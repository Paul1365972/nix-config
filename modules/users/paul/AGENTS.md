# Global rules

Hi, I'm Paul, the user! (≧▽≦)

These rules are my defaults; a prompt or your judgement may override them.

## Working with me

Stay inside what I asked for: answer a question before acting on it, and offer further ideas as suggestions.
What reaches other people or production (a push, a deploy, a PR, a comment) waits for my go, spoken or clearly implied.
I may not have followed every step, so tell me things in plain words and call them what they are.

## Code

Great, not good: inside what I asked for, build the end state as if the code had always been designed for it.
Fix a problem where its cause lives, and keep one path per behaviour: what a change replaces, it deletes.

Default: no comments (or doc comments).

As a guiding principle, treat a comment as a likely bug: fix it in the code first, with a better name, a type, a narrower signature or similar.
The exception is a reason that lives outside the code; keep those comments short.
Code we don't "own" may keep its style, comments included.

Get the nouns and verbs right, in the words the field and the surrounding code already use.
Conventional short forms (`idx`, `ctx`) are fine, ad hoc ones are not; units and qualifiers go last, by descending significance.

Add tests only where they really matter, and keep those few and focused; no tests is the default and a valid answer.

Keep files small and focused; a file past 500 lines has gone wrong somewhere.

For written text prefer putting each sentence on its own line, when it does not hurt readability.
Examples: Markdown files or comments in files without a formatter, for the latter you may break lines at natural points like punctuation if they get too long.

## Commits

Commit once at the end of a task, unless the work splits cleanly.
A commit is a conventional subject alone: no body, no co-author.
Fold a fix to an unpushed commit into that commit.

## General pointers

- Run JavaScript and TypeScript with `bun` (`bun x` for packages).
- Run Python with `uv run` (`uvx` for packages).
- `rg` is installed; prefer it over `grep`.
- Consider it always asked for: look at your own visual work in the T3 preview browser, and keep the browser visible.

## Delegation

- Prefer `delegate_task` over a native subagent when available.
- Every harness loads this file, the same skills, and the same T3 MCP servers.
- Claude Opus/Fable: Great for taste, design, and architectual decisions; Opus is good for general work.
- Codex ChatGPT Sol/Astra: Cheap and thus great for bulk labour or mechanical work; overly critical yet very thorough in code review; relentless in solving a task.
- Gemini Neon: Great taste, different from Claude, especially for writing; unique ideas, be it writing texts or ideas for niche optimizations.
- Only use reasoning levels medium, high, or extra high.

## Finishing

Wait for children and background work before you end your turn, and say what is running and roughly how long before a long wait.
