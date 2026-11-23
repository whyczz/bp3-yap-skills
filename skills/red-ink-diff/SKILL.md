---
name: red-ink-diff
description: "The /diff review loop wearing red-ink clothes: review an existing design or quest by editing its .2b-reviewed.md copy section by section (output, inputs, data, state, functions, names, concepts) at the owner's pace instead of answering one question per round in chat; close with red-ink's red chair of the settled copy, decision record, and proposed experiments. Use when a human invokes /red-ink-diff. Not for chat-paced walkthroughs (red-ink), generic file review without the design walk (/diff), or headless review (auto-red-ink)."
---

# Red ink diff

```text
existing design / quest
    |
    v
/diff loop on <file>.2b-reviewed.md     (owner edits, agent diffs)
    |
walk order: output -> inputs -> data -> state -> fn -> names -> concepts
    |
owner: "happy / settle"
    v
red-ink exit: closing red chair + decision record + proposed experiments
```

```python
def red_ink_diff(artifact, expert=None):
    copy = diff_review_start(artifact)        # /diff Paths and snapshot rules
    attack = opening_attack(copy)             # red-ink: strongest attack, round 1
    for slice in [output, inputs, data, state, fn, names, concepts]:
        seed_slice_questions(copy, slice)     # <<...>> in that section only
        diff_review_until_slice_quiet(copy)   # owner edits + resaves; agent answers
        playback(slice)                       # settled / changed / open, per section
    chair = red_chair(copy)                   # /diff adopter hands back here
    exps = experiments + [concern_exp(c) for c in chair
                          if c.severity in (critical, major)]
    return exit_pack(decisions, open_questions, exps, chair)   # red-ink shape
```

## Context

Reading map for this skill: prose carries context, why, and how
we got here. Diagrams, pseudocode, and tables carry what we do.

`red-ink` walks a design one question per round in chat: agent
asks, owner answers, agent edits. That pace is right when the
owner wants to be led. It is wrong when the owner wants the pen:
they can see three sections ahead, they think by rewriting, and
chat turns their edits into dictation. This skill keeps every
red-ink commitment — copy first, output first, names checked
against code, closing red chair, experiments owed for critical
and major concerns — and swaps the transport: `/diff` carries
the rounds, the owner's resaves carry the decisions.

Everything not restated here is inherited: the mechanism
(copy, snapshot, wait, classification, adoption) from `diff`;
the walk order, round content, and exit pack from `red-ink`.
Where the two disagree on mechanics, `diff` wins; where they
disagree on what a design review must settle, `red-ink` wins.

## When this fires

| Case | Fire |
|---|---|
| `/red-ink-diff`, "let me red-ink this by editing it" | this skill |
| agent-led walk, one question at a time in chat | `red-ink` |
| review loop on a non-design file (notes, prose, rendered diff) | `diff` |
| headless pass while the owner is away | `auto-red-ink` |
| one-shot attack, no loop | `red-chair` |

## What changes versus red-ink

- **Seeding replaces asking.** Each slice opens with the agent's
  Observe and Orient written into the copy as `<<...>>` notes in
  that section, plus at most one detailed Decide question per
  section as a `<<...>>` thread. The owner answers by editing,
  deleting, or replying in `<...>` — not in chat.
- **Hybrid granularity.** The whole copy is visible from round
  one (the owner can read ahead and edit anything), but only
  the current slice is seeded with questions. Edits outside the
  current slice are classified and settled normally; they never
  count as having walked that slice.
- **IIUC is per-section playback.** When a slice goes quiet
  (a resave with no hunks in it, or the owner says next), post
  that section's settled / changed / open in chat and seed the
  next slice. The owner can reopen any settled slice by editing
  it again; the rest stay settled.
- **The opening attack still leads.** Name the single strongest
  attack in round one's chat playback, and seed it into the
  section it threatens; if it is load-bearing, the walk starts
  there instead of at Output by rote.

## Close (red-ink exit, unchanged)

When the owner says happy or settle, `/diff` adoption is
pre-empted by the full `red-ink` close, in order: red-chair the
settled copy (severity-ordered findings, evidence per claim,
what it survived); every critical or major concern is either
settled by reopening the slice it attacks or appended as a
concern experiment whose acceptance proves the design addresses
it; then the exit pack — decision record (before -> after, per
slice), deliberately-open list with owners, final IIUC, proposed
experiments (each with demo, diagram, pseudocode, tables,
failing-today acceptance, and named known-case plus
property-based tests or a stated omission). Only then does the
copy move over the original.

For a quest artifact, the quest-level functional tests from
`red-ink` (whole-quest cases after the per-exp tests) are part
of the close, and names/concepts rounds sync spellings against
CLI verbs, states, ledger fields, files, and branches exactly
as `red-ink` prescribes.

## Rules

| Rule | Why it exists |
|---|---|
| one Decide question seeded per section | a round with no decision produced nothing |
| owner is the gate | the loop ends on the owner's word, per slice and at close |
| decisions recorded in the owner's words | editorials belong in the seeded Orient, before the call |
| never present a clean settle over an open critical/major | the closing chair blocks the exit pack, as in `red-ink` |
| mechanism questions go to `diff` | this skill must not fork the loop it rides |
