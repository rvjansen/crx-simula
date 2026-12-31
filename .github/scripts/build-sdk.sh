#!/usr/bin/env bash
# Build the host tools and libraries from one revision for native and WASI jobs.
set -euo pipefail
src=$1
sdk=$2
platform=$3
revision=9296e46b25d8d64a03879a4d43686a577d5da378
if [[ ! -d $src ]]; then
    git init -q "$src"
    git -C "$src" fetch --no-tags --depth=1 https://github.com/adesutherland/CREXX.git "$revision"
    git -C "$src" checkout --detach FETCH_HEAD
fi
[[ $(git -C "$src" rev-parse HEAD) == "$revision" ]]
case "$platform" in
    linux-*|wasi) llvm=$(llvm-config-18 --cmakedir) ;;
    macos-*) llvm=$(bash "$src/scripts/ci-macos-llvm.sh" "$platform") ;;
    windows-x64)
        root=$(cygpath -m "$RUNNER_TEMP")/llvm-18-msvc
        package=clang+llvm-18.1.8-x86_64-pc-windows-msvc
        mkdir -p "$root"
        curl.exe -fsSL --retry 4 -o "$root/llvm.tar.xz" \
            "https://github.com/llvm/llvm-project/releases/download/llvmorg-18.1.8/$package.tar.xz"
        7z x "$root/llvm.tar.xz" -so | 7z x -aoa -si -ttar -o"$root" >/dev/null
        llvm="$root/$package/lib/cmake/llvm"
        export CC=cl CXX=cl
        ;;
    *) echo "Unsupported platform $platform" >&2; exit 2 ;;
esac
cmake -S "$src" -B "$sdk" -G Ninja \
    -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTING=OFF -DENABLE_LLAMA=OFF \
    -DCREXX_BUILD_RESEARCH_COMPILERS=OFF -DENABLE_PARSER_MODE=OFF \
    -DCREXX_BUILD_COMMIT="$revision" -DCREXX_ENABLE_JIT=ON -DLLVM_DIR="$llvm"
# CMake generates matching headers even when the native host tools were restored.
if [[ $platform == wasi && ${CACHE_HIT:-} == true ]]; then exit 0; fi
targets=(rxc rxas-boot rxforge rxvm_jit_orc rxlean_forge_lib fs_provider_package library)
if [[ $platform != wasi ]]; then
    targets+=(rxas rxdas rxvm rxlean rxvml rxpashim id_provider_package
        _platform_provider_package _keyaccess_provider_package classlib classlib_native)
fi
cmake --build "$sdk" --parallel 3 --target "${targets[@]}"
cp "$src/LICENSE" "$sdk/LICENSE"
if [[ $platform == windows-x64 ]]; then
    cp "$(cygpath -u "$VCToolsRedistDir")"/x64/Microsoft.VC*.CRT/*.dll "$sdk/bin/"
fi
