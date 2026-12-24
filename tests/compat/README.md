# Simula compatibility corpus

The 110 files in `sources/` are verbatim copies of the supplied
`~/test/simula/*.simula` collection. Editor backups and compiled JARs
are excluded. The collection includes fragments, alternate dialects and
programs with their own attribution. Preserve the originals and their
notices. No independent license or provenance review has been performed.

Run `make compat` in the compiler workspace with Python 3 and cREXX on
PATH. With an existing `build/simula.rxbin`, the equivalent command is
`python3 tests/compat/run.py`. Compare the generated report with the
[initial baseline](baseline.tsv) using
`diff -u tests/compat/baseline.tsv build/compatibility.tsv`.

Each file goes through the compiler without card truncation or rewriting.
The runner assembles any successful translation in a temporary directory.
Only programs listed in the expected output table run. Each stage has a
ten-second timeout. A compilation regression in that table, wrong output,
unexpected compiler failure, timeout or assembler failure fails the suite.

The initial run produced 11 exact output matches and 99 compiler
diagnostics. The report records the first diagnostic per rejected source.
This measures coverage of the supplied collection, not conformance to
the IBM compiler. Expected outputs come from reading the examples.
Newly accepted files appear as `assembled` until reviewed and added to
the output checks. Keep the initial baseline for historical comparison.
