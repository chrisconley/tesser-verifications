# pytorch/pytorch#116569 — "Python version inconsistent between Linux and Windows"

- **Issue:** https://github.com/pytorch/pytorch/issues/116569 (filed Dec 2023)
- **Verdict:** reconciled since filing. The code never branched Python by OS; the website
  now lists the same range for all three operating systems.

## Reproduce

```
./reproduce.sh           # checks setup.py @ HEAD
./reproduce.sh v2.1.0    # checks the issue-era release
```

## In code — no per-OS difference, ever

`setup.py` declares a single OS-agnostic floor via `python_min_version`. Verified at HEAD:
`python_min_version = (3, 10, 0)` (`setup.py:263`) — one floor, no OS branching. The only
Windows-specific carve-out elsewhere is that 32-bit runtimes aren't supported.

@malfet confirmed in-thread: "Python-3.11 is supported for all 3 OSes right now."

## On the website — today

https://pytorch.org/get-started/locally/ now lists **Python 3.10–3.14** identically for
Linux, Windows, and macOS. The version-number mismatch the reporter saw is gone. The only
leftover is wording: Windows says "only supports," the others say "recommended" — same range.
