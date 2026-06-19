#!/usr/bin/env bash
# Verify Skyvern-AI/skyvern#5756. Tests the reported `pip install .` ResolutionImpossible
# against the v1.0.31 source (resolves today) and prints the quickstart-sqlite fix commit.
# Self-contained. Uses pip --dry-run (resolves the graph without building/installing).
set -uo pipefail
WORK="$(mktemp -d)"; trap 'rm -rf "$WORK"' EXIT; cd "$WORK"
git clone --quiet --depth 1 --branch v1.0.31 https://github.com/Skyvern-AI/skyvern.git skyvern
cd skyvern
python3 -m venv .venv && . .venv/bin/activate && pip install --quiet --upgrade pip

echo "== pip resolution for v1.0.31 (the reported ResolutionImpossible) =="
if pip install --dry-run . > "$WORK/sky.log" 2>&1; then
  echo ">> resolves today — the failure no longer reproduces. Coexisting versions chosen:"
  grep -oE 'litellm-[0-9.]+|fastmcp-[0-9.]+|python-dotenv-[0-9.]+' "$WORK/sky.log" | sort -u | sed 's/^/   /'
else
  echo ">> still fails: $(grep -iE 'ResolutionImpossible|conflict' "$WORK/sky.log" | head -1)"
fi

echo "== quickstart-sqlite fix: commit 8b203899e, first released in v1.0.32 =="
echo "   inspect it: git show 8b203899e   (reloads Settings() + writes DATABASE_STRING before migrating)"
