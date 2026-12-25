#!/usr/bin/env bash
# Stage only the standalone compiler, bootstrap assembler and lean VM.
set -euo pipefail
sdk=$(cd "$1" && pwd)
platform=$2
mkdir -p build/dist
work=$(mktemp -d build/package.XXXXXXXX)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/package/bin" "$work/addon/forge"
cp .github/scripts/native.crexx simula.crexx examples/recursive.sim "$sdk/bin/library.rxbin" "$work"
cp LICENSE "$work/package"
cp "$sdk/LICENSE" "$work/package/CREXX-LICENSE"
cp "$sdk/LICENSE" "$work/addon/forge/CREXX-LICENSE"
cp .github/licenses/LLVM.txt "$work/addon/forge/"
if [[ $platform == windows-x64 ]]; then
    cp simc.cmd "$work/package/"
    cp "$sdk/bin/"{rxas-boot.exe,vcruntime140.dll} "$work/package/bin/"
    cp "$sdk/bin/"{rxlean.exe,vcruntime140.dll} "$work/package/"
    cp "$sdk/bin/"{rxforge.exe,rxlean_forge.lib,rxvm_jit_orc.dll,msvcp140.dll,vcruntime140.dll,vcruntime140_1.dll} "$work/addon/forge/"
else
    cp simc "$sdk/bin/rxlean" "$work/package/"
    cp "$sdk/bin/rxas-boot" "$work/package/bin/"
    cp "$sdk/bin/"{rxforge,librxlean_forge.a,librxvm_jit_orc.so} "$work/addon/forge/"
fi
cd "$work"
(
    export PATH="$sdk/bin:$PATH"
    export CREXX_HOME="$sdk"
    if [[ $platform == windows-x64 ]]; then
        CREXX_HOME=$(cygpath -w "$sdk")
    fi
    rxc native
    rxas-boot native
    rxvm native.rxbin -a "$platform"
    if [[ $platform == windows-x64 ]]; then
        mkdir build
        cp simula.rxbin build/
        cp ../../simc.cmd .
        cmd.exe //d //c 'simc.cmd --rxbin recursive.sim source.rxbin'
        rxlean source.rxbin >source.txt
        tr -d '\r' <source.txt | grep -Fx '5040/7'
    fi
)
unset CREXX_HOME
if [[ $platform == windows-x64 ]]; then
    powershell.exe -NoProfile -Command "Compress-Archive -Path package/* -DestinationPath ../dist/crx-simula-$platform.zip -Force"
    powershell.exe -NoProfile -Command "Compress-Archive -Path addon/forge -DestinationPath ../dist/crx-simula-forge-$platform.zip -Force"
else
    tar -czf "../dist/crx-simula-$platform.tar.gz" -C package .
    tar -czf "../dist/crx-simula-forge-$platform.tar.gz" -C addon forge
fi
# Test without installing the add-on first, including paths with spaces.
mv package "Simula kit"
awk '{sub(/\r$/, ""); printf "%-72s00000001\r\n", $0}' recursive.sim > "card input.sim"
echo 'BEGIN INTEGER ; END' > invalid.sim
if [[ $platform == windows-x64 ]]; then
    # Keep quotes out of the MSYS-to-cmd command line and pass the
    # driver's status back to Bash explicitly, including negative tests.
    run_driver() {
        local status=0
        printf '%s %s\r\n%s\r\n' '@call "Simula kit\simc.cmd"' "$1" '@exit /b %errorlevel%' > run-driver.cmd
        cmd.exe //d //c run-driver.cmd || status=$?
        echo "simc.cmd $1 returned $status"
        return "$status"
    }
    run_driver '--cards --mode decimal --digits 34 --rxbin "card input.sim" result.rxbin'
    "Simula kit/rxlean.exe" result.rxbin > result.txt
    cp result.rxbin saved.rxbin
    if run_driver '--rxbin invalid.sim result.rxbin'; then exit 1; fi
    if run_driver '--native recursive.sim result.rxbin'; then exit 1; fi
    cmp saved.rxbin result.rxbin
    mv addon/forge "Simula kit/"
    echo "Testing installed Windows forge add-on"
    run_driver '--native recursive.sim result.exe'
    ./result.exe > native.txt
else
    "Simula kit/simc" --cards --mode decimal --digits 34 --rxbin "card input.sim" result.rxbin
    "Simula kit/rxlean" result.rxbin > result.txt
    cp result.rxbin saved.rxbin
    if "Simula kit/simc" --rxbin invalid.sim result.rxbin; then exit 1; fi
    if "Simula kit/simc" --native recursive.sim result.rxbin; then exit 1; fi
    cmp saved.rxbin result.rxbin
    mv addon/forge "Simula kit/"
    if CC=missing-compiler "Simula kit/simc" --native recursive.sim result.rxbin; then exit 1; fi
    cmp saved.rxbin result.rxbin
    "Simula kit/simc" --native recursive.sim result
    ./result > native.txt
fi
printf '5040/7\n' > expected.txt
for output in result.txt native.txt; do tr -d '\r' < "$output" | cmp expected.txt -; done
