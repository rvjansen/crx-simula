#!/usr/bin/env bash
# Embed the version before rxc compiles the driver, including in standalone kits.
set -euo pipefail
version=${VERSION:-}
if [[ ${GITHUB_REF_TYPE:-} == tag ]]; then
    version=$GITHUB_REF_NAME
elif [[ -z $version && -e .git ]]; then
    version=$(git describe --tags --match 'v[0-9]*' --always --abbrev=7 2>/dev/null || echo dev)
fi
version=${version:-dev}
if [[ ! $version =~ ^[A-Za-z0-9][A-Za-z0-9.+_-]*$ ]]; then
    echo "Invalid simc version: $version" >&2
    exit 2
fi
sed "s/^rvers='dev'/rvers='${version#v}'/" simc.crexx
