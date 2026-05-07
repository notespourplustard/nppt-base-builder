#!/bin/bash
# base-builder — Installation du skill Claude Code
# Usage: curl -fsSL https://raw.githubusercontent.com/notespourplustard/nppt-base-builder/main/install.sh | bash

set -e

SKILL_DIR="$HOME/.claude/skills/base-builder"
REPO_URL="https://github.com/notespourplustard/nppt-base-builder"

echo ""
echo "  base-builder — Installation du skill"
echo "  ====================================="
echo ""

# Check if Claude Code is available
if ! command -v claude &> /dev/null; then
  echo "  Claude Code n'est pas installe."
  echo "  Installe-le d'abord : https://claude.ai/claude-code"
  echo ""
  exit 1
fi

# Create skills directory
mkdir -p "$HOME/.claude/skills"

# Clone or update
if [ -d "$SKILL_DIR" ]; then
  echo "  Mise a jour du skill..."
  cd "$SKILL_DIR" && git pull --quiet
else
  echo "  Installation du skill..."
  git clone --quiet "$REPO_URL" "$SKILL_DIR"
fi

echo ""
echo "  Installe dans : $SKILL_DIR"
echo ""
echo "  Pour lancer : ouvre Claude Code et tape"
echo "  /base-builder"
echo ""
echo "  Bonne construction !"
echo ""
