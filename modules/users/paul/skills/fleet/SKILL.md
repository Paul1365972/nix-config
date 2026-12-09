---
name: fleet
description: What this and my other machines provide: uncommon tools, accounts and remote compute. Use when a task needs one of those, another machine, or a command missing here.
---

## Fleet

All devices are on Tailscale; the NixOS hosts deploy from `nix-config`'s `main` via comin.

- **phos**: NixOS (Hyprland), daily laptop OS (dual-boots with `phos-win`; `uname` tells which side you are on).
- **phos-win**: Windows on the same laptop, for games and Office.
- **phos-wsl**: NixOS on WSL inside `phos-win`, for Nix and Linux builds; its Nix cannot read a worktree that Windows Git created.
- **saber**: NixOS home server and Tailscale exit node (Jellyfin, Matrix/Element, Home Assistant, Caddy, Cloudflared, PostgreSQL, `llm-gateway`).
- **darkness**: Raspberry Pi 5 NixOS kiosk (labwc, audio, taildrive).
- **reg**: Android phone.

## phos

- Projects live under `~/Programming`, one folder per topic (`GeoMesh` is company work, the rest is private).
- Only `~/Programming/Infra/nix-config` is native; the rest symlinks into `/mnt/windows/Users/paul/Programming`, mounted read-write.
- Extra tools: `make`, `ninja`, `cmake`, `qemu`, `mitmproxy`.

## phos-win

- Projects live under `C:\Users\paul\Programming`, with the same layout.
- An outbound firewall can block a new program until I allow it.
- Extra compute: `boat` for parallel disposable sandboxes; `aws` signed in with private and company profiles.
- Extra tools: `7z`, Sysinternals, `usbipd`, Windows Sandbox, Fiddler.

## Shared

- Cloud: `hcloud` in the `personal` context (`--context geomesh` is the company, whose servers stay); delete what you rent when the work is done.
- Accounts: `gh` (Paul1365972), `pass-cli` (Proton Pass), `bun x cf` (default private, `--profile geomesh` company), `bun x convex` (company backend).
- Mail: `fastmail` MCP (private), `geomesh-mail` MCP (company).
- Trello: the `trello-official` MCP first; for what it can't do, such as card members, the REST API with the key (username) and token (password) from "Trello API (Claude Code REST)" in the "GeoMesh - API-Keys" vault.
- Browser: use the T3 preview browser by default; for logged-in work, Company Chrome (`geo-mesh.de`) is reachable via Claude in Chrome only, and Private Chrome has no agent integration.
  Never close, copy, or debug-launch Chrome.
- Tools: `tectonic`, `pdftotext`, `pdftoppm`, `magick`, `ffmpeg`, `yt-dlp`, `blender`, `jq`, `zstd`, `xz`, `kache`, `cargo-binstall`, `wasm-bindgen`, `wasm-opt`, `tracy`, Wireshark, RenderDoc.
- Missing: `python` (use `uv`), Docker, `sqlite3` (use `bun:sqlite`), `pandoc`.
