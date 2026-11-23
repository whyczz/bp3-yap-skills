---
name: diff
description: "Review loop over a file the owner edits by hand: make a working copy named <file>.2b-reviewed.md (original untouched), hand the owner an editor link, wait for the resave, then diff the copy against the last snapshot and classify every change as rewrite (settled decision), question (<...> answered inline as <<...>>), delete (rejected proposal), note, or untouched (never approval); answer and give feedback anchored in the copy, repeat until the owner says happy, then adopt the copy over the original. Use when a human invokes /diff or asks to review a document or plan by editing it themselves. Not for git diffs or code review already covered by code-reviewer, one-shot attack (red-chair), or agent-led walkthroughs (red-ink)."
---

# Diff

```text
/diff <file>
    |
    v
copy -> <file>.2b-reviewed.md     (original untouched, snapshot = copy)
    |
    v
hand owner the link -> WAIT for resave
    |
    v
diff copy vs snapshot -> classify hunks -> answer inline -> snapshot := copy
    |
    +---- owner edits + resaves again ----+
    |
owner says happy
    v
mv copy over original, closing summary
```

```python
def diff_review(path):
    copy = duplicate(path, suffix=".2b-reviewed")   # original never edited
    snapshot = write_snapshot(copy)                 # agent-owned, see Paths
    seed_questions(copy)                            # optional <<...>> openers
    hand_link(copy)                                 # markdown link, line 1
    while True:
        wait_for_resave(copy, snapshot)             # the dumb loop, below
        hunks = classify(diff(snapshot, copy))      # rewrite|question|delete|note
        answer_inline(copy, hunks)                  # <<...>> anchored at the ask
        snapshot = write_snapshot(copy)             # handback state
        playback(hunks)                             # settled / answered / open
        if owner_says_happy():
            break
    return adopt(copy, over=path)                   # mv, closing summary
```

## Context

Reading map for this skill: prose carries context, why, and how
we got here. Diagrams, pseudocode, and tables carry what we do.

Review in chat has the direction backwards: the agent asks,
the owner answers, the agent edits. The owner never touches
the proposal, objections surface from memory instead of from
the text, and the thread dies in scrollback. This skill flips
it: the owner edits the copy itself, at their own pace, and
the agent's job per round is to diff, contrast, answer, and
give feedback. The file carries the whole conversation; chat
carries only the playback.

The wait is a dumb deterministic loop, not agent attention:
poll the copy's hash until a resave lands and the hash holds
still, then run one round. An agent polling "did they save
yet" in its own turns burns context to learn nothing; a stat
loop costs nothing and can wait an hour. This is the same
shape as a harness supervisor watching a tape: mechanical
facts outside, judgment inside, exactly one verdict per wait.

Copy-first, snapshot-always: the original never takes an edit
during review, and the snapshot is what makes a resave
legible. Without it the agent cannot tell the owner's latest
edits from its own previous round. With it, every round is a
clean three-way read: original (evidence), snapshot (last
handback), copy (owner's current word).

## When this fires

| Case | Fire |
|---|---|
| `/diff <file>`, "let me edit that and you react" | this skill |
| "show me the git diff / review this PR" | `code-reviewer` / `tldr` |
| walk a design one question per round, agent-led | `red-ink` (chat pace) |
| same walk, owner edits section by section | `red-ink-diff` |
| one-shot adversarial pass, no loop | `red-chair` |
| design reviewed while owner is away | `auto-red-ink` |

## Paths

For a target `QUEST.md`, all review state lives beside it:

| Path | Owner |
|---|---|
| `QUEST.md` | the original; untouched until adoption |
| `QUEST.2b-reviewed.md` | the working copy; both parties edit, owner last |
| `QUEST.2b-reviewed.md.snapshot` | agent only; the copy as last handed back |

The suffix inserts before the extension: `plan.md` becomes
`plan.2b-reviewed.md`. The snapshot name is the copy name plus
`.snapshot`. The owner never edits the snapshot; the agent
never edits the original. If the copy already exists from an
earlier round or session, resume from it and its snapshot —
do not re-copy over an in-flight review.

## The wait

Hand the owner a clickable markdown link to the copy (line 1)
and say, in one line, that saving the file is the signal.
Then wait: a shell loop polling the file hash every second
or two, exiting `changed` when the hash differs from the
snapshot's and then holds stable across two polls (never fold
a half-saved file), exiting `timeout` at the harness's wait
ceiling. On `timeout`, re-arm silently; the owner thinking
for an hour is normal, not a failure. On `changed`, run one
round. Never commit, prompt, or "check in" during the wait.

