#!/bin/bash
# ClaimCheck — run this before starting any work session
# Usage: bash scripts/start_session.sh

set -e

echo "=== ClaimCheck Session Start ==="
echo ""

# 1. Pull latest from main
echo "[1/4] Pulling latest from origin/main..."
git fetch origin
LOCAL=$(git rev-parse HEAD)
REMOTE=$(git rev-parse origin/main)

if [ "$LOCAL" = "$REMOTE" ]; then
  echo "      Already up to date."
else
  echo "      Changes detected. Pulling..."
  git pull origin main
  echo "      Pull complete. Review changes above before continuing."
fi

# 2. Check for uncommitted local changes
echo ""
echo "[2/4] Checking local working state..."
if [ -n "$(git status --porcelain)" ]; then
  echo "      WARNING: You have uncommitted local changes:"
  git status --short
  echo ""
  echo "      Stash or commit before pulling if you haven't already."
else
  echo "      Working tree clean."
fi

# 3. Remind about layer ownership
echo ""
echo "[3/4] Layer ownership reminder:"
echo "      scraper/   -> Backend owner"
echo "      nlp/       -> ML owner"
echo "      decay/     -> ML/Data owner"
echo "      api/       -> Backend owner"
echo "      frontend/  -> Frontend owner"
echo "      alerts/    -> Backend owner"
echo "      tests/     -> All owners"
echo ""
echo "      Do NOT modify files outside your layer without announcing first."

# 4. Remind about demo data
echo "[4/4] Demo data reminder:"
echo "      data/atomberg_demo.csv is FROZEN. Do not edit."
echo "      Copy it with your name prefix if you need to experiment."
echo ""
echo "=== Ready. Load CONTEXT.md into your AI session and begin. ==="
