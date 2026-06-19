#!/usr/bin/env bash
# Reproduce PostHog/posthog#59898 — the kafka-init Compose interpolation bug and its
# Docker-Compose-version boundary.
#
# Self-contained and zero-infra: fetches the two compose files at the reporter's commit and
# runs `docker compose config` (parse only) across a sweep of pinned Compose versions for
# YOUR platform. No clone, no images, no credentials, no daemon needed.
#
# Usage:
#   ./reproduce.sh                 # default version sweep (spans the boundary)
#   ./reproduce.sh 2.10.2 2.11.2   # sweep specific versions
set -uo pipefail
PIN=2370ecd54b
VERSIONS=("$@"); [ ${#VERSIONS[@]} -eq 0 ] && VERSIONS=(2.6.1 2.10.2 2.11.2 2.13.0 2.20.3 2.39.1)

case "$(uname -s)-$(uname -m)" in
  Darwin-arm64)            A=darwin-aarch64 ;;
  Darwin-x86_64)           A=darwin-x86_64 ;;
  Linux-x86_64)            A=linux-x86_64 ;;
  Linux-aarch64|Linux-arm64) A=linux-aarch64 ;;
  *) echo "unsupported platform: $(uname -s) $(uname -m)" >&2; exit 1 ;;
esac

WORK="$(mktemp -d)"; trap 'rm -rf "$WORK"' EXIT; cd "$WORK"
raw="https://raw.githubusercontent.com/PostHog/posthog/$PIN"
curl -fsSL -o docker-compose.hobby.yml "$raw/docker-compose.hobby.yml"
curl -fsSL -o docker-compose.base.yml  "$raw/docker-compose.base.yml"
: > .env; : > .env.services       # empty stubs = the pre-install condition the base file expects
unset ELAPSED TIMEOUT             # the reporter's condition (vars not yet set by the container)

mkdir -p bin
printf "%-9s %-5s %s\n" "COMPOSE" "EXIT" "RESULT ON THE BUGGY FILE"
printf "%-9s %-5s %s\n" "-------" "----" "------------------------"
for v in "${VERSIONS[@]}"; do
  f="bin/dc-$v"
  [ -x "$f" ] || { curl -fsSL -o "$f" "https://github.com/docker/compose/releases/download/v$v/docker-compose-$A" && chmod +x "$f"; }
  out="$("$f" -f docker-compose.hobby.yml config 2>&1)"; ec=$?
  if   grep -qiE 'invalid interpolation format' <<<"$out"; then r="FATAL  invalid interpolation format (the reported abort)"
  elif grep -qiE 'ELAPSED.*not set|TIMEOUT.*not set' <<<"$out" && [ "$ec" -eq 0 ]; then r="warn   ELAPSED/TIMEOUT blanked, parse OK (breaks at runtime)"
  else r="other (exit $ec)"; fi
  printf "%-9s %-5s %s\n" "$v" "$ec" "$r"
done
echo
echo "Boundary: <= 2.10 fatal abort; >= 2.11 silent runtime break. Fixed on main (PR #59903 / 6b49672e)."
