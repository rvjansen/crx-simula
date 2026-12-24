#!/usr/bin/env bash
# Bootstrap the cREXX driver with the selected, verified SDK.
set -euo pipefail
sdk=$(cd "$1" && pwd)
export PATH="$sdk/bin:$PATH"
export CREXX_HOME="$sdk"
if [[ "$2" == windows-x64 ]]; then
    CREXX_HOME=$(cygpath -w "$sdk")
fi
mkdir -p build/dist
work=$(mktemp -d build/package.XXXXXXXX)
trap 'rm -rf "$work"' EXIT
mkdir "$work/package"
cp .github/scripts/native.crexx simula.crexx examples/recursive.sim "$work"
cp LICENSE "$work/package"
cp "$sdk/LICENSE" "$work/package/CREXX-LICENSE"
(
    cd "$work"
    rxc native
    rxas native
    rxvm native.rxbin -a "$2"
)
