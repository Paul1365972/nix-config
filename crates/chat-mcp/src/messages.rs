use chrono::{DateTime, Local, NaiveDate, NaiveDateTime, NaiveTime, SecondsFormat};
use rmcp::schemars::{self, JsonSchema};
use serde::{Deserialize, Serialize};
use tokio_postgres::{Client, Row, types::ToSql};

use crate::{
    Config, db,
    error::Error,
    media::{self, Media},
};

const MESSAGES: &str = r"
SELECT e.event_id, e.room_id, room.name AS chat, e.origin_server_ts, e.stream_ordering,
       coalesce(profile.displayname, e.sender) AS sender,
       e.sender = $1 AS from_me,
       nullif(regexp_replace(coalesce(live.content ->> 'msgtype', e.type), '^m\.', ''), 'text') AS kind,
       CASE WHEN media.media_id IS NULL THEN live.content ->> 'body'
            ELSE nullif(live.content ->> 'body', coalesce(live.content ->> 'filename', live.content ->> 'body'))
       END AS text,
       original.content #>> '{m.relates_to,m.in_reply_to,event_id}' AS reply_to,
       edit.content IS NOT NULL AS edited,
       media.media_id, media.media_type, media.media_length::bigint AS media_length,
       coalesce(live.content ->> 'filename', live.content ->> 'body') AS filename
FROM events e
JOIN local_current_membership joined
  ON joined.room_id = e.room_id AND joined.user_id = $1 AND joined.membership = 'join'
JOIN event_json ON event_json.event_id = e.event_id
CROSS JOIN LATERAL (SELECT event_json.json::json -> 'content' AS content) original
LEFT JOIN LATERAL (
    SELECT edit_json.json::json #> '{content,m.new_content}' AS content
    FROM event_relations relation
    JOIN events e2 ON e2.event_id = relation.event_id AND e2.sender = e.sender AND e2.room_id = e.room_id
    JOIN event_json edit_json ON edit_json.event_id = e2.event_id
    WHERE relation.relates_to_id = e.event_id AND relation.relation_type = 'm.replace'
      AND NOT EXISTS (SELECT FROM redactions WHERE redacts = e2.event_id)
    ORDER BY e2.origin_server_ts DESC, e2.stream_ordering DESC
    LIMIT 1
) edit ON true
CROSS JOIN LATERAL (SELECT coalesce(edit.content, original.content) AS content) live
LEFT JOIN local_media_repository media
  ON starts_with(live.content ->> 'url', $2)
 AND media.media_id = substr(live.content ->> 'url', length($2) + 1)
 AND media.quarantined_by IS NULL
LEFT JOIN room_stats_state room ON room.room_id = e.room_id
LEFT JOIN profiles profile ON profile.full_user_id = e.sender
WHERE e.type IN ('m.room.message', 'm.sticker') AND NOT e.outlier
  AND NOT EXISTS (SELECT FROM event_relations WHERE event_id = e.event_id AND relation_type = 'm.replace')
  AND NOT EXISTS (SELECT FROM redactions WHERE redacts = e.event_id)";

const MATCHES_SEARCH: &str = "e.event_id IN (
    SELECT coalesce(relation.relates_to_id, hit.event_id)
    FROM event_search hit
    LEFT JOIN event_relations relation
      ON relation.event_id = hit.event_id AND relation.relation_type = 'm.replace'
    WHERE hit.key = 'content.body' AND hit.vector @@ websearch_to_tsquery('english', ?))";

const JOINED_CHAT: &str = "
SELECT FROM local_current_membership WHERE room_id = $1 AND user_id = $2 AND membership = 'join'";

#[derive(Clone, Copy, Default, Deserialize, Serialize, JsonSchema)]
#[serde(rename_all = "lowercase")]
#[schemars(inline)]
pub enum Kind {
    #[default]
    Any,
    Media,
    Image,
    Video,
    Audio,
    File,
}

impl Kind {
    fn msgtype(self) -> Option<&'static str> {
        match self {
            Kind::Any | Kind::Media => None,
            Kind::Image => Some("m.image"),
            Kind::Video => Some("m.video"),
            Kind::Audio => Some("m.audio"),
            Kind::File => Some("m.file"),
        }
    }
}

