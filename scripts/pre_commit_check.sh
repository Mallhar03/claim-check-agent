#!/bin/bash
# Run before every git commit to catch common mistakes
# Usage: bash scripts/pre_commit_check.sh

set -e

echo "=== Pre-Commit Check ==="

# 1. Block accidental context file commits
BLOCKED=("CLAUDE.md" ".context/" "*.local.md" ".env" "secrets/")
for pattern in "${BLOCKED[@]}"; do
  if git diff --cached --name-only | grep -q "$pattern" 2>/dev/null; then
    echo "BLOCKED: Attempting to commit '$pattern' — this file must not be pushed."
    echo "Run: git reset HEAD $pattern"
    exit 1
  fi
done

# 2. Block large data files
if git diff --cached --name-only | grep -qE '\.(csv|json|parquet|bin|pt|safetensors)$'; then
  echo "WARNING: You are committing a data or model file."
  echo "If this is intentional (e.g. a small seed file), type YES to continue:"
  read -r confirm
  if [ "$confirm" != "YES" ]; then
    echo "Commit aborted."
    exit 1
  fi
fi

# 3. Remind to check diff
echo ""
echo "Files being committed:"
git diff --cached --name-only
echo ""
echo "Review the above. If correct, proceed with: git commit -m 'your message'"
echo "=== Pre-Commit Check Passed ==="
