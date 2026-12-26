#!/usr/bin/env bash
# Stage the compiler, bytecode tools and runtime libraries.
set -euo pipefail
sdk=$(cd "$1" && pwd)
platform=$2
mkdir -p build/dist
work=$(mktemp -d "$PWD/build/package.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/package/bin" "$work/addon/forge"
cp .github/scripts/native.crexx simc.crexx simula.crexx examples/recursive.sim examples/stringtreemap.sim tests/crexxmap.sim "$sdk/bin/library.rxbin" "$work"
cp LICENSE "$work/package"
license="$sdk/LICENSE"
# A local CMake build keeps the license in the source directory.
if [[ ! -f $license && -f $sdk/CMakeCache.txt ]]; then
    source_dir=$(sed -n 's/^CMAKE_HOME_DIRECTORY:INTERNAL=//p' "$sdk/CMakeCache.txt")
    license="${source_dir:?Missing cREXX source directory}/LICENSE"
fi
cp "$license" "$work/package/CREXX-LICENSE"
cp "$license" "$work/addon/forge/CREXX-LICENSE"
cp .github/licenses/LLVM.txt "$work/addon/forge/"
if [[ $platform == windows-x64 ]]; then
    ext=.exe
    cp "$sdk/bin/"{rxas-boot.exe,vcruntime140.dll} "$work/package/bin/"
    cp "$sdk/bin/"{rxlean.exe,vcruntime140.dll} "$work/package/"
    cp "$sdk/bin/"{rxforge.exe,rxlean_forge.lib,rxvm_jit_orc.dll,msvcp140.dll,vcruntime140.dll,vcruntime140_1.dll} "$work/addon/forge/"
else
    ext=
    cp "$sdk/bin/rxlean" "$work/package/"
    cp "$sdk/bin/rxas-boot" "$work/package/bin/"
    cp "$sdk/bin/"{rxforge,librxlean_forge.a,librxvm_jit_orc.so} "$work/addon/forge/"
fi
cp "$sdk/bin/rxdas$ext" "$work/package/bin/"
cp "$sdk/bin/"{classlib,library}.rxbin "$work/package/"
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
driver="Simula kit/simc$ext"
echo "begin outint(inint+1,2); outimage end" > input.sim
printf "41\n" | "$driver" --run input.sim "run result.rxbin" > run.txt
test -s "run result.rxbin"
"$driver" --module stringtreemap.sim treemap.smi
"$driver" --run crexxmap.sim map.rxbin > map.txt
tr -d "\r" < map.txt | grep -Fx 'maps agree'
tr -d "\r" < run.txt | grep -Fx 42
"$driver" --cards --mode decimal --digits 34 --rxbin "card input.sim" "result & test.rxbin"
"Simula kit/rxlean$ext" "result & test.rxbin" > result.txt
cp "result & test.rxbin" saved.rxbin
if "$driver" --rxbin invalid.sim "result & test.rxbin"; then exit 1; fi
if "$driver" --native recursive.sim "result & test.rxbin"; then exit 1; fi
cmp saved.rxbin "result & test.rxbin"
mv addon/forge "Simula kit/"
if [[ -z $ext ]]; then
    if CC=missing-compiler "$driver" --native recursive.sim "result & test.rxbin"; then exit 1; fi
    cmp saved.rxbin "result & test.rxbin"
fi
CREXX_HOME=missing-sdk "$driver" --native recursive.sim "result$ext"
"./result$ext" > native.txt
printf '5040/7\n' > expected.txt
for output in result.txt native.txt; do tr -d '\r' < "$output" | cmp expected.txt -; done
