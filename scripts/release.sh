#!/usr/bin/env bash
set -e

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

    if gh release view "$tag" >/dev/null; then
        gh release upload "$tag" "$tag"/* --clobber
    else
        gh release create "$tag" "$tag"/* --target "$GITHUB_SHA" \
            --notes "https://crates.io/crates/$crate/$version"
    fi
}

release geph5-client "$CLIENT" geph5-client
release geph5-app "$APP" geph5
