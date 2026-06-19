# pytorch/pytorch#116569 — "Python version inconsistent between Linux and Windows"

- **Issue:** https://github.com/pytorch/pytorch/issues/116569 (filed Dec 2023)
- **Verdict:** reconciled since filing. The code never branched Python by OS; the website now
  lists the **same** Python range for all three operating systems.

Both halves are pinned to reproduce **deterministically** — no floating refs, no live page.
`./reproduce.sh` runs them both (needs only `curl`).

## A — in code: one OS-agnostic floor, no per-OS difference (ever)

`setup.py` declares a single OS-agnostic floor via `python_min_version`; nothing branches it by
operating system. Verified at pinned SHAs:

- `main` @ `b3da35efe5033eb8df4f73d1ec1508b8fc5eefd9` (2026-06-19): `python_min_version = (3, 10, 0)` (`setup.py:263`)
- `v2.1.0` @ `7bcf7da3a268b435777fe87c7794c382f444e86d` (issue-era, Sep 2023): `python_min_version = (3, 8, 0)` (`setup.py:231`)

One floor either way. The only Windows-specific carve-out elsewhere is that 32-bit runtimes
aren't supported. @malfet confirmed in-thread: "Python-3.11 is supported for all 3 OSes."

## B — on the website: same range for all OSes (from the page's pinned source)

The get-started page is generated from per-OS Markdown in `pytorch/pytorch.github.io`. Pinned at
`b25a6b8c52170cafebacb4782cee37cbcc033ddd` (branch `site`, 2026-06-19), all three state **Python
3.9–3.12**:

- Linux — "Python 3.9-3.12 is generally installed by default … which meets our **recommendation**." (`_get_started/installation/linux.md:28`)
- macOS — "It is **recommended** that you use Python 3.9 - 3.12." (`installation/mac.md:16`)
- Windows — "Currently, PyTorch on Windows **only supports** Python 3.9-3.12." (`installation/windows.md:21`)

Same range; only the verb differs (Windows "only supports" vs Linux/macOS "recommended"). The
version-number mismatch the reporter saw is gone.

## Determinism note (corrects the earlier draft)

The first pass of this record claimed the page "lists 3.10–3.14" — that was read off the live,
server-rendered page and was wrong. Pinning the page's actual Markdown source shows **3.9–3.12**.
The *verdict* (same range across OSes, mismatch reconciled) is unchanged; the numbers are now
sourced, not eyeballed. The live `pytorch.org/get-started/locally` page is unpinnable and is **not**
an anchor — the deterministic anchors are A (`setup.py` at a pinned SHA) and B (the page's pinned
Markdown source at a pinned SHA).
