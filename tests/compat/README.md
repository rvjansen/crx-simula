# Simula compatibility corpus

The 109 files in `sources/` are verbatim copies of the supplied
`~/test/simula/*.simula` collection. Editor backups and compiled JARs
are excluded. The collection includes fragments, alternate dialects and
programs with their own attribution. Preserve the originals and their
notices. No independent license or provenance review has been performed.

The [excluded file](excluded/array-length-2.simula) contains the Lisp-style
expression `(length ["apple" "orange"])`. It is preserved outside the
baseline. [The Simula version](sources/array-length-1.simula) remains in both suites.

Run `make compat` with cREXX and GNU timeout on PATH. The [cREXX
runner](../check.crexx) writes `build/compatibility.tsv`. Compare it with the
[initial baseline](baseline.tsv) using
`diff -u tests/compat/baseline.tsv build/compatibility.tsv`.

Each file goes through the compiler without card truncation or rewriting.
The runner builds class images for three library sources and assembles
successful client translations in a temporary directory.
Only programs listed in the expected output table run. Compilation of each original has a
ten-second timeout. A compilation regression in that table, wrong output,
unexpected compiler failure, timeout or assembler failure fails the suite.

For these 109 sources the initial run produced 11 exact output matches and 98 compiler
diagnostics. The report records the first diagnostic per rejected source.
This measures coverage of the supplied collection, not conformance to
the IBM compiler. Expected outputs come from reading the examples.
Newly accepted files appear as `assembled` until reviewed and added to
the output checks. Keep the initial baseline for historical comparison.

## GNU Cim baseline

Run `make cim-corpus` to regenerate `build/cim-compatibility.tsv`.
`make verify` compares it with [cim.tsv](cim.tsv). The [initial results](baseline.tsv) cover the same 109 files.

- The 100 unchanged builds include six modules. Fibonacci, ROT13 and
  quicksort are procedure declarations and use `--module`.
- Seven rows marked `wrapped` preserve the fragment text. The hash-key
  examples use the LISTVAL and HASHKEY modules and a test driver with
  DEBUG disabled. The exponentiation and two string examples need a
  block. Perfect numbers needs a loop index and a driver. Program
  termination needs a Boolean flag and an unreachable output check.
- Two rows marked `corrected` use temporary copies. The rain example
  needs separators, a consistent array parameter and the index I in
  place of 1. In the set example the third virtual declaration names
  REPR but specifies CLONE. The test changes that declaration to CLONE
  and checks all [twelve set results](set.txt).

## Current results

The [current report](current.tsv) retains the original filenames. On the
local cREXX VM, 74 originals match the expected output, three compile as
library modules, 21 are rejected and eleven have narrower checks.
Stored reference results check the full
event traces for the village, dining philosophers and coroutine sieve.
These checks use VM arithmetic and do not establish bit-for-bit agreement
with IBM floating point.

- `anagrams-deranged-anagrams` runs with a four-word dictionary padded
  to the 132-character records requested by its INTEXT calls.
- `prime-decomposition` assembles with the BIGNUM module. The smoke suite
  checks the factors of 12 and 1957 in a build copy with smaller inputs.
- `runtime-evaluation-in-an-environment` assumes ASCII CHAR(32) is a space.
  The original produces a checked diagnostic. A build copy with a space
  literal verifies that separate environments compute 2^5 − 2^3 = 24.
- `avl-tree-1`, `brace-expansion-1` and `pi-1` build the AVL, ARRAYLISTS
  and BIGNUM [class images](../../doc/modules.md). The AVL and brace
  expansion clients have output checks. The unmodified `pi-2` generates
  digits indefinitely, so the smoke suite checks a build copy that stops
  after the first 40 digits.
- `tokenize-a-string` stores SUB views in an object’s text array.
  `determine-if-a-string-is-numeric` reads the last character of a SUB
  view. Its output fixture uses `<U+008D>` for the character produced
  by CHAR(9) under CP037.
- `conways-game-of-life` checks five generations of a blinker and 30
  generations of a glider, with dead cells outside each grid.
- In `array-concatenation` the comment before the second copy loop extends
  to the semicolon after its assignment. The original leaves four elements
  zero. The smoke suite also terminates that comment in a build copy and
  checks that the four elements become 0, 5, 10 and 15.
- `ordered-words` runs twice over a four-word test dictionary and prints
  both longest ordered words.
- The unmodified `mandelbrot-set` assembles. Its escape condition can
  recurse indefinitely. Run the corrected card program described below.
- `24-game` and `24-game-solve` assemble. Both use ASCII CHAR(32) as a
  space. The smoke suite substitutes a space literal in a build copy of
  the solver and checks all 168 solutions for input `6 6 6 6`. The count
  includes 24 permutations of the four positions.
- `15-puzzle-game` assembles. Its interactive move sequence is untested.
- `average-loop-length` assembles. The full run requests 20 million trials
  and is excluded from the timed output checks.
- `safe-primes-and-unsafe-primes` assembles. Its sieve requests 10,000,001
  elements, exceeding the current ten-million-element runtime limit.

- `string-length-2` passes with punctuation whose EBCDIC ranks are below
  128. Its UTF-8 byte algorithm cannot generally use IBM RANK values.
- `count-in-octal` assembles. Its full loop would print 2,147,483,647
  records, so the adapted test exercises values 0 through 64.

Comparisons use exact text after newline normalization, including spaces.
The [reference data](reference.txt) cover arithmetic, calendars, search,
sorting, matrix and random examples. Seeded tests use the documented
360/370 multiplier and the power-of-two modulus. The zero seed convention
is a local choice. The report does not establish identical IBM behavior.

## Card-format variants

The [adapted directory](adapted/) contains separate runnable versions.
The suite checks a 72-byte limit and pads each line to 72 columns.
All 20 variants have expected outputs. Three also pass as original
programs, so these counts overlap.

- [Mandelbrot](adapted/mandelbrot-set.simula) groups the stopping test
  and recursive call inside the radius check. Under the
  [Simula precedence rules](https://portablesimula.github.io/github.io/doc/SimulaStandard86/chap_3.htm),
  AND THEN binds more tightly than OR ELSE. In the original expression
  an escaped point therefore takes the recursive branch even at zero
  remaining iterations. The corrected test keeps the original depth of
  100 and compares the entire 32 × 24 PGM with an iterative reference.
  The [800 × 600 example](../../examples/mandelbrot.sim) uses scalar
  coordinates to avoid allocating complex objects at each iteration.
- `dogs` terminates two comments which otherwise hide the VIRTUAL clause.
  Both the original base method and the corrected override are tested.
- `binary-search` shortens an identifier to avoid a 12-character collision.
  `sum-multiples-of-3-and-5` supplies the missing statement separator
  and shortens a procedure name. `zeckendorf-number-representation`
  removes dollar signs from comments because they act as separators.
- `rain` repairs punctuation, a formal parameter mismatch and digit/letter
  transcription errors. `perfect-numbers` declares the loop index.
- Both Roman numeral variants move declarations before use. The unchanged
  originals now test forward references.
- `rot-13` indexes an explicit alphabet since EBCDIC letters have gaps.
  `count-in-octal` uses a finite test bound.
- The three comment examples, expression and string examples, Fibonacci,
  quicksort and program termination include enclosing blocks or drivers.
  These test the supplied fragments in a complete program.
