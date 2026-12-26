# IBM Release 12.00 differential tests

Run `make differential` offline. This runs the local conformance checks
and compares their verified outcomes with [job 532](release12.txt), run
on TK5R on 24 December 2026 using SIMCG and the Release 12.00 compiler
and runtime. The input cases are from commit 4727fe5.

Each reference line contains the case name, SIM and GO return codes
(a dash means GO was skipped), output between bars, then compiler message
IDs. On a runtime failure the bars contain the runtime message ID.
Successful output comparisons retain internal spaces and case. Errors match
by phase only. The report lists differences without failing the build.
A failing local conformance check stops the comparison.

## Direct files

Run `make direct` to replay the [14 outcomes](direct/release12.txt)
from TK5R Release 12 job 587 on 25 December 2026. Generate the same
job with `sh tests/ibm/deck.sh "$JOBNAME" direct >build/direct.jcl`.
The deck initializes a temporary one-track dataset with IEBGENER,
then accesses it through a BDAM DD. Keep the write case last because
the steps share the dataset.

Job 584 found that writing to a new uninitialized track failed with
NO RECORD FOUND. It also rejected the [local extensions](direct/extensions)
LASTLOC, MAXLOC and DELETEIMAGE as DIRECTFILE attributes. The external
MAXLOC procedure is supported. Jobs 585 and 586 established that OPEN
starts at location 1, LOCATE(0) selects the first physical record and
MAXLOC returned 77 for this allocation. The local runner inserts
`SETACCESS("BDAM")` and supplies the same four initialized records,
padding the host file to 78 records. Local tests also check CP037 record
replacement and rejection of writes past the allocation.

## Sequential files

Run `make sequential` to replay the [20 Release 12 cases](sequential/release12.txt)
from TK5R jobs 581–583 on 25 December 2026. Job 581 covered 13 operations
on unopened files. Jobs 582 and 583 used a single 80-column card with
`42` in the first two columns. The deck supplies the card through GO.DATA.
The local runner writes the same input to a file named DATA. INIMAGE
pads the record to the image width. The comparisons include the error
category and return code when execution fails.

Generate the combined deck with
`sh tests/ibm/deck.sh "$JOBNAME" sequential >build/sequential.jcl`.
The [extra INIMAGE probe](sequential/manual/extra.sim) is excluded.
Reading beyond the EOF marker caused an S001 abend in job 582, skipping
later steps. Job 583 ran those steps separately. The local
[overread test](../cases/repeat-eof.sim) expects a VM range error.

## Printer controls

Run `make printers` to compare 16 PRINTFILE cases with TK5R Release 12
jobs 577, 579 and 580 from 25 December 2026. Generate a combined deck
with `sh tests/ibm/deck.sh "$JOBNAME" printers >build/printers.jcl`.
The [reference](printers/release12.txt) uses a slash between output
lines, source case for text literals and the IBM diagnostic category
for status 8. The comparison checks the program's SYSOUT values and
diagnostics. Local file tests separately check printer output bytes.

Fourteen cases match. Both `closedline` and `state` report the same
difference. IBM returned 256 for LINE before OPEN. The local runtime
returns zero and checks all subsequent LINE and POS readings against IBM.

The [manual probes](printers/manual/) are outside the combined deck.
Release 12 rejected PAGE and Boolean OPEN at compile time. Both are
local extensions. In job 578 OPEN(NOTEXT) reached the following output
before a protection error. The local runtime rejects the empty image
immediately. Jobs 577 and 578 also encountered S605 during steps that
left a printer open. The successful follow-up cases explicitly close it.

## File enquiries and printer defaults

TK5R Release 12 jobs 574–576 ran the [file cases](../enquiries/files/manifest.txt)
on 25 December 2026. All 18 compiled successfully. The manifest lists
the case, guide section and expected execution status. Status 8 denotes
ZYQ077. The local diagnostic omits the IBM system listing and line number.

Job 574 covered explicit system files, unbound references, an unopened
printer, a closed DIRECTFILE, the SYSOUT page length and a blank name.
Job 575 measured the named printer across OPEN, LINESPERPAGE, CLOSE and
reopening. It also checked invalid file arguments. Job 576 isolated the
failure of a zero-length filename during construction.

Run `make enquiries` for the local checks. Generate a combined deck with
`sh tests/ibm/deck.sh "$JOBNAME" files >build/files.jcl`.

## BITS

