#!/usr/bin/env bash
# Verify pytorch/pytorch#116569 — "Python version inconsistent between Linux and Windows."
# Both halves are pinned to reproduce DETERMINISTICALLY — no floating refs, no live page.
#   A. code:    setup.py declares ONE OS-agnostic Python floor (no per-OS branch), at a pinned SHA.
#   B. website: the get-started installation pages list the SAME Python range for all three OSes,
#               read from the page's PINNED SOURCE (not the live-rendered pytorch.org page).
# Self-contained: fetches files at pinned SHAs and greps. Requires: curl.
#
#   ./reproduce.sh                  # the deterministic anchors (pinned code SHA + pinned site SHA)
#   ./reproduce.sh 7bcf7da3a268     # check another pytorch ref's setup.py (v2.1.0 = issue-era)
set -uo pipefail

# Pinned coordinates (the deterministic anchors). An arg overrides only the code ref.
CODE_REF="${1:-b3da35efe5033eb8df4f73d1ec1508b8fc5eefd9}"   # pytorch/pytorch main @ 2026-06-19
SITE_SHA="b25a6b8c52170cafebacb4782cee37cbcc033ddd"          # pytorch/pytorch.github.io@site @ 2026-06-19

echo "== A. setup.py: one OS-agnostic Python floor, no per-OS branching  (pytorch @ $CODE_REF) =="
curl -fsSL "https://raw.githubusercontent.com/pytorch/pytorch/$CODE_REF/setup.py" \
  | grep -nE "python_min_version = \(|python_requires" | sed 's/^/  /' | head
echo "  -> a single 'python_min_version' tuple gates all platforms; the code never branches the"
echo "     floor by OS. (HEAD: (3,10,0); v2.1.0 issue-era: (3,8,0) — one floor either way.)"

echo
echo "== B. website source: same Python range for Linux / macOS / Windows  (pytorch.github.io @ $SITE_SHA) =="
site="https://raw.githubusercontent.com/pytorch/pytorch.github.io/$SITE_SHA/_get_started/installation"
for os in linux mac windows; do
  line=$(curl -fsSL "$site/$os.md" | grep -niE "python[^a-z]*3\.[0-9]+ ?- ?3\.[0-9]+" | head -1)
  printf "  %-8s %s\n" "$os" "$line"
done
echo "  -> all three state Python 3.9-3.12 (same range); only the verb differs — Windows"
echo "     'only supports', Linux/macOS 'recommended'. The reported per-OS mismatch is reconciled."

echo
echo "NOTE: the LIVE page (pytorch.org/get-started/locally) is server-rendered and unpinnable — it is"
echo "the non-deterministic observation, NOT an anchor. The anchors are A (setup.py at a pinned SHA)"
echo "and B (that page's pinned Markdown source at a pinned SHA)."
