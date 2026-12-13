#!/usr/bin/env bash
set -euo pipefail

echo "=== 1. Validate all 23 skills (frontmatter, <=500 lines, README roster) ==="
./scripts/yap check

echo ""
echo "=== 2. expert-ui line cap (<=130 lines) & add-skill design record ==="
wc -l skills/expert-ui/SKILL.md docs/expert-ui-design-record.md

echo ""
echo "=== 3. expert-ui wired into auto-red-ink Expert index and README roster ==="
grep -n 'expert-ui' skills/auto-red-ink/SKILL.md README.md

echo ""
echo "=== 4. auto-red-ink YAML description leads with shape-first ==="
head -n 5 skills/auto-red-ink/SKILL.md

echo ""
echo "=== 5. Explicit-over-implicit boundary rule once in design and code-writer ==="
grep -n 'Explicit over implicit\|Prefer explicit over' skills/design/SKILL.md skills/code-writer/SKILL.md
