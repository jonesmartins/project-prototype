#! /usr/bin/env bash

set -euo pipefail

# Verify that commands for resizing and identifying exist.
# Note: ImageMagick 7 uses `magick`, version 6 uses `convert`

if command -v magick >/dev/null; then
    img_identifier=(magick identify)
elif command -v convert >/dev/null; then
    img_identifier=(identify)
else
    echo "Commands not found: 'magick', 'identify'"
    exit 1
fi

if command -v magick >/dev/null; then
    resizer=(magick)
elif command -v convert >/dev/null; then
    resizer=(convert)
else
    echo "Commands not found: 'magick', 'convert'"
    exit 1
fi

# Now read inputs
[[ $# -ge 2 ]] || {
    echo "Usage: $0 <image> <factor> [factor...]  (0 < factor <= 1)" >&2
    exit 1
}

# Read and validate image
img=$1
[[ -f $img ]] || {
    echo "Not a file: $img" >&2
    exit 1
}

dir=${OUT_DIR:-$(dirname -- "$img")}
base=$(basename -- "$img")
stem=${base%.*}
ext=${base##*.}

if [[ -z $stem || -z $ext ]]; then
    echo "Invalid extension: $img" >&2
    exit 1
fi

if ! "${img_identifier[@]}" -quiet "${img}[0]" >/dev/null 2>&1; then
    echo "Not an image: $img" >&2
    exit 1
fi

# Read and validate factors
factors=("${@:2}")

pcts=()
for f in "${factors[@]}"; do
    awk -v f="$f" 'BEGIN { exit !(f ~ /^[0-9]*\.?[0-9]+$/ && f > 0 && f <= 1) }' ||
        {
            echo "Invalid factor: $f" >&2
            exit 1
        }
    pcts+=("$(awk -v f="$f" 'BEGIN { printf "%g", f * 100 }')")
done

for pct in "${pcts[@]}"; do
    out="$dir/${stem}_resized_${pct}%.${ext}"
    "${resizer[@]}" "$img" \
        -auto-orient \
        -filter Lanczos \
        -resize "${pct}%" \
        -quality 100 \
        -sampling-factor 1x1 \
        +profile '!icc,*' \
        "$out"

    echo "$out"
done
