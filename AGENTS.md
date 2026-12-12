# Repository Guidelines

comin deploys `main` to every host, so a push is a deploy.

## Working Rules

- Great, not good: build the end state as if the config had always been designed for it, refactoring or deleting whatever stands in the way.
- Fix root causes: when something misbehaves or you meet a workaround, find why it happens and redesign until it cannot, or cut the feature to its honest form and say so.
- Make behaviour deterministic by construction; sleeps, delays, retries, settle-waits, synthetic input and silenced errors are hacks, and hacks never ship.
- Deploys fetch from the caches: an override, patch or unfree package compiles on the host, so keep such builds short, and off hosts too small to compile.
- Write self-explanatory code with no comments; a comment means the code is not readable enough. Exceptions are a constraint the code cannot express or comments that follow our current coding style.
- Get the nouns and verbs right; no abbreviations; units and qualifiers last, by descending significance.
- Keep public documentation to a brief introduction and architecture links for readers borrowing parts of the setup.
- Write one sentence per Markdown source line.

## Codebase

- Every `.nix` file under `modules/` is auto-imported.
- `flake.nix` is generated: edit `flake-file.inputs`, then run `nix run .#write-flake`.
- The instructions and skills every agent loads live in `modules/users/paul/` (`AGENTS.md` and `skills/`), linked into each agent by `scripts/link-agents.ps1`.

## Checks

Run `nix fmt` and `nix flake check --all-systems` before a push; Nix only sees tracked files, so `git add` new ones first.
Try desktop changes in `scripts/shell-sandbox.sh` first, and send no synthetic input to the live session.
