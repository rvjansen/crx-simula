#!/bin/bash
# The upstream SDK snapshot has no Linux AArch64 bundle. Build its tools
# from the same commit, including the native LLVM backend used by rxforge.
set -euo pipefail
[[ $(uname -s) == Linux && $(uname -m) == aarch64 ]] || {
    echo 'Expected a native Linux ARM64 runner' >&2
    exit 1
}
src=$1
sdk=$2
revision=227f77d70dd4e5400714bae68f41ade8345b358b
if [[ ! -d $src ]]; then
    git init -q "$src"
    git -C "$src" fetch --no-tags --depth=1 https://github.com/adesutherland/CREXX.git "$revision"
    git -C "$src" checkout --detach FETCH_HEAD
fi
[[ $(git -C "$src" rev-parse HEAD) == "$revision" ]]
cmake -S "$src" -B "$sdk" -G Ninja \
    -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTING=OFF -DENABLE_LLAMA=OFF \
    -DCREXX_BUILD_RESEARCH_COMPILERS=OFF -DENABLE_PARSER_MODE=OFF \
    -DCREXX_BUILD_COMMIT="$revision" -DCREXX_ENABLE_JIT=ON \
    -DLLVM_DIR="$(llvm-config-18 --cmakedir)"
cmake --build "$sdk" --parallel 3 --target rxc rxas rxas-boot rxdas rxvm \
    rxforge rxvm_jit_orc rxlean rxlean_forge_lib rxvml rxpashim \
    fs_provider_package id_provider_package _platform_provider_package _keyaccess_provider_package library classlib classlib_native
cp "$src/LICENSE" "$sdk/LICENSE"
