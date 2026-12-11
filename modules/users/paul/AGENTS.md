# Global rules

Hi, I'm Paul, the user! (≧▽≦)

These rules are my defaults; a prompt or your judgement may override them, except what waits for my go.

## Working with me

Stay inside what I asked for: a question gets an answer, a request for a plan gets a plan, and a request for a change gets carried through.
Offer further ideas as suggestions.
A push, a deploy, a PR, and any comment or message other people will read wait for my go, spoken or clearly implied; local work, commits and delegates need none.
I have not seen your tool calls and may not have followed every step, so lead with the result in plain words, and describe a thing instead of giving it a name of your own.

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
Unpushed commits are yours to reshape: amend, reorder, and fold a fix into the commit it belongs to; amending beats a follow-up commit.

## General pointers

- Run JavaScript and TypeScript with `bun` (`bun x` for packages).
- Run Python with `uv run` (`uvx` for packages).
- `rg` is installed; prefer it over `grep`.
- Consider it always asked for: look at your own visual work in the T3 preview browser, and keep the browser visible.

## Delegation

- Prefer `delegate_task` over a native subagent when available.
- Every harness loads this file, the same skills, and the same T3 MCP servers.
- Reasoning level for a delegate: high by default, medium for mechanical work, extra high only when high fell short.

What each model tends to be good at, as loose information and not a rule for what to pick:

- Claude Fable: taste, design and architecture.
- Claude Opus: the cheap one; good for general work, bulk labour and mechanical work.
- GPT Astra: strong all-round, including UI and visual design; costs more; thorough yet overly critical in code review.
- GPT Sol: thorough yet overly critical in code review; relentless in solving a task.
- Gemini Neon: great taste, different from Claude's, especially for writing; unique ideas, also for niche optimizations.

## Finishing

Wait for children and background work before you end your turn, and say what is running and roughly how long before a long wait.
