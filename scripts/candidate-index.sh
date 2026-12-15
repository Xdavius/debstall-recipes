#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Publish declarative discovery data without executing pacscript code.
set -euo pipefail
root=$(cd -- "${BASH_SOURCE[0]%/*}/.." && pwd)
reader=${MAKEDEBPKG_LIB:-$root/../client/apps/makedebpkg/lib}/debscript.sh
[[ -r $reader ]] || reader=/usr/share/makedebpkg/lib/debscript.sh
# shellcheck source=/dev/null
source "$reader"
work=$(mktemp -d "$root/.candidate-index.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
# Fields use | separators. Descriptions may contain arbitrary prose.
field() { local value=${1:-}; value=${value//$'\n'/ }; value=${value//$'\t'/ }; printf '%s' "${value//|//}"; }
csv() { local IFS=,; printf '%s' "$*"; }
for directory in "$root"/packages/*; do
    [[ -d $directory ]] || continue
    base=${directory##*/}
    path=$base.pacscript
    if [[ -f $directory/$base.debscript ]]; then
        path=$base.debscript
        # A Git Makefile prototype can coexist with its supported pacscript.
        if ! read_debscript "$directory/$path" 2>/dev/null; then
            [[ -f $directory/$base.pacscript && -f $directory/.SRCINFO ]] || continue
            path=$base.pacscript
        fi
    fi
    if [[ $path == *.debscript ]]; then
        [[ $debscript_from != git || $debscript_type == dkms || $debscript_buildsystem == cargo || $debscript_buildsystem == auto ]] || continue
        outputs=$(IFS=';'; printf '%s' "${debscript_pkgnames[*]}")
        [[ $outputs ]] || outputs=$base
        [[ $debscript_from != git ]] || debscript_source=$base
        version=''
        if [[ $debscript_tag =~ ^v?([0-9][0-9A-Za-z.+~]*)$ ]]; then version="${BASH_REMATCH[1]}-debstall1"; fi
        printf '%s|recipe|%s|%s|%s|%s|%s|%s|%s|true|%s|%s\n' \
            "$base" "$(field "$debscript_source")" "$debscript_from" "$debscript_target" \
            "$(csv "${debscript_arch[@]}")" "$version" "$(field "$pkgdesc")" "$path" "$debian_backports" "$outputs" >> "$work/candidates.index"
    elif [[ -f $directory/.SRCINFO ]]; then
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
                if(native != "") version=native
                else if(base ~ /-git$/) version=""
                else version=(epoch!="" ? epoch ":" : "") version "-" (repository ? "debstall" : "pacstall") (release!="" ? release : "1")
                print base "|" (repository ? "repository" : "recipe") "|" source "||" suite "|" arch "|" version "|" description "|" path "|" clean "|" backports "|" outputs
            }
        ' "$directory/.SRCINFO" >> "$work/candidates.index"
    else
        continue
    fi
    while IFS= read -r -d '' file; do
        relative=${file#packages/"$base"/}
        [[ $relative != *'|'* && $relative != *$'\n'* ]] || exit 1
        printf '%s|%s\n' "$base" "$relative" >> "$work/recipe-files.index"
    done < <(git -C "$root" ls-files -z -- "packages/$base")
done
for name in candidates.index recipe-files.index; do
    [[ -f $work/$name ]] || touch "$work/$name"
    chmod 644 "$work/$name"
    mv -fT -- "$work/$name" "$root/$name"
done
