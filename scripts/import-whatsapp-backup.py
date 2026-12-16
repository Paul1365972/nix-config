# /// script
# requires-python = ">=3.12"
# dependencies = ["httpx", "pyyaml", "wa-crypt-tools>=0.1.0"]
# ///
import argparse
import json
import mimetypes
import sqlite3
import sys
import threading
import zlib
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime
from pathlib import Path
from urllib.parse import quote

import httpx
import yaml
from wa_crypt_tools.lib.db.dbfactory import DatabaseFactory
from wa_crypt_tools.lib.key.keyfactory import KeyFactory

SQLITE_MAGIC = b"SQLite format 3\x00"
SPACE = "WhatsApp Archive"
MSGTYPES = {"image": "m.image", "video": "m.video", "audio": "m.audio"}
MAX_BODY_BYTES = 50_000

CHATS = """
SELECT chat._id, jid.user, jid.server, chat.subject,
       count(*) AS messages, min(message.timestamp) AS first, max(message.timestamp) AS last
FROM chat
JOIN jid ON jid._id = chat.jid_row_id
JOIN message ON message.chat_row_id = chat._id
WHERE jid.server IN ('s.whatsapp.net', 'lid', 'g.us')
GROUP BY chat._id
ORDER BY last DESC
"""

MESSAGES = """
SELECT message.key_id, message.from_me, message.timestamp, message.text_data,
       sender.user, sender.server,
       media.message_row_id IS NOT NULL AS has_media,
       media.file_path, media.mime_type, media.media_name, media.media_caption,
       quoted.key_id AS quoted_key_id,
       (SELECT group_concat(option_name, char(10))
        FROM (SELECT option_name FROM message_poll_option
              WHERE message_row_id = message._id ORDER BY _id)) AS poll_options
FROM message
LEFT JOIN jid sender ON sender._id = message.sender_jid_row_id
LEFT JOIN message_media media ON media.message_row_id = message._id
LEFT JOIN message_quoted quoted ON quoted.message_row_id = message._id
WHERE message.chat_row_id = ? AND (message.text_data <> '' OR media.message_row_id IS NOT NULL)
ORDER BY message.timestamp, message._id
"""

STATE = """
PRAGMA journal_mode = WAL;
PRAGMA synchronous = NORMAL;
CREATE TABLE IF NOT EXISTS room (jid TEXT PRIMARY KEY, room_id TEXT NOT NULL);
CREATE TABLE IF NOT EXISTS member (room_id TEXT, user_id TEXT, PRIMARY KEY (room_id, user_id));
CREATE TABLE IF NOT EXISTS event (jid TEXT, key_id TEXT, event_id TEXT NOT NULL, PRIMARY KEY (jid, key_id));
"""


def open_backup(path: Path, key: str | None) -> sqlite3.Connection:
    with path.open("rb") as file:
        if file.read(len(SQLITE_MAGIC)) == SQLITE_MAGIC:
            plain = SQLITE_MAGIC + file.read()
        else:
            file.seek(0)
            decoded = KeyFactory.new("".join((key or "").split()))
            if decoded is None:
                sys.exit("an encrypted backup needs --key with the 64 hex digits of its key")
            encrypted = DatabaseFactory.from_file(file)
            try:
                plain = zlib.decompressobj().decompress(encrypted.decrypt(decoded, file.read()))
            except zlib.error:
                plain = b""
            if not plain.startswith(SQLITE_MAGIC):
                sys.exit("the backup did not decrypt to an SQLite database; check the key")
    backup = sqlite3.connect(":memory:", check_same_thread=False)
    backup.deserialize(plain)
    backup.executescript(
        "CREATE INDEX IF NOT EXISTS _wa_msg_chat ON message(chat_row_id, timestamp, _id);"
        "CREATE INDEX IF NOT EXISTS _wa_poll_msg ON message_poll_option(message_row_id, _id);"
    )
    backup.row_factory = sqlite3.Row
    return backup


def ghost_of(user: str, server: str, homeserver_name: str) -> str:
    return f"@whatsapp_{'lid-' if server == 'lid' else ''}{user}:{homeserver_name}"


def chat_name(chat: sqlite3.Row) -> str:
    return chat["subject"] or (f"+{chat['user']}" if chat["server"] == "s.whatsapp.net" else chat["user"])


def day(timestamp_ms: int) -> str:
    return datetime.fromtimestamp(timestamp_ms / 1000).date().isoformat()


def media_file(message: sqlite3.Row, media_root: Path) -> Path | None:
    path = media_root / message["file_path"] if message["file_path"] else None
    return path if path and path.is_file() else None


def fit_body(text: str) -> str:
    if len(json.dumps(text)) <= MAX_BODY_BYTES:
        return text
    suffix = "\n[truncated]"
    low, high = 0, len(text)
    while low < high:
        mid = (low + high + 1) // 2
        if len(json.dumps(text[:mid] + suffix)) <= MAX_BODY_BYTES:
            low = mid
        else:
            high = mid - 1
    return text[:low] + suffix


