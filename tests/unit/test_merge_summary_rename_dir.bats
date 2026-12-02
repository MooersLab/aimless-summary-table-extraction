#!/usr/bin/env bats
# Unit tests for merge-summary-rename-dir ()

load '../test_helper'

setup ()    { common_setup; }
teardown () { common_teardown; }

@test "merge-summary-rename-dir: a label is required" {
    make_merge
    run merge-summary-rename-dir
    [ "$status" -eq 2 ]
    [[ "$output" == *"Usage:"* ]]
    [ -d merge ]
}

@test "merge-summary-rename-dir: -h prints usage and renames nothing" {
    make_merge
    run merge-summary-rename-dir -h
    [ "$status" -eq 2 ]
    [ -d merge ]
}

@test "merge-summary-rename-dir: --help prints usage and renames nothing" {
    make_merge
    run merge-summary-rename-dir --help
    [ "$status" -eq 2 ]
    [ -d merge ]
}

@test "merge-summary-rename-dir: writes the summary file and renames the directory" {
    make_merge
    run merge-summary-rename-dir xtal1-3 1.8A
    [ "$status" -eq 0 ]
    assert_is_summary_table mergeAimless_xtal1-3_1.8A_Summary.txt
    [ -d merge_xtal1-3_1.8A ]
    [ ! -e merge ]
    [[ "$output" == *"Renamed merge to merge_xtal1-3_1.8A"* ]]
}

@test "merge-summary-rename-dir: summary file name matches the one from merge-summary" {
    make_merge
    run merge-summary xtal1-3
    cp mergeAimless_xtal1-3_Summary.txt expected.txt
    run merge-summary-rename-dir xtal1-3
    [ "$status" -eq 0 ]
    diff expected.txt mergeAimless_xtal1-3_Summary.txt
}

@test "merge-summary-rename-dir: files inside the directory keep their names" {
    make_merge
    run merge-summary-rename-dir xtal1-3
    [ -f merge_xtal1-3/merge_aimless.log ]
}

@test "merge-summary-rename-dir: the label old is refused" {
    make_merge
    run merge-summary-rename-dir old
    [ "$status" -eq 1 ]
    [[ "$output" == *"merge_old"* ]]
    [ -d merge ]
    [ ! -e merge_old ]
}

@test "merge-summary-rename-dir: a label that only starts with old is allowed" {
    make_merge
    run merge-summary-rename-dir old 1.8A
    [ "$status" -eq 0 ]
    [ -d merge_old_1.8A ]
}

@test "merge-summary-rename-dir: missing directory returns 1" {
    run merge-summary-rename-dir xtal1-3
    [ "$status" -eq 1 ]
    [[ "$output" == *"cannot find merge or merge_xtal1-3"* ]]
}

@test "merge-summary-rename-dir: directory without a log file is not renamed" {
    mkdir merge
    run merge-summary-rename-dir xtal1-3
    [ "$status" -eq 1 ]
    [[ "$output" == *"cannot read"* ]]
    [ -d merge ]
}

@test "merge-summary-rename-dir: log file without a table leaves the directory alone" {
    make_merge aimless_no_summary.log
    run merge-summary-rename-dir xtal1-3
    [ "$status" -eq 1 ]
    [ -d merge ]
    [ ! -e merge_xtal1-3 ]
    [ ! -e mergeAimless_xtal1-3_Summary.txt ]
}

@test "merge-summary-rename-dir: refuses when both directories exist" {
    make_merge
    mkdir merge_xtal1-3
    run merge-summary-rename-dir xtal1-3
    [ "$status" -eq 1 ]
    [[ "$output" == *"both merge and merge_xtal1-3 exist"* ]]
    [ -f merge/merge_aimless.log ]
}

@test "merge-summary-rename-dir: a repeated call reads the renamed directory" {
    make_merge
    run merge-summary-rename-dir xtal1-3
    rm mergeAimless_xtal1-3_Summary.txt
    run merge-summary-rename-dir xtal1-3
    [ "$status" -eq 0 ]
    [[ "$output" == *"already renamed"* ]]
    assert_is_summary_table mergeAimless_xtal1-3_Summary.txt
}
