# Chapter 12. Extensions

*Simula 67 Language Reference* · [Contents](README.md) · [Index](index.md)

## Command-line arguments

crx-simula provides two predefined procedures for inspecting the arguments supplied when a program starts. These procedures extend Simula 67. Neither consumes input from SYSIN.

| Procedure | Result |
| --- | --- |
| `INTEGER PROCEDURE ARGCOUNT` | Number of program arguments, zero if none were supplied. |
| `TEXT PROCEDURE ARGUMENT(i)` | Text of the argument at integer position `i`, in the order supplied. |

The first argument has index 1. The program name, compiler options and argument separator are excluded. An empty argument counts as one and yields text of length zero. Repeated calls may read the same position. An index outside `1 .. ARGCOUNT` raises `OUT_OF_RANGE`.

```simula
if argcount > 0 then begin
    outtext(argument(1));
    outimage
end
```

See [Passing program arguments](../simula_programming_guide/running.md#pass-command-line-arguments) for invocation examples.
