# Appendix C. Building the Compiler from Source

*Simula 67 Programming Guide* · [Contents](README.md) · [Index](index.md)

Use this route if you plan to change the compiler. Install GNU Make, a C toolchain and a recent cREXX SDK. Put the SDK's binary directory on PATH. The build needs `rxc`, `rxas-boot`, `rxforge`, the static `rxfs` provider and `library.rxbin`. The [packaging workflow](../../.github/workflows/native.yml) identifies the SDKs used for testing.

```sh
git clone https://github.com/rvjansen/crx-simula.git
cd crx-simula
make
export PATH="$PWD:$PATH"
```

On Windows run these commands in Git Bash with the x64 Visual Studio tools configured. For the [installation check](installation.md#check-the-installation), return to `shop`. Keep the SDK on PATH when using a locally built driver. The [build notes](../../README.md#build-the-native-compiler-from-source) describe how to set SDK_BIN for a separate library directory.

## Build the WebAssembly edition

On a Unix host, use a cREXX source tree and matching CMake build with
the Forge WebAssembly runtime. Put its tools on PATH and install
Emscripten, CMake, Ninja, awk, xxd and Python 3. From the crx-simula
repository root, issue

```sh
make wasi
```

The build locates the cREXX build directory from `rxc` and the source
tree from the CMake cache. If necessary, supply the paths explicitly.

```sh
make wasi CREXX_SOURCE=/path/to/CREXX CREXX_BUILD=/path/to/build
```

Open `build/wasi/simula.html` for the [browser check](installation.md#start-in-a-browser).
The archive `build/wasi/crx-simula-wasi.zip` also includes the two WASI
commands and six examples. With Wasmtime installed, try the following
in the extracted directory using a POSIX shell or Windows Command Prompt.

```sh
wasmtime simc.wasm < examples/recursive.sim > program.rxas
wasmtime simrun.wasm < program.rxas
```

Run the second command only if the first succeeds. On failure the
compiler writes diagnostics to `program.rxas`. On success the runner
assembles the program in memory and prints `5040/7`. Both commands
read their program text from standard input, leaving no further input
for the Simula program.

---

[Previous](commands.md) · [Contents](README.md) · [Next — Index](index.md)
