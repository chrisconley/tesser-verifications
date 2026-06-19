#!/usr/bin/env bash
# Verify Skyvern-AI/skyvern#5756. Every variant is pinned to reproduce deterministically —
# no dependence on today's package index. Requires: python3, uv, curl, git.
set -uo pipefail

echo "############ Failure 2: pip install . -> ResolutionImpossible ############"

echo
echo "== A. The conflict, from immutable PyPI metadata (no resolver, fully deterministic) =="
for pkg in litellm/1.83.13 fastmcp/3.2.0; do
  curl -fsSL "https://pypi.org/pypi/$pkg/json" \
    | python3 -c "import json,sys; d=json.load(sys.stdin); print('  $pkg requires:', [r for r in (d['info'].get('requires_dist') or []) if 'dotenv' in r.lower()])"
done
echo "  -> litellm<=1.83.13 needs python-dotenv==1.0.1; fastmcp>=3.2.0 needs >=1.1.0. Irreconcilable."
echo "     (litellm 1.83.14, 2026-04-26, relaxed it to ==1.2.2 — before the 2026-05-01 report.)"

echo
echo "== A'. pip reports it deterministically on the pinned pair =="
python3 -m venv /tmp/sky-det >/dev/null 2>&1 && . /tmp/sky-det/bin/activate && pip install -q --upgrade pip
pip install --dry-run 'litellm==1.83.13' 'fastmcp==3.2.0' 2>&1 | grep -iE 'Cannot install|depends on python-dotenv' | sed 's/^/  /'
deactivate

echo
echo "== B. skyvern's documented path (uv) resolves — even frozen to the report date =="
WORK="$(mktemp -d)"; trap 'rm -rf "$WORK"' EXIT
git clone -q -c advice.detachedHead=false --depth 1 --branch v1.0.31 https://github.com/Skyvern-AI/skyvern.git "$WORK/s"
( cd "$WORK/s" && uv pip compile --exclude-newer 2026-05-01T00:00:00Z pyproject.toml 2>&1 \
    | grep -iE 'litellm==|fastmcp==|python-dotenv==|no solution' | sed 's/^/  /' )
echo "  -> uv backtracks to litellm==1.83.0 and resolves. Plain pip (the reporter's tool) could not."

echo
echo "== C. skyvern's structural fix: fastmcp base-dep -> [server] extra (v1.0.31 vs v1.0.36) =="
for tag in v1.0.31 v1.0.36; do
  loc=$(curl -fsSL "https://raw.githubusercontent.com/Skyvern-AI/skyvern/$tag/pyproject.toml" \
        | awk '/^\[project\]/{s="base"} /^\[project.optional-dependencies\]|^\[tool/{s="extra/other"} /fastmcp/{print s; exit}')
  echo "  $tag: fastmcp lives in -> ${loc:-not found}"
done

echo
echo "############ Failure 1: quickstart sqlite 'table organizations already exists' ############"
echo "  Fixed in v1.0.32, commit 8b203899e (#5719, 2026-04-30): migrate_db() reloads Settings()"
echo "  and setup_postgresql writes DATABASE_STRING before Alembic runs. Inspect: git show 8b203899e"

echo
echo "NOTE: 'pip install .' on v1.0.31 itself is INDEX-dependent (it failed at the 2026-05-01"
echo "index, resolves against today's). The deterministic anchors are A (the pinned conflict),"
echo "B (uv resolves), and C (the structural fix) — not the live pip resolve."
