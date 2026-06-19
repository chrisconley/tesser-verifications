# PostHog/posthog#59898 — kafka-init Docker Compose variable-escaping

- **Issue:** https://github.com/PostHog/posthog/issues/59898
- **Verdict:** fixed on main (PR #59903, commit `6b49672e`). It's a Compose **parse-time**
  bug, not an image-pull failure. The failure *form* depends on your Docker Compose version.
- **Reproduced with zero infrastructure** — `docker compose config` only. No images, no
  domain, no credentials.

## Reproduce

```
./reproduce.sh
```

or by hand:

```
git clone https://github.com/PostHog/posthog.git && cd posthog
git checkout 2370ecd54b
docker compose -f docker-compose.hobby.yml config
#   Compose <= 2.10 → fatal "invalid interpolation format"  (the reported error)
#   Compose >= 2.11 → warnings, ELAPSED/TIMEOUT blanked, exits 0 (then breaks at runtime)
```

## Root cause

`kafka-init`'s `command` uses single-`$` vars — `${ELAPSED}`, `$((ELAPSED + 2))`, `$ELAPSED`,
`$TIMEOUT`, `${TIMEOUT}` (`docker-compose.hobby.yml:506-510` at commit `2370ecd54b`). Compose
interpolates them from the host env at parse time, before the container shell runs them. The
`$$topic` loop right beside them is escaped correctly; these four missed the doubling.

The installer surfaces this as **"Pull Docker images failed,"** which is misleading — it fails
at parse, before any image is pulled.

## The Docker Compose version boundary

Swept `docker compose config` against the buggy file across 15 v2 releases (v2.6–v2.39):

| Docker Compose | Result on the buggy file |
|---|---|
| ≤ v2.10 | **fatal** `invalid interpolation format` (the reporter's exact error) |
| ≥ v2.11 | warning + blanked vars (exit 0); install proceeds, kafka readiness loop breaks at runtime |

The flip is **v2.10 → v2.11**. So the reporter was on Compose ≤ 2.10; users on modern Compose
get the quieter runtime break instead of the clean abort.

## Fixed

main uses the doubled `$$` form (PR #59903, commit `6b49672e`) and parses clean.
