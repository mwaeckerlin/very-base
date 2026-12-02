- 2026-12-01 **1.0.8**
    - `npm test` tests the image of the build and no longer builds it once more; the second build resolved the parent images again, and when one had been published in between, the pipeline built the whole image a second time

- 2026-12-01 **1.0.7**
    - A push never cancels a run that a person started by hand

- 2026-12-01 **1.0.6**
    - A push cancels the running pipeline of an earlier commit of the same branch

- 2026-12-01 **1.0.5**
    - Documentation distinguishes the inherited build tools from nexe and the Node.js executable added by nodejs-build

- 2026-12-01 **1.0.4**
    - Documentation explains the build-only role, inherited variables and production runtime alternatives in separate usage and development sections

- 2026-11-30 **1.0.3**
    - ARCHITECTURE.md describes how the build image is assembled, used and published, with its diagrams
    - The documentation lists the package commands, the users and the language a build stage gets, and how the image is built, tested and published
    - A test installs a package with `$PKG_INSTALL`, runs it and removes it with `$PKG_REMOVE`, and checks the values of `PKG_REMOVE` and `PKG_SEARCH`

- 2026-09-26 **1.0.2**
    - The image is published for amd64 and arm64 under one tag, built and published automatically on every change and every week
    - Documentation links the Ubuntu counterpart mwaeckerlin/ubuntu-very-base

- 2026-07-17 **1.0.1**
    - Documentation now states the image's role explicitly: build-only, never for production — the run time base for Node.JS applications is now correctly referenced (the previous text pointed to the build image instead)
    - The reason why the image stays root is documented: build stages must be able to install packages; production stages inherit the unprivileged user from the runtime base
    - Image build no longer emits warnings (modernized instruction format)
