# Features

Numbered register of every feature; a number is never reused. Every feature is covered by tests listed in [TESTS.md](TESTS.md); the guard `tests/docs-contract.sh` fails when a feature has no test.

- **F1 — Current Alpine for build stages.** The latest Alpine with every package upgraded at build time, a shell and the package manager `apk`, reachable through `$PKG_INSTALL`, `$PKG_REMOVE` and `$PKG_SEARCH`.
- **F2 — Root for building.** The image runs as `root`, so a build stage can install packages. It is build-only and never the final stage of a production image.
- **F3 — The users and variables of mwaeckerlin/scratch.** `somebody` and `coder` exist with the same ids as in the runtime base, and every variable of `mwaeckerlin/scratch` is set, so a build stage prepares files with `$ALLOW_USER` for the runtime user.
- **F4 — Language.** `LANG` defaults to `en_US.UTF-8`; a derived image sets another one with the build argument `lang`.
- **F5 — Published for amd64 and arm64.** Every push builds the image natively for both architectures and publishes it under one tag on Docker Hub, with the reusable workflow of `mwaeckerlin/scratch`.
