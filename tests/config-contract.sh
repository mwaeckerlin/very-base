#!/usr/bin/env bash
# Config contract: the build-only base works for build stages.
#
# A build stage needs a shell and the package manager, runs as root to install
# packages, and inherits the users and variables of mwaeckerlin/scratch so its
# artefacts can be handed to the unprivileged runtime user. `--pull=never`
# keeps docker from silently pulling a stale image when the local build is
# missing.
#
# Usage: tests/config-contract.sh IMAGE

set -uo pipefail

IMAGE="${1:?usage: tests/config-contract.sh IMAGE}"

PASS=0
FAIL=0
declare -a FAILED_NAMES

_pass() { PASS=$((PASS + 1)); echo "  PASS  $1"; }
_fail() { FAIL=$((FAIL + 1)); FAILED_NAMES+=("$1"); echo "  FAIL  $1: $2"; }

_env_is() {
    local name="$1" expected="$2"
    local value
    value=$(docker image inspect --format '{{range .Config.Env}}{{println .}}{{end}}' "${IMAGE}" | sed -n "s/^${name}=//p")
    if [[ "${value}" == "${expected}" ]]; then
        _pass "env_${name}"
    else
        _fail "env_${name}" "expected '${expected}', got '${value}'"
    fi
}

echo "==> Config contract: build-only Alpine base"

if ! docker image inspect "${IMAGE}" > /dev/null 2>&1; then
    _fail "${IMAGE}_image_exists" "image not built — run 'npm run build' first"
else
    SEARCH=$(docker run --rm --pull=never "${IMAGE}" sh -c '$PKG_SEARCH musl' 2>&1)
    if grep -q '^musl-' <<< "${SEARCH}"; then
        _pass "package_manager_works"
    else
        _fail "package_manager_works" "\$PKG_SEARCH does not reach the Alpine repositories: ${SEARCH}"
    fi

    WHO=$(docker run --rm --pull=never "${IMAGE}" id -u 2>&1)
    if [[ "${WHO}" == "0" ]]; then
        _pass "runs_as_root"
    else
        _fail "runs_as_root" "build stages run as uid '${WHO}'"
    fi

    for user in somebody coder; do
        if docker run --rm --pull=never "${IMAGE}" id "${user}" > /dev/null 2>&1; then
            _pass "user_${user}"
        else
            _fail "user_${user}" "user missing"
        fi
    done
    if docker run --rm --pull=never "${IMAGE}" sh -c 'test -d "$RUN_HOME" && $ALLOW_USER /tmp' > /dev/null 2>&1; then
        _pass "run_home_and_allow_user"
    else
        _fail "run_home_and_allow_user" "\$RUN_HOME missing or \$ALLOW_USER fails"
    fi

    _env_is CONTAINERNAME very-base
    _env_is RUN_USER somebody
    _env_is BUILD_USER coder
    _env_is PKG_INSTALL "apk add --no-cache --clean-protected -u"
    _env_is PKG_REMOVE "apk del --no-cache --purge"
    _env_is PKG_SEARCH "apk search --no-cache"
    if PACKAGE_OUT=$(docker run --rm --pull=never "${IMAGE}" sh -c '$PKG_INSTALL jq && jq --version && $PKG_REMOVE jq && ! sh -c "command -v jq"' 2>&1); then
        _pass "package_install_and_remove"
    else
        _fail "package_install_and_remove" "\$PKG_INSTALL or \$PKG_REMOVE does not install and remove a package: $(tail -n 5 <<< "${PACKAGE_OUT}")"
    fi
    _env_is LANG en_US.UTF-8

    CHILD="${IMAGE%%:*}-config-contract-child"
    if printf 'FROM %s\n' "${IMAGE}" | docker build --quiet --build-arg lang=de_CH.UTF-8 -t "${CHILD}" - > /dev/null 2>&1; then
        CHILD_LANG=$(docker image inspect --format '{{range .Config.Env}}{{println .}}{{end}}' "${CHILD}" | sed -n 's/^LANG=//p')
        docker image rm "${CHILD}" > /dev/null
        if [[ "${CHILD_LANG}" == "de_CH.UTF-8" ]]; then
            _pass "child_lang_build_arg"
        else
            _fail "child_lang_build_arg" "child LANG is '${CHILD_LANG}'"
        fi
    else
        _fail "child_lang_build_arg" "child image does not build"
    fi
fi

echo ""
echo "==> Config contract results: ${PASS} passed, ${FAIL} failed"
if [[ ${FAIL} -gt 0 ]]; then
    echo "==> Failed contracts: ${FAILED_NAMES[*]}"
    exit 1
fi
