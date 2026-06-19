# Skyvern-AI/skyvern#5756 — quickstart sqlite error + `pip install .` ResolutionImpossible

- **Issue:** https://github.com/Skyvern-AI/skyvern/issues/5756 (reported 2026-05-01, on v1.0.31)
- **Verdict:** both failures resolved. Failure 2 was a **pip-vs-uv resolver** problem (not a
  time "self-heal"); Failure 1 was a real code bug fixed in v1.0.32.

Every variant below is pinned to reproduce **deterministically** — independent of today's
package index. `./reproduce.sh` runs them all (needs `uv`).

## Failure 2 — `pip install .` → ResolutionImpossible

The conflict is intrinsic to two packages' **immutable** metadata:

- `litellm` ≤ 1.83.13 requires `python-dotenv==1.0.1`
- `fastmcp` ≥ 3.2.0 requires `python-dotenv>=1.1.0`

**A — the conflict, pinned (reproduces forever):**
```
pip install 'litellm==1.83.13' 'fastmcp==3.2.0'
# ERROR: Cannot install fastmcp==3.2.0 and litellm==1.83.13 — conflicting python-dotenv
#   litellm 1.83.13 depends on python-dotenv==1.0.1
#   fastmcp 3.2.0  depends on python-dotenv>=1.1.0
```
No index/time/resolver dependence — it's two fixed metadata records.

**B — uv resolves it, even frozen to the report date:**
```
uv pip compile --exclude-newer 2026-05-01 pyproject.toml   # on v1.0.31
# -> litellm==1.83.0, fastmcp==3.2.4, python-dotenv==1.2.2   (exit 0)
```
uv backtracks to `litellm==1.83.0` and resolves. Plain `pip` (the reporter's tool) couldn't
backtrack past the conflict. Skyvern's README already documented "use uv" — and that path
**always** worked, including on the report date.

**C — skyvern's structural fix:** `fastmcp` moved from a base dependency (v1.0.31) to the
`[server]` extra (v1.0.36), so a plain `pip install .` of the base no longer pulls it.

**Correction to the obvious story:** this was *not* "litellm dropped its pin and it self-healed."
litellm relaxed `python-dotenv` to `1.2.2` in **1.83.14 (2026-04-26)** — five days *before* the
report. The reporter's failure was pip's resolver hitting the `litellm ≤1.83.13` range and not
backtracking out, where uv (and the documented uv path) does.

**Non-deterministic variant, flagged:** running the reporter's exact `pip install .` on v1.0.31
*today* resolves — but that's index-dependent (it failed at the 2026-05-01 index, resolves at
today's), so it isn't an anchor. The deterministic anchors are A, B, and C.

## Failure 1 — `quickstart` → `sqlite3.OperationalError: table organizations already exists`

Fixed in **v1.0.32**, commit `8b203899e` (#5719, 2026-04-30). On v1.0.31, `setup_postgresql()`
never wrote `DATABASE_STRING` and `migrate_db()` ran Alembic without reloading settings, so the
migration hit the SQLite default instead of the provisioned Postgres and tripped on a leftover
`organizations` table. v1.0.32 reloads `Settings()` and writes `DATABASE_STRING` before migrating
(`skyvern/cli/database.py:167,314`). Deterministic — it's a code fix at a pinned commit:
`git show 8b203899e`.
