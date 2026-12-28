# crx-simula

**Release candidate.** crx-simula is a Simula 67 compiler written
for source compatibility with IBM System/360 and System/370 Simula 67 version 12. It is implemented in [cRexx](https://github.com/adesutherland/CREXX),
and can run on that platform (which means everywhere crexx bytecode runs - macOS, Windows, Linux, z/VM, z/OS, etc), be integrated with applications or produce standalone executables. But it also can run without an installed crexx version, or as native component on your iPad or iPhone or in your web browser - thanks to *rxforge* llvm technology.

**`simc`** (`simc.exe` on Windows) is the native compiler command.
It combines two Level G cREXX modules in one executable.
[simula.crexx](simula.crexx) parses Simula, checks types and generates
RXAS. [simc.crexx](simc.crexx) handles files and card input, runs the
assembler or linker you select and publishes the result on success.
It passes arguments directly to the tools without a command shell.

For IBM programs, see the [Release 12 options](#ibm-release-12-options),
[comparison results](#compatibility-testing) and [known limits](#compatibility-limits).

## Simula 67 books

- [Programming Guide](doc/simula_programming_guide/README.md) — Run your first program, develop a print-shop simulation, convert card input and diagnose problems.
- [Language Reference](doc/simula_language_reference/README.md) — Look up syntax, execution rules, system facilities, IBM options and implementation limits.
- [IBM System 360/370 Programmer’s Guide](doc/programming_guide_360/README.md) — Consult the restored January 1983 Norsk Regnesentral manual.

[Build all three PDF editions](doc/BUILDING.md) with TextTools and XeLaTeX.

## Run in a browser or with WASI

Choose a successful [WebAssembly compiler run](https://github.com/rvjansen/crx-simula/actions/workflows/wasi.yml)
on `main`. Under **Artifacts**, download **crx-simula-wasi** and extract the ZIP.
Open `simula.html` offline in a browser. For local builds the same page is
in `build/wasi/`. To use Wasmtime instead, run the following in the extracted
directory from Windows Command Prompt or a POSIX shell.

```sh
wasmtime simc.wasm < examples/recursive.sim > program.rxas && wasmtime simrun.wasm < program.rxas
```

Both routes use the same compiler, assembler and rxlean VM. See the
[WebAssembly guide](wasi/README.md) for limitations and examples.

### Build the WebAssembly package

Use a Unix host with a cREXX source checkout and matching CMake build
(with cREXX tools on PATH), Emscripten, CMake,
Ninja, xxd, awk and Python 3. Run `make wasi`. The build infers the source
and build directories from rxc. To override them, run

```sh
make wasi CREXX_SOURCE=/path/to/CREXX CREXX_BUILD=/path/to/CREXX/build
```

The build uses `librxlean_forge_wasm.a` beside `rxc` when available.
Otherwise it builds the archive locally from the cREXX checkout. Set
`WASM_RUNTIME=/path/to/librxlean_forge_wasm.a` to use another copy.

Use `make wasi-compiler` for just the standalone compiler. A binary SDK
with the Wasm runtime is sufficient for this target. Run `make test-wasi` with Wasmtime to compare RXAS against native simc
and check diagnostics, recursion and Unicode output.

## Run the native compiler

Download the base package to compile and run Simula programs without
installing cREXX or a C compiler. It contains the native compiler,
the compact assembler `rxas-boot`, the `rxlean` and `rxvm` bytecode runners,
the `rxdas` tool and libraries for [cREXX imports](doc/crexx-classes.md).
The `examples/` directory includes the [Programming Guide examples](examples/guide/README.md).
Try `./simc --run examples/recursive.sim` from the extracted directory.
Add the matching **forge** package to build standalone executables.

### Download for macOS, Windows or Linux

Choose a successful [Native compiler run](https://github.com/rvjansen/crx-simula/actions/workflows/native.yml).
Under **Artifacts**, select the base package for your machine.

| Platform | Base package | Optional native linker |
| --- | --- | --- |
| macOS, Apple Silicon | `crx-simula-macos-arm64` | `crx-simula-forge-macos-arm64` |
| macOS, Intel | `crx-simula-macos-x86_64` | `crx-simula-forge-macos-x86_64` |
| Windows x64 | `crx-simula-windows-x64` | `crx-simula-forge-windows-x64` |
| Linux x64 | `crx-simula-linux-x64` | `crx-simula-forge-linux-x64` |
| Linux ARM64 | `crx-simula-linux-arm64` | `crx-simula-forge-linux-arm64` |

Unzip the download and extract the enclosed `.tar.gz` (macOS and Linux)
or `.zip` (Windows) into a new folder. Keep `simc` or `simc.exe` and its
`bin` directory together. Keep the executable's original name because the
driver runs its compiler stage from the same executable. Use
`simc --help` for the available options. For macOS, prefer a successful version tag run
with `-signed` appended to both artifact names. These packages use Developer ID
signing and Apple notarization. See [macOS release signing](.github/MACOS-SIGNING.md).
Ordinary builds do not go through release signing. The Linux compiler requires glibc 2.38
or newer and the OpenSSL 3 runtime.

On Linux, use `uname -m` to select `linux-arm64` for `aarch64` or `linux-x64`
for `x86_64`. Both downloads in a pair must match the machine and workflow run.
The ARM64 build runs on Ubuntu 24.04 with the LLVM 18 backend. It requires a
64-bit userspace.

### Linux release packages

The [native workflow](.github/workflows/native.yml) builds the ARM64 SDK from
the same pinned cREXX revision as the other platforms. It checks the ELF
architecture of the tools, runtime archive, LLVM plug-in and a generated program.
The compiler and Forge add-on are separate artifacts.

For a new version, first create the tag and release draft. Wait for the
corresponding Linux job to pass. Use GitHub CLI and jq to preview the
downloads, then attach them to the draft. Substitute the actual release
version for the example below.

```sh
make publish-linux-arm64-preview VERSION=0.1.1
make publish-linux-arm64 VERSION=0.1.1
```

The preview checks the successful job on the exact tag and prints SHA-256
checksums. The upload adds both tar archives and `SHA256SUMS-linux-arm64`.
It leaves existing assets untouched. On an already published release the new
files become public immediately. Use `publish-linux-x64-preview` and
`publish-linux-x64` for the other Linux architecture. The original v0.1.0
tag predates the ARM64 job.

### Local macOS releases

Run `make sign` to build and sign with Developer ID, then `make notarize` to
submit the signed packages to Apple. Use `make release` for both steps in one
command. The packages are in `build/dist/`. See [local Keychain setup](.github/MACOS-SIGNING.md#local-releases-on-a-mac).

On Apple silicon with Rosetta, `make release-intel` builds an Intel kit and
`make release-universal` builds one kit for both Mac architectures.

The `simc --help` banner records the version at build time. GitHub tag builds
show the release number without the leading `v`. Local and branch builds use
`git describe`, for example `0.1.0-2-gd168710` for two commits after
`v0.1.0`. Without a matching tag the banner shows the commit ID, or `dev`
without Git metadata.

When building before the tag exists, use the same version throughout.
Run `make release-universal VERSION=0.1.0` to embed the intended release
number, then `make publish-preview VERSION=0.1.0` to check the universal archives locally.
`make publish VERSION=0.1.0` pushes the version tag and uploads a draft
GitHub release. See [publishing instructions](.github/MACOS-SIGNING.md#prepare-a-draft-github-release)
for version selection and architecture options.

### Compile and run bytecode

Save [hello.sim](examples/hello.sim) beside the driver and open a
terminal in the extracted folder.

```simula
begin outtext("Hello, World"); outimage end
```

On **macOS or Linux**, run

```sh
./simc --run hello.sim
```

On **Windows**, use Command Prompt or PowerShell.

```bat
.\simc.exe --run hello.sim
```

Both commands compile, assemble and run the program, printing
`Hello, World`. The driver saves `hello.rxbin` beside the source
and returns the program's exit status. To run it again without
recompiling, use `./rxlean hello.rxbin` or `.\rxlean.exe hello.rxbin`.
Use `--rxbin` to assemble without running.

### Build a standalone executable

Extract the forge add-on from the same workflow run so that `forge/`
sits beside `bin/`. It contains `rxforge`, the LLVM backend and the
lean runtime archive. Both downloads include the examples, the cREXX class
libraries (`classlib.rxbin` and `classlib_native.rxbin`) and `library.rxbin`. The add-on keeps
its copies under `forge/`. The compiler uses the libraries beside `simc`.
The C toolchain is needed only at build time.

| Platform | Requirements for `--native` |
| --- | --- |
| macOS | Xcode Command Line Tools (`xcode-select --install`) |
| Linux x64 and ARM64 | A C compiler and linker, libc development files, OpenSSL 3, zlib, libtinfo 6 and libstdc++. On Ubuntu 24.04 install `build-essential libssl3t64 zlib1g libtinfo6 libstdc++6`. |
| Windows x64 | Visual Studio Build Tools with Desktop development with C++ and the Windows SDK. Run from an x64 Developer Command Prompt with `cl.exe` on PATH. |

On **macOS or Linux**, the driver uses `cc` on PATH. Set `CC` to a
compiler executable such as `clang` to override it.

```sh
./simc --native hello.sim
./hello
```

On **Windows**, run

```bat
.\simc.exe --native hello.sim
.\hello.exe
```

The executable runs without cREXX or the forge add-on. Normal platform
runtime requirements still apply, including the Microsoft Visual C++
x64 runtime on Windows.

### GNU Cim source compatibility

Use `--cim` for GNU Cim sources that distinguish identifiers beyond
the default 12 characters. For example, run

```sh
./simc --cim --run tests/compat/sources/binary-search.simula
```

Identifiers remain case-insensitive. This mode also accepts
comment-only programs, treats dollar signs inside comments as text and
preserves the separating semicolon of a comment immediately after END.
It does not implement all Cim class lookup rules. Use `--module` for a
standalone procedure or class. Run `make cim-compat` for focused tests.

### Choose the output

Run `simc` without arguments for a usage summary. Use `simc -help` or
`simc --help` for all options and defaults. Every option accepts one
or two leading hyphens. Put options before the input filename and use
`--` before a filename that starts with a hyphen.

| Driver option | Default output for `hello.sim` |
| --- | --- |
| `--rxas` or no output option | `hello.rxas` assembly |
| `--rxbin` | `hello.rxbin` bytecode |
| `--run` | `hello.rxbin` bytecode, executed immediately |
| `--native` | `hello` or `hello.exe` for the build platform |

Give an optional output path after the source, for example
`./simc --native --mode ibm370 hello.sim greeting`. The output option
and arithmetic mode are independent. The driver uses temporary files
and replaces the output only on success. Use `--module` and `--relink`
separately from these output options.

## Build the native compiler from source

Run GNU Make from the repository root with a recent cREXX SDK on
`PATH`. The build uses `rxc`, `rxas-boot`, `rxforge`, the static
`rxfs` provider and a C toolchain. The beta.3 release predates
`rxforge`. The [packaging workflow](.github/workflows/native.yml)
lists the SDK builds used for testing.

On macOS and Linux, run

```sh
make
./simc --run examples/hello.sim
make clean
```

On Windows, run GNU Make in a Git Bash environment with the x64
Visual Studio build tools configured. The resulting `simc.exe` also
runs directly from PowerShell or Command Prompt.

```sh
make
./simc.exe --run examples/hello.sim
make clean
```

The local executable uses the SDK tools on `PATH` for assembly,
execution and native linking. Use `make SDK_BIN=/path/to/sdk/bin`
if `library.rxbin` is installed separately from `rxc`. For a relocatable
toolchain, follow the [packaging instructions](tests/README.md#test-the-distributable-toolchain).

`make clean` removes the native compiler, intermediate files and
generated test results. It preserves downloaded SDKs, packaged
toolchains and files you create outside `build/`. To keep the example
bytecode under `build/`, use `./simc --run examples/hello.sim build/hello.rxbin`.

Run `make test` for the regression suite or `make verify` for the
[full compatibility checks](#compatibility-testing). Both build the
native compiler first.

## Floating-point modes

Choose arithmetic at compile time. `simc` accepts these options before the source file.

| Option | Arithmetic | Rows for −3 STEP 0.2 UNTIL 2.4 |
| --- | --- | --- |
| `--mode native` (default) | VM binary64 for REAL and LONG REAL | 27 |
| `--mode decimal` | cREXX decimal, 34 significant digits by default | 28 |
| `--mode ibm370` | Experimental IBM hexadecimal arithmetic with 6 hex digits for REAL and 14 for LONG REAL | 27 |

To run an example with 80 significant digits, use

```sh
./simc --run --mode decimal --digits 80 examples/hello.sim build/hello.rxbin
```

`--digits` accepts 1 through 1000 in decimal mode. Use the default cREXX
decimal provider for both decimal and IBM modes. In IBM mode a plain
literal such as `0.2` retains long precision in a LONG REAL assignment,
a LONG REAL step or an operation with a LONG REAL variable. A value
already stored in REAL retains its short rounding when widened. See the
[measurements and limitations](doc/floating-point.md).

## UTF-8 and character handling

Save source as UTF-8 without a BOM (the default) or select EBCDIC input
with `--source-encoding cp1047`. Text positions count Unicode code
points. Identifiers use ASCII. Use `--charset unicode` or `--charset ebcdic`
to select how CHAR, RANK and CHARACTER comparisons work.

| Compilation options | Default character semantics | RANK('A') |
| --- | --- | ---: |
| Native or decimal arithmetic | Unicode | 65 |
| `--mode ibm370` | IBM CP037 | 193 |
| `--cim` with any arithmetic mode | Unicode | 65 |

An explicit `--charset` takes precedence regardless of option order.
For the previous character behavior with native arithmetic, run
`./simc --charset ebcdic --run examples/utf8.sim`. File encoding remains
independent and is controlled by SETACCESS. See the
[UTF-8 technical note](doc/utf8.md) and [example](examples/utf8.sim).

## IBM source conventions

The language reference is Dahl, Myhrhaug and Nygaard’s
[SIMULA 67 Common Base Language](doc/91ni00345.pdf) (1970 edition).
Section 5.4 (PDF page 46) defines reference identity. The
[identity test](tests/identity.sim) covers aliases, separate instances
with equal fields, and NONE. Two text references are identical when
they describe the same frame, starting position and length. Their
current cursors may differ.

For IBM conventions use the *Simula Programmer’s Guide* for
360/370, especially Appendix A, “Hardware representation of the source
language”. [hello.sim](examples/hello.sim) uses the source from the
guide's SIMCG smoke test. Supply one record per line. For example,
`./simc --source-encoding cp1047 --cards deck.sim` reads an IBM-1047 deck.
Use `./simc --cards deck.sim` to discard columns after 72, including
sequence numbers. In `--mode ibm370`, simc also accepts a single
[job deck](doc/simula_programming_guide/migration.md#run-a-job-deck-directly)
starting with `//`. It compiles the in-stream `//SIM.SYSIN DD *` or
`//SYSIN DD *` source. With `--run`, an optional following `//GO.SYSIN DD *`
supplies standard input for this run only. No JCL steps are executed.

```sh
./simc --mode ibm370 --cards --sysin-cards --ibm-scope --run \
    doc/programming_guide_360/jcl/appendix-i.jcl build/index.rxbin
```

- Identifiers ignore case and use the first 12 characters by default.
  `--cim` makes subsequent characters significant. Text and
  character literals retain case. Double quotes inside text are doubled.
- Both semicolon and dollar sign terminate statements. COMMENT and !
  comments run to a separator. END can carry a trailing comment.
  CIM-style percent comments run to the end of the line. The
  `%COPY OSSIMULA` card retains its library meaning.
- EQ, NE, LT, LE, GT and GE are accepted alongside symbolic comparisons.
  Array bounds and subscripts use parentheses.

## IBM Release 12 options

The options are independent. Use the driver to combine
them for a card-format source file.

```sh
./simc --cards --ibm-scope --ibm-labels --mode ibm370 tests/ibm/control/switch.sim build/switch.rxas
rxas build/switch.rxas
rxvm build/switch.rxbin
# XY
```

| Option | Effect |
|---|---|
| `--cards` | Read the first 72 columns of each source line. |
| `--sysin-cards` | Give SYSIN an 80-column image, blank-padded records and the IBM end-of-input marker. |
| `--ibm-scope` | Apply IBM prefix and remote-access restrictions (SIM505 and SIM531) and bind DETACH to the lexical class. |
| `--ibm-labels` | Reproduce Release 12 fall-through when a bare switch element is passed to a default LABEL parameter. |
| `--mode ibm370` | Use experimental IBM hexadecimal arithmetic. |

Without `--ibm-labels`, the [example](tests/ibm/control/switch.sim) prints
`Y` because `GOTO L` jumps to the second label. With the option enabled,
the caller evaluates the index, the procedure continues past `GOTO L`,
and control returns to the statement that prints `X`. Execution then reaches
`Y`. An explicit `NAME L; LABEL L;` evaluates the index at each use in
both modes. The [instrumented IBM tests](tests/ibm/README.md#switch-elements-as-label-arguments)
show how the two behaviours were distinguished.

## Compatibility testing

Run `make -j5 verify` for the local regression suite. It checks the
compiler, runtime, arithmetic modes, separate compilation, storage,
book examples and archived IBM comparisons. It also compares the default and GNU Cim reports
against their recorded results for all 109 sources. Use `make appendix` separately with the supplied guide deck.

The nine groups below match **145 of 156** recorded outcomes. The
eleven differences include four letter-case differences, three
compile-time decisions, one nested switch, one NORMAL result and two
readings of the same closed printer state. The two pet store simulations
are compared separately.

`make differential` replays stored [IBM Release 12.00 results](tests/ibm/README.md)
offline. It runs nine comparison groups and the two pet store simulations.

| Group | Verified result |
|---|---|
| [Control transfers, classes and card input](tests/ibm/control/release12.txt) | All 34 outcomes match IBM job 552 in IBM scope, label and arithmetic modes, including expected rejections and runtime failures. Run `make control` for this group alone. |
| [Designational expressions](tests/ibm/README.md#designational-expressions) | 21 of 22 outcomes match IBM job 554. One nested switch triggers an IBM protection error. Run `make designators` for this group alone. |
| [Parameter lifetimes](tests/ibm/README.md#parameter-lifetimes) | IBM job 557 matched seven suspended-call results and seven scope rejections. Run `make lifetimes` to check both groups and the local extensions. |
| [Coroutines and SYSIN](tests/ibm/README.md#coroutines-and-sysin) | All nine outcomes match job 558. Run `make runtime`. |
| [Scheduling and random draws](tests/ibm/README.md#scheduling-and-random-draws) | Six of seven reports match job 562 exactly. Both five-job schedules match. One NORMAL draw differs in the sixth decimal place. Run `make dispatch`. |
| [Printer controls](tests/ibm/README.md#printer-controls) | 14 of 16 results match. Both differences concern LINE before OPEN. Run `make printers`. |
| [Sequential files](tests/ibm/README.md#sequential-files) | All 20 results match jobs 581–583, including closed-file enquiries and runtime errors. Run `make sequential`. |
| [Direct files](tests/ibm/README.md#direct-files) | All 14 results match job 587 using the BDAM layout for preallocated records. Run `make direct`. |
| [Original language comparisons](tests/ibm/release12.txt) | 13 of 20 outcomes match. Four of the seven differences involve letter case. |
| [Pet store](examples/petstore.sim) | All 19 lines match [job 538](tests/ibm/petstore.txt) in all three arithmetic modes. |
| [Two-counter pet store](examples/petrush.sim) | All 43 lines match [job 539](tests/ibm/petrush.txt) in all three arithmetic modes. |

`make test` includes both simulations, 16 IBM numeric output checks
(`make ibmformat`) and 74 [Common Base Language checks](tests/conformance/README.md)
(`make conformance`). The language checks use the specification as their
reference and share some programs with the IBM comparisons. Each checks
output, a compile-time rejection or a runtime error. Run `make ibmprobes`
for 29 additional IBM cases, including comparisons across arithmetic modes.

Run `make appendix` with the included Programmer’s Guide deck to reproduce the
[Appendix I index builder](tests/ibm/README.md#appendix-i) comparison.
All 14 lines match the archived output from IBM job 529.

Run `make compat` with cREXX and GNU `timeout` or `gtimeout` (coreutils).
The [compatibility suite](tests/compat/README.md)
checks [109 original sources](tests/compat/sources/) and separately exercises
[20 variants](tests/compat/adapted/) formatted for 72-column input.
Run `make cim-corpus` for the [GNU Cim report](tests/compat/cim.tsv).
Both reports count each original filename once. A build can produce an
assembled program or a separately compiled module.

| Mode | Unchanged builds | With added context | With source corrections | Still rejected |
| --- | ---: | ---: | ---: | ---: |
| [Default](tests/compat/current.tsv) | 88/109 (80.7%) | — | — | 21 |
| [GNU Cim](tests/compat/cim.tsv) | 100/109 (91.7%) | 107/109 (98.2%) | 109/109 (100%) | 0 |

The GNU Cim totals are cumulative. Seven fragments need an import,
declarations or an enclosing program. Two more cases, `rain` and `set`,
pass output checks after corrections in temporary copies. The baseline
excludes the [Lisp-style example](tests/compat/excluded/array-length-2.simula).

Both modes have 75 exact output matches for unwrapped programs, up from
11 in the [initial baseline](tests/compat/baseline.tsv). Build counts
also include programs without full output checks. Run `make cim-compat`
for focused tests. The generated reports are `build/compatibility.tsv`
and `build/cim-compatibility.tsv`.

The [Mandelbrot example](examples/mandelbrot.sim) renders 800 × 600 pixels
with a recursive escape test. Run it in the build directory because it
creates or overwrites `out.pgm` in the working directory.

```sh
make build/mandelbrot.rxbin
(cd build && rxvm mandelbrot.rxbin)
```

The [Lamprecht compatibility review](doc/lamprecht-compatibility.md)
covers the 1983 second edition, including the floating-point loop
endpoint and remaining gaps. The tests use independent programs and
require no copy of that book.

Run `make seven` for the [Simula chapter of Seven Obscure Languages
in Seven Weeks](tests/seven/README.md). It verifies the publisher's
archive and tests 20 programs using two class libraries. Try
`rxvm build/seven/nim/nim.rxbin` after the build.

## Implemented features

- BEGIN/END blocks, shadowing, initialized constants, IF expressions and
  statements, WHILE, FOR lists, STEP/UNTIL, FOR/WHILE and labels.
  GOTO can reach an enclosing label through [recursive calls](tests/nonlocal.sim)
  or [through CALL](tests/ibm/control/calljump.sim). A transfer back to the
  [suspended resumer](tests/jumpresume.sim) raises a runtime error.
  The target identifies the specific
  invocation that declared the label. [LABEL and SWITCH parameters](tests/jumps.sim)
  and [indexed switch entries](tests/switchscope.sim) preserve that identity.
  GOTO, LABEL arguments and SWITCH entries accept parenthesized and
  conditional targets. Switch entries can reference later declarations.
  Each selection evaluates only the [chosen expression](tests/ibm/designators/lazy.sim)
  in its declaring activation. An out-of-range index makes GOTO fall through.
- Local class objects can [share captured variables](tests/escape.sim) after
  their declaring procedure returns. [Separate calls](tests/stackescape.sim)
  retain independent variables. A [jump into a returned call](tests/expired.sim)
  fails with `Inactive label activation`, even during a later call to the same procedure.
- INTEGER, REAL, BOOLEAN, CHARACTER and TEXT. Arithmetic includes MOD,
  REM, MIN, MAX and the elementary mathematical functions. Boolean
  AND, OR, IMP and EQV are eager. The explicit AND THEN
  and OR ELSE extensions short-circuit.
- [TEXT references](tests/textframes.sim) share characters but keep
  separate cursors. SUB and STRIP create views. START is relative to
  the original frame, including for nested views. COPY and VALUE TEXT
  create independent frames. [Text fields and arrays](tests/textfields.sim)
  preserve views, and [numeric editing](tests/textedit.sim) updates
  the backing frame.
- [Arrays](examples/array.sim) with dynamic, multidimensional bounds,
  runtime range checks, LOWERBOUND, UPPERBOUND and a limit of ten
  million elements. Arrays share storage by default. [VALUE arrays](tests/parameters.sim)
  of simple value types copy the bounds and elements at the call site.
- [Procedures](examples/recursive.sim) support scalar parameters, recursion,
  nested scopes and forward references within block declarations.
  Explicit scalar [NAME parameters](tests/name.sim) re-evaluate actuals
  in the caller's scope on each use, including writes to indexed variables.
  [Recursive calls](tests/recname.sim) can forward a NAME parameter or
  pass an expression that refers to an earlier activation.
  Procedure parameters support typed results, nested callbacks and
  forwarding. An explicit [IS profile](tests/callback.sim) specifies
  the callback arguments and modes, including scalar NAME parameters.
  [Reference results](tests/refcallback.sim) retain their class qualification.
- [Classes](tests/prefix.sim) support inherited parameters and fields,
  operating rules with INNER, [single-statement bodies](tests/conformance/extended/class-statement.sim),
  typed methods, reference fields and
  [array attributes](tests/arrayfield.sim). Base methods can call virtual
  overrides declared later in the same block. IBM-style
  [typed virtual procedures](tests/ibm/probes/typed.sim) check the result
  type of the implementing method. [Reference expressions](tests/qualification.sim)
  support IF with NONE or a common prefix class, chained method calls,
  QUA, IS, IN and THIS in nested INSPECT statements. The
  [technical note on inheritance](doc/inheritance.md) traces field access,
  INNER and virtual calls through the generated cREXX assembly.
- [Procedure-local classes](tests/localclass.sim) capture the declaring
  invocation’s variables. A local method can call a sibling procedure
  through [virtual dispatch](tests/localvirtual.sim). A [nested class](tests/nestedclass.sim)
  can access its enclosing object’s fields. [DETACH and RESUME](tests/localresume.sim)
  keep the connection to a live declaring procedure.
- [SIMSET](tests/sets.sim) provides HEAD and LINK with INTO, OUT, FOLLOW,
  PRECEDE, CLEAR, SUC, PRED, FIRST, LAST, EMPTY and CARDINAL.
- [Coroutines](tests/compat/sources/sieve-of-eratosthenes-2.simula)
  retain per-object execution state across DETACH, CALL and RESUME.
  Each coroutine has a stack of saved procedure and method activations.
  [Nested calls](tests/nested.sim) and [NAME expressions](tests/continuation.sim)
  can suspend and resume without repeating earlier argument evaluations.
- [SIMULATION](tests/events.sim) supports PROCESS, ACTIVATE and REACTIVATE
  with AT, DELAY, PRIOR, [BEFORE and AFTER](tests/order.sim), HOLD, CANCEL,
  WAIT, PASSIVATE, CURRENT, MAIN, TIME, IDLE, EVTIME, NEXTEV and TERMINATED.
  [Immediate activation](tests/preempt.sim) keeps the interrupted process
  on the event list. The [village example](tests/compat/sources/village.simula)
  uses NORMAL and a FIFO queue to share one fishing rod.
- [Image and record I/O](doc/io.md) includes buffered SYSOUT, SYSIN,
  image positioning and numeric editing on text and SUB fields. OUTIMAGE
  transmits the pending record. BREAKOUT writes a prompt without a newline.
- CHARACTER comparisons, CHAR and RANK follow the selected
  [character semantics](#utf-8-and-character-handling). RANDINT uses the guide's multiplier 5**13 and
  modulus 2**32. A zero seed starts at one. DRAW, UNIFORM and NEGEXP use the
  same generator. In `ibm370` mode, seeds are signed 32-bit integers
  and UNIFORM uses the high 24 bits. NORMAL uses the signed coordinates
  observed in Release 12. Native and decimal retain the guide's formula.
  The [random procedures](doc/simula_language_reference/facilities.md#random-drawing)
  include POISSON, ERLANG, DISCRETE, LINEAR and HISTD. HISTO updates
  weighted bins. CLOCKTIME returns seconds since local midnight.
- Sequential, printer, byte and direct files use host paths. Sequential
  output OPEN truncates existing files. Modified direct files are rewritten
  on CHECKPOINT, CLOSE or normal termination.
  INFILE blank-fills short records and sets ENDFILE on reading the EOF
  image. For programs expecting physical line lengths and EOF lookahead,
  see [the sequential input loop and SIMULA_HOST_LINES](doc/io.md#sequential-files).
  DIRECTFILE accepts LASTITEM, ININT, INREAL and INFRAC.
  [PRINTFILE](doc/io.md#printer-controls) supports page length, spacing,
  overprinting, explicit ejection and automatic page breaks.
  SETACCESS selects fixed or variable records, CP037 and ASA controls.
  File objects require a newer assembler than the pinned beta.3 SDK.

## Separate compilation

Build a class image and a recursive procedure object, then compile a
client against both members.

```sh
mkdir -p build/lib
./simc --module tests/modules/meter.sim build/lib/library.smi
./simc --module tests/modules/fact.sim build/lib/fact.smi
./simc --lib build/lib tests/modules/client.sim build/client.rxas
rxas build/client
rxvm build/client
# 120
```

For each `.smi` file, the compiler checks the working directory first,
then repeated `--lib` options in order, then `SIMULA_PATH` (colon-separated
on macOS and Linux, semicolon-separated on Windows). The first matching
file wins, including for dependencies and relinking.
See [Search several libraries](doc/simula_programming_guide/members.md#search-several-libraries).

To [call Simula from cREXX](doc/simula_programming_guide/integration.md#call-simula-from-crexx),
export the class image above with `./simc --crexx build/lib/library.smi build/lib/meter.rxbin`.
A cREXX caller can then use `import meter`, construct `m = .Meter(4)` and
call `m.next()`. The [examples](examples/crexx) also show how to export a
Simula TEXT procedure.

Run `make hashkeys` to build `listval.smi` and `hashkey.smi` in
`build/hashkeys/`. Compile clients with `--cim --lib build/hashkeys` and
declare `EXTERNAL CLASS HASHKEY;` before the program block. The module
includes the [LISTVAL base class](examples/listval.sim) and the original
[HASHKEY declaration](tests/compat/sources/abstract-type-1.simula).
`make cim-compat` tests both with the original
[TEXTHASHKEY subclass](tests/compat/sources/abstract-type-2.simula).

The [module guide](doc/modules.md) covers EXTERNAL CLASS, member names,
program prefixes and replacing procedure objects with `--relink`.
Procedure objects can call other members, accept callbacks, and pass NAME,
VALUE array, LABEL and SWITCH arguments. Class images can export procedures
with qualified REF parameters and results. Changing a class requires
recompiling its clients.

New procedure objects use the P2 format for garbage collection across
module boundaries. The compiler still reads P1 objects. Recompile the
client when upgrading an imported member from P1 to P2.

## Calling cREXX classes

Import a class by its qualified SDK name. The optional `AS` clause
chooses the name visible in the Simula block. This lets a Simula class
called `StringTreeMap` coexist with the cREXX implementation.

```simula
external class StringTreeMap=treemap;
begin
    external crexx class data.StringTreeMap as RexxMap;
    ref(StringTreeMap) local;
    ref(RexxMap) m;
    local :- new StringTreeMap;
    m :- new RexxMap;
    local.put("language", "Simula");
    m.put("language", local.get("language"));
    outtext(m.get("language"));
    outimage
end
```

Without `AS`, the local name defaults to `StringTreeMap`. The usual
12-character IBM limit applies to local names. The compiler checks the
full external name case-insensitively. An import brings only one name
into scope. A duplicate in the same block is an error.

The compiler discovers classes and signatures from the SDK's
`classlib.rxbin` and then `classlib_native.rxbin`. For [plugin-backed
classes](doc/simula_programming_guide/sdk.md#use-a-class-with-native-plugins)
such as `id_id.ID` and `system.OS`, `--run` selects `rxvm` automatically
and `--native` links the providers into the executable.
For [application classes](doc/simula_programming_guide/sdk.md#use-a-newly-exported-numeric-class),
`external crexx class accounting.Invoice;` selects `accounting.rxbin`
when the SDK has no such class. Use the same `--lib` directories and
`SIMULA_PATH` as for Simula members. The driver supplies the matching
libraries to RXVM or Forge automatically.

Import each class you use, including the concrete
types of object results. No compiler changes are needed for new
classes using supported signatures.

```sh
./simc --module examples/stringtreemap.sim build/treemap.smi
./simc --lib build --run tests/crexxmap.sim build/map.rxbin
./simc --run tests/crexxclasses.sim build/collections.rxbin
./simc --run tests/crexxvalues.sim build/values.rxbin
```

The [Simula StringTreeMap](examples/stringtreemap.sim) implements an AVL
tree using ordinary Simula objects. The [comparison test](tests/crexxmap.sim)
checks it against the SDK map. See [StringTreeMap operations and
benchmark](doc/stringtreemap.md) for the API and measurements.

See [Calling cREXX classes](doc/crexx-classes.md) for type mappings,
iterators, optional arguments, SDK requirements and limitations.
The [numeric bridge](doc/crexx-classes.md#floating-point-and-decimal-methods)
supports cREXX `.float` and `.decimal` in all three arithmetic modes.

## External procedures

Use `EXTERNAL ASSEMBLY` declarations or a `%COPY OSSIMULA` card to enable
the [supported NCC library procedures](doc/external-procedures.md).
The implementation includes timing, identifier scanning, free-format
input and output (`READINTO` and `WRITEOUT`), limited
[binary GET and PUT](doc/io.md#binary-transfers), job parameters,
DATE, numeric limits, IBM storage widths, file enquiries, extrema and
program termination. Run `make enquiries` to check the library routines.

## Source diagnostics

Compiler errors include a message number, severity and source line, for example
`SIM305 E LINE 3: Expected ; near [PAGES]`. E means compilation stops immediately.
Runtime diagnostics use ZYQ numbers. See the [message catalogue](doc/simc-messages.md)
and [IBM 360/370 cross-reference](doc/simc-360-messages.md).
SIM9xx, SIMAxx and ZYQ8xx are reserved for local extensions.

Run `./simc --run --trace --symbdump --profile examples/factorial.sim`
to follow assignments, inspect final values and count executions.
Use `--trace=100` to keep the last hundred events for a failure.
Diagnostics go to standard error. See the [Programming Guide](doc/simula_programming_guide/debugging.md)
for IBM job parameters and program controls.

## Runtime storage

The generated program automatically reuses unreachable object slots and
TEXT backing frames between main-program statements, inside eligible
procedures, between simulation events and during a running process.
The collector follows nested and recursive statement calls from main,
including NAME, LABEL and SWITCH arguments, remote methods and bound
callbacks. Functions can collect while preserving the caller's unfinished
expressions. The collector also tracks implicit receivers in INSPECT and prefixed blocks. Its
non-moving mark-and-sweep algorithm preserves object identity and shared SUB views.
It releases captured procedure frames together when no reachable object
can still use them. At a direct HOLD the collector traces fields and local
REF and TEXT values, including arrays in nested blocks. Other saved
continuations and captured frames can defer collection. File objects keep
dedicated slots.

Run `make storage` for the [100,000-customer simulation](tests/gcload.sim)
and tests of cycles, SIMSET and captured state. Set `SIMULA_GC_STATS=1`
when running the generated bytecode to append a storage report to stdout.
The [BITS enquiry](doc/storage.md#the-bits-enquiry) estimates free storage
against a configurable IBM-style budget. See [storage management](doc/storage.md)
for measurements and limits.

## Compatibility priorities

| Priority | Work |
|---|---|
| 1 | Check nonlocal jumps across additional nested activations and coroutine transfers |
| 2 | Extend local class, virtual procedure and parameter lifetime tests |
| 3 | Map remaining Common Base Language rules to positive and negative tests |
| 4 | Compare more historical applications alongside the [Appendix I index builder](tests/ibm/README.md#appendix-i) |
| 5 | Verify standard file operations and exceptions against IBM |
| 6 | Trace more suspended execution states during storage collection |
| 7 | Evaluate optional IBM device and data set support |

## Compatibility limits

See [compiler limits](doc/limits.md) for numeric bounds on source size,
arrays, text, file images and precision.

For callbacks without an IS profile the compiler infers scalar argument
types at each call and checks the signature at runtime. Use an IS profile
for array or NAME arguments. Switch actuals require a named switch. Virtual dispatch
uses the classes visible in the declaration block. A nested class can
use a sibling prefix declared earlier in the enclosing class.
The default accepts the two extensions restricted by
[`--ibm-scope`](#ibm-release-12-options).
Local classes can retain NAME arguments, array aliases and nested
callbacks after the caller returns. [Storage tests](tests/gcparameters.sim)
cover shared updates and later reclamation. Retention is conservative
when a program declares classes inside procedures. Tests also cover label
expiration on normal block exit and re-entry.
Full IBM coroutine sequencing and jumps across suspended frames remain
unverified. [Direct files](doc/io.md#direct-files) buffer the entire file
in memory and support one writer at a time. The [file-positioning
note](doc/rxvm-file-positioning.md) explains why and proposes an rxvm
seek instruction.
Blocked IBM data sets and full printer behavior remain open.
Text ordering follows the VM. Legacy P1 procedure objects and delayed
NAME evaluations can postpone collection. Function calls and FOR loops
with NAME control variables conservatively retain earlier allocations
until the call or loop ends.

SHORT INTEGER uses VM integers. Full IBM exception handling and hardware
printer channels remain open. Source
input is decoded text. The scanner reads sources smaller than 16 MiB into memory.
The [floating-point assessment](doc/floating-point.md) compares cREXX
binary and decimal arithmetic with System/370 instructions under
Hercules.
