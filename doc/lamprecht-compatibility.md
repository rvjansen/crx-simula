# Compatibility with Lamprecht's Introduction to SIMULA 67

Günther Lamprecht, second edition, Vieweg, 1983. Page numbers below are
printed page numbers. The book covers several implementations. This
compiler targets the IBM 360/370 dialect and runs on the cREXX VM.

## What was checked

Two short polynomial examples were compiled from the local PDF after
correcting OCR errors in punctuation and digits. They were assembled
and executed in a temporary directory. No PDF, extracted text or book
program is needed for the repository tests.

- The opening example (p. 1) produced the expected value of −0.800000.
- The real STEP loop in chapter 3 (p. 12) produced 27 rows in native mode. It stopped
  at 2.2. Repeated addition of 0.2 put the next binary floating-point
  value just above 2.4. The compiler tests the actual value against the
  bound. The independent loop in [the mode tests](../tests/cases/loop27.sim)
  gives 28 rows in decimal mode and 27 at both IBM precisions.
  An integer loop counter with a separately calculated argument
  is preferable when the number of samples must be exact.

The rest of this review maps language features to independent tests
and compiler limitations. It does not claim that every listing or
exercise was transcribed or run.

| Chapters | Coverage and limits |
| --- | --- |
| 1–3 | Arithmetic, mixed numeric expressions, GOTO, conditional statements and list, WHILE and STEP loops. Logical precedence runs from NOT through AND, OR, IMP and EQV. Tests cover descending real steps, all implication and equivalence pairs and mixed priorities. |
| 4 | Dynamic bounds and multidimensional arrays work. The separate compatibility corpus now checks a matrix determinant and permanent. Array size and numeric ranges are VM-dependent. |
| 5–6 | INREAL reads signed decimal fields and exponents, including an implied mantissa. ININT, INIMAGE and LASTITEM share the input cursor. SYSOUT buffers records and supports cursor editing. Historical field and printer layout remain partially verified. |
| 7 | GETINT and GETREAL advance the text cursor without consuming the delimiter. DIGIT and LETTER recognize decimal digits and basic Latin letters. Numeric editing through SUB, GETFRAC and PUTFRAC are available. Text aliases still have limitations. |
| 8–9 | Procedures, recursion and scalar NAME are covered by the existing suite. Formal procedure arguments remain unsupported. The math checks cover the table on p. 70, with ABS preserving its argument type. MOD retains the compiler's IBM behavior. |
| 10–11 | Class initialization, inheritance, virtual methods, INSPECT and INNER have regression tests. Visibility of later overrides and separately compiled classes remains limited. |
| 12–14 | Nested suspension, SIMSET operations, event order and preemption have independent tests. The village and hospital simulations exercise shared resources and waiting. Full coroutine sequencing and the complete distribution library remain open. |
| 15 | Sequential character and byte copies are exercised by the Seven suite. The [I/O tests](../tests/cases/manifest.txt) exercise direct access, record positioning, printer files, fixed and variable records and CP037 conversion. |
| 16 | Selected NCC external assembly routines are implemented internally. General external class imports and linkage to arbitrary FORTRAN or assembler routines remain open. |

## Reproducing the checks

- `make test` runs [language probes](../tests/lamprecht.sim) and the existing compiler tests.
- `make compat` compares [numeric results](../tests/numeric.sim) against
  [reference values](../tests/cases/reference.txt) and runs the existing 110-source suite.
  The comparison uses 12 inputs and a tolerance of 0.000000051 for
  results printed to seven decimal places. It checks ordinary finite
  inputs, not accuracy near singularities or for very large arguments.
- `make seven` runs a separate [book suite](../tests/seven/README.md).
  Its download is unrelated to Lamprecht's book.
