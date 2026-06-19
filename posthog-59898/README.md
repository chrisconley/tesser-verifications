# PostHog/posthog#59898 — kafka-init Docker Compose variable-escaping

- **Issue:** https://github.com/PostHog/posthog/issues/59898
- **Verdict:** fixed on main (PR #59903, commit `6b49672e`). It's a Compose **parse-time**
  bug, not an image-pull failure. The failure *form* depends on your Docker Compose version.
- **Reproduced with zero infrastructure** — `docker compose config` only. No images, no
  domain, no credentials, no daemon.

## Reproduce

```
./reproduce.sh                 # sweeps Compose versions for your platform
./reproduce.sh 2.10.2 2.11.2   # or specific versions
```

It fetches the two compose files at commit `2370ecd54b`, downloads pinned `docker compose`
binaries for your OS/arch — each **verified against the release's published `.sha256` sidecar**,
so a truncated or corrupt download can never silently produce a wrong row — and runs `config`
against each. Every coordinate is pinned (commit SHA + exact binary bytes), so the sweep
reproduces deterministically.

## Result (this sweep, macOS arm64)

| Docker Compose | `config` exit | result on the buggy file |
|---|---|---|
| v2.6.1 | 15 | **FATAL** `invalid interpolation format` (the reporter's error) |
| v2.10.2 | 15 | **FATAL** `invalid interpolation format` |
| v2.11.2 | 0 | warn + ELAPSED/TIMEOUT blanked, parse OK |
| v2.13.0 | 0 | warn + blanked, parse OK |
| v2.20.3 | 0 | warn + blanked, parse OK |
| v2.39.1 | 0 | warn + blanked, parse OK |

**Flip is v2.10 → v2.11.** On Compose ≤ 2.10 the install aborts at parse (the reported
failure). On ≥ 2.11, parse succeeds with the vars blanked, so the install proceeds and the
kafka readiness loop's arithmetic breaks later at runtime. The reporter was on Compose ≤ 2.10.

This same boundary was first pinned on amd64 Linux and reproduces identically here on arm64
macOS — the bug is **Docker Compose version**-dependent, not CPU-arch-dependent.

## Root cause

`kafka-init`'s `command` uses single-`$` vars — `${ELAPSED}`, `$((ELAPSED + 2))`, `$ELAPSED`,
`$TIMEOUT`, `${TIMEOUT}` (`docker-compose.hobby.yml:506-510` at commit `2370ecd54b`). Compose
interpolates them from the host env at parse time, before the container shell runs them. The
`$$topic` loop right beside them is escaped correctly; these four missed the doubling.

The installer surfaces this as **"Pull Docker images failed,"** which is misleading — it fails
at parse, before any image is pulled.

## Fixed

main uses the doubled `$$` form (PR #59903, commit `6b49672e`) and parses clean.
