# Seven Obscure Languages in Seven Weeks

Run `make seven` from the repository root with curl, unzip, sha256sum or shasum, GNU timeout and
cREXX on PATH. The target uses the Simula chapter of Dmitry Zinoviev's
[Seven Obscure Languages in Seven Weeks](https://pragprog.com/titles/dzseven/seven-obscure-languages-in-seven-weeks/).

On the first run the test downloads the [publisher's source archive](https://media.pragprog.com/titles/dzseven/code/dzseven-code.zip)
and verifies its SHA-256 digest against the October 2024 archive. For
offline use, place that zip at `build/dzseven.zip` before running the
target. The archive and extracted examples stay under the ignored
`build/` directory. The archive contains no separate redistribution
license. This suite is independent of `make test` and `make compat`.

The target preserves all 22 original files in `build/seven/originals/`.
Each program also gets a directory with its buildable source, RXAS and
RXBIN. For example, run the hospital simulation with

```sh
rxvm build/seven/hospital/hospital.rxbin
```

For file copying, run from the program's directory so the sample can
open its own source. It writes a .bak file there.

```sh
(cd build/seven/copybinfile && rxvm copybinfile.rxbin)
(cd build/seven/copytextfile && SIMULA_HOST_LINES=1 rxvm copytextfile.rxbin)
```

The original text-copy example tests ENDFILE before INIMAGE and copies
characters until MORE becomes false. The test runner sets
`SIMULA_HOST_LINES=1` for this example to preserve the input line lengths
and trailing blanks. See [sequential input](../../doc/io.md#sequential-files).

## Coverage

| Programs | Checks |
| --- | --- |
| hello, greet, copy, inspect, swap, prefixed, loop, fibonacci | Exact output including spaces and line endings after newline normalization |
| goto, switch | Short and long input, embedded blank and all three choices |
| circle, point2d-test, pets-1, pets-2 | Inheritance, method results, virtual dispatch and INSPECT |
| copybinfile, copytextfile | Exact source copies, empty files, all byte values or blank and padded text lines |
| nim | Alternating players, legal moves, match counts and loser |
| hospital, hospital-diag, counter | Summary and trace consistency, counter rows and fixed-seed regression values |

The compiler builds `build/seven/animal.smi` and `build/seven/point2d.smi`
separately. The four EXTERNAL CLASS clients compile unmodified with
`--lib build/seven`. The fixed-seed point test uses a separate temporary
image of the Point2d class. See the [module guide](../../doc/modules.md).

The five clock-seeded programs run first with the original clock expression
and again with seed 1 in a temporary source. The hospital and counter
baselines record cREXX results. The saved binaries retain CLOCKTIME.
The two hospital versions use different urgency probabilities. Their
discharge counters increment when an examination starts, so the diagnostic
test compares that count with the trace of patients taken for examination.
The counter example keeps generators alive across its ten runs.
