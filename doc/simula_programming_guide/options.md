# Chapter 12. Selecting Compiler and Runtime Options

*Simula 67 Programming Guide* · [Contents](README.md) · [Index](index.md)

An old job prints the right page totals but sorts customer codes in the wrong order. Changing every compatibility option at once might correct the order and alter the charges. Start by identifying the operation that differs. Keep a working command and change one selection at a time.

## Decide when a selection takes effect

| When | Selection |
| --- | --- |
| Reading source | `--source-encoding utf-8` (default) or `--source-encoding cp1047` selects the input encoding. `--cards` and `--cim` affect what reaches the parser and the names it sees. |
| Binding declarations | Each `--lib` adds a directory to the [member search path](members.md#search-several-libraries). `--ibm-scope` restricts certain declarations and accesses. |
| Generating operations | `--mode`, `--digits`, `--charset` and `--ibm-labels` affect the generated program. |
| Generating input support | `--sysin-cards` determines how SYSIN will present the data when the program runs. |
| Starting the program | Supply the input streams, environment and current directory. These can change between runs of the same bytecode. |

Select the compiler options again when recompiling. A runner cannot change an arithmetic instruction already in the bytecode. Relinking an assembly file cannot restore columns discarded during translation.

## Separate the two card readers

For a job containing control cards, see [Run a job deck directly](migration.md#run-a-job-deck-directly). Use `--cards` for a source deck with sequence numbers in columns 73 through 80. The driver takes at most the first 72 positions of each source line before translation. A short line stays short. Remove job control statements and decode the source to host text first. Expand tabs according to the original punching convention. A tab that appears to span several screen columns can move the apparent cut point.

Use `--sysin-cards` for data read by the program. SYSIN starts with length 80 and position 81. Each INIMAGE reads one host line, pads a short line with blanks or discards positions beyond 80. The end image starts with `/*` followed by blanks. These rules matter to a program that tests positions or reads fixed fields, even if a simple ININT gives the same number in both modes.

```sh
./simc --sysin-cards --run examples/guide/batch.sim \
    build/guide/cards.rxbin <build/guide/orders.dat
```

This run uses the ordinary source file and card data. It prints `Pages   7`. If the source also has sequence numbers, add `--cards`. If only the source came from cards, use `--cards` alone. The driver rejects `--cards` with `--relink` because the latter reads generated assembly.

Neither switch supplies the access method of a named file. For example, a fixed CP037 file needs the appropriate SETACCESS selection before OPEN. Check [the file interface](../io.md) when a record contains a length prefix, carriage control or binary data.

## Select the source dialect

By default letters in identifiers ignore case and the first twelve characters are significant. The identifiers `CustomerCodeA` and `CustomerCodeB` both start with CustomerCode. Declaring both in one block produces a conflict. For portable source, put the distinguishing characters earlier. To retain long identifiers from a GNU Cim program, specify `--cim`.

CIM mode also permits an empty program and a dollar sign inside a comment. In the default dialect a dollar sign can terminate the comment early, leaving the rest to be scanned as program text. Inspect the preceding comment when an error points at an apparently ordinary word. The switch is a collection of source conventions. Test the actual program before assuming compatibility with a particular Cim implementation.

When an external class or method has a long name, distinguish the cREXX export spelling from the local identifier. A short alias often avoids a change of dialect. See [Class names and aliases](sdk.md#choose-local-names).

## Choose arithmetic and precision

With `--mode native`, both REAL and LONG REAL use binary64. Operations use the VM's binary floating-point instructions. A decimal fraction such as 0.2 has no finite binary representation. Every addition can introduce another rounding error. An integer comparison on an independent pass counter can therefore give a different stopping point from a comparison on the accumulated real quantity.

With `--mode decimal`, the compiler generates decimal constants, storage and arithmetic instructions. `--digits n` selects the working precision for both real types. The default is 34 significant digits. Values from 1 through 1000 are accepted. Use separate arguments, for example `--mode decimal --digits 18`. Specifying digits with native or IBM arithmetic is an error.

Precision and field width serve different purposes. Dividing one by seven at seven significant digits and then requesting twenty printed places cannot recreate the discarded remainder. Raising precision also cannot supply extra digits to a constant already rounded by the author. Check the [arithmetic experiments](../floating-point.md) when choosing a precision for a production run.

With `--mode ibm370`, the compiler models IBM hexadecimal floating point. A REAL fraction has six hexadecimal digits and LONG REAL has fourteen. The compiler uses decimal operations and generated routines to reproduce hexadecimal scaling and rounding. An exponent step changes the scale by a factor of sixteen. The number of useful leading binary bits can therefore vary with the value. Treat this mode as experimental and compare critical intermediate results with a recorded run.

Repeat [Listing 9.1](diagnosis.md#isolate-an-arithmetic-difference) with the following commands after saving it as `steps.sim`.

```sh
./simc --run steps.sim build/guide/binary.rxbin
./simc --run --mode decimal --digits 34 steps.sim build/guide/dec.rxbin
./simc --run --mode ibm370 steps.sim build/guide/hex.rxbin
```

The three counts are 27, 28 and 27. Equality of the first and third counts establishes only that both loops stop on the same pass. To compare the arithmetic, print the control variable immediately before and after the last addition.

## Select a character order

**Listing 12.1 — [selection.sim](../../examples/guide/selection.sim)**

```simula
begin
    outint(rank('A'),4);
    if 'A' < '0' then outtext(" letters first")
                 else outtext(" digits first");
    outimage
end
```

```sh
src=examples/guide/selection.sim
./simc --run "$src" build/guide/u.rxbin
./simc --run --mode ibm370 "$src" build/guide/e.rxbin
./simc --run --mode ibm370 --cim "$src" build/guide/c.rxbin
./simc --run --charset ebcdic "$src" build/guide/r.rxbin
```

| Selection | Rank of A and result |
| --- | --- |
| Default | 65, digits first |
| IBM arithmetic | 193, letters first |
| IBM arithmetic with CIM | 65, digits first |
| Native arithmetic with explicit EBCDIC | 193, letters first |

The default is Unicode except when IBM arithmetic is selected without CIM. An explicit `--charset unicode` or `--charset ebcdic` overrides the default in either order. To investigate a numerical difference in isolation, hold the character order fixed across both translations.

The selection affects CHAR, RANK and CHARACTER comparisons. It does not transcode the source, convert a data file or change the ordering of whole TEXT values. A sort written with character subscripts and a map maintained by an SDK method may use different comparison rules. Test letters, digits and punctuation from the real key set.

## Reproduce IBM control transfers

Use `--ibm-scope` when checking programs against the IBM rules for prefixes and remote access. The compiler can issue SIM505 for a prefix declared at another block level and SIM531 for remote access to a class containing local classes. The option also selects the lexical class for DETACH. If a method calls a procedure which detaches, identify the class surrounding the declaration as well as the object making the call. Recheck the sequence of output on each side of the transfer.

Use `--ibm-labels` for the Release 12 behaviour of a bare switch element supplied as a default LABEL argument. In the [recorded example](migration.md#compare-a-recorded-transfer) the ordinary call prints Y. The compatibility call evaluates the index and falls through the transfer, printing XY. Explicit NAME transmission evaluates the switch element on use. A simple branch to a local label will not exercise this difference.

A job requiring all four IBM conventions might be translated as follows. Use this combination only after the individual trials.

```sh
./simc --cards --sysin-cards --ibm-scope --ibm-labels \
    --mode ibm370 --rxbin deck.sim build/guide/deck.rxbin
```

## Supply the execution environment

The following settings are read by generated support routines. Set them in the process starting the runner or executable. With `--run` the child inherits the environment. With a saved program you can change a setting without translating again.

| Setting | Operating consequence |
| --- | --- |
| `SIMULA_GC_STATS=1` | Add the final storage report to standard output. Keep it out of a production file that is read as data. |
| `SIMULA_STORAGE_BYTES=n` | Set the accounting budget for BITS to 0 through 268435455 bytes. Reaching zero does not prevent further allocations. |
| `SIMULA_HOST_LINES=1` | Use physical line lengths and lookahead for plain named INFILE input. SYSIN and fixed records retain their own rules. |
| `SIMULA_PARM` | Supply the user parameter string for the optional PARM operation. |

For a program using PARM, the shell assignment `SIMULA_PARM='A,B=5,C==3'` before the runner command supplies four successive fields, A, B, 5 and C=3. A doubled delimiter supplies one literal delimiter. Further calls yield NOTEXT. See [External procedures](../external-procedures.md) for the declaration and related operations. An extra word after the output filename on a simc command is an excess operand.

When investigating a failed job, record the working directory as well as the library directory. The working directory determines relative host paths. The library selection `--lib` controls [Simula members](members.md) and [application cREXX classes](sdk.md#use-a-newly-exported-numeric-class). It does not redirect data files opened by the running application.

---

[Previous](driver.md) · [Contents](README.md) · [Next — Chapter 13. Building and Using Simula Class Libraries](members.md)
