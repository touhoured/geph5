#!/bin/sh
set -eu

package() {
    name=$1
    version=${2%%+*}-r1
    binary=$3
    shift 3

    root=$(mktemp -d)
    mkdir -p "$root/usr/bin"
    cp "out/bin/$binary" "$root/usr/bin/"
    apk mkpkg --info "name:$name" --info "version:$version" --info "arch:$ARCH" \
        --info license:MPL-2.0 "$@" --files "$root" --output "out/apk/$name-$version.apk"
    rm -rf "$root"
}

mkdir -p out/apk
package geph5-client "$CLIENT" geph5-client
package geph5-app "$APP" geph5 --info 'depends:geph5-client kmod-tun'
