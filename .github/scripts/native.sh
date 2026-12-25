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
    if [[ "$2" == windows-x64 ]]; then
        mkdir -p build
        cp simula.rxbin build/
        cp ../../simc.cmd .
        # Exercise the source driver separately from the packaged executable.
        awk '{sub(/\r$/, ""); printf "%-72s00000001\r\n", $0}' recursive.sim > "card input.sim"
        cmd.exe //d //c 'simc.cmd --cards --mode decimal --digits 34 "card input.sim" driver.rxas'
        rxas driver
        rxvm driver.rxbin > driver.txt
        cmp result.txt driver.txt
        cp driver.rxas saved.rxas
        echo 'BEGIN INTEGER ; END' > invalid.sim
        if cmd.exe //d //c 'simc.cmd invalid.sim driver.rxas'; then
            exit 1
        fi
        cmp saved.rxas driver.rxas
    fi
)