#[derive(Clone, Copy)]
pub struct Position {
    ts: i64,
    stream: i64,
}

impl Position {
    fn at_time(ts: i64) -> Position {
        let stream = i64::MIN;
        Position { ts, stream }
    }

    pub fn predecessor(self) -> Position {
        let stream = self.stream - 1;
        Position { stream, ..self }
    }
}

#[derive(Default)]
pub struct Filter<'a> {
    pub chat_id: Option<&'a str>,
    pub event_id: Option<&'a str>,
    pub query: Option<&'a str>,
    pub kind: Kind,
    pub after: Option<Position>,
    pub before: Option<Position>,
}

#[derive(Serialize)]
pub struct Message {
    pub event_id: String,
    #[serde(skip_serializing_if = "Option::is_none")]
    chat_id: Option<String>,
    #[serde(skip_serializing_if = "Option::is_none")]
    chat: Option<String>,
    at: String,
    sender: String,
    #[serde(skip_serializing_if = "std::ops::Not::not")]
    from_me: bool,
    #[serde(skip_serializing_if = "Option::is_none")]
    kind: Option<String>,
    #[serde(skip_serializing_if = "Option::is_none")]
    text: Option<String>,
    #[serde(skip_serializing_if = "Option::is_none")]
    reply_to: Option<String>,
    #[serde(skip_serializing_if = "std::ops::Not::not")]
    edited: bool,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub media: Option<Media>,
    #[serde(skip)]
    pub room_id: String,
    #[serde(skip)]
    pub position: Position,
}

struct Statement<'a> {
    sql: String,
    values: Vec<&'a (dyn ToSql + Sync)>,
}

impl<'a> Statement<'a> {
    fn and(&mut self, condition: &str, values: &[&'a (dyn ToSql + Sync)]) {
        let mut condition = condition.to_owned();
        for value in values {
            self.values.push(*value);
            condition = condition.replacen('?', &format!("${}", self.values.len()), 1);
        }
        self.sql += "\n  AND ";
        self.sql += &condition;
    }
}

pub struct Reader<'a> {
    config: &'a Config,
    synapse: Client,
    mxc_prefix: String,
}

