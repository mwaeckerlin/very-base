# Alpine build base

**Build on Alpine and prepare files for an unprivileged runtime.**

`mwaeckerlin/very-base` supplies Alpine, its package manager and the users and environment variables of the mwaeckerlin image family. Use it in build stages, then copy the application and its required libraries into a final stage on [mwaeckerlin/scratch](https://github.com/mwaeckerlin/scratch).

For builds that need Ubuntu, for example the GNU C library or packages only Ubuntu provides, use its Ubuntu counterpart [mwaeckerlin/ubuntu-very-base](https://github.com/mwaeckerlin/ubuntu-very-base): the same role, the same users and the same variables, with `apt` instead of `apk`.

An earlier build was recorded at approximately 7.05MB. Image size varies with the Alpine release and build.

## Image authors

This is a **build-only image**. It runs as `root` and contains a shell and `apk`, so a build stage can install packages. Production images use a runtime base such as [mwaeckerlin/scratch](https://github.com/mwaeckerlin/scratch) or [mwaeckerlin/nodejs](https://github.com/mwaeckerlin/nodejs) for their final stage.

See [mwaeckerlin/nginx](https://github.com/mwaeckerlin/nginx) for a service built with this pattern.

For Node.js applications, [mwaeckerlin/nodejs-build](https://github.com/mwaeckerlin/nodejs-build) inherits the compilers and build tools from [mwaeckerlin/build](https://github.com/mwaeckerlin/build) and adds `nexe` with a Node.js executable built from source. [mwaeckerlin/nodejs](https://github.com/mwaeckerlin/nodejs) provides the production runtime.

### Variables

The image carries the users and variables of [mwaeckerlin/scratch](https://github.com/mwaeckerlin/scratch), so a build stage prepares files for the unprivileged runtime user:

- `PKG_INSTALL`: `apk add --no-cache --clean-protected -u`, installs packages
- `PKG_REMOVE`: `apk del --no-cache --purge`, removes packages
- `PKG_SEARCH`: `apk search --no-cache`, searches the Alpine repositories
- `ALLOW_USER`: `chown -R` to the runtime user `RUN_USER` (`somebody`), such as `RUN ${ALLOW_USER} /app/data`
- `BUILD_USER`: `coder`, the user of build steps that need no root
- `LANG`: `en_US.UTF-8`; a derived image sets another language with the build argument `lang`

## Development

The image is built and published for amd64 and arm64 by the reusable workflow of [mwaeckerlin/scratch](https://github.com/mwaeckerlin/scratch), on every push and when Alpine changes, under the tags `latest`, `YYYYMMDD`, the version and the version with the date.

`npm run build` builds the image, `npm test` runs the docs contract, the pipeline contract and the config contract. `npm test` does not build the image itself; it tests the image of the last `npm run build`. All features are listed in [FEATURES.md](FEATURES.md), all tests in [TESTS.md](TESTS.md), the changes in [CHANGELOG.md](CHANGELOG.md), the architecture in [ARCHITECTURE.md](ARCHITECTURE.md); `npm run build:doc` renders its diagrams with PlantUML.
