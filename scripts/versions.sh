#!/usr/bin/env bash
set -e

for name in client app; do
    version=$(curl -fsSL -A "Geph5 autobuild ($GITHUB_REPOSITORY)" \
        "https://crates.io/api/v1/crates/geph5-$name" | jq -er '.crate.max_stable_version')
    echo "$name=$version" >> "$GITHUB_OUTPUT"
done
