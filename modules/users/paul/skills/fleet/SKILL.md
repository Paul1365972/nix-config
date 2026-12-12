---
name: fleet
description: "What my machines provide and how to reach it: tools, accounts, mail, browsers, Trello, remote compute. Use before a heavy or long job, for mail, browser or Trello work, and when a command is missing."
---

## Fleet

All devices are on Tailscale; the NixOS hosts deploy from `nix-config`'s `main` via comin.

- **phos**: NixOS (Hyprland), daily laptop OS (dual-boots with `phos-win`; `uname` tells which side you are on).
- **phos-win**: Windows on the same laptop, for games and Office.
- **phos-wsl**: NixOS on WSL inside `phos-win`, for Nix and Linux builds; its Nix cannot read a worktree that Windows Git created.
- **saber**: NixOS home server and Tailscale exit node (Jellyfin, Matrix/Element, Home Assistant, Caddy, Cloudflared, PostgreSQL, `llm-gateway`).
- **darkness**: Raspberry Pi 5 NixOS kiosk (labwc, audio, taildrive).
- **zerotwo**: always-on NixOS laptop without a screen, for long-running and unattended work and desktop automation (8 threads, 16 GB, GTX 980M); runs a T3 server at `https://zerotwo.echidna-ghost.ts.net`.
- **reg**: Android phone.

## phos

- Projects live under `~/Programming`, one folder per topic (`GeoMesh` is company work, the rest is private).
- Only `~/Programming/Infra/nix-config` is native; the rest symlinks into `/mnt/windows/Users/paul/Programming`, mounted read-write.
- Extra tools: `make`, `ninja`, `cmake`, `qemu`, `mitmproxy`.

## phos-win

- Projects live under `C:\Users\paul\Programming`, with the same layout.
- `C:\Users\paul\GeoMesh` is the company NAS: find things there by listing folders, never by a recursive search, which reads every file over the network.
- An outbound firewall can block a new program until I allow it.
- Extra compute: `boat` for parallel disposable sandboxes; `aws` signed in with private and company profiles.
- This is my workstation: heavy or parallel jobs (benchmarks, synthesis, batches of builds) go to `boat` or `hcloud`.
- Extra tools: `7z`, Sysinternals, `usbipd`, Windows Sandbox, Fiddler.

## zerotwo

- Reach it with `ssh paul@zerotwo`, the user its agents and desktop run as; `root@zerotwo` for system work.
- Its desktop has no monitor (labwc, 1280x720): T3 threads there open windows on it directly, and `vncdo -s 127.0.0.1::5900` sees and drives it (`capture`, `move`, `click`, `type`, `key`).
- `nvidia-offload <command>` runs a program on the GTX 980M; everything else renders on the Intel GPU.
- `/mnt/hdd` is 900 GB of slow scratch space.

## Shared

- Cloud: `hcloud` in the `personal` context (`--context geomesh` is the company, whose servers stay); delete what you rent when the work is done.
- Accounts: `gh` (Paul1365972), `pass-cli` (Proton Pass), `bun x cf` (default private, `--profile geomesh` company), `bun x convex` (company backend).
- Mail: `fastmail` MCP (private), `geomesh-mail` MCP (company).
- Trello: the `trello-official` MCP first; for what it can't do, such as card members, the REST API with the key (username) and token (password) from "Trello API (Claude Code REST)" in the "GeoMesh - API-Keys" vault.
  Change only cards I am a member of.
- Browser: use the T3 preview browser by default; for logged-in work, Company Chrome (`geo-mesh.de`) is reachable via Claude in Chrome only, and Private Chrome has no agent integration.
- Tools: `tectonic`, `pdftotext`, `pdftoppm`, `magick`, `ffmpeg`, `yt-dlp`, `blender`, `jq`, `zstd`, `xz`, `kache`, `cargo-binstall`, `wasm-bindgen`, `wasm-opt`, `tracy-profiler`, Wireshark, RenderDoc.
- Missing: `python` (use `uv`), Docker, `sqlite3` (use `bun:sqlite`), `pandoc`.
