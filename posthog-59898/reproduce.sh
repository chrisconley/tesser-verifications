#!/usr/bin/env bash
# Reproduce PostHog/posthog#59898 at the reporter's commit. Self-contained: clones upstream
# at the pin and runs `docker compose config` (parse only — no images, no credentials).
# No local data. The cloned repo carries docker-compose.base.yml, which the hobby file extends.
set -uo pipefail
PIN=2370ecd54b
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

git clone --quiet --depth 1 https://github.com/PostHog/posthog.git "$WORK/posthog"
cd "$WORK/posthog"
git fetch --quiet --depth 1 origin "$PIN"
git checkout --quiet FETCH_HEAD

echo "== docker compose config on the buggy hobby file (your Compose: $(docker compose version --short 2>/dev/null)) =="
out="$(docker compose -f docker-compose.hobby.yml config 2>&1 || true)"
if grep -qiE 'invalid interpolation format' <<<"$out"; then
  echo ">> FATAL parse error (Compose <= 2.10) — the reporter's exact failure"
elif grep -qiE 'ELAPSED.*not set|TIMEOUT.*not set' <<<"$out"; then
  echo ">> WARN + blanked ELAPSED/TIMEOUT (Compose >= 2.11) — install proceeds, breaks at runtime"
else
  echo ">> no interpolation signal (unexpected for this commit)"
fi

echo "== control: HEAD is fixed (PR #59903 / 6b49672e) =="
git fetch --quiet --depth 1 origin main
git checkout --quiet FETCH_HEAD
if docker compose -f docker-compose.hobby.yml config >/dev/null 2>&1; then
  echo ">> HEAD parses clean"
else
  echo ">> HEAD still warns/fails (unexpected)"
fi
