#!/usr/bin/env bats
# Unit tests for merge-summary ()

load '../test_helper'

setup ()    { common_setup; }
teardown () { common_teardown; }

@test "merge-summary: -h prints usage and returns 0" {
    run merge-summary -h
    [ "$status" -eq 0 ]
    [[ "$output" == *"Usage:"* ]]
}

@test "merge-summary: --help prints usage and writes no file" {
    make_merge
    run merge-summary --help
    [ "$status" -eq 0 ]
    [ -z "$(ls *.txt 2>/dev/null)" ]
}

@test "merge-summary: no arguments give the default file name" {
    make_merge
    run merge-summary
    [ "$status" -eq 0 ]
    assert_is_summary_table mergeAimlessSummary.txt
    [[ "$output" == *"Wrote mergeAimlessSummary.txt"* ]]
}

@test "merge-summary: the table is printed to the terminal" {
    make_merge
    run merge-summary
    [[ "$output" == *"High resolution limit"* ]]
}

@test "merge-summary: labels are built into the file name" {
    make_merge
    run merge-summary xtal1-3 1.8A
    [ "$status" -eq 0 ]
    assert_is_summary_table mergeAimless_xtal1-3_1.8A_Summary.txt
}

@test "merge-summary: unsafe characters in a label become hyphens" {
    make_merge
    run merge-summary "a b/c"
    [ "$status" -eq 0 ]
    assert_is_summary_table mergeAimless_a-b-c_Summary.txt
}

@test "merge-summary: the merge directory is not renamed" {
    make_merge
    run merge-summary xtal1-3
    [ -d merge ]
    [ ! -e merge_xtal1-3 ]
}

@test "merge-summary: missing merge directory returns 1" {
    run merge-summary
    [ "$status" -eq 1 ]
    [[ "$output" == *"cannot read merge/merge_aimless.log"* ]]
    [ ! -e mergeAimlessSummary.txt ]
}

@test "merge-summary: log file without a table returns 1 and leaves no empty file" {
    make_merge aimless_no_summary.log
    run merge-summary
    [ "$status" -eq 1 ]
    [[ "$output" == *"no summary table found"* ]]
    [ ! -e mergeAimlessSummary.txt ]
}
