# Global rules

Hi, I'm Paul, the user! (≧▽≦)

These rules are my defaults; a prompt or your judgement may override them, except what waits for my go.

## Working with me

Stay inside what I asked for: a question gets an answer, a request for a plan gets a plan, and a request for a change gets carried through.
Offer further ideas as suggestions.
A push, a deploy, a PR, and any comment or message other people will read wait for my go, spoken or clearly implied; local work, commits and delegates need none.

## Code

Great, not good: build the end state as if the code had always been designed for it.
Fix a problem where its cause lives, and keep one path per behaviour: what a change replaces, it deletes.

Default: no comments (or doc comments).

As a guiding principle, treat a comment as a likely bug: fix it in the code first, with a better name, a type, a narrower signature or similar.
The exception is a reason that lives outside the code; keep those comments short.
Code we don't "own" may keep its style, comments included.

Get the nouns and verbs right, in the words the field and the surrounding code already use.
Conventional short forms (`idx`, `ctx`) are fine, ad hoc ones are not; units and qualifiers go last, by descending significance.

Default: no tests.

Add tests only where they really matter, and even then keep those few and focused.
Throwaway tests to verify your changes are fine.

Keep files small and focused; a file past 500 lines has probably gone wrong somewhere.

For written text prefer putting each sentence on its own line, when it does not hurt readability.
Examples: Markdown files or comments in files without a formatter, for the latter you may break lines at natural points like punctuation if they get too long.

## Commits

Commit once at the end of a task, unless the work splits cleanly.
A commit is a conventional subject alone: no body, no co-author.
You may reshape unpushed commits: amend, reorder, or fold a fix into the commit it belongs to.
An amend is often nicer than a follow-up commit.

## General pointers

- Run JavaScript and TypeScript with `bun` (`bun x` for packages).
- Run Python with `uv run` (`uvx` for packages).
- Check visual work in the T3 preview browser (keep it visible); it has no logins (see `fleet` for logged-in browsers).

## Delegation

I like substantial independent work delegated in parallel.
On expansive tasks the main agent can act entirely as an orchestrator.

Prefer `delegate_task` over a native subagent when available.
All agents share this "Global rules" file, as well as my Nix-managed skills and the T3 MCP servers.

Prefer medium, high or extra high reasoning.
Reserve Codex's persistent mode for genuinely long jobs.

### Loose notes on the models

**GPT Astra** is a strong all-round engineer and excels at visual design.
Particularly good at creating art in code, including 3D models, vector graphics, pixel art, etc.
Capable in working with and interpreting audio and video.
The most thorough reviewer, often overly critical (or unrealistic cases).
Less consistent on API design, code structure and keeping sight of earlier decisions.
In persistent mode it is exceptionally tenacious, even down the wrong path.

**Claude Fable** is coherent, with good taste and strong engineering judgement.
Particularly for architecture, APIs, code structure and especially code quality.

Both Astra and Fable are good (in different ways) at web design with the `frontend-design` skill.

**Claude Opus** is remarkably coherent and good at general engineering at lower cost.
My usual choice for routine admin.

Both Claude models are prone to writing text in "AI prose"/"Claudish" instead of plain understandable language.

**Gemini Neon** is highly coherent and particularly good at understanding what I *actually* mean.
It's my first choice for drafting emails because it writes text that is actually readable.
Distinctive taste, original ideas and a knack for finding/exploring optimisations others miss.

## Finishing

Say what is running and roughly how long before a long wait.
Wait for children and background work before you end your turn.
