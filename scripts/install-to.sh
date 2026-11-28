#!/usr/bin/env bash
# Install pstack-factory into an existing git repository.
# Usage: ./scripts/install-to.sh <target-repo-path>
set -euo pipefail

SRC_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [ $# -lt 1 ]; then
  echo "Usage: $0 <target-repo-path>" >&2
  exit 1
fi

TARGET="$1"

if [ ! -d "$TARGET" ]; then
  echo "Error: Directory '$TARGET' does not exist." >&2
  exit 1
fi

TARGET="$(cd "$TARGET" && pwd)"

# Verify target is a git repo
if ! git -C "$TARGET" rev-parse --show-toplevel > /dev/null 2>&1; then
  echo "Error: '$TARGET' is not a git repository." >&2
  exit 1
fi

echo "Installing pstack-factory into $TARGET..."

# 1. Copy factory/ binaries and configuration
mkdir -p "$TARGET/factory/bin"
cp "$SRC_ROOT/factory/config.json" "$TARGET/factory/config.json"
cp "$SRC_ROOT/factory/checks.sh" "$TARGET/factory/checks.sh"
cp "$SRC_ROOT/factory/dashboard.html" "$TARGET/factory/dashboard.html"
cp "$SRC_ROOT/factory/bin/job" "$TARGET/factory/bin/job"
cp "$SRC_ROOT/factory/bin/gate" "$TARGET/factory/bin/gate"
cp "$SRC_ROOT/factory/bin/route" "$TARGET/factory/bin/route"
chmod +x "$TARGET/factory/checks.sh" "$TARGET/factory/bin/job" "$TARGET/factory/bin/gate" "$TARGET/factory/bin/route"

# 2. Copy .claude skills and agents
mkdir -p "$TARGET/.claude/skills/factory"
mkdir -p "$TARGET/.claude/agents"
cp "$SRC_ROOT/.claude/skills/factory/SKILL.md" "$TARGET/.claude/skills/factory/SKILL.md"
cp "$SRC_ROOT/.claude/agents/"*.md "$TARGET/.claude/agents/"

# 3. Create .agents symlinks for agy and codex
mkdir -p "$TARGET/.agents/skills"
ln -sf "../../.claude/skills/factory" "$TARGET/.agents/skills/factory"
ln -sf "../.claude/agents" "$TARGET/.agents/agents"

# 4. Copy AGENTS.md if not present
if [ ! -f "$TARGET/AGENTS.md" ]; then
  cp "$SRC_ROOT/AGENTS.md" "$TARGET/AGENTS.md"
fi

# 5. Append to .gitignore
GITIGNORE="$TARGET/.gitignore"
touch "$GITIGNORE"
if ! grep -q "^/factory/jobs/" "$GITIGNORE" 2>/dev/null; then
  echo "" >> "$GITIGNORE"
  echo "# pstack-factory runtime state and worktrees" >> "$GITIGNORE"
  echo "/factory/jobs/" >> "$GITIGNORE"
fi
if ! grep -q "^/\.worktrees/" "$GITIGNORE" 2>/dev/null; then
  echo "/.worktrees/" >> "$GITIGNORE"
fi

# 6. Setup GitHub labels if gh is available and authenticated
if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
  echo "Ensuring GitHub labels exist on remote..."
  (cd "$TARGET" && gh label create factory --color 5319E7 --description "Build this with the software factory" 2>/dev/null || true)
  (cd "$TARGET" && gh label create factory:needs-info --color FBCA04 --description "The factory asked the author a question" 2>/dev/null || true)
  (cd "$TARGET" && gh label create factory:needs-human --color D93F0B --description "The factory needs a human decision on the PR" 2>/dev/null || true)
fi

echo "=== pstack-factory successfully installed into $TARGET ==="
echo "Next steps:"
echo "1. Adapt $TARGET/factory/checks.sh to run your repository's test suite and linters."
echo "2. Adapt $TARGET/factory/config.json with your default branch ('main') and settings."
echo "3. Test the installation by running: (cd $TARGET && bash factory/checks.sh)"
