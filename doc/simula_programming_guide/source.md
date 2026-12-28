# Appendix C. Building, Testing and Distributing the Compiler

*Simula 67 Programming Guide* · [Contents](README.md) · [Index](index.md)

Use this appendix when maintaining the compiler or preparing a distribution. To compile an application with an installed copy of `simc`, see [Appendix B](commands.md).

## Build a working copy

Use this route if you plan to change the compiler. Install GNU Make, a C toolchain and a recent cREXX SDK. Put the SDK's binary directory on PATH. The build needs `rxc`, `rxas-boot`, `rxforge`, the static `rxfs` provider and `library.rxbin`. The [packaging workflow](../../.github/workflows/native.yml) identifies the SDKs used for testing.

```sh
git clone https://github.com/rvjansen/crx-simula.git
cd crx-simula
```

On Windows run these commands in Git Bash with the x64 Visual Studio tools configured. For the [installation check](installation.md#check-the-installation), return to `shop`. Keep the SDK on PATH when using a locally built driver. The [build notes](../../README.md#build-the-native-compiler-from-source) describe how to set SDK_BIN for a separate library directory.

Issue the following commands in the directory containing the project Makefile. The explicit path selects the driver you have just built, even if an older copy is on PATH.

```sh
make help
make
./simc --help
./simc --run examples/recursive.sim
```

The example prints `5040/7`. To use the compiler from another directory in Bash or Zsh, issue `export PATH="$PWD:$PATH"` from the repository root.

With no target, Make selects `all`. The cREXX compiler and assembler translate the Simula compiler and its driver into two bytecode files under `build/compiler`. Forge links them with the runtime library and file system support to produce the executable.

Make checks source dates and the driver version on each invocation. After changing the SDK or C compiler, issue `make clean` and then `make`. Cleaning removes the compiler and known intermediate and test files. It leaves downloaded SDKs and distribution archives in place.

To retain the assembly listing or bytecode for a particular example, name the desired product.

```sh
make build/recursive.rxas
make build/recursive.rxbin
rxvm build/recursive.rxbin
```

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

Run `make test-wasi` to check the output against the native compiler and test diagnostics, recursion and Unicode. Use `make wasi-compiler` to build only `simc.wasm`.

## Identify the build

The banner shows the version. For example, `0.1.0-3-g13eacfd` identifies the third commit after tag `v0.1.0` along that development history. The final field abbreviates the Git commit identifier. The date in parentheses belongs to the cREXX runtime. Uncommitted edits do not change the identifier.

At a release tag the banner normally shows only the version number. Without a matching tag it shows the abbreviated commit identifier. A source tree without Git metadata uses `dev`. To prepare a release before creating its tag, give Make the intended version.

```sh
make VERSION=0.1.1
./simc --help
```

The number is compiled into the driver. A subsequent plain `make` restores automatic selection. The GitHub tag workflow takes the version from the tag.

## Select the tests

Run `make test` after a compiler change. Before distributing the compiler, run `make -j5 verify`. The option permits five jobs at a time. Omit it to run serially when tracing a failure.

Verification includes the ordinary tests, recorded IBM comparisons, additional language probes and the compatibility corpus. It compares the two generated reports with the baselines in `tests/compat`. A reported difference from IBM can be a previously recorded result. Check the command exit status and examine any changes to the baselines before accepting a new result.

To repeat one group, give its name after `make`. For example, issue `make lifetimes` to investigate a parameter that survives a suspended call.

| Target | Scope |
| --- | --- |
| `conformance`, `enquiries` | Language rules and environmental enquiries |
| `differential`, `ibmprobes` | Recorded IBM results and additional probes |
| `ibmformat`, `petstore`, `petrush` | Source format and historical applications |
| `storage`, `lifetimes` | Storage and parameter lifetime |
| `control`, `designators` | Transfers and designators |
| `runtime`, `dispatch` | Runtime facilities and scheduling |
| `printers`, `sequential`, `direct` | Printer, sequential and direct files |
| `cases`, `compat` | Compatibility cases and default report |
| `cim-corpus`, `cim-compat` | Cim corpus and focused checks |
| `hashkeys` | Separate compilation of LISTVAL and HASHKEY |
| `seven` | Examples from Seven Obscure Languages in Seven Weeks |
| `precision`, `hercules` | Arithmetic measurements and emulator comparison |

Run `make appendix` separately to check the index builder in Appendix I of the IBM guide. Use `INDEX_DECK` to substitute another deck. The three import targets use `pdftotext` to extract a JES listing. Select the target that matches the job.

```sh
make appendix INDEX_DECK=local.jcl
make jesimport PDF=job.pdf
make petimport PDF=petstore.pdf
make rushimport PDF=petrush.pdf
```

## Prepare a macOS distribution

Use a Mac with a Developer ID Application certificate and its private key in the Keychain. Set up a notarization profile as described in the [macOS signing instructions](../../.github/MACOS-SIGNING.md). Building both architectures on Apple silicon requires Rosetta.

| Processor | Build and sign | Submit signed files | Both operations |
| --- | --- | --- | --- |
| Host | `sign` | `notarize` | `release` |
| Intel | `sign-intel` | `notarize-intel` | `release-intel` |
| Both | `sign-universal` | `notarize-universal` | `release-universal` |

For example, use the following sequence to make a universal distribution. Substitute the intended release number throughout. Commit the sources first. The preview checks the existing archives, so rebuild them after any source or version change.

```sh
make release-universal VERSION=0.1.1
make publish-preview VERSION=0.1.1
```

Inspect the base and Forge archives in `build/dist`. A release target sends files to Apple for notarization and leaves the resulting packages on the Mac. The preview does not create a tag or upload a package to GitHub.

## Create and complete a GitHub release

Authenticate the GitHub CLI with write access to the project. Check the working tree and the commit to be released. The next command pushes the version tag if necessary and creates a **draft** containing the macOS packages and checksums. It refuses a dirty working tree or a tag pointing to a different commit.

```sh
make publish VERSION=0.1.1
```

The tag push starts the native builds on GitHub. Wait for the Linux job for each processor to succeed. The Linux targets require `gh` and `jq`. Each preview downloads and checks the pair of archives from the tagged run. Omit the preview suffix to repeat the checks and upload the packages and checksums to the existing release.

```sh
make publish-linux-x64-preview VERSION=0.1.1
make publish-linux-arm64-preview VERSION=0.1.1
make publish-linux-x64 VERSION=0.1.1
make publish-linux-arm64 VERSION=0.1.1
```

If a job is missing, check the tag and the availability of its artifacts in GitHub Actions. A branch build does not qualify. Review the files and release notes in the draft, then choose **Publish release** on GitHub when ready.

## Override the defaults

Place assignments after the target, as in `make sign SIGN_IDENTITY=...`. For a single architecture, use the same selection for preview and publication.

| Variable | Use |
| --- | --- |
| `CC` | C compiler for the local Unix build |
| `SDK_BIN` | SDK library directory, normally the directory containing `rxc` |
| `VERSION` | Banner override and required publication version |
| `SIGN_IDENTITY` | Certificate fingerprint when several identities are available |
| `NOTARY_PROFILE` | Keychain profile, normally `crx-notary` |
| `RELEASE_ARCH` | macOS publication selection, normally `universal`, alternatively `arm64` or `x86_64` |

---

[Previous](commands.md) · [Contents](README.md) · [Next — Index](index.md)
