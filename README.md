# crx-simula

A Simula 67 compiler in cREXX targeting source compatibility with Simula for
IBM System/360 and System/370. The scanner, recursive descent parser,
type checks and RXAS generator live in [simula.crexx](simula.crexx)
and compile with `options levell`. The shell driver handles files and
optional card columns. See the [compatibility limits](#compatibility-limits) for known differences. Generated programs run directly on the cREXX VM.

## Build and run

Put `rxc`, `rxas` and `rxvm` on PATH with the matching cREXX standard
library installed. Tested with cREXX 1.0.0-beta.3+local.g309f8b0562d8.

```sh
make
./simc examples/recursive.sim build/recursive.rxas
rxas build/recursive.rxas
rxvm build/recursive.rxbin
# 5040/7
make test
make compat
```

Omit the second argument to write the assembly beside the source.
For a bundled example, `make build/points.rxbin` produces both assembly
and bytecode. To invoke the compiler directly, run
`rxvm build/simula.rxbin -a program.sim`. It writes RXAS or a diagnostic
to standard output. The driver sends errors to standard error and
preserves the previous assembly on a compilation failure.

## Native compiler downloads

The [Native compiler workflow](.github/workflows/native.yml) builds on pushes,
pull requests and manual runs. Download the artifact for Linux x64, Windows
x64, macOS Apple Silicon or macOS Intel from the Actions run. Extract the
artifact and its enclosed archive into a separate directory to avoid
overwriting the repository's `simc` shell driver.

The native executable embeds the cREXX runtime and writes RXAS to stdout.
Run it from the extracted directory with a Simula source file, for example
`./simc hello.sim > hello.rxas` on macOS or Linux, or
`simc.exe hello.sim > hello.rxas` in Windows Command Prompt.
Check the exit status before assembling. On error the redirected file
contains a diagnostic. Use `rxas hello.rxas` and `rxvm hello.rxbin`
from cREXX to assemble and run the generated program.

Each job verifies the cREXX SDK archive against a pinned SHA-256 digest,
builds the executable and checks the recursive example before uploading.
The workflow does not sign, notarize or publish releases.

## Floating-point modes

Choose arithmetic at compile time. Both the shell driver and packaged compiler
accept these options before the source file.

| Option | Arithmetic | Rows for −3 STEP 0.2 UNTIL 2.4 |
| --- | --- | --- |
| `--mode native` (default) | VM binary64 for REAL and LONG REAL | 27 |
| `--mode decimal` | cREXX decimal, 34 significant digits by default | 28 |
| `--mode ibm370` | Experimental IBM hexadecimal arithmetic with 6 hex digits for REAL and 14 for LONG REAL | 27 |

For example, using the shell driver with 80 significant digits,

```sh
./simc --mode decimal --digits 80 examples/hello.sim build/hello.rxas
rxas build/hello
rxvm build/hello
```

`--digits` accepts 1 through 1000 in decimal mode. Use the default cREXX
decimal provider for both decimal and IBM modes. In IBM mode a plain
literal such as `0.2` retains long precision in a LONG REAL assignment,
a LONG REAL step or an operation with a LONG REAL variable. A value
already stored in REAL retains its short rounding when widened. See the
[measurements and limitations](doc/floating-point.md).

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
guide's SIMCG smoke test. Supply decoded text with one record per line.
Use `./simc --cards deck.sim` to discard columns after 72, including
sequence numbers. Extract the Simula source from JCL first.

- Identifiers ignore case and use the first 12 characters. Text and
  character literals retain case. Double quotes inside text are doubled.
- Both semicolon and dollar sign terminate statements. COMMENT and !
  comments run to a separator. END can carry a trailing comment.
  CIM-style percent comments run to the end of the line. The
  `%COPY OSSIMULA` card retains its library meaning.
- EQ, NE, LT, LE, GT and GE are accepted alongside symbolic comparisons.
  Array bounds and subscripts use parentheses.

## Compatibility testing

The [pet store simulation](examples/petstore.sim) models eight customers,
one checkout and a delivery during business hours. Run `make petstore`
to compare the complete event log and closing totals in all three arithmetic
modes with [IBM job 538](tests/ibm/petstore.txt).

Run `make petrush` for the [two-counter simulation](examples/petrush.sim).
Twenty customers can leave the queue if they wait too long. Both counters
compete for one scale. The test compares all 43 lines with
[IBM job 539](tests/ibm/petrush.txt). Both applications run offline as
part of `make test` and `make differential`.

Run `make differential` to compare the 20 conformance cases with
[Release 12.00 results from MVS](tests/ibm/README.md). The first run
matched 13 outcomes and found seven differences, including four in letter case.
Run `make ibmprobes` for the 29 follow-up cases, including comparisons
of native, ibm370 and decimal output with the original runtime.
`make ibmformat` checks the 16 numeric results from the IBM compiler
in ibm370 mode. This check is also part of `make test`.

Run `make control` to replay 27 additional IBM cases. The compiler matches
26 outcomes with `--ibm-scope`. Passing a switch element as a LABEL argument
prints `Y` here and `XY` on IBM. This group also runs in `make differential`.

Run `make conformance` for 33 checks in the [Common Base Language checks](tests/conformance/README.md).
`make test` includes them. Both targets require GNU `timeout` or `gtimeout`
(coreutils). Each case identifies its source page and checks the expected
output, compile-time rejection or runtime error.

Run `make compat` with cREXX and GNU `timeout` or `gtimeout` (coreutils).
The [compatibility suite](tests/compat/README.md)
compiles all 110 supplied sources and separately exercises 20 variants
formatted for 72-column input. The [latest local results](tests/compat/current.tsv)
include 74 exact output matches for originals and three separately built
class images, up from 11 exact matches initially.
The complete report is regenerated as `build/compatibility.tsv`.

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
  operating rules with INNER, typed methods, reference fields and
  [array attributes](tests/arrayfield.sim). Base methods can call virtual
  overrides declared later in the same block. IBM-style
  [typed virtual procedures](tests/ibm/probes/typed.sim) check the result
  type of the implementing method. [Reference expressions](tests/qualification.sim)
  support IF with NONE or a common prefix class, chained method calls,
  QUA, IS, IN and THIS in nested INSPECT statements.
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
- CHARACTER comparisons, CHAR and RANK use IBM code page 037 for
  Latin-1 characters. RANDINT uses the guide's multiplier 5**13 and
  modulus 2**32. A zero seed starts at one. DRAW, UNIFORM and NEGEXP use the
  same generator. CLOCKTIME returns seconds since local midnight.
- Sequential, printer, byte and direct files use host paths. Output OPEN
  truncates existing files. Modified direct files are rewritten on CLOSE.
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

The [module guide](doc/modules.md) covers EXTERNAL CLASS, member names,
program prefixes and replacing procedure objects with `--relink`.
Changing a class requires recompiling its clients.

## External procedures

Use `EXTERNAL ASSEMBLY` declarations or a `%COPY OSSIMULA` card to enable
the [supported NCC library procedures](doc/external-procedures.md).
The implementation includes timing, identifier scanning, job parameters,
numeric limits, extrema and program termination.

## Runtime storage

The generated program automatically reuses unreachable object slots and
TEXT backing frames at main-program statement boundaries. A non-moving
mark-and-sweep collector preserves object identity and shared SUB views.
It releases captured procedure frames together when no reachable object
can still use them. A process suspended at a direct HOLD can be traced through
its fields. Other saved continuations and captured frames can defer collection. File objects keep dedicated slots.

Run `make storage` for the [100,000-customer simulation](tests/gcload.sim)
and tests of cycles, SIMSET and captured state. Set `SIMULA_GC_STATS=1`
when running the generated bytecode to append a storage report to stdout.
See [storage management](doc/storage.md) for measurements and limits.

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

For callbacks without an IS profile the compiler infers scalar argument
types at each call and checks the signature at runtime. Use an IS profile
for array or NAME arguments. Label actuals accept identifiers and indexed
switch entries. Switch actuals require a named switch. Virtual dispatch
uses the classes visible in the declaration block. A nested class can
use a sibling prefix declared earlier in the enclosing class.
`--ibm-scope` enables two Release 12 restrictions on user prefixes declared
at another block level (SIM505) and remote access to objects with local
classes (SIM531). The default accepts these extensions.
Captured NAME, array and callback arguments may still depend on caller
storage. Tests cover label expiration on normal block exit and re-entry.
Full IBM coroutine sequencing and jumps across suspended frames remain
unverified. Direct files are memory-backed.
Blocked IBM data sets and full printer behavior remain open.
Text ordering follows the VM. Storage may grow between collection points,
particularly inside a long procedure or a simulation that never returns
control to the main program.

SHORT INTEGER uses VM integers. IBM exception handling, antithetic
random draws and hardware printer channels are not emulated. Source
input is decoded text. The scanner reads sources smaller than 16 MiB into memory.
The [floating-point assessment](doc/floating-point.md) compares cREXX
binary and decimal arithmetic with System/370 instructions under
Hercules. Comparisons with the IBM compiler cover the conformance cases,
focused probes and two pet store simulations.