TK5R Release 12 jobs 572 and 573 ran [freebits](../enquiries/freebits.sim)
and [bitsizes](../enquiries/bitsizes.sim) on 25 December 2026. Both
programs started with 6,091,328 free bits and returned 0000. The runtime
reported ten and eight storage collections respectively. A minimal
program in job 573 started with 6,124,352 free bits. The local default
uses the starting value from the two allocation probes.

Run `make enquiries` to compare the changes in free space and test a
local 64-byte budget. Generate a combined IBM job with
`sh tests/ibm/deck.sh "$JOBNAME" bits >build/bits.jcl`.

## SETTIME

TK5R Release 12 jobs 568 and 569 ran the six [timer cases](../enquiries/settime.txt)
on 25 December 2026. All six GO steps returned 0000. Job 568 printed
EXPIRED, STARTED and EXPIRED. Job 569 printed UNWOUND, EXPIRED and
EXPIRED. These cases cover label transfer, termination, replacement,
procedure unwinding and the distinction between declaration blocks
and compound statements. Each loop has a finite upper bound.

Run `make enquiries` for the local checks. Generate a combined deck
with `sh tests/ibm/deck.sh "$JOBNAME" settime >build/settime.jcl`.

## Binary array records

TK5R Release 12 jobs 563 and 564 ran on 25 December 2026. Both returned
0000. Each probe prints the position after PUT and the decimal RANK of
each occupied byte before OUTIMAGE. Regenerate the jobs from the repository
root with

```sh
sh tests/ibm/binary/deck.sh "$JOBNAME" arrays >build/arrays.jcl
sh tests/ibm/binary/deck.sh "$JOBNAME" ranks >build/ranks.jcl
```

Job 563 produced six non-text array allocations of 56, 40, 40, 48, 32
and 32 bytes, followed by three text bytes and a separate scalar control.
The [80-byte fixture](../cases/binary-array.arrays.out.bin) uses the seven
array dumps, converts AB and XYZ from EBCDIC to Latin-1 and fills unused
record space with ASCII blanks. Job 564 produced allocations of 88, 72,
88 and 48 bytes for ranks 3, 4, 5 and 1. The [120-byte fixture](../cases/binary-rank.ranks.out.bin)
preserves these bytes and adds ASCII blank padding. Run `make cases`
to check the local output against both fixtures.

### Mixed CP037 records

TK5R Release 12 job 570 ran [mixed.sim](binary/mixed.sim) on
25 December 2026. PUT started at position 2 and left the image at
position 57. The [local fixture](../cases/binary-037.BIN.out.bin)
contains the 56 bytes reported by RANK followed by 24 EBCDIC blanks
to fill the 80-byte record. Byte 23 is 137 (lowercase i), even though
the JES2 listing shows uppercase output. GET read back the values and
the job returned 0000.

Generate the job with
`sh tests/ibm/binary/deck.sh "$JOBNAME" mixed >build/mixed.jcl`.
Run `make cases` to check the record in all three arithmetic modes
and to test every octet through a CP037 DIRECTFILE.

### Reading a different array descriptor

TK5R jobs 565–567 used a six-element INTEGER array with bounds
`(1:2,1:3)`. To generate the same SIMCG tests, run

```sh
sh tests/ibm/binary/get.sh "$JOBNAME" declared >build/declared.jcl
sh tests/ibm/binary/get.sh "$JOBNAME" source >build/source.jcl
sh tests/ibm/binary/get.sh "$JOBNAME" alias >build/alias.jcl
```

| Job | Observation |
| --- | --- |
| 565 | GET rejected a different rank, type or padded allocation with ZYQ077. It accepted five elements in the same 56 bytes. Receivers with shifted bounds and reshaped dimensions reached position 57, then failed when indexed using their declared bounds. |
| 566 | All three receivers returned `11 21 12 22 13 23` using the source subscripts and ended with code 0000. |
| 567 | Both `(3,1)` and `(-1,3)` returned 12. Both positions map to the same linear index as `(1,2)`. |

The [local GET test](../cases/binary-get.sim) combines the five-element
receiver with both alias reads. It runs in native and IBM 370 modes.

## Pet store application

[Pet store](../../examples/petstore.sim) is an original deterministic
SIMULATION program. Eight buyers share one checkout. WAIT puts each
waiting process into a SIMSET FIFO queue. At checkout the buyer either
pays for the entire order or leaves without buying. The next buyer is
removed from the queue and activated after the current process.

