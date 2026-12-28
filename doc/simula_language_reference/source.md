# Chapter 1. Source Programs and Program Structure

*Simula 67 Language Reference* · [Contents](README.md) · [Index](index.md)

## Program

```text
{ external-declaration ; }... [ prefix ] BEGIN declarations statements END
```

A program enters the outer block once. A prefix supplies an enclosing environment. `SIMSET` introduces list handling and `SIMULATION` adds process scheduling. A program may also use a separately compiled program prefix. See [External declarations](modules.md).

A block groups declarations and statements. Declarations precede executable statements in that block. A compound statement groups statements between `BEGIN` and `END` wherever a single statement is required. A nested block can introduce local names. A nearer declaration normally hides an outer declaration of the same spelling.

```simula
begin
    integer total;
    total := 8;
    begin
        integer total;
        total := 3;
        outint(total,1)
    end;
    outint(total,1); outimage
end
```

The result is `38`. The two variables occupy separate storage. On leaving the inner block, the outer declaration again determines the meaning of `total`.

## Source records

Supply one physical source record per line. The default encoding is UTF-8 without a byte order mark. For EBCDIC code page 1047, use `--source-encoding cp1047`. Either X'15' or X'25' ends a line in CP1047. The compiler decodes the entire file before processing cards or job control statements.

For example, to compile and run a CP1047 source file with sequence numbers in columns 73 through 80, use

```sh
./simc --source-encoding cp1047 --cards --run sample.sim
```

The `--charset` option controls character operations in the running program. It does not select the source encoding.

A new line is white space between tokens. It does not terminate a statement. A semicolon separates statements. A dollar sign is also accepted as a separator. A separator immediately before `END` permits an empty final statement.

`--cards` retains columns 1 through 72 before scanning. Columns 73 onward may then contain sequence numbers. With `--mode ibm370`, the driver can extract source and in-stream data from a [job deck](../simula_programming_guide/migration.md#run-a-job-deck-directly). `--sysin-cards` concerns records read by the executing program.

## Identifiers

An identifier begins with a letter (A–Z or a–z). Subsequent characters may be letters, decimal digits (0–9) or underscores. These rules apply to both UTF-8 and EBCDIC CP1047 source files. Accented letters and other national characters are not permitted in identifiers.

The default scanner converts letters to upper case and retains the first twelve characters. `customerCodeA` and `customerCodeB` therefore designate the same name. `--cim` retains the suffix. Use consistent options when compiling related members.

## Comments

`COMMENT` or `!` begins a comment ending at the next separator. A percent sign introduces a line comment except for the library directive `%COPY OSSIMULA`. In CIM mode a dollar sign inside a comment does not terminate it. A name after `END` can serve as an end comment. Write the separator after the comment.

## Constants

| Form | Example | Interpretation |
| --- | --- | --- |
| Unsigned integer | `42` | Decimal digits |
| Real | `.25`, `2.5&-1` | An ampersand introduces a power of ten |
| Long real | `25&&-2` | Double ampersand selects the long form |
| Character | `'A'` | One character |
| Text | `"He said ""go"""` | Double a quotation mark within the string |
| Boolean | `TRUE`, `FALSE` | Truth values |
| Empty reference | `NONE`, `NOTEXT` | Object and text cases respectively |

A leading sign is an operator. In particular, distinguish the ampersand adjoining the digits of a real constant from the concatenation operator between text expressions.

## Execution

Each time a block or procedure runs, it has its own set of local variables. One such execution is called an **activation**. For example, if a procedure calls itself, the two calls have separate copies of each local variable.

A procedure declared inside a block can refer to the block’s local variables. An object of a class declared in the block can retain access to those variables after the block finishes. Once the block finishes, however, a `GO TO` can no longer transfer control to a label in that activation. See [Storage and limits](limits.md).

---

[Previous](history.md) · [Contents](README.md) · [Next — Chapter 2. Data, Assignment and Arrays](data.md)
