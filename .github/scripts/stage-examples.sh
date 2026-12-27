#!/usr/bin/env bash
# Use the checkout on both build and signing runners. Exclude local build products.
set -euo pipefail
git ls-files -z -- examples | while IFS= read -r -d '' file; do
    for dest in "$@"; do
        mkdir -p "$dest/${file%/*}"
        cp "$file" "$dest/$file"
    done
done
