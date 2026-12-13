---
name: expert-ui
description: "UI design lens for red-ink and auto-red-ink walks, or standalone when a human asks for UI design rules: Slice 1 shape (ASCII wireframes for mobile and desktop), public output (mobile-first breakpoints, zero horizontal overflow, touch targets), inputs (keyboard-safe Vim rails, Esc, help), and internals (server-authoritative rev, symmetric mount/unmount teardown). Use when a design under review is a web or interactive UI. Not for building UI components (code-writer), CLI design (expert-cli), or authoring from a blank problem (design)."
---

# Expert: UI

The lens an interactive UI design is walked against, slice by slice.
Shape, Output, Inputs, and Internals are stack-agnostic; the compact
`rich-web-ui` default reference at the end defers to any repo's
`context.json`.

## Shape (Slice 1 — layout truth first)

- ASCII UI wireframes: draw both mobile (`<768px`) and desktop
  (`>=1280px`) layouts in plain ASCII before specifying components,
  CSS, or internals. The wireframe is the single layout truth —
  never hedge with throwaway HTML/SVG scratch mockups that drift
  from the spec.
- Plane separation: keep read-only status/telemetry views distinct
  from mutating controls and irreversible actions. Name which pane
  owns each concern before expanding downstream sections.
- Primary task first: every viewport shows the user's primary task
  above the fold; secondary inspectors collapse into drawers, tabs,
  or modals on narrow screens instead of squeezing side by side.

## Output (mobile-first responsive presentation)

- Breakpoints: design mobile-first across three named bands —
  mobile (`<768px`), tablet (`768..1279px`), and desktop (`>=1280px`)
  — stating how panes stack, collapse, or reveal at each boundary.
- Zero viewport overflow: at `320px` and `390px` CSS widths, the
  viewport scrolls vertically only. Never paper over layout bugs
  with root `overflow-x: hidden` clipping; add `min-w-0` on flex
  and grid children so long text wraps or truncates cleanly.
- Scoped scroll: confine horizontal scrolling (`overflow-x: auto`)
  strictly to dense data tables, code blocks, and charts inside
  their own bounded containers.
- Touch targets and feedback: interactive controls meet WCAG 2.2
  `>=24x24px` minimum (`44x44px` recommended for primary mobile
  touch targets). Loading, empty, stale, and error states are part
  of output — never blank screens or silent failures.

## Inputs (pointer, touch, and keyboard rails)

- Keyboard-safe Vim Normal-mode rails: single-key navigation and
  action bindings must auto-yield whenever focus is inside editable
  controls (`input`, `textarea`, `select`, `contenteditable`), during
  IME composition (`isComposing`), or when modifier chords
  (`Ctrl`/`Meta`/`Alt`) are held.
- Escape and discoverability: `Esc` reliably unwinds the innermost
  mode, modal, or input focus back to Normal mode; `?` toggles a
  compact keybinding help overlay documenting every active shortcut.
- Explicit input ownership: state which controls submit, cancel, or
  mutate versus filter locally, and require explicit confirmation for
  destructive actions.

## Internals (state authority and lifecycle)

- Server-authoritative `rev`: treat server state and its monotonic
  `rev` (or ETag/version token) as truth. Optimistic UI updates are
  allowed only with explicit rollback/reconciliation rules; stale
  writes fail loud instead of silently overwriting newer state.
- Symmetric mount/unmount teardown: every subscription, stream,
  timer, `ResizeObserver`, keyboard listener, or canvas/chart
  instance pairs creation with deterministic cleanup on unmount.
  Never hide live heavy canvases with `display: none` where hidden
  panes leak observers, memory, or zero-size resize thrash.
- Narrow state boundaries: keep ephemeral view state (active tab,
  draft filter, open modal) separate from persisted domain state so
  route or viewport changes never corrupt data.

## Walk order

Shape (ASCII wireframes), output (breakpoints and states), inputs
(keyboard/pointer rails), then internals (state authority and
teardown) — the order `red-ink` and `auto-red-ink` present. A UI
design that starts at internals or component trees has skipped the
screen its users actually see.

## Default stack reference (`rich-web-ui`, overridable)

> Applies when the repo declares `rich-web-ui` and `context.json` does not override:
> - UI & build: Svelte 5 Runes + TypeScript, offline Vite bundle embedded into OCaml static assets.
> - Runtime: zero runtime Node or external CDN dependencies; single local binary serves UI and API.
> - Workspace & charts: `dockview-core` panes + `lightweight-charts` with live Server-Sent Events (SSE).
> - Security: strict CSP, CSRF protection on mutations, and zero raw `innerHTML` injection.
> - Override: repo-local `context.json` always outranks this default reference.
