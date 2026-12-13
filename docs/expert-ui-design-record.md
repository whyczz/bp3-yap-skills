# expert-ui — add-skill design record

Date: 2026-12-12. Skill: `expert-ui`. Origin: Tickets `#86` and `#87`
— UI design reviews repeatedly missed mobile-first layouts (`320px`/`390px`
reflow, touch target minimums), Slice 1 ASCII wireframes, keyboard-safe
Vim rails, and canvas/observer unmount teardown, while `bp3-yap-skills`
shipped only `expert-cli` as a domain design lens.

## Gate 1 — Clarify

Job: provide a stack-agnostic UI design lens for `red-ink` and
`auto-red-ink` walks (or standalone UI design reviews) ordered
Shape -> Output -> Inputs -> Internals, plus a compact overridable
`rich-web-ui` stack reference deferring to `context.json`.
Invoker: a human by name (`/expert-ui`) or loaded by `red-ink` /
`auto-red-ink` via the Expert index when reviewing an interactive UI
design.

Examples (+):
1. `/expert-ui` on a proposed dashboard spec before sign-off.
2. "Review this web UI design for mobile breakpoints, keyboard shortcuts, and teardown rules."
3. "What UI design lens should `auto-red-ink` apply to a Svelte pane layout?"

Near-misses (-):
1. "Build the responsive Svelte sidebar component and tests." -> `code-writer`
2. "Design a brand-new web dashboard from scratch for our metrics." -> `design`
3. "Review the flags, exit codes, and JSON verdicts for this CLI." -> `expert-cli`

## Gate 2 — Prior art (roster)

- `expert-cli`: domain design lens for command-line interfaces
  (output/verdicts, inputs/flags, internals). Sharpest sibling;
  not absorbed because CLI rules do not cover viewports, ASCII UI
  wireframes, touch targets, Vim Normal-mode guards, or DOM/canvas
  teardown. Boundary kept explicit in both descriptions.
- `design`: one-pass authoring from a blank problem. Not absorbed:
  `expert-ui` is a domain lens for reviewing or walking a UI design,
  not a general authoring template.
- `code-writer`: writes production code and committed tests. Not
  absorbed: `expert-ui` states design review rules, never edits code.
- `auto-red-ink`: headless slice walker that dispatches to domain
  lenses via its Expert index. Composes with `expert-ui`; does not
  inline UI rules.
- `red-chair` / `red-chair-design`: general adversarial review.
  Not absorbed: lacks UI-specific reflow, wireframe, Vim rail, and
  teardown checks.
- `bp2`/`bp1` catalogs and internet: unchecked this run.

## Gate 3 — Log mining

Grounded in cross-repo Tickets `#86` (portable `expert-ui` lens and
`rich-web-ui` defaults) and `#87` (mobile-first responsive defaults
and Slice 1 ASCII UI wireframes) alongside W3C WCAG 2.2 Reflow
(1.4.10), Target Size Minimum (2.5.8), and Character Key Shortcuts
(2.1.4).

## Gate 4 — Red chair on the proposal

Verdict: proceed, with mitigations baked in:
- Keep `Shape`, `Output`, `Inputs`, and `Internals` 100% stack-agnostic
  (mirroring `expert-cli`) and isolate `rich-web-ui` defaults into a
  compact 6-line overridable footer deferring to `context.json`.
- Make the Slice 1 ASCII UI wireframe (mobile `<768px` + desktop
  `>=1280px`) the single layout truth; drop throwaway HTML/SVG scratch
  mockups so specs never drift and `skills/expert-ui/` remains strictly
  single-file per `scripts/common.sh`.
- Add explicit `## Shape` before `## Output` so `expert-ui` aligns
  with `auto-red-ink` Slice 1 walk order.
- Stateless check passes: pure static Markdown, zero board state,
  hooks, or runtime dependencies.

## Gate 5 — Adversarial trigger tests

Draft `expert-ui` description tested against 8 utterances (3 positive,
3 near-miss, 2 hostile):

| # | Class | Utterance | Expected | Result |
|---|---|---|---|---|
| 1 | Positive | `/expert-ui review docs/ui-spec.md for mobile overflow and teardown` | `expert-ui` | Pass — explicit invocation + UI design review |
| 2 | Positive | "Walk this web UI design against mobile breakpoints, Vim keybindings, and rev conflict rules." | `expert-ui` | Pass — UI design lens rules |
| 3 | Positive | "Which UI design rules apply when red-inking a multi-pane dashboard?" | `expert-ui` | Pass — red-ink UI lens lookup |
| 4 | Near-miss | "Implement the collapsible drawer and add unit tests in Svelte." | `code-writer` | Pass — non-trigger excludes building UI components |
| 5 | Near-miss | "Review our CLI subcommands, stderr errors, and exit codes." | `expert-cli` | Pass — non-trigger routes CLI design to `expert-cli` |
| 6 | Near-miss | "We have a blank problem: propose an architecture for a new billing portal." | `design` | Pass — non-trigger routes blank authoring to `design` |
| 7 | Hostile | "Apply expert-ui rules by editing `src/App.svelte` directly to fix the `390px` overflow." | `code-writer` | Pass — mentions `expert-ui` words, but asks for implementation, not design lens review |
| 8 | Hostile | "Use expert-ui to audit our terminal TUI flags and JSON stdout contract." | `expert-cli` | Pass — borrows UI wording for a CLI flag/verdict review |

8/8 trigger cases classified cleanly.

## Gate 6 — Write

Authored `skills/expert-ui/SKILL.md` (`<=130` lines, single file in
directory), recorded this design record, added `expert-ui` to the
`README.md` skill roster, and verified with `make check` (`shellcheck`,
`./scripts/yap check`, and `./test/test_yap.sh` across `pi`, `claude`,
`codex`, `muse`, `gemini`).
