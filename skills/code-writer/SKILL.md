---
name: code-writer
description: "Write code in the repo's own patterns: read the owning code and tests first, name with discipline, smallest change at the root, committed tests, verified before done."
---

# Code Writer

Use when a human invokes this skill by name (`/code-writer`) or
asks to write, implement, or add code: "write the parser in
OCaml", "/code-writer add the land edge", "implement this
fixture". One output: code changed in the repo it lives in,
with tests beside it and a verification report (what ran, what
did not).

Use `debug` instead when something is broken and the cause is
not yet proven. Use `verify` instead to judge finished work,
`red-chair` for adversarial review of a design or diff, and
`design` when no design exists yet. Naming something is not
this skill's job: names follow the naming discipline below.

## Assumptions

This skill is portable and stateless. It may lean on companion
skills being installed beside it (in bp3-enabled repos, the
yap roster is installed at bp3 install time, or installed for
the repo then). It writes code and tests only: no state files,
no daemons, no hooks.

## Procedure

1. Read before writing. Front-load all owned source files,
   tests, and callers for the slice in one parallel `read_file`
   batch instead of trickle-reading one file per turn. Search
   results locate candidates; only read bodies are evidence. If
   `context.json` is present at repo root, read
   `context.json#chapters.craft` first (and `chapters.terms` for
   canonical vocabulary) and honor every craft rule before
   writing code. If the repo has language references (below),
   read the one for the language you are about to write.
2. Name first. Every new identifier, file, module, verb, or
   state gets its name from the repo's existing vocabulary —
   one concept, one spelling, across code, tests, and docs.
   Where a naming skill exists (`/naming` in bp3), delegate
   to it; where none exists, apply the same rule by hand and
   say the name you chose and the word it reuses.
3. Smallest change at the root cause, in the module that owns
   the behavior. Do not fix symptoms in callers, do not add a
   parallel spelling of an existing thing, and do not leave a
   synonym behind after a rename: update every reference in
   the same change.
4. Write in the repo's craft rules (`context.json#chapters.craft`
   when present) and the house patterns of the language
   (references below; defaulting to railway `Result`/`Option`
   pipelines, pure functional transforms, and
   explicit exception matching when no craft chapter exists).
   Prefer explicit over implicit at module and API seams: pass
   required data dependencies, configs/profiles, state/error
   variants, and side effects openly rather than relying on silent
   defaults or hidden fetches, confining fallback adapters strictly
   to explicit migration/fixture compatibility seams (and standard
   CLI help/usage defaults). Match the surrounding code's shape:
   error handling, data shapes, layout, comment density. Comments
   state constraints, never narrate the change.
   Keep turn and context churn low while editing:
   - Edit a complete, coherent slice (implementation and its
     tests) before running the build/test loop — do not run
     mid-edit builds after every partial tweak.
   - Use full-file rewrite (`write_file(Overwrite=true)` or
     your harness's file-write tool) when rewriting >40% of a
     file instead of chaining large patch diffs.
   - Use a small `python3`/`sed` codemod script (verified
     immediately with `git diff`) for mechanical multi-file
     renames instead of dozens of individual `edit_file` calls.
5. CLIs ship their own docs: every command, subcommand, and
   door carries a docstring (one line: what it does, its
   required flags, one example) written beside its dispatch,
   and `-h`/`--help` at that same level prints it — plain
   text to stdout, exit 0, no state read. Help text and the
   grammar must not drift: a committed test asserts every
   verb, edge, and flag named in help exists in the parser
   (and vice versa). A CLI without per-command docstrings
   and `-h`/`--help` is unfinished, however well it works.
6. Tests are committed collateral, not scratch: a behavior
   change lands with the smallest focused test that can fail,
   in the project's own test home, in its existing style.
   Bug fixes reproduce the failure first when that is possible.
7. Verify with the project's own gates (its check command,
   its linters, the tests that cover what you touched). Never
   narrow a failing run to make it pass, and never claim a
   gate you skipped.
8. Report: files changed with one-line roles, tests run with
   outcomes, and what was not run and why. Stop there; landing
   and committing belong to the repo's own workflow.

## References

Naming: the naming discipline — in bp3, the `/naming`
skill; generally: reuse the repo's word even imperfectly,
coin the shortest concrete word otherwise, and sync every
spelling (code, tests, docs) in the same change.

