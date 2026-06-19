# Skyvern-AI/skyvern#5756 — quickstart sqlite error + `pip install .` ResolutionImpossible

- **Issue:** https://github.com/Skyvern-AI/skyvern/issues/5756 (reported on v1.0.31)
- **Verdict:** both failures fixed; neither reproduces on current versions.
- **Checked at:** v1.0.31, v1.0.41, HEAD.

## 1. `quickstart` → `sqlite3.OperationalError: table organizations already exists`

Fixed in **v1.0.32** (commit `8b203899e`, #5719). On v1.0.31, `setup_postgresql()` never
wrote `DATABASE_STRING` and `migrate_db()` ran Alembic without reloading settings, so the
migration hit the SQLite default (`~/.skyvern/data.db`) instead of the Postgres the wizard
provisions, and tripped on a leftover `organizations` table. v1.0.32 reloads `Settings()`
and writes `DATABASE_STRING` before migrating (`skyvern/cli/database.py:167,314`).

Verified by running the migration path on current main against a throwaway Postgres: 49
tables created, idempotent on re-run. Inspect the fix directly:

```
git clone https://github.com/Skyvern-AI/skyvern.git && cd skyvern
git show 8b203899e        # the DATABASE_STRING / Settings()-reload fix
```

It shipped 2026-05-01, the same day the issue was filed — v1.0.31 was a release behind.

## 2. `pip install .` → ResolutionImpossible (python-dotenv)

Doesn't reproduce on any version now. `fastmcp` moved to the `[server]` extra in v1.0.36,
and the resolver no longer lands on the litellm / python-dotenv pins that used to collide.

## Reproduce

```
./reproduce.sh
```

Runs `pip install .` on the v1.0.31 source (the reported failure) and shows it resolves
today, then prints the quickstart-fix commit.
