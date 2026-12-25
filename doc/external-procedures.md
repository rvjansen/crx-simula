# Optional 360/370 SIMULA procedures

The reference is the Norwegian Computing Center's [External Procedure
Library](External_Procedure_Library.pdf), publication S.56.0, 1 November
1973, including the SETCC addendum. Page numbers below refer to the
printed guide.

Use explicit declarations in a block, as in [the assembly test](../tests/assembly.sim).

```simula
begin
    external assembly text procedure getid;
    external assembly integer procedure max;
    text s;
    s :- copy("  Part32,");
    outtext(getid(s));
    outint(max(3, 5, 2), 2);
    outimage
end
```

Alternatively, place a `%COPY OSSIMULA` card among the declarations, as
in [the card test](../tests/library.sim). The compiler installs the
supported names for that block. It generates RXAS directly. No external
assembler object or copy library is required.

| Guide | Supported calls | Behavior on cREXX |
| --- | --- | --- |
| 1, 5 | CLOCK, TIMEOFDAY | Local time since midnight in hundredths, or text in `hh:mm:ss.cc` format |
| 2 | CPUTIME | VM clock ticks since program entry, scaled to hundredths of a second using the host clock frequency |
| 3 | DATE | Local calendar date formatted as `25 DEC 2026` |
| 6 | TIMER | First call returns zero. Subsequent calls count 38,400 units per second using UTC time of day, with one midnight rollover |
| 8 | MAXSHORT, MAXINT | IBM limits of 32,767 and 2,147,483,647 |
| 8 | BITSININ, BITSINRE, BITSINSI, BITSINLR, BITSINRF, BITSINCH | IBM widths of 32, 32, 16, 64, 32 and 8 bits |
| 8 | SMALLREAL, SMALLONG, MAXREAL, MAXLONGR | Normalized hexadecimal floating-point limits, converted to the chosen arithmetic mode |
| 9 | ERROR | Declared library call prints ZYQ104 and a 16-character message, then exits with code 8. The default message is FORCED ERROR |
| 10–12 | FILENAME, LINECNT, MAXLOC | Named file's trailing-blank-stripped name, print page length or record count of an open DIRECTFILE |
| 13 | PARM | Reads successive fields from the user portion of an EXEC parameter string supplied via `SIMULA_PARM` |
| 16 | GETID | Reads a letter followed by letters or digits from a text cursor or SYSIN. Skips leading blanks, leaves the delimiter unread and returns NOTEXT on failure |
| 17 | MIN, MAX | One to 18 numeric arguments. An explicit declaration selects the result type. With no explicit type the result is real if any argument is real |
| Addition 1 | SETCC | Terminates with an integer status from 0 to 4095. The host shell may expose only the low eight bits |

For the guide's PARM example, run a compiled program with
`SIMULA_PARM='A,B=5,C==3' rxvm program.rxbin`. Four calls yield
`A`, `B`, `5` and `C=3`. Double a comma or equals sign to include it in
a field. Further calls yield NOTEXT. Supply only the user parameters.
The runtime does not parse JCL or SIMULA runtime control options.

## Remaining dependencies

- SETTIME requires timed execution services. TIMER cannot measure full
  days. CPUTIME inherits the host C library's clock semantics.
- BITS would need a free-storage model and a forced collection. The
  implemented width enquiries describe IBM storage, regardless of VM size.
- Binary GET/PUT, READINTO, WRITEOUT and general file arguments to GETID
  remain open. Use LINECNT without arguments for SYSOUT. Job 560 reported
  60 lines. Explicit SYSOUT arguments to LINECNT and FILENAME raised
  ZYQ077 on IBM. The compiler accepts LINECNT(SYSOUT) and rejects
  FILENAME(SYSOUT). MAXLOC(f) counts records, whereas f.maxloc is capacity.
- COPYTEXT is a register-level helper for assembler callers. CODE,
  HEXDUMP and DEBUG depend on mainframe machine state or memory layouts.
- EXTERNAL CLASS is a separate compilation facility. The corpus imports
  ARRAYLISTS, AVL and BIGNUM through it. Those classes are outside S.56.0.
