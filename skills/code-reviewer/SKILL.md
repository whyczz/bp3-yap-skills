---
name: code-reviewer
description: "Review a diff or branch for defects before it lands: correctness, design patterns, tests, and comments that must agree with the code, with severity-ranked findings and a ship or fix-first verdict."
---

# Code Reviewer

Use when a human invokes this skill by name (`/code-reviewer`)
or asks for a code review of a diff, branch, or change:
"review my diff", "code review before I land this", "/code-reviewer
on this branch". One output: severity-ranked findings bound to
file and line, plus a land verdict (`ship` or `fix_first`).

Use `verify` instead when the question is only "does it work" —
claims proven by running checks. Use `red-chair` instead to
attack a plan or design before code exists. Use `tldr` instead
to explain a diff to a human reader. Use `code-writer` to write
the fix once findings exist; this skill never edits.

## Assumptions

Portable and read-only. It may lean on companion skills being
installed beside it (`verify` for gate-running, `code-writer`
for house patterns). It changes no files and takes no state.

## Procedure

1. Read the whole change: the diff, the files it touches in
   full, the tests around them, and the callers of anything
   whose contract moved. A diff read without its owners is a
   rumor. If `backpack.json` is present at repo root, run
   `bp3 config` (or read `backpack.json` and `context.json` /
   legacy `docs/concepts.json` directly if `bp3` is unavailable)
   to calibrate posture by `lifecycle` (and `lifecycle_note`)
   and load the repo's typed glossary; skip cleanly in non-bp3
   repos.
   - `alpha`: favor cheapest clean code — encourage bold
     refactors, renames, and hard rewrites; skip backwards-compat,
     deprecation-shim, and migration nits unless explicitly
     claimed.
   - `beta`: dogfooding — rewrites are welcome and strict
     backwards compat is not required, but weigh `blast_radius`
     and impact on trailing versions / active dogfooders.
   - `prod`: live users/capital — enforce backwards
     compatibility, safe migrations, rollback paths, and
     `blast_radius` rigor.
2. State the claims: what the author says this does (commit
   message, quest or exp acceptance, PR text), one per line.
   Every finding hangs off a claim or a contract.
3. Correctness walk, hunk by hunk: does the code do what the
   claims say on the happy path, the error paths, and the
   boundaries (empty, None, stale, concurrent)? Verdicts and
   guards must bind the exact thing they judge.
4. Design patterns: is the pattern used the one the problem
   asks for, at this scale? Flag over-abstraction (machinery
   for one caller), under-abstraction (the same logic spelled
   three times), parallel spellings of an existing thing, and
   state with no owner. A pattern that fits is not a finding.
5. Comments and names, reviewed as claims: a comment is
   high-signal when it states a constraint, invariant, or why
   that the code cannot say itself. A comment that disagrees
   with its code is a defect finding — the next reader will
   trust the wrong one. Narration and restatement comments are
   noise findings. Names follow the naming discipline
   (the repo's vocabulary; `context.json` `chapters.terms` or
   legacy `docs/concepts.json` when present; `/naming` where it
   exists): an avoided alias or new synonym for an existing
   canonical concept is a finding.
6. Tests: can each new or changed test actually fail? Does it
   cover the error and boundary paths the claims imply, or
   only the happy path? A weakened or skipped test is a
   finding, never a pass. Generated files must be regenerated,
   not hand-edited; a hand edit there is a finding.
7. Gates: run the project's own check (or invoke `verify`'s
   procedure) and record exact outcomes. Unrun gates shrink
   the verdict; they never borrow a green.

## Output

```text
Verdict: <ship | fix_first>
Lifecycle: <alpha | beta | prod> (<lifecycle_note>)   # include when backpack.json is present

Findings (severity order):
1. [critical|major|minor] <defect> — <file:line>
   Evidence: <code read, command run, or output quoted>
   Fix shape: <smallest change that addresses the cause>

Unchecked:
- <claim or gate> — <why it was not checked>

What would change my mind: <evidence that flips the verdict>
```

## Rules

- Read-only: no edits, no commits, no fixes "while you're
  here". Findings name the fix shape; `code-writer` writes it.
- Severity is consequence, not taste. Style preferences are
  minor or omitted; a lying comment outranks a misplaced blank
  line.
- Every finding is checked against the code as it stands.
  Unverified suspicions are labeled inference, not fact.
- Praise is not a finding, and neither is a restatement of
  the diff. If the change survives, say so and name the
  strongest check it withstood.
