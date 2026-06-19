# tesser-verifications

Reproducible verifications of open-source install/quickstart issues, each grounded in the
project's own source at a pinned commit.

You don't have to trust any of this. Each folder has a `reproduce.sh` that clones the
target at the pinned SHA and runs it, so you get the same result on your own machine. The
citations point into the project's source so you can check each claim directly.

These were produced by **tesser**, a tool that checks a claim about a dependency against
its actual source at a pinned SHA. The verification stands on its own — tesser is just
what ran it.

| Issue | Verdict | Folder |
|---|---|---|
| [amd/gaia#1074](https://github.com/amd/gaia/issues/1074) | still reproduces at HEAD | [`amd-gaia-1074/`](amd-gaia-1074/) |
| [Skyvern-AI/skyvern#5756](https://github.com/Skyvern-AI/skyvern/issues/5756) | fixed in v1.0.32 | [`skyvern-5756/`](skyvern-5756/) |
| [PostHog/posthog#59898](https://github.com/PostHog/posthog/issues/59898) | fixed in PR #59903; failure form depends on Docker Compose version | [`posthog-59898/`](posthog-59898/) |
| [pytorch/pytorch#116569](https://github.com/pytorch/pytorch/issues/116569) | reconciled since filing | [`pytorch-116569/`](pytorch-116569/) |

Each folder: a one-screen summary, the exact commands, the result, and source citations.

**Environment:** all four are arch-independent — they reproduce on arm64 macOS and amd64
Linux alike, and none requires specific hardware. posthog's Compose-version boundary was
first pinned on amd64 Linux and gives the identical result on arm64; gaia/skyvern are pure
Python; pytorch is source + website. Verified 2026-06-18, re-validated on arm64 macOS
2026-06-19. The scripts regenerate the results on demand.
