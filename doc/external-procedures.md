# Optional 360/370 SIMULA procedures

The reference is the Norwegian Computing Center's [External Procedure
Library](External_Procedure_Library.pdf), publication S.56.0, 1 November
1973, including the SETCC addendum. Page numbers below refer to the
printed guide.

The [debugging procedures](simula_programming_guide/debugging.md) include
TRACE, NOTRACE, TRACEON, TRACEOFF, TRACETXT, SYMBDUMP and the integer
function TRACECNT.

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
| 4 | SETTIME | Schedule a one-shot CPU timer in hundredths of a second. Expiry transfers to the optional label or terminates with status zero |
| 6 | TIMER | First call returns zero. Subsequent calls count 38,400 units per second using UTC time of day, with one midnight rollover |
| 8 | MAXSHORT, MAXINT | IBM limits of 32,767 and 2,147,483,647 |
| 8 | BITS | Requests garbage collection and estimates free bits under the [Simula storage budget](storage.md#the-bits-enquiry) |
| 8 | BITSININ, BITSINRE, BITSINSI, BITSINLR, BITSINRF, BITSINCH | IBM widths of 32, 32, 16, 64, 32 and 8 bits |
| 8 | SMALLREAL, SMALLONG, MAXREAL, MAXLONGR | Normalized hexadecimal floating-point limits, converted to the chosen arithmetic mode |
| 9 | ERROR | Declared library call prints ZYQ104 and a 16-character message, then exits with code 8. The default message is FORCED ERROR |
| 10–12 | FILENAME, LINECNT, MAXLOC | Named file's trailing-blank-stripped name, print page length or record count of an open DIRECTFILE |
| 13 | PARM | Reads successive fields from the user portion of an EXEC parameter string supplied via `SIMULA_PARM` |
| 14 | GET, PUT | Transfer up to 17 simple variables or whole arrays of numeric, Boolean, character or text values in a fixed record. See [binary transfers](io.md#binary-transfers) |
| 16 | GETID | Reads a letter followed by letters or digits from a text cursor, SYSIN, INFILE or DIRECTFILE. Skips leading blanks, leaves the delimiter unread and returns NOTEXT on failure |
| 17 | MIN, MAX | One to 18 numeric arguments. An explicit declaration selects the result type. With no explicit type the result is real if any argument is real |
| 18 | READINTO | Reads numeric and character variables or arrays from SYSIN. An open INFILE or DIRECTFILE selects the source for subsequent arguments |
| 19 | WRITEOUT | Writes numbers, characters, text and arrays to SYSOUT. An open OUTFILE, PRINTFILE or DIRECTFILE selects the destination for subsequent arguments |
| Addition 1 | SETCC | Terminates with an integer status from 0 to 4095. The host shell may expose only the low eight bits |

READINTO and WRITEOUT accept up to 18 arguments including file references.
Whole arrays are traversed with the first subscript varying fastest.
WRITEOUT starts a new line and leaves the final image available for
further output or OUTIMAGE. Integer fields use 12 columns, or 6 for SHORT
INTEGER. REAL uses OUTREAL with 5 digits in 12 columns and LONG REAL
uses 11 digits in 18 columns. Simple variables and whole arrays retain
their declared widths. Expressions use their compiled type.

For the guide's PARM example, run a compiled program with
`SIMULA_PARM='A,B=5,C==3' rxvm program.rxbin`. Four calls yield
`A`, `B`, `5` and `C=3`. Double a comma or equals sign to include it in
a field. Further calls yield NOTEXT. Supply only the user parameters.
The runtime does not parse JCL or SIMULA runtime control options.

## File enquiries

Use LINECNT without arguments for SYSOUT or pass a named PRINTFILE.
An unopened printer reports 60 lines by default. LINESPERPAGE(0)
and CLOSE restore that value. MAXLOC(f) requires an open DIRECTFILE.
It counts records in the default layout and returns the highest record
index in [BDAM mode](io.md#ibm-direct-record-layout). The local
f.maxloc extension reports capacity.

Explicit SYSIN or SYSOUT arguments, unbound file references and
incompatible file classes raise `ZYQ077 SPECIFICATION` with status 8.
A zero-length name fails during file construction. An all-blank name
fails when FILENAME strips its trailing blanks. See the [IBM file
probes](../tests/ibm/README.md#file-enquiries-and-printer-defaults).

## CPU time limits

Declare `external assembly procedure settime;` in the outer program
block. For example, `settime(100,expired)` schedules a transfer to
`expired` after one second of CPU time. A subsequent outer-block call
replaces the pending timer. A compound statement without declarations
stays at the enclosing block level. Calls in procedures or nested
declaration blocks leave the existing timer alone.

The compiler checks the host CPU clock at statement boundaries in the
compilation containing SETTIME. Expiry can unwind an active procedure.
Blocking operations, long expressions and separately compiled routines
can delay delivery until the next check. The host implementation has
no IBM RTS TIME budget against which to reject a longer request.

## Remaining dependencies

- TIMER cannot measure full
  days. CPUTIME inherits the host C library's clock semantics.
- BITS estimates storage. The width enquiries describe IBM storage,
  regardless of VM size.
- Binary GET/PUT require fixed records. CP037 and Latin-1 are supported.
- COPYTEXT is a register-level helper for assembler callers. CODE,
  HEXDUMP and DEBUG depend on mainframe machine state or memory layouts.
- EXTERNAL CLASS is a separate compilation facility. The corpus imports
  ARRAYLISTS, AVL and BIGNUM through it. Those classes are outside S.56.0.
