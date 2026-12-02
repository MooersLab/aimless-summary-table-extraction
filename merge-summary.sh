merge-summary () {
    case "$1" in
        -h|--help)
            echo "Extracts the summary table from merge/merge_aimless.log written by multiscale.sh."
            echo "Usage:   merge-summary [label ...]"
            echo "Example: merge-summary"
            echo "Example: merge-summary xtal1-3 1.8A"
            return 0
            ;;
    esac

    # Join any arguments into a filename-safe tag.
    local tag=""
    local arg
    for arg in "$@"; do
        tag+="_${arg//[^A-Za-z0-9.+-]/-}"
    done
    if [ -n "$tag" ]; then
        tag+="_"
    fi

    local log="merge/merge_aimless.log"
    local out="mergeAimless${tag}Summary.txt"

    if [ ! -r "$log" ]; then
        echo "merge-summary: cannot read $log" >&2
        echo "Run merge-summary from the folder that holds the merge directory." >&2
        return 1
    fi

    awk '/SUMMARY_BEGIN/,/SUMMARY_END/' "$log" > "$out"

    if [ ! -s "$out" ]; then
        echo "merge-summary: no summary table found in $log" >&2
        rm -f "$out"
        return 1
    fi

    echo "Wrote $out"
    echo 'Use spacebar to move forward a page and `b` to go back a page. Use `q` to quit the more viewer.'
    more "$out"
}
