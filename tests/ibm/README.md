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