The [19-line reference](petstore.txt) comes from TK5R job 538 on
24 December 2026. Release 12.00 reported no diagnostics. SIM and GO
both returned 0000. At minute 4 the fourth arrival precedes the first
checkout completion, making the peak queue three. A delivery at minute
10 allows customer 5 to buy four packs of flakes at minute 11.
The inventory check is nine packs of flakes at 325 cents and three
packs of seed at 480 cents, totalling 4365 cents. Five buyers completed
purchases and three left without buying. Their combined wait was 14 minutes.

Run `make petstore` to check the entire trace locally. To repeat the
mainframe run, supply the job name and select its CRXPETS PDF in JES2.

```sh
mkdir -p build
sh tests/ibm/petstore.sh "$JOBNAME" >build/petstore.jcl
sub build/petstore.jcl
make petimport PDF="$PDF"
diff -u tests/ibm/petstore.txt build/petstore.ibm
```

The importer checks both step codes and the runtime footer. It extracts
one report page using the v1403 margins and preserves field spacing.
The comparison uses uppercase text, integer minutes and prices in cents
to make scheduling and stock changes reproducible across platforms.

## First observations

* 10 outputs matched exactly. Both compilers rejected prefix-cycle and
  object-equality. Negative BLANKS failed at runtime on both systems,
  with IBM reporting ZYQ077 (decimal data) and cREXX OUT_OF_RANGE.
* The IBM listing and output showed uppercase OK for text-identity, empty,
  links and next. The local programs print lowercase ok.
* IBM reported SIM306 at IS in the virtual profile and SIM309 in the
  text-order test. Both compile and run locally.
* IBM diagnosed the Boolean assignment to an integer with SIM703 and
  allowed GO with compiler RC 4. The local compiler rejects it.

## Two counters sharing one scale

[Pet rush](../../examples/petrush.sim) schedules 20 arrivals before the
simulation starts. Each customer draws an interarrival time of 0–3 minutes,
a patience limit of 2–7 minutes and a purchase of 1–6 kg. The integer
generator starts at 37 and multiplies by 75 modulo 65537 for each draw.
The same draws reach all three arithmetic modes and the IBM compiler.

An arrival finding both counters busy joins a FIFO queue and schedules a
timeout with HOLD. A free counter transfers its number to the first buyer
and uses REACTIVATE to replace that timeout. Buyers who time out remove
themselves. Both counters stay occupied while waiting for the scale,
which has its own FIFO queue. At minute 25 customer 15 leaves before
customer 11 finishes payment at the same simulated time.

[Job 539](petrush.txt) compiled without diagnostics on TK5R on 24 December
2026. SIM and GO both returned 0000. The counters served 8 and 7 customers,
and 5 left. Selling 57 kg at 175 cents per kg produced 9975 cents.
The 42 minutes of checkout waiting include the five abandoned visits.
Waiting for the scale added another 6 minutes. Both queues ended empty.

Run `make petrush` for an offline comparison. To repeat the IBM run,
select the CRXRUSH PDF after submission.

```sh
mkdir -p build
sh tests/ibm/petstore.sh "$JOBNAME" petrush >build/petrush.jcl
sub build/petrush.jcl
make rushimport PDF="$PDF"
diff -u tests/ibm/petrush.txt build/petrush.ibm
```

## Follow-up experiments

`make ibmprobes` compares 29 programs with [job 536](probes/release12.txt).
The first 23 records reproduce job 535 exactly. Jobs 533 and 534 were
preliminary runs. Use the original 20 conformance
tests to track the earlier differences independently.

`make ibmformat` checks all 16 numeric programs that produced IBM output.
Both targets fail on an ibm370 output mismatch for these cases, including
field padding. The two remaining numeric programs use the double ampersand
exponent that Release 12.00 rejects. Native mode has a 15-place OUTFIX limit,
so the 16-place assigned test checks for its range error separately.

* Both systems print 2 for `virtual: integer procedure score;` and
  `virtual: procedure score;` with a matching INTEGER implementation.
  The local compiler also accepts the explicit IS profile.
* All three variants using `t :- "A"` received SIM309 on the assignment
  line. With `t :- copy("A")`, comparison against NOTEXT, an empty text
  variable and a longer string each printed Y.
* After `i := 7; i := true`, IBM reported SIM703 and printed 1. The local
  compiler rejects this assignment. The IBM value is error recovery.
