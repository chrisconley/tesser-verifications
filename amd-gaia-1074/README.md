# amd/gaia#1074 — developer Quickstart omits the `[rag]` / `[ui]` extras

- **Issue:** https://github.com/amd/gaia/issues/1074
- **Verdict:** still reproduces on a clean install at HEAD.
- **Pinned at:** `894d9783955770320c9afb6c774dec2a0daac888`

## Reproduce

```
./reproduce.sh          # static proof (fast): the docs/packaging mismatch
./reproduce.sh --run    # run-grade: venv + install + the actual import failures (heavy)
```

## The mismatch (static proof)

`[ui]` (fastapi, `setup.py:133-159`) is in **no** documented install path. The developer
Quickstart installs `[dev]` (`docs/quickstart.mdx:345,416`), which is the pytest/lint
toolchain only (`setup.py:179-209`) — it has zero fastapi/faiss/sentence-transformers as
deps (the only mention is a comment at `:203` explaining their exclusion). `[rag]` is at
`setup.py:232-239`. Even the "all extras" tip lists only `[dev,talk,rag]`
(`docs/quickstart.mdx:349,422`) — never `[ui]`. So following the docs all the way through
still leaves `gaia chat --ui` broken. (`docs/reference/dev.mdx:128` already recommends the
full `".[dev,talk,rag,ui]"`.)

Verified at the pin: `[ui]` carries `fastapi>=0.115.0` (`setup.py:134`); real fastapi/faiss
deps inside `[dev]`: **0**; `[ui]` mentions across the Quickstart's install commands: **0**.

## The failures (run-grade)

`./reproduce.sh --run` installs `[dev]` (the documented dev command) and runs:

- `gaia chat --ui` → `No module named 'fastapi'` (exit 1). Guard at `src/gaia/cli.py:960-971`.
- `gaia chat --index …` → `Missing required RAG dependencies: pypdf, sentence-transformers,
  faiss-cpu` (exit 1). Guard at `src/gaia/rag/sdk.py:215-233`, via `src/gaia/agents/chat/agent.py:272`.

One detail on the original report: on a box with no model server, bare `gaia chat` stops
earlier at "Lemonade server is not running"; the RAG guard fires on the `--index` path, and
`--ui` fails immediately.

## Fix

Make `[dev]` depend on `[rag,ui]`, or add both extras to the Quickstart command and tip.
