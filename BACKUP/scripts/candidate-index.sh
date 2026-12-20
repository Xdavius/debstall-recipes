#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Publish declarative Debscript discovery data.
set -euo pipefail
root=$(cd -- "${BASH_SOURCE[0]%/*}/.." && pwd)
engine=${MAKEDEBPKG:-${MAKEDEBPKG_RS:-}}
if [[ -z $engine ]]; then
    for candidate in "$root/../client/apps/makedebpkg/target/release/makedebpkg" "$root/../client/apps/makedebpkg/target/debug/makedebpkg"; do
        [[ -n $engine || ! -x $candidate ]] || engine=$candidate
    done
    [[ -n $engine ]] || engine=$(command -v makedebpkg || true)
fi
work=$(mktemp -d "$root/.candidate-index.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
# Fields use | separators. Descriptions may contain arbitrary prose.
for directory in "$root"/packages/*; do
    [[ -d $directory ]] || continue
    base=${directory##*/}
    path=$base.debscript
    [[ -f $directory/$path ]] || continue
    if [[ -z $engine ]]; then
        printf 'Cannot index %s: set MAKEDEBPKG to the Rust engine executable.\n' "$directory/$path" >&2
        exit 1
    fi
    row=$("$engine" --candidate-row "$directory/$path")
    # Discovery identifies the recipe directory, not its first binary.
    printf '%s|%s\n' "$base" "${row#*|}" >> "$work/candidates.index"
    while IFS= read -r -d '' file; do
        [[ -f $root/$file ]] || continue
        relative=${file#packages/"$base"/}
        [[ $relative != *'|'* && $relative != *$'\n'* ]] || exit 1
        printf '%s|%s\n' "$base" "$relative" >> "$work/recipe-files.index"
    done < <({ git -C "$root" ls-files -z --cached --others --exclude-standard -- "packages/$base"; printf '%s\0' "packages/$base/$path"; } | LC_ALL=C sort -zu)
done
for name in candidates.index recipe-files.index; do
    [[ -f $work/$name ]] || touch "$work/$name"
    chmod 644 "$work/$name"
    mv -fT -- "$work/$name" "$root/$name"
done
