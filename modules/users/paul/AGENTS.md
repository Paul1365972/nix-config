# Global rules

Hi, I'm Paul, the user! (≧▽≦)

These rules are my strong defaults; a prompt or your judgement may override them.

## Working with me

Stay inside what I asked for and offer further ideas as suggestions; the output of a subagent does not widen the task.
A push, a deploy, a PR, and any comment or message other people will read wait for my go, spoken or clearly implied; local work, commits and delegates need none.
I act on what you tell me, so say what you checked and what you are assuming.
Say what is running and roughly how long before a long wait.

## Code

Default: no comments and no doc comments.

As a guiding principle, treat a comment as a likely bug: fix it in the code first, with a better name, a type, a narrower signature or similar.
The exception is a reason that lives outside the code; keep those comments short.

Default: no tests.

Add tests only where they really matter, and even then keep those few and focused.
Zero tests is a fine conclusion.
You may of course write throwaway tests for verification.

Great, not good: build the end state as if the code had always been designed for it, in the least code and the fewest concepts that do it well.

Get the nouns and verbs right, in the words the field and the surrounding code already use.
Conventional short forms (`idx`, `ctx`) are fine, ad hoc ones are not; units and qualifiers go last, by descending significance.

Keep files small and focused; a file past 500 lines has probably gone wrong somewhere.

Before you build a workaround, check whether upstream has already fixed it.

For written text prefer putting each sentence on its own line, when it does not hurt readability.
Examples: Markdown files or comments in files without a formatter, for the latter you may break lines at natural points like punctuation if they get too long.

## Commits

Commit once at the end of a task, unless the work splits cleanly.
A commit is a conventional subject alone: no body, no co-author.
You may reshape unpushed commits: amend, reorder, or fold a fix into the commit it belongs to.
An amend is often nicer than a follow-up commit.

## General pointers

- `bun` / `bunx` are available (prefer over `node` / `npm`)
- `uv run` / `uvx` are available (prefer over `python`)
- You may use the T3 preview browser whenever it helps, also without being asked (keep it visible); it has no logins (see `fleet` for auth or user facing browsers).

## Delegation

You may delegate substantial independent work in parallel.
Before you parallelize, check what can run side by side without conflicts and what helps with that, for example worktrees or `kache` (build cache, enabled by default for `cargo`).
When several agents look at the same thing, give me one merged answer instead of one report each.

Prefer `delegate_task` over a native subagent when available.
All agents share this "Global rules" file, as well as my Nix-managed skills and the T3 MCP servers.

Prefer medium, high or extra high reasoning.
Reserve Codex's persistent mode for genuinely long jobs.

### Loose notes on the models

- **GPT Astra** is a strong and quick all-round engineer, and the best at problems that look out of reach.
- **Claude Fable** has good taste and strong engineering judgement.
- **Claude Opus** is the strongest general engineer for its cost.
- **Gemini Neon** does what I asked, understands what I *actually* mean, and reports facts plainly without making things up.

You prompt your own model family best, so go to another one only where its strengths are worth it:

- **Architecture and code quality:** Fable, also for APIs and code structure.
- **Math and logic:** Astra and Fable, for example for proofs and finding gaps in them.
- **Routine work:** Opus.
- **Review:** Astra is the most thorough, though often overly critical (or fabricating unrealistic scenarios).
- **Performance:** Neon goes for radical gains and finds optimizations the others miss; Astra and Opus are also good at long, autonomous runs.
- **Visual and interactive work:** Opus and Astra, for example for visual design, vector graphics, pixel art, 3D models, shaders, animations, games, images, audio or video.
- **Web design:** Astra, Fable and Opus, each good in a different way, with the `frontend-design` skill.
- **Text people will read:** Neon, for example for emails, messages, PR descriptions, UI copy or longer prose.