class Matrix:
    def __init__(self, args: argparse.Namespace):
        limits = httpx.Limits(
            max_connections=max(20, args.workers * 4), max_keepalive_connections=max(20, args.workers * 2)
        )
        self.http = httpx.Client(base_url=args.homeserver, timeout=300, limits=limits)
        self.me = args.user
        self.server_name = args.user.split(":", 1)[1]
        self.tokens = {
            own: yaml.safe_load(registration.read_text())["as_token"]
            for own, registration in ((True, args.double_puppet_registration), (False, args.registration))
        }
        self.max_upload_size = self.call("GET", "media/v3/config", self.me).json().get("m.upload.size")

    def call(self, method: str, path: str, user: str, accept: int | None = None, **request) -> httpx.Response:
        response = self.http.request(
            method,
            f"/_matrix/{path}",
            params={"user_id": user, **request.pop("params", {})},
            headers={"Authorization": f"Bearer {self.tokens[user == self.me]}", **request.pop("headers", {})},
            **request,
        )
        if response.status_code != accept:
            response.raise_for_status()
        return response

    def create_room(self, name: str | None, creation_content: dict) -> str:
        room = {"preset": "private_chat", "creation_content": {"m.federate": False, **creation_content}}
        if name:
            room["name"] = name
        return self.call("POST", "client/v3/createRoom", self.me, json=room).json()["room_id"]

    def join_as_ghost(self, room_id: str, ghost: str) -> None:
        registration = {"type": "m.login.application_service", "username": ghost[1:].split(":", 1)[0]}
        self.call("POST", "client/v3/register", ghost, accept=400, json=registration)
        self.call("POST", f"client/v3/rooms/{quote(room_id)}/invite", self.me, json={"user_id": ghost})
        self.call("POST", f"client/v3/rooms/{quote(room_id)}/join", ghost, json={})

    def upload(self, file: Path, name: str, mime_type: str, sender: str) -> str | None:
        if self.max_upload_size is not None and file.stat().st_size > self.max_upload_size:
            return None
        response = self.call(
            "POST",
            "media/v3/upload",
            sender,
            accept=413,
            params={"filename": name},
            headers={"Content-Type": mime_type},
            content=file.read_bytes(),
        )
        return None if response.status_code == 413 else response.json()["content_uri"]

    def send(self, room_id: str, sender: str, key_id: str, timestamp_ms: int, content: dict) -> str:
        path = f"client/v3/rooms/{quote(room_id)}/send/m.room.message/whatsapp-backup-{quote(key_id, safe='')}"
        return self.call("PUT", path, sender, params={"ts": timestamp_ms}, json=content).json()["event_id"]


class Import:
    def __init__(self, matrix: Matrix, state: sqlite3.Connection, media_root: Path):
        self.matrix = matrix
        self.state = state
        self.media_root = media_root
        self.lock = threading.Lock()
        self.space_id = self.room(SPACE, SPACE, {"type": "m.space"})

    def lookup(self, query: str, *values: str) -> str | None:
        with self.lock:
            row = self.state.execute(query, values).fetchone()
            return row and row[0]

    def room(self, jid: str, name: str | None, creation_content: dict) -> str:
        room_id = self.lookup("SELECT room_id FROM room WHERE jid = ?", jid)
        if room_id is None:
            room_id = self.matrix.create_room(name, creation_content)
            with self.lock:
                self.state.execute("INSERT INTO room VALUES (?, ?)", (jid, room_id))
        return room_id

    def chat_room(self, jid: str, name: str | None) -> str:
        room_id = self.room(jid, name, {})
        child = f"client/v3/rooms/{quote(self.space_id)}/state/m.space.child/{quote(room_id)}"
        self.matrix.call("PUT", child, self.matrix.me, json={"via": [self.matrix.server_name]})
        return room_id

    def ensure_joined(self, room_id: str, sender: str) -> None:
        member = (room_id, sender)
        if sender != self.matrix.me and not self.lookup(
            "SELECT 1 FROM member WHERE room_id = ? AND user_id = ?", *member
        ):
            self.matrix.join_as_ghost(room_id, sender)
            with self.lock:
                self.state.execute("INSERT INTO member VALUES (?, ?)", member)

    def content(self, message: sqlite3.Row, sender: str) -> dict:
        text = message["text_data"] or message["media_caption"] or ""
        if message["poll_options"]:
            options = enumerate(message["poll_options"].split("\n"), 1)
            text = "\n".join([text, "", *(f"{number}. {option}" for number, option in options)])
        if not message["has_media"]:
            return {"msgtype": "m.text", "body": fit_body(text)}
        file = media_file(message, self.media_root)
        name = message["media_name"] or Path(message["file_path"] or "attachment").name
        mime_type = message["mime_type"] or mimetypes.guess_type(name)[0] or "application/octet-stream"
        url = file and self.matrix.upload(file, name, mime_type, sender)
        if not url:
            reason = "is too large for the homeserver" if file else "is not in the backup"
            return {"msgtype": "m.notice", "body": fit_body("\n\n".join(filter(None, [f"[{name} {reason}]", text])))}
        return {
            "msgtype": MSGTYPES.get(mime_type.split("/")[0], "m.file"),
            "body": fit_body(text or name),
            "filename": name,
            "url": url,
            "info": {"mimetype": mime_type, "size": file.stat().st_size},
        }

    def message(self, jid: str, room_id: str, chat: sqlite3.Row, message: sqlite3.Row) -> None:
        if message["from_me"]:
            sender = self.matrix.me
        else:
            origin = message if message["user"] else chat
            sender = ghost_of(origin["user"], origin["server"], self.matrix.server_name)
        self.ensure_joined(room_id, sender)
        content = self.content(message, sender)
        quoted = message["quoted_key_id"] and self.lookup(
            "SELECT event_id FROM event WHERE jid = ? AND key_id = ?", jid, message["quoted_key_id"]
        )
        if quoted:
            content["m.relates_to"] = {"m.in_reply_to": {"event_id": quoted}}
        event_id = self.matrix.send(room_id, sender, message["key_id"], message["timestamp"], content)
        with self.lock:
            self.state.execute("INSERT INTO event VALUES (?, ?, ?)", (jid, message["key_id"], event_id))

    def chat(self, jid: str, chat: sqlite3.Row, pending: list[sqlite3.Row]) -> None:
        room_id = self.chat_room(jid, chat["subject"] or None)
        if chat["server"] != "g.us":
            self.ensure_joined(room_id, ghost_of(chat["user"], chat["server"], self.matrix.server_name))
        for message in pending:
            self.message(jid, room_id, chat, message)