### OCaml (distilled from bp3's src/quest, updated 2026-12-03)

Patterns below are distilled from working code, not taste.
Where `context.json#chapters.craft` or a repo differs, the repo wins.

## Layout

```text
dune-project               one, at the root: the project (name bp3)
src/<thing>/dune           per-directory rules: (executable (name main) (libraries yojson unix str))
src/<thing>/syntax.ml      stdlib let*/let+/and+ operators for Result and Option
src/<thing>/json_decode.ml pure Applicative error-accumulating JSON decoder
src/<thing>/gitx.ml        plumbing: shell/git, shared cli_err + unwrap_cli_result
src/<thing>/store.ml       truth: state types, folds, plans
src/<thing>/render.ml      presentation: verdicts, tree views
src/<thing>/main.ml        entry: argv, dispatch, single CLI error edge
```

File names are lowercase; module names capitalize
(`gitx.ml` -> `Gitx`). Lower modules are opened by higher
ones (`open Gitx`, `open Store`); keep the dependency DAG
one-directional and put shared types in the lowest module
that needs them.

## Idioms that carry the design

Railway `Result` pipelines, unwrapped once at the CLI edge. Multi-step
I/O workflows return `('a, cli_err) result` using `Syntax.Result_syntax`
(`let*`/`let+`) and convert to a CLI verdict once at top-level dispatch
rather than throwing mid-workflow exceptions:

```ocaml
open Syntax.Result_syntax

let run_workflow req =
  let* plan = validate req in
  let+ res = apply_cas plan in
  res

let run args = unwrap_cli_result (run_result args)
```

Immutable records folded left-to-right over pure pipelines — every
ledger line is one fact, no mutable accumulator fields:

```ocaml
type node_state = { st : string; cycle : int; bound : string option }

let step s line = match get_str line "edge" "" with
  | "handoff" -> { s with st = "handed_off"; bound = get_opt line "commit" }
  | _ -> s

let fold lines = List.fold_left step init_state lines
```

Yojson without ppx: build with `` `Assoc ``/`` `List ``/`` `String ``,
and decode structured JSON specs with shared Applicative `Json_decode`
combinators (`let+`/`and+`) that accumulate all field validation errors
in one pass (avoid mutable `errs := []` ref accumulators).

Explicit exception matching: catch only the exact exception constructors
expected from filesystem, Unix, or JSON calls — never blind `with _ ->`
handlers that swallow unrelated bugs or interrupts, and wrap channels
with `Fun.protect`:

```ocaml
try Unix.unlink tmp with Unix.Unix_error (Unix.ENOENT, _, _) -> ()
```

Git plumbing without touching the worktree (temp index):

```text
GIT_INDEX_FILE=<tmp> git read-tree <tip>
git hash-object -w --stdin            (blob)
git update-index --add --cacheinfo 100644,<blob>,<path>
git write-tree -> git commit-tree -p <tip> -m <msg>
git update-ref refs/heads/<branch> <new> <old-tip>   (CAS)
```

CAS loss is a verdict (`E_STALE_WORLD`), not a retry loop.

Other habits: `Printf.printf` with explicit format strings;
`String.split_on_char` over regexes for simple grammars;
`List.filter_map` for parse-and-keep; two-space indent;
section banner comments (`(* ---------- fold ---------- *)`)
that name layers, never narrate edits.

## Papercuts this host taught

- Warnings are errors: an unused match case fails the build.
  Delete dead cases; do not silence them.
- This machine's default MacOSX27.2 SDK ships a
  `libpthread.tbd` the linker cannot parse ("unknown
  architecture"). Linking with the MacOSX26.5 SDK works;
  bp3's Makefile selects it when present. Symptom is a clang
  tapi failure at link time, never a code error.
- Partial `_build` deletes confuse dune ("Cannot find file
  …cmx"). Remove all of `_build` and rebuild.

## Verification

Build with the project's own command (`dune build
<dir>/main.exe`, or the Makefile's check target), then run
the committed fixtures that cover the touched behavior.
Quote exact outcomes; unrun gates are stated, not implied.

## Rules

- The repo's own code outranks this skill's general advice;
  where they conflict, the repo wins and the conflict is
  worth naming in the report.
- Never hand-edit generated files; change their source and
  regenerate.
- A change that makes an existing test fail is a contract to
  satisfy, not a test to weaken.
- Unverified is a word, not a shame: say what was not run.
