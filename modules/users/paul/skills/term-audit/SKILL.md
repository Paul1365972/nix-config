---
name: term-audit
description: Audit names and terms for coinages where the field already has a word. Use only when explicitly invoked.
disable-model-invocation: true
argument-hint: [path, commit range, or nothing for what the branch adds]
---

# Term audit

Audit what the argument names; with no argument, what the current branch adds over its base.
Present the findings before renaming anything.

List every name and term the scope introduces, with a script over the diff: types, functions, modules, fields, flags and file names, and the nouns in docs, comments, commit subjects and PR text.
Judge each by what a specialist would call the thing, looking in this order: the surrounding and older code, the project's design notes, the field's literature.
A term that older code, the community or the literature already uses for the same thing is established and stays.
A false positive costs more than a missed nit.

Every other term ends in one of three outcomes:

- **Rename.** The field has a word for it, or the code already calls the same thing by another name. Give the standard term with one source that uses it that way (an older `file:line`, a book or paper title, or a URL you opened), and the cost: occurrences, public API or file format, already merged upstream.
- **Define.** The concept is ours and has no standard name. It keeps one name and gets one definition line in the design note that owns it, or in the project's agent file where there is none.
- **Describe.** It labels your own work in progress, such as a step, a script or a batch of changes. It gets plain words and no name.

Report each finding as `file:line` with the term, what it refers to in one plain sentence, and its outcome, grouped by outcome with the cheapest renames first.
