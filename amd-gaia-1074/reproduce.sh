#!/usr/bin/env bash
# Verify amd/gaia#1074 at the pinned commit.
#
#   ./reproduce.sh          # static proof (fast, deterministic): [ui] is in no documented
#                           # install path, and [dev] carries none of its runtime deps.
#   ./reproduce.sh --run    # run-grade: clone + venv + the documented [dev] install, then
#                           # the two failing commands (heavy — pulls torch/transformers).
set -uo pipefail
PIN=894d9783955770320c9afb6c774dec2a0daac888
raw="https://raw.githubusercontent.com/amd/gaia/$PIN"

if [ "${1:-}" != "--run" ]; then
  WORK="$(mktemp -d)"; trap 'rm -rf "$WORK"' EXIT
  curl -fsSL -o "$WORK/setup.py"       "$raw/setup.py"
  curl -fsSL -o "$WORK/quickstart.mdx" "$raw/docs/quickstart.mdx"

  echo "== [ui] extra carries fastapi (setup.py) =="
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
  echo ">> For the actual import failures: ./reproduce.sh --run"
  exit 0
fi

# --run: heavy run-grade reproduction
WORK="$(mktemp -d)"; trap 'rm -rf "$WORK"' EXIT
git clone --quiet --depth 1 https://github.com/amd/gaia.git "$WORK/gaia"; cd "$WORK/gaia"
git fetch --quiet --depth 1 origin "$PIN"; git checkout --quiet FETCH_HEAD
python3 -m venv .venv && . .venv/bin/activate
echo "== pip install -e .[dev]  (docs/quickstart.mdx:345) =="
pip install --quiet -e ".[dev]"
echo "== gaia chat --ui  (expect: No module named 'fastapi', exit 1) =="
gaia chat --ui; echo "exit $?"
printf '' > "$WORK/x.pdf"
echo "== gaia chat --index  (expect: Missing required RAG dependencies, exit 1) =="
gaia chat --index "$WORK/x.pdf" --query hi; echo "exit $?"
