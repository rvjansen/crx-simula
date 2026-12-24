# Floating-point compatibility

Use `--mode native` (the default) for binary64, `--mode decimal` for
exercises that need exact decimal steps, and `--mode ibm370` to investigate
historical precision effects. The compiler emits RXAS for the selected mode.
Run `make cases` to exercise the generated code
through rxas and rxvm. The same tests run under `make compat`.

## Measurements

These results use cREXX 1.0.0-beta.3+local.g309f8b0562d8 on macOS arm64
and SDL Hercules 4.9.0.11499 in System/370 mode. Reproduce with

```sh
make precision
make hercules
```

The first command requires rxas and rxvm. It discovers optional decimal
providers beside rxvm and runs an integer fixed-point model of the HFP additions.
The second also runs a standalone instruction sequence under Hercules
without a guest OS or disks. It checks every stored sum and both cancellation
results against the model. The probe uses temporary files and no book data.

For the [Lamprecht loop](lamprecht-compatibility.md), start at −3, add
0.2 repeatedly and compare with 2.4. The starting value is row one.
The table reports the difference between the 27th sum and the **stored**
bound, measured before formatting. Positive differences exclude the last
row. The last two columns measure the increment recovered after adding a
small quantity to a large one and then subtracting the original large value.

| Arithmetic | Rows | Difference | (2⁵³ + 1) − 2⁵³ | (2²⁰ + ¼) − 2²⁰ |
| --- | ---: | ---: | ---: | ---: |
| cREXX binary64 | 27 | +8.882e−16 | 0 | 0.25 |
| IEEE binary32 model | 27 | +4.768e−7 | 0 | 0.25 |
| IBM HFP short, Hercules | 27 | +5.722e−6 | 0 | 0 |
| IBM HFP long, Hercules | 27 | +1.332e−15 | 1 | 0.25 |
| cREXX default decimal, 7 digits | 28 | 0 | 0 | 0 |
| cREXX default decimal, 18, 34 or 80 digits | 28 | 0 | 1 | 0.25 |

The binary64 result displays as 2.4 under ordinary VM formatting even
though the comparison excludes it. Matching the number of printed rows
does not establish matching arithmetic. Keep exact comparisons. A global
epsilon could change program branches, convergence and event ordering.

## What cREXX provides

Native mode maps both REAL and LONG REAL to F and generates binary
operations such as FADD. Decimal mode emits D constants and operations,
uses decimal storage and formats decimal digits directly. Select working
precision with `--digits 1` through `--digits 1000` (default 34). Precision
applies to both real types. OUTFIX accepts up to 1000 fractional places
and OUTREAL up to 1000 significant digits in both non-native modes.
Printing more digits cannot recover information lost during arithmetic.
Elementary functions still use finite constants and approximations.

For D operations, the default engine and the explicit mc, dfp128 and
bcd370 providers matched the rounded repeating decimal for 1/7 at all four requested
precisions. The installed dfp128 and bcd370 implementations promote wide
values to arbitrary precision. The db provider uses host long double
and returned only 15 fractional digits at requests of 18 or more on
this machine. The provider names refer to decimal implementations.
In particular, bcd370 uses packed decimal. Arbitrary precision still
requires a working precision and rounding for recurring fractions.
Thirty-four digits is a suggested starting point with headroom for
intermediate work. Seven already suffices for the particular decimal loop.

## What IBM compatibility requires

Appendix F of the IBM 360/370 SIMULA Programmer's Guide assigns REAL and
LONG REAL to single and double precision. The [IBM System/370 Principles
of Operation, chapter 9](https://www.bitsavers.org/pdf/ibm/370/princOps/GA22-7000-6_IBM_System_370_Principles_of_Operation_7th_ed_198003.pdf#page=171)
describes the six- and fourteen-hex-digit fractions, alignment guard
digit and instruction-specific results. Precision varies with the leading
hex digit. A fixed decimal digit count cannot reproduce these boundaries.

The test supplies explicit HFP constants. The 27th short sum was
`4126666C` against `41266666`. The long sum was `412666666666666C`
against `4126666666666666`. These are instruction-level measurements.
The Release 12.00 tests below cover literal conversion and selected output
fields. Register scheduling and temporary precision remain open.
Lamprecht's Appendix A also discusses differences
between machines. The mathematically inclusive 28-row sequence is useful
for teaching but is not a universal historical transcript.

## Scope of the IBM mode

The generated helpers use 200 decimal working digits to represent HFP
values. They normalize in powers of 16, round real literals to nearest,
align addition and subtraction with one hexadecimal guard digit and
truncate results toward zero. Multiplication and division truncate to
the expression precision. Mixed REAL and LONG REAL arithmetic uses long
precision after operand conversion. Underflow flushes to zero and
exponent overflow triggers a VM range error.

The end-to-end tests compare all 28 sums and both cancellation results
at each precision with the same fixed-point reference used in the Hercules
test. This check covers normalized addition and subtraction for those
operands. IBM instructions can retain a long product from short
multiplication. The compiler does not model register scheduling, all
instruction-specific intermediate precisions, condition codes, traps
or the IBM mathematical and printing libraries. The decimal provider
must support the working precision. Avoid the host `db` provider here.

## Release 12.00 programs

Run `make ibmprobes` for the [programs](../tests/ibm/probes) and
[printer results](../tests/ibm/probes/release12.txt) from MVS job 536.
Each pair below gives REAL followed by LONG REAL. The table omits field
padding. The comparison checks it.

| Probe | Release 12.00 | native | ibm370 | decimal |
|---|---|---|---|---|
| Cancellation at 2²⁰ | 0.00, 0.25 | 0.25, 0.25 | 0.00, 0.25 | 0.25, 0.25 |
| Loop rows with decimal literals | 27, 27 | 27, 27 | 27, 27 | 28, 28 |
| 27 additions from −3 | 2.4000053, 2.400000000000000 | 2.4000000, 2.400000000000001 | 2.4000053, 2.400000000000000 | 2.4000000, 2.400000000000000 |

Release 12.00 rejected the double ampersand exponent with SIM103.
The table uses loop-long and sum-long, which spell out decimal places.
In ibm370 mode the compiler keeps the spelling of a decimal literal until
the operation or destination determines its precision. Direct OUTFIX of
0.2 with ten fractional places prints 0.2000000000 on both systems.
Storing it in REAL first produces 0.1999999881. The accumulate test
also scales the difference between the long sum and 2.4 by a billion.
Both systems print 0.00000133, revealing the residual hidden by formatting.

All three modes matched the fixed and scientific field examples and the
values just above and below halfway. At one decimal place IBM printed
1.2, −1.2 and 1.7 for 1.25, −1.25 and 1.75. IBM mode matches those results.
Native and decimal modes print 1.3, −1.3 and 1.8. At zero decimal places
all systems rounded 2.5 to 3.

The IBM fixed editor models ZYQPUTFI by adding a half unit in long
hexadecimal arithmetic before extracting digits for 1 to 15 places.
The reduced precision of this addition affects ties. Scientific output
models the truncated reciprocal used by ZYQSCALE when scaling values such
as 12.5. The routines approximate the original scaling and packing steps.
Requests beyond 15 fractional places use the extended decimal editor.
`make ibmformat` checks the 16 successful numeric programs byte for byte
against the extracted printer fields.
