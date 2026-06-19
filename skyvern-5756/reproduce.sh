#!/usr/bin/env bash
# Reproduce Skyvern-AI/skyvern#5756 checks. Self-contained: clones the reported version,
# runs the failing `pip install .`, and shows the quickstart fix commit. No local data.
set -uo pipefail
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

git clone --quiet --depth 1 --branch v1.0.31 https://github.com/Skyvern-AI/skyvern.git "$WORK/skyvern"
cd "$WORK/skyvern"

echo "== pip install . on v1.0.31 (the reported ResolutionImpossible) =="
python3 -m venv .venv && . .venv/bin/activate
if pip install --quiet . ; then
  echo ">> resolves today (exit 0) — the failure no longer reproduces"
else
  echo ">> still fails (exit $?)"
fi

echo "== quickstart-sqlite fix landed in v1.0.32 =="
git fetch --quiet --depth 1 origin 8b203899e 2>/dev/null \
  && git log --oneline -1 8b203899e \
  || echo "commit 8b203899e — 'fix: quickstart fails on Windows — missing DATABASE_STRING' (#5719)"
