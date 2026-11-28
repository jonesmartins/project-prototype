#!/usr/bin/env bash

set -euo pipefail

[[ $# -ge 2 ]] || {
    echo "Usage: $0 <dir> <factor> [factor...]" >&2
    exit 1
}

# Verify that resize.bash exists
curr_dir=$(dirname -- "$(readlink -f -- "$0")")
resize_script="$curr_dir/resize.bash"
[[ -f $resize_script ]] || {
    echo "Resize script not found: $resize_script" >&2
    exit 1
}
[[ -x $resize_script ]] || {
    echo "Resize script is not executable: $resize_script" >&2
    exit 1
}

source_dir=$1
[[ -d $source_dir ]] || {
    echo "Not a directory: $source_dir" >&2
    exit 1
}

factors=("${@:2}")

tmp=$(mktemp -d)
echo "Output directory: $tmp" >&2
trap 'rm -rf "$tmp"' EXIT

# All files in source_dir that have extensions ('*.*' glob)
find "$source_dir" -maxdepth 1 -type f -name '*.*' -print0 |
    while IFS= read -r -d '' img; do
        # Any validation is done in resize.bash
        OUT_DIR=$tmp "$resize_script" "$img" "${factors[@]}"
    done
