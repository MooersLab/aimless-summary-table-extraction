# Shared setup and helper functions for the bats tests.
# Loaded by each test file with:  load '../test_helper'

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FIXTURES="$REPO_ROOT/tests/fixtures"

common_setup () {
    # Load the four functions under test.
    source "$REPO_ROOT/summary.sh"
    source "$REPO_ROOT/summary-rename-dir.sh"
    source "$REPO_ROOT/merge-summary.sh"
    source "$REPO_ROOT/merge-summary-rename-dir.sh"

    # Replace the interactive pager so that no test waits for a keypress.
    more () { cat "$@"; }

    # Each test runs in its own empty directory.
    TEST_DIR="$(mktemp -d "${TMPDIR:-/tmp}/aimless-summary-test.XXXXXX")"
    cd "$TEST_DIR" || return 1
}

common_teardown () {
    cd "$REPO_ROOT" || return 1
    case "$TEST_DIR" in
        */aimless-summary-test.*) rm -rf "$TEST_DIR" ;;
    esac
}

# make_run <stem> <run> [fixture]
# Mimic the output directory of one autoxds run.
make_run () {
    local fixture="${3:-aimless_with_summary.log}"
    mkdir -p "${1}_${2}_xds"
    cp "$FIXTURES/$fixture" "${1}_${2}_xds/${1}_${2}_aimless.log"
}

# make_merge [fixture]
# Mimic the merge directory written by multiscale.sh.
make_merge () {
    local fixture="${1:-aimless_with_summary.log}"
    mkdir -p merge
    cp "$FIXTURES/$fixture" merge/merge_aimless.log
}

# assert_is_summary_table <file>
# The file must start and end with the summary markers and exclude the surrounding text.
assert_is_summary_table () {
    [ -s "$1" ]
    head -n 1 "$1" | grep -q 'SUMMARY_BEGIN'
    tail -n 1 "$1" | grep -q 'SUMMARY_END'
    grep -q 'High resolution limit' "$1"
    ! grep -q 'must not be extracted' "$1"
}
