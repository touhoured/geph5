#!/usr/bin/env bash
set -eo pipefail

upstream_diff() {
    local crate=$1 tag=$2 upstream=https://github.com/geph-official/geph5
    git ls-remote --refs --sort=version:refname "$upstream" "refs/tags/$crate-v*" |
        awk -F/ -v tag="$tag" -v upstream="$upstream" '
            /-v[0-9]+\.[0-9]+\.[0-9]+(\+.*)?$/ {
                if (++count > 1 && $NF == tag)
                    printf "\n\n[Upstream changes](%s/compare/%s...%s)", upstream, previous, tag
                previous = $NF
            }
        '
}

release() {
    local crate=$1 version=$2 binary=$3
    local tag=$crate-v$version
    local apk_base=$crate-${version%%+*}-r1
    local dir
    mkdir "$tag"

    for dir in artifacts/linux-*; do
        chmod +x "$dir/$binary"
        tar -czf "$tag/$tag-${dir##*/}.tar.gz" -C "$dir" "$binary"
    done
    for dir in artifacts/windows-*; do
        python3 -m zipfile -c "$tag/$tag-${dir##*/}.zip" "$dir/$binary.exe"
    done
    for dir in artifacts/openwrt-*; do
        cp "$dir/$apk_base.apk" "$tag/$apk_base-${dir##*/}.apk"
    done

    local url=https://crates.io/crates/$crate/$version notes body
    notes="$url$(upstream_diff "$crate" "$tag")"
    if body=$(gh release view "$tag" --json body --jq .body); then
        gh release upload "$tag" "$tag"/* --clobber
        if [[ $body == "$url" && $body != "$notes" ]]; then
            gh release edit "$tag" --notes "$notes"
        fi
    else
        gh release create "$tag" "$tag"/* --target "$GITHUB_SHA" --notes "$notes"
    fi
}

release geph5-client "$CLIENT" geph5-client
release geph5-app "$APP" geph5