While the agent's round is running it owns the copy; when it
hands back (snapshot updated, playback posted) the owner owns
it. Sessions can die mid-wait: the copy plus snapshot are the
whole state, and a fresh session resumes by diffing them.

## Classification (the round)

Diff snapshot against copy, hunk by hunk, at block grain
(paragraph, heading, list, table, code block, diagram block):

| Hunk | Meaning | Agent move |
|---|---|---|
| text rewritten | settled decision | adopt; record before -> after |
| `<...>` added | question or instruction | answer as `<<...>>` right there; edit plus reply when the answer forces one |
| block deleted | proposal rejected | confirm the kill; record deliberately open or ask for the replacement |
| comment, no text change | note / feedback | respond inline; change nothing silently |
| no change | not yet reviewed | report as untouched; never as approval |

Rules inside the round:

- Read every open `<...>` before editing anything; hunks
  interact, and one edit can moot another thread.
- A thread the agent cannot settle stays in the copy with a
  `<<reply>>` saying what decision it needs. A thread it
  settles is removed with the edit it caused.
- Voice memos arrive as pasted transcript blocks: treat as a
  note anchored to the nearest heading or block above it; if
  no anchor exists, ask which block it bites.
- ASCII diagrams are ordinary blocks: redrawn means settled,
  annotated node means question. (Excalidraw and other binary
  diagram sources are out of scope until an adapter renders
  their elements as text blocks.)
- Feedback goes both places: specific answers inline in the
  copy, and a short playback in chat — settled, answered,
  still open — with the copy's link again.

## Cases

| Situation | Move |
|---|---|
| owner saves with zero changes | round with zero hunks; say so, keep waiting |
| original changed since the copy was made | stop; report drift, never merge silently; owner picks re-copy or hand-merge |
| owner's rewrite contradicts an earlier settled decision | name the contradiction in chat; the newer text wins only when the owner confirms |
| copied artifact is code or a commit range | render it as a review copy (file -> hunk blocks); owner edits are instructions, never code — apply them to the tree, re-render, hand back |
| owner says happy / settle / adopt | adopt (below) |
| owner abandons mid-review | leave copy and snapshot in place; say where they are; a later `/diff` on the same file resumes |

## Adoption and exit

On the owner's word only: snapshot the original first when it
is not already in git, then move the working copy over the
original (`mv`, never a merge), delete the snapshot, and post
the closing summary: every settled decision (before -> after),
every question answered, everything deliberately left open.
This skill's exit is deliberately thin — a caller like
`red-ink-diff` layers its own exit pack (decision record,
closing red chair, proposed experiments) on top.

## Rules

| Rule | Why it exists |
|---|---|
| copy first; name all three paths in round one | the original never takes an edit |
| resave is the only signal; silence is not consent | quiet means thinking, never agreement |
| untouched is never approval | a rubber-stamped round is a failed round |
| snapshot after every handback | the next diff must separate owner's edits from agent's |
| stateless skill | copy + snapshot carry all memory; no daemon, queue, or hook |
| storage stays plain text in the copy | an optional editor plugin may hide or fold threads, but brackets in the file are the record; remove the plugin and the loop still works |
