#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Publish declarative discovery data without executing pacscript code.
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
    path=$base.pacscript
    if [[ -f $directory/$base.debscript ]]; then
        path=$base.debscript
    fi
    if [[ $path == *.debscript ]]; then
        if [[ -z $engine ]]; then
            printf 'Cannot index %s: set MAKEDEBPKG to the Rust engine executable.\n' "$directory/$path" >&2
            exit 1
        fi
        row=$("$engine" --candidate-row "$directory/$path")
        # Discovery identifies the recipe directory, not its first binary.
        printf '%s|%s\n' "$base" "${row#*|}" >> "$work/candidates.index"
    elif [[ -f $directory/$path && -f $directory/.SRCINFO ]]; then
        clean=true
        backports=false
        if grep -Eq "^[[:blank:]]*debian_backports[[:blank:]]*=[[:blank:]]*(true|\"true\"|'true')[[:blank:]]*(#.*)?$" "$directory/$path"; then backports=true; fi
        if grep -Eq "^[[:blank:]]*clean_build[[:blank:]]*=[[:blank:]]*[\"']?false" "$directory/$path"; then clean=false; fi
        awk -v clean="$clean" -v backports="$backports" -v base="$base" -v path="$path" '
            BEGIN { FS="[[:space:]]*=[[:space:]]*" }
            function append(previous,value) { return previous == "" ? value : previous "," value }
            function emit_output() {
                if (name != "") outputs=outputs (outputs!="" ? ";" : "") (gives != "" ? gives : (global_gives != "" ? global_gives : name)) "~" output_arch
            }
            { key=$1; sub(/^[[:space:]]+/,"",key); value=substr($0,index($0,"=")+1); sub(/^[[:space:]]+/,"",value); gsub(/\|/,"/",value) }
            key=="pkgname" { emit_output(); name=value; gives=""; output_arch=""; next }
            key=="gives" { if(name=="") global_gives=value; else gives=value }
            key=="arch" { if(name=="") arch=append(arch,value); else output_arch=append(output_arch,value) }
            name!="" { next }
            key=="pkgver" { version=value }
            key=="pkgrel" { release=value }
            key=="epoch" { epoch=value }
            key=="debian_version" { native=value }
            key=="debian_source_package" { source=value }
            key=="compatible" { suite=append(suite,value) }
            key=="pkgdesc" { description=value }
            key=="apt_repo_url" { repository=1 }
            END {
                emit_output()
                if (version == "" && native == "") exit
                if(native != "") version=native "+makedebpkg" (release!="" ? release : "1")
                else if(base ~ /-git$/) version=""
                else version=(epoch!="" ? epoch ":" : "") version "-makedebpkg" (release!="" ? release : "1")
                print base "|" (repository ? "repository" : "recipe") "|" source "||" suite "|" arch "|" version "|" description "|" path "|" clean "|" backports "|" outputs
            }
        ' "$directory/.SRCINFO" >> "$work/candidates.index"
    else
        continue
    fi
    while IFS= read -r -d '' file; do
        [[ -f $root/$file ]] || continue
        relative=${file#packages/"$base"/}
        [[ $relative != *'|'* && $relative != *$'\n'* ]] || exit 1
        printf '%s|%s\n' "$base" "$relative" >> "$work/recipe-files.index"
    done < <({ git -C "$root" ls-files -z -- "packages/$base"; printf '%s\0' "packages/$base/$path"; } | LC_ALL=C sort -zu)
done
for name in candidates.index recipe-files.index; do
    [[ -f $work/$name ]] || touch "$work/$name"
    chmod 644 "$work/$name"
    mv -fT -- "$work/$name" "$root/$name"
done