* The ranks of the three characters in `"aBc"` were 129, 194 and 131 on
  both systems. The JES2 PDF displayed ABC and rendered CHAR(129) as A.
  IEBGENER also printed the raw control card in uppercase. The observed
  case change is in the output path. These tests cannot distinguish spool
  processing from printer rendering. The comparison retains the raw case.
* See the [numeric comparisons](../../doc/floating-point.md#release-1200-programs)
  for the differences between arithmetic modes.

## Refreshing the fixture

Run from the repository root with a valid job name for the target system.
Only the sub command submits work. Select the returned CRXCBL listing in
iCloud JES2 and set PDF to its full path.

```sh
mkdir -p build
sh tests/ibm/deck.sh "$JOBNAME" >build/cbl.jcl
sub build/cbl.jcl
make jesimport PDF="$PDF"
diff -u tests/ibm/release12.txt build/ibm.txt
```

For the second deck append `probes` to the deck.sh command, select its
own PDF and compare with `tests/ibm/probes/release12.txt`.

Review the differences before replacing the fixture. The importer expects
Poppler pdftotext and this v1403 printer layout (6.84 points per column,
13 columns of margin). It supports the current single-line cases only.
Check the source revision and job number manually. Keep raw JES logs local.

The catalogued SIMCG procedure appends to a passed temporary LOADSET.
Each step overrides both SYSGO and SYSLIN with a unique object dataset.
Without these overrides the loader can execute the first program repeatedly,
as observed in discarded job 531.

## Control transfers, classes and card input

`make control` replays [job 552](control/release12.txt) locally. For the six
IBM compile failures it checks the first diagnostic code under
`--ibm-scope --ibm-labels`, then tests the extension with that option off. Runtime
failures compare the failure stage and check the local message. Successful
programs compare the output including spaces. The cards case uses three
records from [cards.in](control/cards.in).

### Switch elements as LABEL arguments

The original [switch case](control/switch.sim) prints XY on Release 12.
Both labels follow the call, so XY alone cannot distinguish a jump to the
first label from ordinary return. Job 550 added a fall-through marker and
tested different indices and label orders. Job 551 marked the procedure
entry (P), the statement after GOTO (R), the return site (F) and index
evaluation (I). Job 552 repeated the seven instrumented cases in the
combined deck. All 34 control outcomes match with the IBM options enabled.

| Case | Release 12 output | Observation |
|---|---|---|
| [Default LABEL](control/entry.sim) | PRF | The procedure continues past GOTO and returns |
| [Explicit NAME](control/named.sim) | PB | GOTO reaches label B |
| [Changed index](control/mutate.sim) | PRF | Changing the index in the procedure leaves fall-through unchanged |
| [Changed index with NAME](control/late.sim) | PC | GOTO uses the new index |
| [Index function](control/side.sim) | IPRF | Evaluation precedes procedure entry |
| [Index function with NAME](control/nameside.sim) | PIB | Evaluation occurs inside the procedure |
| [Out-of-range index](control/invalid.sim) | PRF | No bounds trap for default LABEL transmission on IBM |

`--ibm-labels` models the observed default transmission with an empty
label descriptor. Direct switch jumps and ordinary label arguments retain
their targets. The runner also checks the original default output Y and
the timing of explicit NAME arguments without IBM options.

Generate the deck with `sh tests/ibm/deck.sh "$JOBNAME" control >build/control.jcl`.
After submitting it and receiving the printer listing, run
`make jesimport PDF="$PDF"` and compare build/ibm.txt with control/release12.txt.

## Designational expressions

Run `make designators` to compare [22 programs](designators/manifest.txt)
against [Release 12 job 554](designators/release12.txt). This target also
runs under `make test` and `make differential`. To regenerate the deck,
use `sh tests/ibm/deck.sh "$JOBNAME" designators >build/designators.jcl`.
After submission, import the PDF with `make jesimport PDF="$PDF"` and
compare build/ibm.txt with designators/release12.txt.

* [Lazy evaluation](designators/lazy.sim) prints AIB. The first jump
  skips the index function. The second calls it once after the index changes.
* [Recursion](designators/recursive.sim) prints AB. Each invocation sees
  its own variable and label targets. [Forwarding](designators/relay.sim)
  passes a local switch to a procedure that jumps back to its caller.
* [Conditional transmission](designators/paramitem.sim) prints B even
  with `--ibm-labels`. A conditional selects the destination before the
  call. The fall-through behaviour applies to a bare switch actual.
* [Nested index function](designators/side.sim) is the one difference.
  IBM printed I and reported ZYQ077 PROTECTION at line 9 with GO RC 8.
  The local runtime evaluates the function once and continues safely.
  It prints IPRF with `--ibm-labels` and IPB with default options.

## Parameter lifetimes

`make lifetimes` compares [14 cases](lifetimes/manifest.txt) with
[Release 12 job 557](lifetimes/release12.txt). Both `make test` and
`make differential` include this group.

* Seven programs interleave two instances of a class. A procedure
  declared inside the class detaches twice. The output checks NAME
  variables and expressions, nested callbacks, ordinary and VALUE arrays,
  and forwarding through another procedure. The ordinary array reflects
  writes by the callee. The VALUE array leaves the caller's elements intact.
* The seven `post` cases declare a PROCESS subclass inside a procedure.
  Release 12 rejects this cross-level prefix with SIM505. The runner
  checks that diagnostic with `--ibm-scope`, then compiles without it
  and compares the output with the local expectation after the vertical
  bar in the manifest. These successful executions test a cREXX extension.
  They have no IBM execution result.

The placement of DETACH matters. In exploratory job 556, moving the
procedures outside the class let both calls finish before RESUME and
produced ZYQ077 on IBM. The default dialect suspends the calling object. The IBM scope option now
reproduces the lexical behaviour. See the [runtime probes](#coroutines-and-sysin).

Generate the deck with `sh tests/ibm/deck.sh "$JOBNAME" lifetimes >build/lifetimes.jcl`.
After submission, run `make jesimport PDF="$PDF"` and compare
build/ibm.txt with lifetimes/release12.txt.

## Coroutines and SYSIN

`make runtime` checks [job 558](runtime/release12.txt) with
`--ibm-scope --ibm-labels --mode ibm370 --cards --sysin-cards`.

* [Outer procedure](runtime/outer.sim) prints PQTM. With IBM scope rules,
  DETACH in this procedure has no enclosing class instance to suspend.
  The caller finishes before the main program prints M. Attempting to
  [resume that object](runtime/returned.sim) gives ZYQ077 on IBM and
  `Object is not detached` locally. The test compares the failure stage.
* [Local procedure](runtime/inner.sim) and [callback](runtime/callback.sim)
  both print PMQT. A procedure passed as an argument retains its receiver.
* Five card programs check initial position, shared IMAGE fields, the
  end-of-input marker, column 80 and numeric input across an empty card.

## Scheduling and random draws

`make dispatch` compares the [seven reports](dispatch/release12.txt)
from job 562. The [five-job simulation](dispatch/model.sim) adapts the
scheduling scenario in the Programmer's Guide dynamic profile example.
It prints the completion order and queue counts in place of the machine
storage dump. Both explicit and [implicit INTO](dispatch/implicit.sim)
produce the same report. With seed 5 the jobs finish in order 5, 1, 3, 4, 2.

Release 12 uses two signed coordinates for the rejection step in NORMAL.
The printed algorithm in the guide transforms only the first coordinate.
The IBM arithmetic mode now follows the observed sequence. It retains
a signed 32-bit seed and forms XI from the upper 24 bits. The [positive](dispatch/xi.sim)
and [negative](dispatch/anti.sim) UNIFORM streams and [RANDINT](dispatch/integers.sim)
values and seeds match. For [NORMAL with seed 1](dispatch/one.sim)
the second result is 0.285197 here and 0.285196 on IBM. The test reports
that difference and verifies every remaining digit, including the seeds.

Generate either comparison deck using
`sh tests/ibm/deck.sh "$JOBNAME" runtime >build/runtime.jcl` or
`sh tests/ibm/deck.sh "$JOBNAME" dispatch >build/dispatch.jcl`.
After submission, import the printer PDF with `make jesimport PDF="$PDF"`
and compare build/ibm.txt with the corresponding release12.txt.

## Appendix I

`make appendix` tests the [original deck](../../doc/programming_guide_360/jcl/appendix-i.jcl)
both by extracting the source and 18 input cards independently and by
passing the complete deck to simc in IBM mode. Override the default with
`make appendix INDEX_DECK=/path/to/appendix-i.jcl`. The test compiles
the original source in card mode with IBM scope checks and ibm370
arithmetic. It compares all 14 output lines against the [report](appendix-i.txt)
from archived job 529, preserving spacing. The standard suite also tests source and data separation, inherited input,
column 73 and duplicate source sections in [instream.sh](instream.sh).
