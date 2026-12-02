#!/usr/bin/env bats
# Unit tests for summary ()

load '../test_helper'

setup ()    { common_setup; }
teardown () { common_teardown; }

@test "summary: no arguments prints usage and returns 2" {
    run summary
    [ "$status" -eq 2 ]
    [[ "$output" == *"not enough arguments"* ]]
    [[ "$output" == *"Usage:"* ]]
}

@test "summary: one argument returns 2 and writes no file" {
    make_run 3091 1
    run summary 3091
    [ "$status" -eq 2 ]
    [ -z "$(ls *.txt 2>/dev/null)" ]
}

@test "summary: stem and run number give the default file name" {
    make_run 3091 1
    run summary 3091 1
    [ "$status" -eq 0 ]
    assert_is_summary_table 3091aimlessRun1Summary.txt
    [[ "$output" == *"Wrote 3091aimlessRun1Summary.txt"* ]]
}

@test "summary: the table is printed to the terminal" {
    make_run 3091 1
    run summary 3091 1
    [[ "$output" == *"High resolution limit"* ]]
    [[ "$output" == *"Space group: H 3 2"* ]]
}

@test "summary: one label is built into the file name" {
    make_run 3091 1
    run summary 3091 1 native
    [ "$status" -eq 0 ]
    assert_is_summary_table 3091aimlessRun1_native_Summary.txt
}

@test "summary: several labels are joined with underscores" {
    make_run 3091 1
    run summary 3091 1 native 1.8A
    [ "$status" -eq 0 ]
    assert_is_summary_table 3091aimlessRun1_native_1.8A_Summary.txt
}

@test "summary: unsafe characters in a label become hyphens" {
    make_run 3091 1
    run summary 3091 1 "a b/c"
    [ "$status" -eq 0 ]
    assert_is_summary_table 3091aimlessRun1_a-b-c_Summary.txt
}

@test "summary: the output directory is not renamed" {
    make_run 3091 1
    run summary 3091 1 native
    [ -d 3091_1_xds ]
    [ ! -e 3091_1_native_xds ]
}

@test "summary: a different run number reads a different directory" {
    make_run 3091 2
    run summary 3091 2
    [ "$status" -eq 0 ]
    assert_is_summary_table 3091aimlessRun2Summary.txt
}

@test "summary: missing log file returns 1 and writes no file" {
    run summary 3091 1
    [ "$status" -eq 1 ]
    [[ "$output" == *"cannot read 3091_1_xds/3091_1_aimless.log"* ]]
    [ ! -e 3091aimlessRun1Summary.txt ]
}

@test "summary: log file without a table returns 1 and leaves no empty file" {
    make_run 3091 1 aimless_no_summary.log
    run summary 3091 1
    [ "$status" -eq 1 ]
    [[ "$output" == *"no summary table found"* ]]
    [ ! -e 3091aimlessRun1Summary.txt ]
}
