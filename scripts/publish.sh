#!/usr/bin/env bash
set -e

publish() {
    local crate=$1 version=$2
    local image=ghcr.io/${GITHUB_REPOSITORY_OWNER,,}/$crate
    docker buildx build --platform linux/amd64,linux/arm64 --target "$crate" \
        -f Containerfile --push -t "$image:${version/+/_}" -t "$image:latest" ctx
}

publish geph5-client "$CLIENT"
publish geph5-app "$APP"
