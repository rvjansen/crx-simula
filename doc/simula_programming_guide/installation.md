# Chapter 0. Installing crx-Simula 67

*Simula 67 Programming Guide* · [Contents](README.md) · [Index](index.md)

## Obtain the compiler

The [crx-simula repository](https://github.com/rvjansen/crx-simula) contains the compiler sources, sample programs and tests. For the exercises in this book, download the **base package**. It contains the compiler driver, assembler, bytecode runner and libraries. You can run the examples without installing a separate cREXX system or C compiler.

1. Sign in to GitHub with an account that can read the repository. Open **Actions** and select [Native compiler](https://github.com/rvjansen/crx-simula/actions/workflows/native.yml).
2. Choose a successful version tag run or a main branch build. Record the commit identifier so that you can retrieve the matching sources.
3. In **Artifacts**, select the package for your operating system and processor. If the artifact has expired, choose a newer successful run or build from source.

| System | Base package |
| --- | --- |
| Mac with Apple silicon | `crx-simula-macos-arm64` |
| Mac with Intel processor | `crx-simula-macos-x86_64` |
| Windows x64 | `crx-simula-windows-x64` |
| Linux x64 | `crx-simula-linux-x64` |
| Linux ARM64 | `crx-simula-linux-arm64` |

On a Mac, check **About This Mac**. On Linux, use `uname -m`. Select Linux x64 for `x86_64` and Linux ARM64 for `aarch64`. The Linux package requires glibc 2.38 or later and the OpenSSL 3 runtime. For macOS, prefer the Developer ID signed and notarized packages from a successful version tag run. Look for the suffix `-signed` on both the base package and the optional Forge add-on. Ordinary builds omit release signing. Check the source of the download before running it.

## Unpack the base package

Unzip the GitHub download. Extract the archive inside it into a new, writable directory. On macOS and Linux the inner archive ends in `.tar.gz`. On Windows it ends in `.zip`. For example, from the directory containing the Linux archive, issue

```sh
mkdir simula
tar -xzf crx-simula-linux-x64.tar.gz -C simula
cd simula
```

On macOS substitute the appropriate Mac archive name. On Windows use **Extract All** for both archives and open PowerShell in the folder containing `simc.exe`.

Keep the directory intact. The driver invokes itself for one stage of compilation, so keep its original name. Look for `simc`, `rxlean`, `rxvm`, `library.rxbin`, `classlib.rxbin`, `classlib_native.rxbin` and the `bin`, `providers` and `examples` subdirectories. Executable names on Windows end in `.exe`. The assembler and disassembler belong in `bin`. If you move the installation, move the whole directory.

## Check the installation

Save the following plain text as `hello.sim` beside the driver. Check that the editor has not appended `.txt`.

```simula
begin outtext("Hello, World"); outimage end
```

On macOS or Linux, issue

```sh
./simc --help
./simc --run hello.sim
./rxlean hello.rxbin
```

On Windows, issue

```text
.\simc.exe --help
.\simc.exe --run hello.sim
.\rxlean.exe hello.rxbin
```

The first command lists options. The next command compiles, assembles and runs the program. The last one runs the saved bytecode. You should see `Hello, World` twice. If help works but assembly fails, check for `rxas-boot` in `bin`. If no bytecode file appears, check the compiler diagnostic and write access to the source directory.

## Add native linking

To produce a standalone executable, download the matching forge artifact from the same run. For example, pair the Linux ARM64 package with `crx-simula-forge-linux-arm64`. Extract it so that `forge` and `bin` are neighbours. The add-on includes its own copies of `examples`, both class libraries and `library.rxbin` under `forge`. Its static provider archives are in `forge/providers`. Keep the original libraries beside `simc` for both bytecode and native builds. Install the Xcode Command Line Tools on macOS, a C compiler and development libraries on Linux, or Visual Studio C++ Build Tools and the Windows SDK on Windows. Use an x64 Developer Command Prompt on Windows. See the [native linking instructions](../../README.md#build-a-standalone-executable) for platform dependencies and commands.

## Build from source

Use this route if you plan to change the compiler. Install GNU Make, a C toolchain and a recent cREXX SDK. Put the SDK's binary directory on PATH. The build needs `rxc`, `rxas-boot`, `rxforge`, the static `rxfs` provider and `library.rxbin`. The [packaging workflow](../../.github/workflows/native.yml) identifies the SDKs used for testing.

```sh
git clone https://github.com/rvjansen/crx-simula.git
cd crx-simula
make
./simc --run examples/hello.sim
```

On Windows run these commands in Git Bash with the x64 Visual Studio tools configured and use `./simc.exe`. Keep the SDK on PATH when using a locally built driver. The [build notes](../../README.md#build-the-native-compiler-from-source) describe how to set SDK_BIN for a separate library directory.

---

[Previous](about.md) · [Contents](README.md) · [Next — Chapter 1. Preparing and Running a Program](running.md)
