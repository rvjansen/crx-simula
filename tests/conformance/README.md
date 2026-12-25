# Common Base Language checks

Run `make conformance` from the repository root with cREXX and GNU
`timeout` or `gtimeout` on PATH. The [cREXX runner](../check.crexx)
builds each program in a private directory. It stops at the first failure
and prints the case name and PDF page.

The [manifest](manifest.txt) records expected behaviour derived from the
[1970 Common Base Language](../../doc/91ni00345.pdf). Page numbers start
at 1 on the PDF cover. These are focused examples of individual rules.
They do not measure complete section coverage or establish IBM compatibility.

| PDF pages | Rules exercised |
|---|---|
| 25–28 | Self-prefix rejection, INNER order and replacement of a virtual procedure |
| 45–46 | IS versus IN, text prefix ordering, object and text identity, invalid object comparison |
| 50, 62, 68 | Assignment types, INSPECT selection and NAME re-evaluation |
| 75–76 | RESUME after DETACH and a jump to the enclosing recursive invocation |
| 81 | PUTCHAR advances the cursor, BLANKS at zero and below zero |
| 100 | Output field width and placement |
| 119 | SIMSET insertion and removal with neighbour updates |
| 127, 130 | NEXTEV and BEFORE/AFTER ordering at equal event times |

## Adding a case

Add a short, self-contained `.sim` program and one manifest line in the
form `stem page outcome expectation`. Use one space between fields.
Derive the expectation from the rule before running the compiler.

* `run` requires successful compilation, assembly and execution. The
  expectation is one exact output line with an implicit final newline.
  Keep significant padding inside visible delimiters as in `width.sim`.
* `reject` requires compiler exit 1 and the specified diagnostic fragment.
* `trap` requires successful compilation and assembly, then cREXX VM
  exit 8 with the specified signal on stderr and empty stdout.

Diagnostic wording and exit codes are local conventions. The specification
determines which programs are invalid and when a runtime error is required.

The 64 checks include the original 20 cases and 19 annotated rows from the
[control manifest](../ibm/control/manifest.txt). These exercise recursive
suspension, label lifetimes, local prefixes, NAME indexing and TEXT
transmission. A `runtime` row requires exit 1 and the specified message.
Rows with just a name and a page are IBM probes only. Pages identify
related language topics. The separate Release 12 records supply the
observed IBM results for all 34 control rows.

The runner also reads 12 [designational expression cases](../ibm/designators/manifest.txt)
and seven [parameter lifetime cases](../ibm/lifetimes/manifest.txt).
They check conditional and nested targets, lazy selection, forwarding,
and how local state survives suspension. Rows marked `extension`
exercise the default dialect under `make lifetimes` and are excluded
from the language checks.

The six [additional cases](extended/manifest.txt) test a recursive jump
through two attached objects on repeated invocations, a jump to a
suspended caller, and virtual dispatch through a local prefix with a
NAME parameter across two calls. Three also check single-statement class
bodies, including prefix order, DETACH and missing separators. These cases have no IBM transcript.
