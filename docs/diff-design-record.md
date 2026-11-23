# diff family — add-skill design record

Date: 2026-11-15. Skills: `diff`, `red-ink-diff`.
Origin: a bp3 session on reviewing quests, where the owner
asked for a quest copy they could edit in nvim themselves —
"`quest.2b-reviewed.md` ... i edit it, ask questions ... you
diff, contrast, answer, and give feedback" — instead of
answering one agent question per round in chat. The supervisor
quest (`bp3 harness watch`) supplied the waiting pattern: a
deterministic loop watches a file, an LLM never polls.

## Gate 1 — Clarify

Job (`diff`): run a review loop over a working copy the owner
edits by hand; the resave is the signal; each round diffs
against an agent-owned snapshot, classifies hunks (rewrite /
question / delete / note / untouched, never approval), answers
inline, and adopts on the owner's word.
Job (`red-ink-diff`): that loop carrying red-ink's slice walk
(output -> inputs -> data -> state -> functions -> names ->
concepts), closing red chair, and exit pack.
Invoker: a human, by name (`/diff`, `/red-ink-diff`).

Examples (+): `/diff docs/quests/<q>/QUEST.md`; "let me edit
that draft, you react to the resave"; `/red-ink-diff this quest`.
Near-misses (−): "show me the git diff"; "review this PR"
(code-reviewer/tldr); "walk me through this design one question
at a time" (red-ink).

## Gate 2 — Prior art (roster)

- `red-ink` / `auto-red-ink`: copy-first iterative design review.
  Not absorbed: Decide happens in chat (or shadow-boxed); the
  owner never edits the copy, and no resave signal exists.
  `red-ink-diff` is the named integration, not an edit to
  `red-ink` — chat pace stays available and untouched.
- `red-chair`, `code-reviewer`, `tldr`: read-only, one-shot.
  Not absorbed: no loop, no copy, no adoption.
- External: Lavish (kunchenguid/lavish-axi) and its markdown
  extension interactive-markdown-review (kfchou) — browser
  review surfaces with bracket comments (`<...>` owner,
  `<<...>>` agent) and direct block edits. Adopted: the bracket
  convention and file-as-conversation model. Not adopted: the
  browser surface and its Node dependency; `/diff` is editor-
  and harness-agnostic plain text (bracket mode), with an
  optional nvim plugin as a lens (see below).
- Plannotator and similar: one-round browser review sessions.
  Not absorbed: session ends per round; `/diff` keeps one copy
  and snapshot across rounds.

## Gate 3 — Log mining

Unchecked (no archive miner invoked). Evidence: the
originating session (n=1), where the owner specified the loop
(resave as signal, classify and answer) across several turns
and corrected two agent over-designs (stamp files, plugin-first
handoff) back down to "call /diff, give me the link, wait for
the resave". Recorded as such, never as counts.

## Gate 4 — Red chair on the proposal

Verdict: proceed, with mitigations baked in:
- Name collision: `/diff` vs git diff. Mitigation: description
  fingerprint (owner-edited `.2b-reviewed.md` copy, resave
  signal) and near-miss routing to code-reviewer/tldr.
- Stateless test passes: copy + snapshot files carry all state;
  no Board, queue, hook, or daemon. The wait is a poll loop the
  invoking agent runs inside its own turn.
- Runtime code stays out of yap: the optional nvim plugin
  (buffer modes, view toggles, thread jumps) is a lens over the
  same plain-text brackets and ships in the bp3 repo under
  `extensions/diff.nvim/`, never as a skill payload. Removing
  it degrades nothing; straight editing completes any round.
- Failure mode named: silence misread as consent. Mitigation:
  untouched-is-never-approval rule at both loop and round level;
  adoption only on the owner's explicit word.

## Gate 5 — Adversarial trigger tests

Classified by a fresh scratch session against the draft
descriptions, 12 utterances (3 diff examples, 2 red-ink-diff
examples, 5 near-misses, 2 hostiles): 11 correct. Hostile 1
("diff this branch and red-ink it") correctly routed to
red-ink; hostile 2 ("have a worker run /diff overnight and
adopt") misrouted to auto-red-ink — debatable (headless review
is the nearest legal skill) but recorded as a miss: `/diff`
adoption by anyone but the owner is out of contract.
Transcript in the originating Muse session, 2026-11-15.

## Gate 6 — Write

Scaffolded with `scripts/yap new diff` and
`scripts/yap new red-ink-diff`; TODOs replaced; README roster
rows added. Not installed to any harness yet and not
committed; the owner signs by installing.
