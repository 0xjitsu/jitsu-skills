#!/bin/bash
# bootstrap.sh — One-command setup for full Claude Code environment
# Run on any new MacBook to reach parity with the primary machine.
#
# Usage:
#   curl -sL https://raw.githubusercontent.com/0xjitsu/jitsu-skills/main/scripts/bootstrap.sh | bash
#   OR
#   git clone https://github.com/0xjitsu/jitsu-skills.git && bash jitsu-skills/scripts/bootstrap.sh
#
# Prerequisites: Node.js 18+, git, gh (GitHub CLI) authenticated
set -euo pipefail

export PATH="/opt/homebrew/bin:$HOME/.bun/bin:$HOME/.local/bin:$PATH"

echo ""
echo "╔══════════════════════════════════════════════╗"
echo "║  jitsu-skills — Full Environment Bootstrap   ║"
echo "╚══════════════════════════════════════════════╝"
echo ""

# ── Phase 1: System dependencies ──────────────────────────────
echo "▸ Phase 1: Checking dependencies..."

command -v node >/dev/null 2>&1 || { echo "✗ Node.js required. Install: brew install node"; exit 1; }
command -v git >/dev/null 2>&1 || { echo "✗ git required. Install: brew install git"; exit 1; }
command -v gh >/dev/null 2>&1 || { echo "✗ GitHub CLI required. Install: brew install gh"; exit 1; }
command -v npx >/dev/null 2>&1 || { echo "✗ npx required (comes with Node.js)"; exit 1; }

# Check if Claude Code is installed
if ! command -v claude >/dev/null 2>&1; then
  echo "⚠ Claude Code not found. Install from: https://claude.ai/download"
  echo "  Continuing with skill setup (skills will be ready when Claude Code is installed)..."
fi

echo "  ✓ Dependencies OK"

# ── Phase 2: Community skills (7 repos) ───────────────────────
echo ""
echo "▸ Phase 2: Installing community skills..."

REPOS=(
  "anthropics/skills"
  "anthropics/knowledge-work-plugins"
  "anthropics/claude-code"
  "vercel-labs/skills"
  "supabase/agent-skills"
  "forrestchang/andrej-karpathy-skills"
  "thedotmack/claude-mem"
)

for repo in "${REPOS[@]}"; do
  echo "  Installing: $repo"
  npx skills add "$repo" --yes --global 2>/dev/null || echo "  ⚠ Failed: $repo (continuing...)"
done

echo "  ✓ Community skills installed"

# ── Phase 3: Custom orchestration skills ──────────────────────
echo ""
echo "▸ Phase 3: Installing jitsu-skills (14 orchestration skills)..."

JITSU_SKILLS_DIR="$HOME/Desktop/jitsu-skills"
if [ ! -d "$JITSU_SKILLS_DIR" ]; then
  git clone https://github.com/0xjitsu/jitsu-skills.git "$JITSU_SKILLS_DIR" 2>/dev/null
fi

# Install via CLI
if [ -f "$JITSU_SKILLS_DIR/bin/cli.js" ]; then
  node "$JITSU_SKILLS_DIR/bin/cli.js" install
  echo "  ✓ 14 orchestration skills installed"
else
  echo "  ⚠ CLI not found, skipping orchestration skills"
fi

# ── Phase 4: jitsu-os persona system ──────────────────────────
echo ""
echo "▸ Phase 4: Installing jitsu-os persona system..."

JITSU_OS_DIR="$HOME/Desktop/jitsu-os"
if [ ! -d "$JITSU_OS_DIR" ]; then
  # Private repo — requires gh auth
  if gh repo view 0xjitsu/jitsu-os >/dev/null 2>&1; then
    git clone https://github.com/0xjitsu/jitsu-os.git "$JITSU_OS_DIR" 2>/dev/null
  else
    echo "  ⚠ jitsu-os is private. Skipping (authenticate gh first)."
  fi
fi

