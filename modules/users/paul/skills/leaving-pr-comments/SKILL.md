---
name: leaving-pr-comments
description: Trigger this before you draft a GitHub comment with findings the user has not examined.
metadata:
  source: https://raw.githubusercontent.com/t3dotgg/tstack/main/skills/leaving-pr-comments/SKILL.md
  vendored: adapted
---

# Leaving PR Comments

Add this note when the user invokes this skill, or when the comment's findings or judgement are yours and the user approved posting without examining them, so readers do not credit the user with the check.
Work the user directed and decided is theirs and goes without the note.

```md
> [!NOTE]
> 🤖 **<model> responding on behalf of @<login>**

Actual comment starts here.
```

Use the verified public name of the model that wrote the comment, and the user's GitHub login.
If the harness does not expose a model name, use the harness name.
The note is the only attribution.
Leave it off PR descriptions and commit messages.

Write the comment for a reader who knows the project but not the user's setup:

- Lead with the conclusion.
- Leave out setup details, exact counts and internal names that would not help that reader.
- Skip canned thanks and status narration.
- Distinguish verified facts from judgement.

Show the user the final Markdown as a draft and post it only after they approve that text.
