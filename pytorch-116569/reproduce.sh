#!/usr/bin/env bash
# Check pytorch/pytorch#116569: the Python floor is a single OS-agnostic value in setup.py,
# not a per-OS difference. Self-contained: shallow-clones upstream and greps. No local data.
# (The website half — pytorch.org/get-started/locally listing one range for all OSes — is a
#  manual check; open the page.)
set -uo pipefail
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

git clone --quiet --depth 1 https://github.com/pytorch/pytorch.git "$WORK/pytorch"
cd "$WORK/pytorch"
echo "== single OS-agnostic Python floor in setup.py (no per-OS branching) =="
grep -n "python_min_version" setup.py
echo
echo "Website check (manual): https://pytorch.org/get-started/locally/ — Python 3.10-3.14"
echo "lists identically for Linux / Windows / macOS."
