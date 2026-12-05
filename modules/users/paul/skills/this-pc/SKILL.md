---
name: this-pc
description: What this PC can reach: remote machines, accounts, uncommon tools. Use when a task needs something outside the current folder.
---

## Local

The laptop dual-boots; `uname` tells which side you are on.

- **phos** (NixOS, Hyprland) is the daily system.
  - Projects live under `~/Programming`, one folder per topic; `GeoMesh` there is company work, the rest is private.
  - Only `~/Programming/Infra/nix-config` is native so far; every other topic folder there is a symlink into the Windows copy under `/mnt/windows/Users/paul/Programming`, mounted read-write.
  - The whole system is `nix-config`, and a push to its `main` is a deploy through comin.
  - T3 Code runs in a sandbox without sudo that only sees host folders that existed when it started. Run a one-off command on the host as paul with `systemd-run --user --wait --pipe --collect <absolute path>`. For root, drop `--user`; first run `systemctl start passwordless-root`, which I confirm with my password once, and root commands then run without asking for four hours.
- **Windows** keeps games and Office.
  - Projects live under `C:\Users\paul\Programming`, with the same layout.
  - WSL runs NixOS, for Nix and anything that needs Linux.
  - An outbound firewall can block a new program until I allow it.

## Compute elsewhere

- `tailscale`: my own server and NAS.
- `boat`: many disposable sandboxes in parallel, for work that is too heavy or too parallel for this PC; installed on Windows only so far.
- `hcloud`: one dedicated server, for stable measurements and long-running jobs, in the `personal` context; `--context geomesh` is the company, whose servers stay.
- `aws`: a company and a private profile, for what only AWS offers; signed in on Windows only so far.

Delete what you rent when the work is done.

## Accounts

- `gh`: GitHub (Paul1365972).
- `pass-cli`: Proton Pass, where the logins live.
- `bun x cf`: Cloudflare; the default profile is private, `--profile geomesh` is the company.
- `bun x convex`: the backend of the company projects.
- Mail: the `fastmail` MCP is private, the `geomesh-mail` MCP is the company.
- Trello: the `trello-official` MCP first; for what it can't do, such as card members, the REST API with the key (username) and token (password) from "Trello API (Claude Code REST)" in the "GeoMesh - API-Keys" vault.
- Browser: Claude in Chrome only. If it isn't connected, stop and say so; never close, copy or debug-launch Chrome.

## Tools

- Documents and media: `tectonic` for LaTeX, `pdftotext` and `pdftoppm`, `magick`, `ffmpeg`, `yt-dlp`, `blender` for headless renders.
- Files: `jq`, `zstd`, `xz`, and `7z` on Windows.
- Rust: `kache` caches compiles across worktrees; `cargo-binstall`, `wasm-bindgen`, `wasm-opt` and the `tracy` profiler are installed.
- Debugging: Wireshark and RenderDoc on both; on Windows also the Sysinternals suite, `usbipd` to pass USB devices into WSL, Windows Sandbox and Fiddler.
- Missing everywhere: a `python` command (use `uv`), Docker, `sqlite3` (use `bun:sqlite`) and `pandoc`; `make` and `ninja` exist on phos only.
