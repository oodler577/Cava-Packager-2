#!/bin/sh
set -eu

if [ "$#" -ne 1 ]; then
    printf 'Usage: %s /path/to/Cava-Packager-2.wiki\n' "$0" >&2
    exit 2
fi

repo=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
wiki=$(CDPATH='' cd -- "$1" && pwd)
origin=$(git -C "$wiki" remote get-url origin)

case "$origin" in
    git@github.com:oodler577/Cava-Packager-2.wiki.git|https://github.com/oodler577/Cava-Packager-2.wiki.git) ;;
    *) printf 'Expected the Cava-Packager-2 wiki checkout.\n' >&2; exit 2 ;;
esac

cp "$repo/README.md" "$wiki/Home.md"
for page in Citrus-Perl-and-Cava Release-Provenance Recovery-Log Modern-Citrus-Application-Packaging Windows-Beginner-Tutorial Windows-Desktop; do
    cp "$repo/docs/$page.md" "$wiki/$page.md"
done
