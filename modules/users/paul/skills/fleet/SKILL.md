---
name: fleet
description: Trigger this before a heavy or long job, before calling WSL, for mail, browser, Trello, account or API-key work, and when a command is missing.
---

All devices are on Tailscale; the NixOS hosts deploy from `nix-config`'s `main` via comin.

- **phos**: NixOS (Hyprland), daily laptop OS, dual-booting with `phos-win`.
- **phos-win**: Windows on the same laptop, for games and Office.
- **phos-wsl**: NixOS on WSL inside `phos-win`, for Nix and Linux builds; its Git and Nix cannot read a worktree that Windows Git created.
- **saber**: NixOS home server and Tailscale exit node (Jellyfin, Matrix/Element, Home Assistant, Caddy, Cloudflared, PostgreSQL, `llm-gateway`).
- **darkness**: Raspberry Pi 5 NixOS kiosk (labwc, audio, taildrive).
- **zerotwo**: always-on NixOS laptop without a screen, for long-running and unattended work and desktop automation (8 threads, 16 GB, GTX 980M); runs a T3 server.
- **reg**: Android phone.

## Laptop

phos and phos-win are my workstation: heavy or parallel jobs (benchmarks, synthesis, batches of builds) go to `boat` or `hcloud`.

- Projects: one folder per topic (`GeoMesh` is company work, the rest is private), in `C:\Users\paul\Programming` and `~/Programming`.
- Tools: `tectonic`, `pdftotext`, `pdftoppm`, `magick`, `ffmpeg`, `yt-dlp`, `blender`, `jq`, `zstd`, `xz`, `kache`, `cargo-binstall`, `wasm-bindgen`, `wasm-opt`, `tracy-profiler`, Wireshark, RenderDoc; phos adds `make`, `ninja`, `cmake`, `qemu`, `mitmproxy`, and phos-win `7z`, Sysinternals, `usbipd`, Fiddler.
- Accounts: `gh` (Paul1365972), `pass-cli` (Proton Pass, API keys too), `bun x cf` (default private, `--profile geomesh` company), `bun x convex` (company backend).
- Cloud: `hcloud` in the `personal` context (`--context geomesh` is the company, whose servers stay); delete what you rent when the work is done.
  phos-win also has `boat` for parallel disposable sandboxes and `aws` signed in with private and company profiles.

### phos-win

- `C:\Users\paul\GeoMesh` is the company NAS: find things there by listing folders, never by a recursive search, which reads every file over the network.
- An outbound firewall (simplewall) can block a new program until I allow it.
- Call WSL as `wsl -e bash -lc '…'`, with `MSYS_NO_PATHCONV=1` in front from Git Bash; `wsl -- …` empties the command's `$variables`.

## Other machines

The other NixOS hosts have `git`, `rg` and `fd`, phos-wsl and zerotwo also `bun` and `uv`; run anything else with `nix shell nixpkgs#<package> -c <command>`.

### zerotwo

- Reach it with `ssh paul@zerotwo`, the user its agents and desktop run as; `root@zerotwo` for system work.
- Its desktop has no monitor (labwc, 1280x720): T3 threads there open windows on it directly, and `vncdo -s 127.0.0.1::5900` sees and drives it (`capture`, `move`, `click`, `type`, `key`).
- `nvidia-offload <command>` runs a program on the GTX 980M; everything else renders on the Intel GPU.
- `/mnt/hdd` is 900 GB of slow scratch space.

## Services

- Mail: `fastmail` MCP (private), `geomesh-mail` MCP (company).
- Trello: the `trello-official` MCP first; for what it can't do, such as card members, the REST API with the key (username) and token (password) from "Trello API (Claude Code REST)" in the "GeoMesh - API-Keys" vault.
  Change only cards I am a member of.
- Browser: use the T3 preview browser by default; for logged-in work, Company Chrome (`geo-mesh.de`) is reachable via Claude in Chrome only, and Private Chrome has no agent integration.