impl<'a> Reader<'a> {
    pub async fn open(config: &'a Config) -> Result<Reader<'a>, Error> {
        Ok(Reader {
            config,
            synapse: db::synapse(config).await?,
            mxc_prefix: format!("mxc://{}/", config.user.server_name),
        })
    }

    pub async fn page(
        &self,
        filter: &Filter<'_>,
        newest_first: bool,
        limit: usize,
    ) -> Result<(Vec<Message>, bool), Error> {
        let mut messages = self.fetch(filter, newest_first, limit + 1).await?;
        let has_more = messages.len() > limit;
        messages.truncate(limit);
        if newest_first {
            messages.reverse();
        }
        Ok((messages, has_more))
    }

    pub async fn message(&self, event_id: &str) -> Result<Message, Error> {
        let filter = Filter {
            event_id: Some(event_id),
            ..Filter::default()
        };
        self.fetch(&filter, true, 1).await?.pop().ok_or_else(|| {
            Error::Invalid(format!("no message {event_id} in a chat the user is in"))
        })
    }

    pub async fn position(&self, bound: &str) -> Result<Position, Error> {
        if bound.starts_with('$') {
            return Ok(self.message(bound).await?.position);
        }
        parse_time(bound).map(Position::at_time).ok_or_else(|| {
            Error::Invalid(format!(
                "`{bound}` is neither an event_id nor a time such as 2026-03-01 or 2026-03-01T18:30"
            ))
        })
    }

    pub async fn require_chat(&self, chat_id: &str) -> Result<(), Error> {
        let user = &self.config.user.mxid;
        match self
            .synapse
            .query_opt(JOINED_CHAT, &[&chat_id, user])
            .await?
        {
            Some(_) => Ok(()),
            None => Err(Error::Invalid(format!(
                "the user is in no chat {chat_id}; take the chat_id from list_chats"
            ))),
        }
    }

    async fn fetch(
        &self,
        filter: &Filter<'_>,
        newest_first: bool,
        limit: usize,
    ) -> Result<Vec<Message>, Error> {
        let msgtype = filter.kind.msgtype();
        let mut statement = Statement {
            sql: MESSAGES.to_owned(),
            values: vec![&self.config.user.mxid, &self.mxc_prefix],
        };
        if let Some(chat_id) = &filter.chat_id {
            statement.and("e.room_id = ?", &[chat_id]);
        }
        if let Some(event_id) = &filter.event_id {
            statement.and("e.event_id = ?", &[event_id]);
        }
        if let Some(query) = &filter.query {
            statement.and(MATCHES_SEARCH, &[query]);
        }
        if let Some(msgtype) = &msgtype {
            statement.and("live.content ->> 'msgtype' = ?", &[msgtype]);
        }
        if matches!(filter.kind, Kind::Media) {
            statement.and("media.media_id IS NOT NULL", &[]);
        }
        if let Some(after) = &filter.after {
            statement.and(
                "(e.origin_server_ts, e.stream_ordering) > (?, ?)",
                &[&after.ts, &after.stream],
            );
        }
        if let Some(before) = &filter.before {
            statement.and(
                "(e.origin_server_ts, e.stream_ordering) < (?, ?)",
                &[&before.ts, &before.stream],
            );
        }
        let direction = if newest_first { "DESC" } else { "ASC" };
        statement.sql += &format!(
            "\nORDER BY e.origin_server_ts {direction}, e.stream_ordering {direction} LIMIT {limit}"
        );

        let rows = self
            .synapse
            .query(&statement.sql, &statement.values)
            .await?;
        let in_one_chat = filter.chat_id.is_some();
        rows.iter()
            .map(|row| self.message_from(row, in_one_chat))
            .collect()
    }

    fn message_from(&self, row: &Row, in_one_chat: bool) -> Result<Message, Error> {
        let room_id: String = row.try_get("room_id")?;
        let ts: i64 = row.try_get("origin_server_ts")?;
        let filename: Option<String> = row.try_get("filename")?;
        let media = row
            .try_get::<_, Option<String>>("media_id")?
            .map(|id| -> Result<Media, Error> {
                Ok(Media {
                    download_url: media::download_url(self.config, &id, filename.as_deref()),
                    id,
                    filename,
                    mime_type: row.try_get("media_type")?,
                    size_bytes: row.try_get("media_length")?,
                })
            })
            .transpose()?;
        Ok(Message {
            event_id: row.try_get("event_id")?,
            chat_id: (!in_one_chat).then(|| room_id.clone()),
            chat: if in_one_chat {
                None
            } else {
                row.try_get("chat")?
            },
            at: format_time(ts),
            sender: row.try_get("sender")?,
            from_me: row.try_get("from_me")?,
            kind: row.try_get("kind")?,
            text: row.try_get("text")?,
            reply_to: row.try_get("reply_to")?,
            edited: row.try_get("edited")?,
            media,
            room_id,
            position: Position {
                ts,
                stream: row.try_get("stream_ordering")?,
            },
        })
    }
}

pub fn format_time(ts: i64) -> String {
    DateTime::from_timestamp_millis(ts)
        .unwrap_or_default()
        .with_timezone(&Local)
        .to_rfc3339_opts(SecondsFormat::Secs, false)
}

fn parse_time(text: &str) -> Option<i64> {
    if let Ok(time) = DateTime::parse_from_rfc3339(text) {
        return Some(time.timestamp_millis());
    }
    let local = NaiveDateTime::parse_from_str(text, "%Y-%m-%dT%H:%M:%S")
        .or_else(|_| NaiveDateTime::parse_from_str(text, "%Y-%m-%dT%H:%M"))
        .or_else(|_| {
            NaiveDate::parse_from_str(text, "%Y-%m-%d").map(|date| date.and_time(NaiveTime::MIN))
        })
        .ok()?;
    Some(
        local
            .and_local_timezone(Local)
            .earliest()?
            .timestamp_millis(),
    )
}
