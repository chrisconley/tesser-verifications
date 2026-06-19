# pytorch/pytorch#116569 — "Python version inconsistent between Linux and Windows"

- **Issue:** https://github.com/pytorch/pytorch/issues/116569 (filed Dec 2023)
- **Verdict:** reconciled since filing. The code never branched Python by OS; the website
  now lists the same range for all three operating systems.

## In code — no per-OS difference, ever

`setup.py` declares a single OS-agnostic floor via `python_min_version`. The only
Windows-specific carve-out is that 32-bit runtimes aren't supported. Check it at any ref:

```
./reproduce.sh
# or:
git clone --depth 1 https://github.com/pytorch/pytorch.git && cd pytorch
grep -n "python_min_version" setup.py
#   current HEAD: python_min_version = (3, 10, 0)   — one floor, no OS branching
```

@malfet confirmed in-thread: "Python-3.11 is supported for all 3 OSes right now."

## On the website — today

https://pytorch.org/get-started/locally/ now lists **Python 3.10–3.14** identically for
Linux, Windows, and macOS. The version-number mismatch the reporter saw is gone. The only
leftover is wording: Windows says "only supports," the others say "recommended" — same range.
