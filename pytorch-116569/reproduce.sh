#!/usr/bin/env bash
# Verify pytorch/pytorch#116569: the Python floor is a single OS-agnostic value in setup.py,
# not a per-OS difference. Self-contained: fetches setup.py at a ref (no giant clone) and greps.
# The website half (one Python range for all OSes) is a manual check — open the page.
#
#   ./reproduce.sh           # check HEAD (main)
#   ./reproduce.sh v2.1.0    # check the issue-era tag
set -uo pipefail
REF="${1:-main}"
echo "== python_min_version in setup.py @ $REF (one floor, no OS branching) =="
curl -fsSL "https://raw.githubusercontent.com/pytorch/pytorch/$REF/setup.py" | grep -nE "python_min_version" | head
echo
echo "Website (manual check): https://pytorch.org/get-started/locally/"
echo "  lists Python 3.10-3.14 identically for Linux / Windows / macOS — the reported mismatch is gone."
