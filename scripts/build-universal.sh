#!/bin/bash
# build-universal.sh — Generate portable prompt.txt from each SKILL.md
# Strips YAML frontmatter and claude-code-only sections for cross-platform use
set -euo pipefail

SKILLS_DIR="$(cd "$(dirname "$0")/../skills" && pwd)"
ERRORS=0
BUILT=0

echo "╔══════════════════════════════════════════════╗"
echo "║  jitsu-skills — Universal Build              ║"
echo "╚══════════════════════════════════════════════╝"
echo ""

for skill_dir in "$SKILLS_DIR"/*/; do
  [ -d "$skill_dir" ] || continue
  skill_md="$skill_dir/SKILL.md"
  [ -f "$skill_md" ] || continue

  skill_name=$(basename "$skill_dir")

  # Validate frontmatter
  if ! head -1 "$skill_md" | grep -q '^---$'; then
    echo "  ✗ $skill_name — missing YAML frontmatter"
    ERRORS=$((ERRORS + 1))
    continue
  fi

  # Extract name from frontmatter
  fm_name=$(sed -n '/^---$/,/^---$/p' "$skill_md" | grep '^name:' | head -1 | sed 's/name: *//')
  if [ -z "$fm_name" ]; then
    echo "  ✗ $skill_name — missing 'name' in frontmatter"
    ERRORS=$((ERRORS + 1))
    continue
  fi

  # Validate description length
  desc_len=$(sed -n '/^---$/,/^---$/p' "$skill_md" | grep -A 20 '^description:' | sed -n '2,/^[a-z]/p' | head -20 | wc -c)
  if [ "$desc_len" -gt 1024 ]; then
    echo "  ⚠ $skill_name — description exceeds 1024 chars ($desc_len)"
  fi

  # Generate prompt.txt — strip frontmatter (everything between first two ---)
  awk 'BEGIN{fm=0} /^---$/{fm++; next} fm>=2{print}' "$skill_md" > "$skill_dir/prompt.txt"

  # Generate prompt-portable.txt — also strip claude-code-only sections
  awk 'BEGIN{fm=0} /^---$/{fm++; next} fm>=2{print}' "$skill_md" | \
    awk '/<!-- claude-code-only -->/{skip=1} /<!-- \/claude-code-only -->/{skip=0; next} !skip{print}' > "$skill_dir/prompt-portable.txt"

  echo "  ✓ $skill_name → prompt.txt ($(wc -l < "$skill_dir/prompt.txt" | tr -d ' ') lines)"
  BUILT=$((BUILT + 1))
done

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Built: $BUILT skills | Errors: $ERRORS"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

[ "$ERRORS" -eq 0 ] && exit 0 || exit 1
