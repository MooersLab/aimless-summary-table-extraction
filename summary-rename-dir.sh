summary-rename-dir () {
if [ $# -lt 3 ]; then
echo "summary-rename-dir: not enough arguments" >&2
echo "Extracts the summary table from the aimless.log file of an autoxds run" >&2
echo "and renames the output directory with the same labels." >&2
echo "Usage: summary-rename-dir <image file stem> <run number> <label> [label ...]" >&2
echo "Example: summary-rename-dir 3091 1 native 1.8A" >&2
return 2
fi

local stem=$1
local run=$2
shift 2

# Join the labels into a filename-safe tag.
local tag=""
local arg
for arg in "$@"; do
    tag+="_${arg//[^A-Za-z0-9.+-]/-}"
done

local olddir="${stem}_${run}_xds"
local newdir="${stem}_${run}${tag}_xds"
local out="${stem}aimlessRun${run}${tag}_Summary.txt"

# Decide which directory holds the log file.
local dir
if [ -d "$olddir" ] && [ -e "$newdir" ]; then
    echo "summary-rename-dir: both $olddir and $newdir exist. Choose different labels." >&2
    return 1
elif [ -d "$olddir" ]; then
    dir=$olddir
elif [ -d "$newdir" ]; then
    dir=$newdir
    echo "Directory was already renamed to $newdir"
else
    echo "summary-rename-dir: cannot find $olddir or $newdir" >&2
    return 1
fi

local log="${dir}/${stem}_${run}_aimless.log"
if [ ! -r "$log" ]; then
    echo "summary-rename-dir: cannot read $log" >&2
    return 1
fi

awk '/SUMMARY_BEGIN/,/SUMMARY_END/' "$log" > "$out"

if [ ! -s "$out" ]; then
    echo "summary-rename-dir: no summary table found in $log" >&2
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