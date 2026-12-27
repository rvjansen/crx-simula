#!/bin/bash
# Build the same architecture-specific kits as CI, using its pinned SDKs.
set -euo pipefail
source .github/scripts/providers.sh
target=$1
work=$2
case "$target" in
    x86_64) slices=(x86_64) ;;
    universal) slices=(x86_64 arm64) ;;
    *) exit 2 ;;
esac
# Rosetta may inherit an Intel process architecture even when the installed
# Command Line Tools only ship an arm64 libxcrun. Run cc on the host CPU.
host_cpu=$(uname -m)
if arch -arm64 /usr/bin/true 2>/dev/null; then host_cpu=arm64; fi
mkdir -p build/release-sdk
for cpu in "${slices[@]}"; do
    if ! arch "-$cpu" /usr/bin/true; then
        echo "Cannot run $cpu tools. Universal builds require Apple silicon with Rosetta." >&2
        exit 1
    fi
done
for cpu in "${slices[@]}"; do
    platform=macos-$cpu
    # Match the matrix entry, including the asset ID in the cache key.
    pin=$(awk -v platform="$platform" '
        $1=="platform:" { selected=($2==platform) }
        selected && $1=="asset:" { id=$2 }
        selected && $1=="sha256:" { print id, $2; exit }
    ' .github/workflows/native.yml)
    read -r asset digest <<< "$pin"
    [[ $asset =~ ^[0-9]+$ && $digest =~ ^[0-9a-f]{64}$ ]] || exit 1
    zip="build/release-sdk/$asset.zip"
    if [[ ! -f $zip ]]; then
        curl -fsSL --retry 3 -H 'Accept: application/octet-stream' \
            "https://api.github.com/repos/adesutherland/CREXX/releases/assets/$asset" -o "$work/sdk.zip"
        echo "$digest  $work/sdk.zip" | shasum -a 256 -c -
        mv "$work/sdk.zip" "$zip"
    fi
    echo "$digest  $zip" | shasum -a 256 -c -
    unzip -q "$zip" -d "$work"
    # Apple's cc can still default to arm64 when invoked under Rosetta.
    mkdir "$work/cc-$cpu"
    printf '#!/bin/sh\nexec /usr/bin/arch -%s /usr/bin/cc -arch %s "$@"\n' "$host_cpu" "$cpu" > "$work/cc-$cpu/cc"
    chmod +x "$work/cc-$cpu/cc"
    PATH="$work/cc-$cpu:$PATH" arch "-$cpu" /bin/bash .github/scripts/native.sh "$work/CREXX-sdk-$platform" "$platform"
done
if [[ $target == x86_64 ]]; then exit 0; fi

# Only Mach-O files and the static link library differ between the kits.
for cpu in "${slices[@]}"; do
    mkdir "$work/$cpu"
    for prefix in crx-simula crx-simula-forge; do
        tar -xzf "build/dist/$prefix-macos-$cpu.tar.gz" -C "$work/$cpu"
    done
done
arm="$work/arm64"
intel="$work/x86_64"
for file in LICENSE CREXX-LICENSE classlib.rxbin classlib_native.rxbin library.rxbin forge/{CREXX-LICENSE,LLVM.txt,classlib.rxbin,classlib_native.rxbin,library.rxbin}; do
    cmp "$arm/$file" "$intel/$file"
done
for file in simc rxlean rxvm "${plugins[@]}" "${archives[@]}" bin/{rxas-boot,rxdas} forge/{rxforge,librxvm_jit_orc.so,librxlean_forge.a}; do
    lipo -create "$arm/$file" "$intel/$file" -output "$work/merged"
    mv "$work/merged" "$arm/$file"
done
export COPYFILE_DISABLE=1
tar -czf build/dist/crx-simula-macos-universal.tar.gz -C "$arm" --exclude='./forge' .
tar -czf build/dist/crx-simula-forge-macos-universal.tar.gz -C "$arm" forge
