# Tests

Register of all tests, sorted by the [FEATURES.md](FEATURES.md) number each test covers. `npm test` runs everything; the guard `tests/docs-contract.sh` fails when a feature has no test entry here.

## Image contract

- **F1** `tests/config-contract.sh` › package_manager_works, package_install_and_remove, env_PKG_INSTALL, env_PKG_REMOVE, env_PKG_SEARCH — `$PKG_SEARCH` reaches the Alpine repositories, `$PKG_INSTALL` installs a package that runs and `$PKG_REMOVE` removes it again.
- **F2** `tests/config-contract.sh` › runs_as_root — build stages run as uid 0.
- **F3** `tests/config-contract.sh` › user_somebody, user_coder, run_home_and_allow_user, env_RUN_USER, env_BUILD_USER, env_CONTAINERNAME — the users, the home and the variables of the runtime base.
- **F4** `tests/config-contract.sh` › env_LANG, child_lang_build_arg — the default language, and a child image built with `--build-arg lang=de_CH.UTF-8` carries it.

## Workflow contract

- **F5** `tests/pipeline-contract.sh` › test_reads_built_image — no npm script named `test` or `test:*`, no pre or post script and no script they call with `npm run` builds an image, so the test step of the pipeline tests the image of its build step (regression: `npm run build` inside `test:config` built the image a second time and resolved its parent images again).
- **F5** `tests/workflow-contract.sh` of `mwaeckerlin/scratch` — the reusable workflow selects exactly the images a repository publishes; this repository calls it from `.github/workflows/docker.yml`.
