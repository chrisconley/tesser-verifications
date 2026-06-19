# Skyvern-AI/skyvern#5756 — quickstart sqlite error + `pip install .` ResolutionImpossible

- **Issue:** https://github.com/Skyvern-AI/skyvern/issues/5756 (reported on v1.0.31)
- **Verdict:** both failures fixed; neither reproduces on current versions.
- **Checked at:** v1.0.31 (`c577af9`), v1.0.32 (`cf863e8`), HEAD.

## Reproduce

```
./reproduce.sh
```

Runs `pip install --dry-run .` on the v1.0.31 source (the reported failure) and shows it
resolves today, then points at the quickstart fix commit.

## 1. `pip install .` → ResolutionImpossible (python-dotenv)

Doesn't reproduce on any version now. On v1.0.31, `fastmcp` was a base dependency, so a plain
`pip install .` pulled it and collided with litellm's `python-dotenv` pin. `fastmcp` moved to
the `[server]` extra in v1.0.36, and the resolver no longer lands on the conflicting pins.

Verified on the v1.0.31 source today: `pip install --dry-run .` resolves cleanly, choosing
**litellm 1.89.2 + fastmcp 3.4.2 + python-dotenv 1.2.2** (these coexist).

## 2. `quickstart` → `sqlite3.OperationalError: table organizations already exists`

Fixed in **v1.0.32** (commit `8b203899e`, #5719 — "fix: quickstart fails on Windows — missing
DATABASE_STRING", 2026-04-30). On v1.0.31, `setup_postgresql()` never wrote `DATABASE_STRING`
and `migrate_db()` ran Alembic without reloading settings, so the migration hit the SQLite
default (`~/.skyvern/data.db`) instead of the Postgres the wizard provisions, and tripped on a
leftover `organizations` table. v1.0.32 reloads `Settings()` and writes `DATABASE_STRING`
before migrating (`skyvern/cli/database.py:167,314`). Inspect it directly:

```
git clone https://github.com/Skyvern-AI/skyvern.git && cd skyvern && git show 8b203899e
```

Verified by running the migration path on current main against a throwaway Postgres: 49
tables created, idempotent on re-run. It shipped 2026-05-01, the day the issue was filed.
