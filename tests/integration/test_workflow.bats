#!/usr/bin/env bats
# Integration tests: the four functions used together the way they are at the beamline.

load '../test_helper'

setup ()    { common_setup; }
teardown () { common_teardown; }

# Mimic what autoxds does to an existing output directory on a rerun.
autoxds_rerun () {
    local dir="${1}_${2}_xds"
    if [ -d "old_$dir" ]; then rm -rf "old_$dir"; fi
    if [ -d "$dir" ]; then mv "$dir" "old_$dir"; fi
    make_run "$1" "$2"
}

# Mimic what multiscale.sh does to an existing merge directory on a rerun.
multiscale_rerun () {
    if [ -d merge_old ]; then rm -rf merge_old; fi
    if [ -d merge ]; then mv merge merge_old; fi
    make_merge
}

@test "workflow: labeled summaries from two resolution trials are both kept" {
    autoxds_rerun 3161 1
    run summary 3161 1 1.34A
    autoxds_rerun 3161 1
    run summary 3161 1 1.38A
    assert_is_summary_table 3161aimlessRun1_1.34A_Summary.txt
    assert_is_summary_table 3161aimlessRun1_1.38A_Summary.txt
}

@test "workflow: a renamed run directory survives two autoxds reruns" {
    autoxds_rerun 3161 1
    run summary-rename-dir 3161 1 native 1.34A
    [ "$status" -eq 0 ]
    autoxds_rerun 3161 1
    autoxds_rerun 3161 1
    autoxds_rerun 3161 1
    [ -f 3161_1_native_1.34A_xds/3161_1_aimless.log ]
    [ -d 3161_1_xds ]
    [ -d old_3161_1_xds ]
}

@test "workflow: a renamed merge directory survives two multiscale reruns" {
    multiscale_rerun
    run merge-summary-rename-dir xtal1-3 1.8A
    [ "$status" -eq 0 ]
    multiscale_rerun
    multiscale_rerun
    multiscale_rerun
    [ -f merge_xtal1-3_1.8A/merge_aimless.log ]
    [ -d merge ]
    [ -d merge_old ]
}

@test "workflow: the same labels cannot be reused after a rerun" {
    autoxds_rerun 3161 1
    run summary-rename-dir 3161 1 native
    autoxds_rerun 3161 1
    run summary-rename-dir 3161 1 native
    [ "$status" -eq 1 ]
    [ -d 3161_1_xds ]
    run summary-rename-dir 3161 1 native take2
    [ "$status" -eq 0 ]
    [ -d 3161_1_native_xds ]
    [ -d 3161_1_native_take2_xds ]
}

@test "workflow: run and merge functions work side by side in one folder" {
    make_run 3161 1
    make_run 3162 1
    make_merge
    run summary-rename-dir 3161 1 xtalA
    [ "$status" -eq 0 ]
    run summary 3162 1 xtalB
    [ "$status" -eq 0 ]
    run merge-summary-rename-dir xtalA-B
    [ "$status" -eq 0 ]
    [ -d 3161_1_xtalA_xds ]
    [ -d 3162_1_xds ]
    [ -d merge_xtalA-B ]
    [ "$(ls *Summary.txt | wc -l)" -eq 3 ]
}

@test "workflow: all four functions extract an identical table from the same log" {
    make_run 3161 1
    make_merge
    run summary 3161 1
    run merge-summary
    run summary-rename-dir 3161 1 x
    run merge-summary-rename-dir x
    diff 3161aimlessRun1Summary.txt mergeAimlessSummary.txt
    diff 3161aimlessRun1Summary.txt 3161aimlessRun1_x_Summary.txt
    diff 3161aimlessRun1Summary.txt mergeAimless_x_Summary.txt
}
