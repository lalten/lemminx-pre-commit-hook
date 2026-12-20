#!/usr/bin/env bash
# Smoke test: the hook command reformats an XML file (exit code 1, as pre-commit
# expects for a modified file) and leaves an already formatted file alone
# (exit code 0). Usage: test.sh lemminx-format
set -euo pipefail

HOOK=("${@:?usage: $0 COMMAND...}")
SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)
WORKDIR=$(mktemp -d)
trap 'rm -rf "${WORKDIR}"' EXIT

run_hook() {
    (cd "${WORKDIR}" && "${HOOK[@]}" "$@")
}

check() {
    local name="$1" expected="$2"
    shift 2
    echo "=== ${name}"
    cp "${SCRIPT_DIR}/unformatted.xml" "${WORKDIR}/test.xml"

    local rc=0
    run_hook "$@" test.xml || rc=$?
    if [ "${rc}" -ne 1 ]; then
        echo "ERROR: expected exit code 1 for an unformatted file, got ${rc}"
        exit 1
    fi
    diff -u "${expected}" "${WORKDIR}/test.xml"

    rc=0
    run_hook "$@" test.xml || rc=$?
    if [ "${rc}" -ne 0 ]; then
        echo "ERROR: expected exit code 0 for an already formatted file, got ${rc}"
        exit 1
    fi
}

check "default options" "${SCRIPT_DIR}/expected-default.xml"

cp "${SCRIPT_DIR}/../settings.json" "${WORKDIR}/settings.json"
check "--settings settings.json" "${SCRIPT_DIR}/expected-settings.xml" --settings settings.json

echo "All tests passed"
