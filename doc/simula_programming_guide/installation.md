# Chapter 0. Installing crx-Simula 67

*Simula 67 Programming Guide* · [Contents](README.md) · [Index](index.md)

## Start in a browser

You can try the first print-shop program with just `simula.html`. Sign in to GitHub,
choose a successful [WebAssembly compiler run](https://github.com/rvjansen/crx-simula/actions/workflows/wasi.yml)
on `main` and select **crx-simula-wasi** under **Artifacts**.
Extract `crx-simula-wasi.zip` and open `simula.html` in Safari or Chrome.
[Appendix C](source.md#build-the-webassembly-edition) describes how to build
the package. The page includes the editor, compiler, assembler and program
runner. It works offline and keeps your source on your device.

Select **Compile & run**. The initial example, `recursive.sim`, prints
`5040/7` in **Output**. The first number is the factorial of 7. The second
counts calls to the procedure. Select **Stop** to interrupt a long run.

Continue with [the first listing](running.md#run-your-first-program-in-the-browser)
if you want to work in the editor. Install the base package below for
exercises that read input records, use external files or libraries, or
pass arguments on the command line.

## Obtain the compiler

The [crx-simula repository](https://github.com/rvjansen/crx-simula) contains the compiler sources, sample programs and tests. For the exercises in this book, download the **base package**. It contains the compiler driver, assembler, bytecode runner and libraries. You can run the examples without installing a separate cREXX system or C compiler.

1. Sign in to GitHub with an account that can read the repository. Open **Actions** and select [Native compiler](https://github.com/rvjansen/crx-simula/actions/workflows/native.yml).
2. Choose a successful version tag run or a main branch build. Record the commit identifier so that you can retrieve the matching sources.
3. In **Artifacts**, select the package for your operating system and processor. If the artifact has expired, choose a newer successful run or [build from source](source.md).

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

On macOS substitute the appropriate Mac archive name. On Windows use **Extract All** for both archives and open Command Prompt or PowerShell in the folder containing `simc.exe`.

Keep the directory intact. The driver invokes itself for one stage of compilation, so keep its original name. Look for `simc`, `rxlean`, `rxvm`, `library.rxbin`, `classlib.rxbin`, `classlib_native.rxbin` and the `bin`, `providers` and `examples` subdirectories. Executable names on Windows end in `.exe`. The assembler and disassembler belong in `bin`. If you move the installation, move the whole directory.

## The compiler on PATH

The shell searches the directories on `PATH` for commands. Adding the directory containing `simc` and its `bin` subdirectory makes the compiler, runners and disassembler available from any working directory.

Before setting PATH, you can check the compiler in its installation directory. In PowerShell, use `.\simc --help` to select the program in the current directory. Command Prompt normally searches that directory first, so `simc --help` works there. In Bash or Zsh, use `./simc --help`.

The following commands apply to the current terminal session. In the directory containing `simc` or `simc.exe`, use the command for your shell.

### Linux and macOS (Bash or Zsh)

```sh
export PATH="$PWD:$PWD/bin:$PATH"
```

For future sessions, add the same line to `~/.bashrc` for interactive Bash shells or `~/.zshrc` for Zsh, replacing both occurrences of `$PWD` with the full installation path. Bash login shells use a login file such as `~/.bash_profile`.

### Windows Command Prompt (cmd)

```text
set "PATH=%CD%;%CD%\bin;%PATH%"
```

### Windows PowerShell

```text
$env:Path = "$PWD;$PWD\bin;$env:Path"
```

For future sessions in either Windows shell, open **Edit environment variables for your account**. Under **User variables**, edit **Path** and add two entries with **New**. One is the full installation directory, for example `C:\Simula`, and the other is its subdirectory `C:\Simula\bin`. After saving, open a new terminal.

## The shop directory

The examples use a working directory called `shop`. It can be anywhere you have write access. In the same terminal, change to the directory where you want to keep your work. These commands work in each shell listed above.

```text
mkdir shop
cd shop
```

## Check the installation

In `shop`, save the following plain text as `hello.sim`. Check that the editor has not appended `.txt`.

```simula
begin outtext("Hello, World"); outimage end
```

```text
simc --help
simc --run hello.sim
rxlean hello.rxbin
```

The first command lists options. The next command compiles, assembles and runs the program. The last one runs the saved bytecode. You should see `Hello, World` twice. If the banner shows an older compiler, locate it with `Get-Command simc` in PowerShell, `where simc` in Command Prompt or `command -v simc` on macOS and Linux. If help works but assembly fails, check for `rxas-boot` in `bin`. If no bytecode file appears, check the compiler diagnostic and write access to the source directory.

## Add native linking

To produce a standalone executable, download the matching Forge add-on from the same build as the base package. For Linux ARM64, the add-on is named

`crx-simula-forge-linux-arm64`

Extract the add-on into the installation directory. Both `bin` and `forge` sit directly inside `simula`, alongside the compiler.

```text
simula/
|-- simc
|-- bin/
|-- forge/
|   `-- providers/
`-- providers/
```

This simplified view shows the two separate `providers` directories. The add-on includes its own copies of `examples`, both class libraries and `library.rxbin` under `forge`. Its static provider archives are in `forge/providers`. Keep the original libraries beside `simc` for both bytecode and native builds.

Install the Xcode Command Line Tools on macOS, a C compiler and development libraries on Linux, or Visual Studio C++ Build Tools and the Windows SDK on Windows. Use an x64 Developer Command Prompt on Windows. See the [native linking instructions](../../README.md#build-a-standalone-executable) for platform dependencies and commands.

---

[Previous](about.md) · [Contents](README.md) · [Next — Chapter 1. Preparing and Running a Program](running.md)
