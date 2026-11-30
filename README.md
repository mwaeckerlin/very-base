# Minimum Alpine Docker Image with Definitions and Non Root User

Minimal docker base image built on alpine. Use this image as base in your build stages, then add an additional stage for production, where you inherit from [mwaeckerlin/scratch](https://github.com/mwaeckerlin/scratch) and where you copy only the required files and dependencies.

For builds that need Ubuntu, for example the GNU C library or packages only Ubuntu provides, use its Ubuntu counterpart [mwaeckerlin/ubuntu-very-base](https://github.com/mwaeckerlin/ubuntu-very-base): the same role, the same users and the same variables, with `apt` instead of `apk`.

Image size: ca. 7.05MB (depends on `alpine`, so it may vary from build to build)

## Build-Only Image

This image is **build-only** — use it exclusively in build stages of a multi-stage Dockerfile and **never in production**. It contains a shell and a package manager and it runs as `root` so that build stages can install packages; that is exactly what a hardened runtime image must not do. The final stage of a production image always inherits from [mwaeckerlin/scratch](https://github.com/mwaeckerlin/scratch) (directly or via a runtime base like [mwaeckerlin/nodejs](https://github.com/mwaeckerlin/nodejs)).

See [mwaeckerlin/nginx](https://github.com/mwaeckerlin/nginx) as an example on how to build a service using this image.

Use [mwaeckerlin/nodejs-build](https://github.com/mwaeckerlin/nodejs-build) as build image for Node.JS applications.

Use [mwaeckerlin/nodejs](https://github.com/mwaeckerlin/nodejs) as production ready run time base image for your Node.JS applications.

## Variables

The image carries the users and variables of [mwaeckerlin/scratch](https://github.com/mwaeckerlin/scratch), so a build stage prepares files for the unprivileged runtime user:

- `PKG_INSTALL`: `apk add --no-cache --clean-protected -u`, installs packages
- `PKG_REMOVE`: `apk del --no-cache --purge`, removes packages
- `PKG_SEARCH`: `apk search --no-cache`, searches the Alpine repositories
- `ALLOW_USER`: `chown -R` to the runtime user `RUN_USER` (`somebody`), such as `RUN ${ALLOW_USER} /app/data`
- `BUILD_USER`: `coder`, the user of build steps that need no root
- `LANG`: `en_US.UTF-8`; a derived image sets another language with the build argument `lang`

## Development

The image is built and published for amd64 and arm64 by the reusable workflow of [mwaeckerlin/scratch](https://github.com/mwaeckerlin/scratch), on every push and when Alpine changes, under the tags `latest`, `YYYYMMDD`, the version and the version with the date.

`npm run build` builds the image, `npm test` runs the docs contract and the config contract. All features are listed in [FEATURES.md](FEATURES.md), all tests in [TESTS.md](TESTS.md), the changes in [CHANGELOG.md](CHANGELOG.md), the architecture in [ARCHITECTURE.md](ARCHITECTURE.md); `npm run build:doc` renders its diagrams with PlantUML.
