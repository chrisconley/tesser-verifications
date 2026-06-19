# amd/gaia#1074 — developer Quickstart omits the `[rag]` / `[ui]` extras

- **Issue:** https://github.com/amd/gaia/issues/1074
- **Verdict:** still reproduces on a clean install at HEAD.
- **Pinned at:** `894d9783955770320c9afb6c774dec2a0daac888`
- **Run:** fresh venv on macOS. The dependency guards trip at import, before any
  Ryzen-AI/Lemonade code, so the failure is platform-independent.

## Reproduce

```
./reproduce.sh
```

or by hand:

```
git clone https://github.com/amd/gaia.git && cd gaia
git checkout 894d9783955770320c9afb6c774dec2a0daac888
python3 -m venv .venv && . .venv/bin/activate
pip install -e ".[dev]"                 # the documented developer Quickstart command (docs/quickstart.mdx:345)
gaia chat --ui                          # → No module named 'fastapi'                   (exit 1)
gaia chat --index x.pdf --query hi      # → Missing required RAG dependencies: …        (exit 1)
```

## Result

Both commands fail on a clean install:

- `gaia chat --ui` → `No module named 'fastapi'` (exit 1). Guard at `src/gaia/cli.py:960-971`.
- `gaia chat --index …` → `Missing required RAG dependencies: pypdf, sentence-transformers,
  faiss-cpu` (exit 1). Guard at `src/gaia/rag/sdk.py:215-233`, via `src/gaia/agents/chat/agent.py:272`.

## Why

`[ui]` (fastapi, `setup.py:133-159`) is in no documented install path. The developer
Quickstart installs `[dev]` (`docs/quickstart.mdx:345,416`), which is the pytest/lint
toolchain only (`setup.py:179-209`). Even the "all extras" tip lists only `[talk,rag]`
(`docs/quickstart.mdx:349,422`), so following the docs all the way through still leaves
`gaia chat --ui` broken. (`[rag]` is at `setup.py:232-239`.) `docs/reference/dev.mdx:128`
already recommends the full `".[dev,talk,rag,ui]"`.

One detail on the original report: on a box with no model server, bare `gaia chat` stops
earlier at "Lemonade server is not running"; the RAG guard fires on the `--index` path, and
`--ui` fails immediately.
