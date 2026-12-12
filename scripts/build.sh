#!/usr/bin/env bash
set -eo pipefail

build() {
    local crate=$1 version=$2 binary=$3
    if [[ $RUNNER_OS == Linux ]]; then
        local source_dir=$crate-$version
        curl -fsSL "https://static.crates.io/crates/$crate/$source_dir.crate" | tar -xz
        local flags=()
        if [[ -n $CPU ]]; then
            flags+=(--config "target.$TARGET.rustflags=['-C','target-cpu=$CPU']")
        fi
        (cd "$source_dir" && cross build "${flags[@]}" --release \
            --target "$TARGET" --target-dir target --bin "$binary")
        install -D "$source_dir/target/$TARGET/release/$binary" "out/bin/$binary"
    else
        RUSTFLAGS="-C target-feature=+crt-static${CPU:+ -C target-cpu=$CPU}" \
            cargo install --no-track --target "$TARGET" --version "=$version" \
            --bin "$binary" --root . "$crate"
    fi
}

if [[ $RUNNER_OS == Linux ]]; then
    cargo install cross --locked
fi
build geph5-client "$CLIENT" geph5-client
build geph5-app "$APP" geph5
