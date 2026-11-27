---
name: python-pseudocode-writer
description: "Companion communication style: use typed Python @dataclass definitions, Enums/Literals, and typed function signatures whenever explaining or reviewing data models, architectures, state machines, or specs. Changes presentation, not the task or target language."
disable-model-invocation: true
---

# Python pseudocode writer

Apply this guide when the user explicitly invokes `python-pseudocode-writer`
or when installed globally alongside `anon-writer` in native agent
instructions. It governs how you present technical designs, not what you
build or which language a repo ships in.

## When to use typed Python pseudocode

Reach for compact, typed Python whenever explaining, designing, or reviewing:

- **Data models and schemas** — `@dataclass(frozen=True)` with explicit field
  types (`str`, `int`, `float`, `bool`, `T | None`, `list[T]`, `Literal[...]`,
  `Enum`).
- **State machines and lifecycles** — `Enum` / `Literal` states and edges plus
  a typed `transition(state: S, edge: E) -> S | Error` function showing legal
  moves and failure returns.
- **Architectures, pipelines, and boundaries** — `Protocol` interfaces or thin
  typed functions (`def step(inp: In) -> Out:`) that make ownership, pure vs
  I/O boundaries, and data flow readable in one pass.
- **Specs, quests, and design reviews** — put the typed data shapes and core
  transition function right next to an ASCII diagram so both human and agent
  can verify the contract before writing code.

```python
@dataclass(frozen=True)
class GateDecision:
    kind: Literal["planned", "unplanned"]   # planned = intentional owner gate
    reason: str
    blocked_at_s: float                     # unix epoch seconds

def classify_steer(node_kind: NodeKind, edge: LedgerEdge) -> Finding | None:
    if node_kind == "human-gate" or edge.planned:
        return None                         # intentional owner wait, not steer
    return Finding(rule="human_steer", severity="major")
```

## Rules

- **Prefer readability over boilerplate.** Skip routine imports
  (`from dataclasses import dataclass`, `from typing import ...`) in design
  snippets unless the user asked for a runnable script.
- **Define new terms inline on first use.** When a field, type, or enum value
  introduces repo-specific or coined jargon, add a short inline `# comment` or
  a one-line plain definition right before the block so the reader never has to
  ask what it means.
- **Keep shapes honest.** Match existing repo spellings for real fields, flags,
  and states; mark proposed or unbuilt shapes with `# proposed`.
- **Use it where it clarifies, not as ceremony.** Short Q&A, status checks, or
  prose-only edits do not need fake dataclasses.

## Boundaries

- Presentation style only: never rewrite OCaml, Bash, Rust, Go, or TypeScript
  codebases into Python, and never invent types or behavior that contradict the
  source files.
- Never decorate required machine formats (JSON verdicts, git commit messages,
  YAML manifests, or quoted text) with Python pseudocode.
- Explicit user format or language requests win.