def main() -> None:
    parser = argparse.ArgumentParser(description="Import a WhatsApp Android backup into Matrix rooms under one space.")
    parser.add_argument("mode", choices=["inspect", "import", "dry-run"])
    parser.add_argument("backup", type=Path, help="msgstore.db, plain or as .crypt15")
    parser.add_argument("--key", help="the 64 hex digits of the backup key")
    parser.add_argument("--media", type=Path, default=Path(), help="the phone's WhatsApp folder, holding Media/")
    parser.add_argument("--state", type=Path, default=Path("whatsapp-import-state.db"))
    parser.add_argument("--homeserver", default="http://127.0.0.1:8008")
    parser.add_argument("--user", default="@paul:matrix.paul.moe")
    parser.add_argument(
        "--registration", type=Path, default=Path("/var/lib/mautrix-whatsapp/whatsapp-registration.yaml")
    )
    parser.add_argument(
        "--double-puppet-registration", type=Path, default=Path("/var/lib/matrix-double-puppet/registration.yaml")
    )
    parser.add_argument("--workers", type=int, default=6, help="number of chats to import concurrently")
    args = parser.parse_args()

    backup = open_backup(args.backup, args.key)
    chats = backup.execute(CHATS).fetchall()
    if args.mode == "inspect":
        for chat in chats:
            print(f"{chat_name(chat)}: {chat['messages']} messages, {day(chat['first'])} to {day(chat['last'])}")
        return
    writes = args.mode == "import"
    state = sqlite3.connect(
        args.state if writes or args.state.exists() else ":memory:", isolation_level=None, check_same_thread=False
    )
    state.executescript(STATE)
    importer = Import(Matrix(args), state, args.media) if writes else None
    backup_lock = threading.Lock()

    def process(chat: sqlite3.Row) -> None:
        jid = f"{chat['user']}@{chat['server']}"
        with importer.lock if importer else backup_lock:
            imported = {key_id for (key_id,) in state.execute("SELECT key_id FROM event WHERE jid = ?", (jid,))}
        with backup_lock:
            pending = [
                message for message in backup.execute(MESSAGES, (chat["_id"],)) if message["key_id"] not in imported
            ]
        missing = sum(1 for message in pending if message["has_media"] and not media_file(message, args.media))
        if pending or not importer:
            print(
                f"{chat_name(chat)}: {len(pending)} to import, {len(imported)} done, {missing} media files missing",
                flush=True,
            )
        if importer and pending:
            importer.chat(jid, chat, pending)
            print(f"finished {chat_name(chat)}: {len(pending)} imported", flush=True)

    if importer and args.workers > 1:
        with ThreadPoolExecutor(max_workers=args.workers) as pool:
            for future in [pool.submit(process, chat) for chat in chats]:
                future.result()
    else:
        for chat in chats:
            process(chat)


if __name__ == "__main__":
    main()
