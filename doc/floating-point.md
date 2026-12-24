# Floating-point compatibility

**Recommendation.** Keep the current binary64 implementation as the
portable default. For exercises that expect exact decimal steps, offer
an optional decimal mode using cREXX's default decimal engine at 34
significant digits. For faithful IBM 360/370 behavior, prioritize a
separate hexadecimal floating-point (HFP) implementation. Neither proposed
mode is currently a compiler option.

## Measurements

These results use cREXX 1.0.0-beta.3+local.g309f8b0562d8 on macOS arm64
and SDL Hercules 4.9.0.11499 in System/370 mode. Reproduce with

```sh
python3 tests/precision.py
python3 tests/precision.py --hercules
```

The first command requires rxas and rxvm. It discovers optional decimal
providers beside rxvm and runs an exact rational model of the HFP additions.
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

The compiler currently maps both REAL and LONG REAL to F and generates
binary operations such as FADD. Changing the decimal provider or setting
NUMERIC DIGITS to 7, 18, 34 or 80 did not change the binary loop count.
A decimal implementation must emit decimal constants and D operations
and preserve decimal values through input, arrays, parameters, comparisons,
runtime helpers and formatting. A conversion after a binary calculation
cannot recover discarded information.

For D operations, the default engine and the explicit mc, dfp128 and
bcd370 providers matched Python Decimal for 1/7 at all four requested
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
The surviving SIMULA compiler's literal conversion, register scheduling,
temporary precision and library output routines still need validation
with compiled programs. Lamprecht's Appendix A also discusses differences
between machines. The mathematically inclusive 28-row sequence is useful
for teaching but is not a universal historical transcript.

For an IBM implementation, retain the two Simula types and literal
precisions through code generation. Use a sign, base-16 exponent and
integer fraction, with wide intermediate arithmetic for multiplication
and division. Implement the actual normalization, guard digits, range
checks and rounding or truncation for each operation. In particular,
short multiplication can produce a long result. Test encoded words
against Hercules, then compare full SIMULA listings and printed results
before making this the default. The probe models only normalized addition
and subtraction in the tested range.
