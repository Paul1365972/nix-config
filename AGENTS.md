# nix-config

comin deploys `main` to every host, so a push is a deploy.

## Working Rules

- Where only a workaround would do, cut the feature to its honest form and say so.
- Make behaviour deterministic by construction; sleeps, delays, retries, settle-waits, synthetic input and silenced errors are hacks, and hacks never ship.
- Deploys fetch from the caches: an override, patch or unfree package compiles on the host, so keep such builds short, and off hosts too small to compile.
- Keep public documentation to a brief introduction and architecture links for readers borrowing parts of the setup.

## Codebase

- Every `.nix` file under `modules/` is auto-imported.
- `flake.nix` is generated: edit `flake-file.inputs`, then run `nix run .#write-flake`.
- The instructions and skills every agent loads live in `modules/users/paul/` (`AGENTS.md` and `skills/`), linked into each agent by `scripts/link-agents.ps1`.

## Checks

Run `nix fmt` and `nix flake check --all-systems` before a push; Nix only sees tracked files, so `git add` new ones first.
Try desktop changes in `scripts/shell-sandbox.sh` first, and send no synthetic input to the live session.
