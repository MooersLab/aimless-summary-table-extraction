merge-summary-rename-dir () {
    if [ $# -lt 1 ] || [ "$1" = "-h" ] || [ "$1" = "--help" ]; then
        echo "Extracts the summary table from merge/merge_aimless.log written by multiscale.sh" >&2
        echo "and renames the merge directory with the same labels." >&2
        echo "Usage:   merge-summary-rename-dir <label> [label ...]" >&2
        echo "Example: merge-summary-rename-dir xtal1-3 1.8A" >&2
        return 2
    fi

    # Join the labels into a filename-safe tag.
    local tag=""
    local arg
    for arg in "$@"; do
        tag+="_${arg//[^A-Za-z0-9.+-]/-}"
    done

    local olddir="merge"
    local newdir="merge${tag}"
    local out="mergeAimless${tag}_Summary.txt"

    # multiscale.sh owns the name merge_old and replaces that directory on a rerun.
    if [ "$newdir" = "merge_old" ]; then
        echo "merge-summary-rename-dir: the label old would give merge_old, which multiscale.sh replaces on a rerun. Choose a different label." >&2
        return 1
    fi

    # Decide which directory holds the log file.
    local dir
    if [ -d "$olddir" ] && [ -e "$newdir" ]; then
        echo "merge-summary-rename-dir: both $olddir and $newdir exist. Choose different labels." >&2
        return 1
    elif [ -d "$olddir" ]; then
        dir=$olddir
    elif [ -d "$newdir" ]; then
        dir=$newdir
        echo "Directory was already renamed to $newdir"
    else
        echo "merge-summary-rename-dir: cannot find $olddir or $newdir" >&2
        return 1
    fi

    local log="${dir}/merge_aimless.log"
    if [ ! -r "$log" ]; then
        echo "merge-summary-rename-dir: cannot read $log" >&2
        return 1
    fi

    awk '/SUMMARY_BEGIN/,/SUMMARY_END/' "$log" > "$out"

    if [ ! -s "$out" ]; then
        echo "merge-summary-rename-dir: no summary table found in $log" >&2
        rm -f "$out"
        return 1
    fi
    echo "Wrote $out"

    # Rename the directory only after the summary file was written.
    if [ "$dir" = "$olddir" ]; then
        mv "$olddir" "$newdir" || return 1
        echo "Renamed $olddir to $newdir"
    fi

    echo 'Use spacebar to move forward a page and `b` to go back a page. Use `q` to quit the more viewer.'
    more "$out"
}
