summary () {
    if [ $# -lt 2 ]; then
        echo "summary: not enough arguments" >&2
        echo "Extracts the summary table from the aimless.log file of an autoxds run." >&2
        echo "Usage:   summary <image file stem> <run number> [label ...]" >&2
        echo "Example: summary 3091 1" >&2
        echo "Example: summary 3091 1 native 1.8A" >&2
        return 2
    fi

    local stem=$1
    local run=$2
    shift 2

    # Join any remaining arguments into a filename-safe tag.
    local tag=""
    local arg
    for arg in "$@"; do
        tag+="_${arg//[^A-Za-z0-9.+-]/-}"
    done
    if [ -n "$tag" ]; then
        tag+="_"
    fi

    local log="${stem}_${run}_xds/${stem}_${run}_aimless.log"
    local out="${stem}aimlessRun${run}${tag}Summary.txt"

    if [ ! -r "$log" ]; then
        echo "summary: cannot read $log" >&2
        return 1
    fi

    awk '/SUMMARY_BEGIN/,/SUMMARY_END/' "$log" > "$out"

    if [ ! -s "$out" ]; then
        echo "summary: no summary table found in $log" >&2
        rm -f "$out"
        return 1
    fi

    echo "Wrote $out"
    echo 'Use spacebar to move forward a page and `b` to go back a page. Use `q` to quit the more viewer.'
    more "$out"
}
