# Running the checks

Use a recent cREXX toolchain on PATH. The [test driver](check.crexx)
uses Level B for inline VM file and integer operations. The compiler uses Level G
and the native packaging driver uses Level L. The shell launcher creates
and removes a private work directory. Install GNU coreutils for
`timeout` or `gtimeout`. The Make targets run from the project root.

## Test the distributable toolchain

The [native workflow](../.github/workflows/native.yml) pins cREXX SDK
archives from commit `227f77d70dd4e5400714bae68f41ade8345b358b`.
The Linux asset is a rolling snapshot. When refreshing the SDK, update
the asset IDs and SHA-256 values together and check the archive roots.
Use the full SDK only on the build machine. For example, from the
repository root on Apple Silicon, run

```sh
bash .github/scripts/native.sh /path/to/CREXX-sdk-macos-arm64 macos-arm64
```

The script builds the compiler, stages the base and forge packages in
`build/dist/` and tests them in a directory with spaces in its name.
It runs bytecode before adding forge, checks that failed builds preserve
the previous output, then builds and runs a standalone executable.
Both executions of `recursive.sim` must print `5040/7`.

## Regression targets

| Target | Coverage |
| --- | --- |
| `make verify` | Runs test, differential, compat, cim-corpus, cim-compat, seven and ibmprobes, then checks both 109-source reports against their baselines |
| `make test` | Compiler smoke tests and diagnostics |
| `make conformance` | 74 checks linked to Common Base Language topics |
| `make differential` | Offline comparison with IBM Release 12 listings, including reported differences |
| `make enquiries` | Date, numeric limits, storage widths and file enquiries |
| `make storage` | [Storage cases](storage.txt) for objects, TEXT, procedure activations, connected blocks and suspended processes |
| `make cases` | Numeric functions, arithmetic modes, compiler options and I/O |
| `make compat` | Cases plus the [original and adapted corpus](compat/README.md) |
| `make seven` | [Seven examples](seven/README.md), including two class libraries |
| `make precision` | Installed decimal providers and binary32 and HFP addition models |
| `make hercules` | Precision checks plus an installed SDL Hercules in System/370 mode |

## Editing fixtures

The [case manifest](cases/manifest.txt) lists the Simula source stem,
expected VM exit code, arithmetic mode and optional compiler arguments
or files. For example, `sequential 0 decimal in/data out/result` reads
`sequential.sim`, copies `sequential.data.in.bin` to the guest file
`data` and compares `result` with `sequential.result.out.bin` byte for byte.

Each suite's `reference.txt` stores the expected values from the previous
independent reference calculations. These are fixed regression fixtures.
The test runner never regenerates them from compiler output. When adding
a case, derive and review the expected result separately.

Each `@name` starts a value. Vertical bars enclose each line to preserve
spaces. A final `||` represents a final newline, and a single `||` on
its own represents empty output. Use `<CR>` for a literal carriage return.
An `input/` prefix provides standard input, and `card/` identifies an
adapted program. The numeric table uses a tolerance of 0.000000051.
The HFP word vectors are checked against both the cREXX integer model
and the optional Hercules instruction sequence.
