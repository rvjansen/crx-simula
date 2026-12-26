# Chapter 9. Problem Determination and Storage

*Simula 67 Programming Guide* · [Contents](README.md) · [Index](index.md)

## Determine which step failed

Run each step separately when a combined command gives too little information. With a matching SDK, use this known program first.

```sh
./simc examples/recursive.sim build/trace.rxas
rxas build/trace
rxvm build/trace.rxbin
```

The expected result is `5040/7`. The two fields give the factorial and the number of procedure entries. If this succeeds, substitute the failing source and retain its options. Preserve the first diagnostic and the source line preceding it.

| Observation | First check |
| --- | --- |
| A declaration ends unexpectedly | A missing separator, an unterminated comment or a name cut off in column 72 |
| Two declarations are reported as duplicates | Case folding, twelve-character significance and imported names |
| A new class member cannot be found | The lowercase filename, `--lib` and the name after `=` |
| The assembler rejects an instruction | The assembler version and the runtime version. File objects need typed attribute instructions. |
| A procedure object is incompatible | Rebuild dependents with the same mode, interface and object version |
| A cREXX import fails | Presence of `rxdas`, matching classlib and the concrete result type import |
| Runtime reports an inactive label | The declaring invocation may already have returned |
| A file operation reports ZYQ077 | Check OPEN, access direction, position and end-of-file handling |
| Numeric output contains stars | Check the field width and the warning status |
| Part of a line is missing at a prompt | Issue BREAKOUT before asking for input |

## Isolate an arithmetic difference

Write the control variable and a separate integer pass number on each pass. Compare the first differing line. If the pass number changes before any reported quantity changes, print additional significant digits.

**Listing 9.1 — `steps.sim`**

```simula
begin
    real x;
    integer passes;
    passes := 0;
    for x := -3 step 0.2 until 2.4 do passes := passes+1;
    outint(passes,2); outimage
end
```

Run once with each selection, for example `./simc --mode decimal --run steps.sim build/steps.rxbin`. The counts for native, decimal and IBM modes are 27, 28 and 27 respectively. A change of representation affects the accumulated step and the final bound comparison. If the requirement is exactly 28 observations, count them explicitly.

## Read the storage report

```sh
./simc --rxbin tests/gcload.sim build/load.rxbin
SIMULA_GC_STATS=1 rxvm build/load.rxbin
```

The setting requests a final collection and writes statistics to standard output. Remove the setting before comparing application reports. Distinguish the total number of allocations from the number of slots acquired and the number of live objects. Many allocations with a stable slot count can indicate successful reuse.

If live storage grows, check long-lived HEAD objects, arrays of references, suspended processes and saved views of large text frames. An apparently small view can keep the complete frame accessible. Copy the characters into an independent frame if the original frame must be released. Then repeat the same workload.

The optional BITS enquiry estimates free bits under a model budget. `SIMULA_STORAGE_BYTES` changes that budget. It does not impose a host memory ceiling. See [Reading the counters](../storage.md#reading-the-counters).

## Record a reproducible case

Save the smallest source that exhibits the failure and the exact input, including final blanks and line endings. Include tool versions, options, environment settings, exit status and expected and actual output. For a historical comparison identify the original job, its compile and execution return codes and any diagnostic identifier. The [IBM comparison directory](../../tests/ibm/README.md) illustrates this practice.

---

[Previous](migration.md) · [Contents](README.md) · [Next — Chapter 10. Passing Control Between Objects](coroutines.md)
