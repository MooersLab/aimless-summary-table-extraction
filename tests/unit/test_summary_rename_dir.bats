#!/usr/bin/env bats
# Unit tests for summary-rename-dir ()

load '../test_helper'

setup ()    { common_setup; }
teardown () { common_teardown; }

@test "summary-rename-dir: no arguments prints usage and returns 2" {
    run summary-rename-dir
    [ "$status" -eq 2 ]
    [[ "$output" == *"Usage:"* ]]
}

@test "summary-rename-dir: a label is required" {
    make_run 3091 1
    run summary-rename-dir 3091 1
    [ "$status" -eq 2 ]
    [ -d 3091_1_xds ]
    [ -z "$(ls *.txt 2>/dev/null)" ]
}

@test "summary-rename-dir: writes the summary file and renames the directory" {
    make_run 3091 1
    run summary-rename-dir 3091 1 native 1.8A
    [ "$status" -eq 0 ]
    assert_is_summary_table 3091aimlessRun1_native_1.8A_Summary.txt
    [ -d 3091_1_native_1.8A_xds ]
    [ ! -e 3091_1_xds ]
    [[ "$output" == *"Renamed 3091_1_xds to 3091_1_native_1.8A_xds"* ]]
}

@test "summary-rename-dir: summary file and directory share the same labels" {
    make_run 3091 1
    run summary-rename-dir 3091 1 native 1.8A
    [ -e 3091aimlessRun1_native_1.8A_Summary.txt ]
    [ -d 3091_1_native_1.8A_xds ]
}

@test "summary-rename-dir: summary file name matches the one from summary" {
    make_run 3091 1
    run summary 3091 1 native
    cp 3091aimlessRun1_native_Summary.txt expected.txt
    run summary-rename-dir 3091 1 native
    [ "$status" -eq 0 ]
    diff expected.txt 3091aimlessRun1_native_Summary.txt
}

@test "summary-rename-dir: files inside the directory keep their names" {
    make_run 3091 1
    run summary-rename-dir 3091 1 native
    [ -f 3091_1_native_xds/3091_1_aimless.log ]
}

@test "summary-rename-dir: unsafe characters in a label become hyphens" {
    make_run 3091 1
    run summary-rename-dir 3091 1 "a b/c"
    [ "$status" -eq 0 ]
    [ -d 3091_1_a-b-c_xds ]
    [ -e 3091aimlessRun1_a-b-c_Summary.txt ]
}

@test "summary-rename-dir: missing directory returns 1" {
    run summary-rename-dir 3091 1 native
    [ "$status" -eq 1 ]
    [[ "$output" == *"cannot find 3091_1_xds or 3091_1_native_xds"* ]]
}

@test "summary-rename-dir: directory without a log file is not renamed" {
    mkdir 3091_1_xds
    run summary-rename-dir 3091 1 native
    [ "$status" -eq 1 ]
    [[ "$output" == *"cannot read"* ]]
    [ -d 3091_1_xds ]
    [ ! -e 3091_1_native_xds ]
}

@test "summary-rename-dir: log file without a table leaves the directory alone" {
    make_run 3091 1 aimless_no_summary.log
    run summary-rename-dir 3091 1 native
    [ "$status" -eq 1 ]
    [ -d 3091_1_xds ]
    [ ! -e 3091_1_native_xds ]
    [ ! -e 3091aimlessRun1_native_Summary.txt ]
}

@test "summary-rename-dir: refuses when both directories exist" {
    make_run 3091 1
    mkdir 3091_1_native_xds
    run summary-rename-dir 3091 1 native
    [ "$status" -eq 1 ]
    [[ "$output" == *"both 3091_1_xds and 3091_1_native_xds exist"* ]]
    [ -f 3091_1_xds/3091_1_aimless.log ]
    [ -z "$(ls 3091_1_native_xds)" ]
}

@test "summary-rename-dir: a repeated call reads the renamed directory" {
    make_run 3091 1
    run summary-rename-dir 3091 1 native
    rm 3091aimlessRun1_native_Summary.txt
    run summary-rename-dir 3091 1 native
    [ "$status" -eq 0 ]
    [[ "$output" == *"already renamed"* ]]
    assert_is_summary_table 3091aimlessRun1_native_Summary.txt
    [ -d 3091_1_native_xds ]
}