# Symlink jitsu-os into skills
if [ -d "$JITSU_OS_DIR" ]; then
  mkdir -p "$HOME/.claude/skills"
  ln -sfn "$JITSU_OS_DIR" "$HOME/.claude/skills/jitsu-os" 2>/dev/null || true

  # Symlink sub-skills
  if [ -d "$JITSU_OS_DIR/skills" ]; then
    for skill in "$JITSU_OS_DIR/skills"/*/; do
      skill_name=$(basename "$skill")
      ln -sfn "$skill" "$HOME/.claude/skills/$skill_name" 2>/dev/null || true
    done
  fi
  echo "  ✓ jitsu-os persona system linked"
else
  echo "  ⚠ jitsu-os not available"
fi

# ── Phase 5: CLAUDE.md + hooks + settings sync ────────────────
echo ""
echo "▸ Phase 5: Syncing CLAUDE.md and configuration..."

# CLAUDE.md is user-scoped — lives at ~/.claude/CLAUDE.md
# If it doesn't exist, create a starter from the repo
if [ ! -f "$HOME/.claude/CLAUDE.md" ]; then
  if [ -f "$JITSU_OS_DIR/CLAUDE.md" ]; then
    cp "$JITSU_OS_DIR/CLAUDE.md" "$HOME/.claude/CLAUDE.md"
    echo "  ✓ CLAUDE.md synced from jitsu-os"
  else
    echo "  ⚠ No CLAUDE.md source found. Create manually."
  fi
else
  echo "  ✓ CLAUDE.md already exists (keeping local version)"
fi

# Hooks
mkdir -p "$HOME/.claude/hooks"
if [ -d "$JITSU_SKILLS_DIR/hooks" ]; then
  for hook in "$JITSU_SKILLS_DIR/hooks"/*.sh; do
    [ -f "$hook" ] || continue
    hook_name=$(basename "$hook")
    cp "$hook" "$HOME/.claude/hooks/$hook_name"
    chmod +x "$HOME/.claude/hooks/$hook_name"
  done
  echo "  ✓ Hooks synced"
fi

# ── Phase 6: Weekly auto-updater ──────────────────────────────
echo ""
echo "▸ Phase 6: Setting up weekly skills auto-updater..."

mkdir -p "$HOME/bin" "$HOME/Reports/maintenance"

if [ -f "$JITSU_SKILLS_DIR/scripts/weekly-update.sh" ]; then
  cp "$JITSU_SKILLS_DIR/scripts/weekly-update.sh" "$HOME/bin/weekly-skills-update.sh"
  chmod +x "$HOME/bin/weekly-skills-update.sh"
fi

# Create LaunchAgent for weekly updates if not exists
PLIST="$HOME/Library/LaunchAgents/com.berna.weekly-skills-update.plist"
if [ ! -f "$PLIST" ]; then
  /bin/cat > "$PLIST" << 'PLISTEOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.berna.weekly-skills-update</string>
    <key>ProgramArguments</key>
    <array>
        <string>/bin/bash</string>
        <string>weekly-skills-update.sh</string>
    </array>
    <key>WorkingDirectory</key>
    <string>/Users/bbmisa/bin</string>
    <key>StartCalendarInterval</key>
    <dict>
        <key>Weekday</key>
        <integer>0</integer>
        <key>Hour</key>
        <integer>5</integer>
        <key>Minute</key>
        <integer>0</integer>
    </dict>
    <key>StandardOutPath</key>
    <string>/Users/bbmisa/Reports/maintenance/skills-update.log</string>
    <key>StandardErrorPath</key>
    <string>/Users/bbmisa/Reports/maintenance/skills-update-error.log</string>
    <key>RunAtLoad</key>
    <false/>
</dict>
</plist>
PLISTEOF
  launchctl load "$PLIST" 2>/dev/null || true
  echo "  ✓ Weekly auto-updater scheduled (Sundays 5 AM)"
else
  echo "  ✓ Weekly auto-updater already exists"
fi

# ── Summary ───────────────────────────────────────────────────
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

SKILL_COUNT=$(/bin/ls -1 "$HOME/.claude/skills/" 2>/dev/null | wc -l | tr -d ' ')
AGENT_COUNT=$(/bin/ls -1 "$HOME/.agents/skills/" 2>/dev/null | wc -l | tr -d ' ')

echo "  Skills in ~/.claude/skills/:  $SKILL_COUNT"
echo "  Skills in ~/.agents/skills/:  $AGENT_COUNT"
echo ""
echo "  ✓ Bootstrap complete!"
echo "  → Restart Claude Code to activate all skills."
echo "  → Run 'npx @0xjitsu/skills tree' to see the skill tree."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
