#!/bin/sh
set -eu

mkdir -p out/apk
for name in geph5-client geph5-app; do
    set --
    case $name in
        geph5-client) binary=geph5-client; version=$CLIENT ;;
        geph5-app) binary=geph5; version=$APP; set -- --info depends:geph5-client ;;
    esac
    version=${version%%+*}-r1
    root=$(mktemp -d)
    mkdir -p "$root/usr/bin"
    cp "out/bin/$binary" "$root/usr/bin/"
    apk mkpkg --info "name:$name" --info "version:$version" --info "arch:$ARCH" \
        --info license:MPL-2.0 "$@" --files "$root" --output "out/apk/$name-$version.apk"
    rm -rf "$root"
done
