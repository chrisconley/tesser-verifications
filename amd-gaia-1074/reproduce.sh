#!/usr/bin/env bash
# Reproduce amd/gaia#1074 at the pinned commit. Self-contained: clones upstream, runs the
# documented developer Quickstart install, then the two failing commands. No local data.
set -uo pipefail
PIN=894d9783955770320c9afb6c774dec2a0daac888
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

git clone --quiet --depth 1 https://github.com/amd/gaia.git "$WORK/gaia"
cd "$WORK/gaia"
git fetch --quiet --depth 1 origin "$PIN"
git checkout --quiet FETCH_HEAD

python3 -m venv .venv && . .venv/bin/activate
echo "== pip install -e .[dev]  (the developer Quickstart command, quickstart.mdx:345) =="
pip install --quiet -e ".[dev]"

echo "== gaia chat --ui  (expect: No module named 'fastapi', exit 1) =="
gaia chat --ui; echo "exit $?"

echo "== gaia chat --index  (expect: Missing required RAG dependencies, exit 1) =="
printf '' > "$WORK/x.pdf"
gaia chat --index "$WORK/x.pdf" --query hi; echo "exit $?"
