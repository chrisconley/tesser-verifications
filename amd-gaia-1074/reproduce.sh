#!/usr/bin/env bash
# Verify amd/gaia#1074 at the pinned commit. Every variant reproduces deterministically:
# source is pinned to a SHA, and dependency resolution is frozen with `uv --exclude-newer`
# (no dependence on today's package index).
#
#   ./reproduce.sh          # static proof (fast, deterministic, clone-free): [ui] is in no
#                           # documented install path, and [dev] carries none of its runtime deps.
#   ./reproduce.sh --run    # adds (a) a date-frozen RESOLVE proof — [dev] pulls no fastapi/faiss/
#                           # sentence-transformers even transitively — and (b) a heavy run-grade
#                           # confirmation: install [dev] frozen, then the two failing commands.
set -uo pipefail
PIN=894d9783955770320c9afb6c774dec2a0daac888   # amd/gaia @ 2026-06-18
FREEZE=2026-06-19T00:00:00Z                      # resolution frozen just after the pin commit
raw="https://raw.githubusercontent.com/amd/gaia/$PIN"

if [ "${1:-}" != "--run" ]; then
  WORK="$(mktemp -d)"; trap 'rm -rf "$WORK"' EXIT
  curl -fsSL -o "$WORK/setup.py"       "$raw/setup.py"
  curl -fsSL -o "$WORK/quickstart.mdx" "$raw/docs/quickstart.mdx"

  echo "== [ui] extra carries fastapi (setup.py @ $PIN) =="
  awk '/^        "ui":/{f=1} f{print NR": "$0} /^        \],/{if(f)exit}' "$WORK/setup.py" | grep -E '"ui":|fastapi' | head -2

  echo "== [dev] carries NO fastapi/faiss/sentence-transformers as deps (only a comment names them) =="
  awk '/^        "dev":/{f=1} f{print} /^        \],/{if(f)exit}' "$WORK/setup.py" \
    | grep -E '^\s*"[a-zA-Z]' | grep -ciE 'fastapi|faiss|sentence-transformers' \
    | sed 's/^/  real dep hits in [dev]: /'

  echo "== documented developer install commands (quickstart) =="
  grep -nE 'install -e .*\[' "$WORK/quickstart.mdx"
  echo "  [ui] mentions across all of them: $(grep -E 'install -e .*\[' "$WORK/quickstart.mdx" | grep -c 'ui')"

  echo
  echo ">> [ui] (and thus fastapi, needed by 'gaia chat --ui') is in no documented install path."
  echo ">> For the date-frozen resolve proof + the actual import failures: ./reproduce.sh --run"
  exit 0
fi

# --run: deterministic resolve proof (light) + run-grade reproduction (heavy), both frozen.
command -v uv >/dev/null || { echo "this path needs uv (https://docs.astral.sh/uv/)"; exit 1; }
WORK="$(mktemp -d)"; trap 'rm -rf "$WORK"' EXIT
git clone --quiet -c advice.detachedHead=false --depth 1 https://github.com/amd/gaia.git "$WORK/gaia"
cd "$WORK/gaia"; git fetch --quiet --depth 1 origin "$PIN"; git checkout --quiet FETCH_HEAD

echo "== A. resolve proof (deterministic): [dev] frozen to $FREEZE pulls no fastapi/faiss/sentence-transformers =="
uv pip compile --quiet --exclude-newer "$FREEZE" --extra dev pyproject.toml -o "$WORK/dev-lock.txt"
total=$(grep -cE '^[a-z]' "$WORK/dev-lock.txt"); hits=$(grep -ciE 'fastapi|faiss|sentence-transformers' "$WORK/dev-lock.txt")
echo "  [dev] resolves $total packages; fastapi/faiss/sentence-transformers among them: $hits"
echo "  -> even transitively, the documented [dev] install cannot provide them. (deterministic anchor)"

echo
echo "== B. run-grade confirmation (heavy, frozen): install [dev], then the failing commands =="
python3 -m venv .venv && . .venv/bin/activate
uv pip install --quiet --exclude-newer "$FREEZE" -e ".[dev]"
echo "-- gaia chat --ui  (expect: No module named 'fastapi', exit 1) --"
gaia chat --ui; echo "exit $?"
printf '' > "$WORK/x.pdf"
echo "-- gaia chat --index  (expect: Missing required RAG dependencies, exit 1) --"
gaia chat --index "$WORK/x.pdf" --query hi; echo "exit $?"
