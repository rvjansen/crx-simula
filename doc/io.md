# Image and record I/O

The [I/O tests](../tests/cases/manifest.txt) compile Simula programs, assemble
the RXAS, run in temporary directories and compare output and file bytes.
Run `make compat` or `make cases` after building the compiler.
Use a recent matching rxas and rxvm for file programs. The pinned beta.3
SDK can build the compiler and run the recursive smoke test. Its assembler
lacks the typed attribute instructions used for file objects. The local
tests used cREXX 1.0.0-beta.3+local.g309f8b0562d8.

## Images and cursors

`OUTCHAR`, `OUTTEXT` and formatted output edit a pending record. Positions
start at 1. `SETPOS` can move back to replace characters. `OUTIMAGE`
sends the record and starts a fresh image. `BREAKOUT` sends pending host
text without a newline. Normal termination sends pending SYSOUT text
without adding a newline. Use BREAKOUT before waiting for interactive
input if the prompt has no newline.

```simula
begin
    outtext("item 000");
    sysout.setpos(6);
    outint(42,3);
    outimage
end
```

SYSOUT is a PRINTFILE reference. Its capacity is 132 characters in
`ibm370` mode and 32767 otherwise, to accommodate wide decimal results.
SYSIN reads decoded host lines. `SYSIN.IMAGE`, `POS`, `MORE`, `LENGTH`,
`SETPOS`, `INIMAGE` and item reads refer to the current input record.
INTEXT(n) reads n characters across host lines in the same way as
successive INCHAR calls. Inside `INSPECT SYSIN DO`, unqualified
`IMAGE` exposes an 80-character card buffer. Saved SUB views follow each
INIMAGE, so the same fields can read successive cards, including numeric
fields read with GETINT. See [cards.sim](../tests/ibm/control/cards.sim).
Other file IMAGE queries return a text snapshot. Edits made directly through
`file.image` are written back. An independently saved text descriptor or
the argument supplied to OPEN does not track later changes automatically.

### SYSIN card images

With `--sysin-cards`, SYSIN starts with length 80 and position 81.
Each host line supplies one image. Short lines are padded with blanks
and columns beyond 80 are discarded. At end of input, INIMAGE supplies
`/*` followed by blanks. Direct `SYSIN.IMAGE.SUB` views follow subsequent
reads. This is independent of `--cards`, which reads source columns 1–72.
The [input probes](../tests/ibm/runtime) include an empty card between two
numeric records and a character read across the column 80 boundary.

## Numeric editing

| Operation | Integer | Fraction | Fixed | Scientific |
| --- | --- | --- | --- | --- |
| Output | OUTINT | OUTFRAC | OUTFIX | OUTREAL |
| Edit text, including SUB fields | PUTINT | PUTFRAC | PUTFIX | PUTREAL |
| Input | ININT | INFRAC | INREAL | INREAL |
| Scan text | GETINT | GETFRAC | GETREAL | GETREAL |

`OUTFRAC(-123456789,4,0)` prints `-12 345.678 9`. The decimal position
ranges from 0 to 12. Fractional input accepts blank and comma separators
and returns the digits as a signed integer. `LOWTEN('@')` changes the
exponent marker for real input and output.

A positive width in IBM mode and a PUT field in all modes constrain the
result. An overflowing field fills with asterisks and sets a warning and
return-code increment of 4 at normal termination. Width zero requests
the unpadded representation. Native and decimal OUT operations retain
minimum-width formatting for compatibility with existing samples.
Exact historical rounding, diagnostic text and every numeric picture
have yet to be verified against IBM compiler output.

## Sequential files

Paths resolve against the running program's working directory. Opening
an output file **truncates the existing file**. OPEN and CLOSE can be
used as statements or tested as Boolean expressions. ISOPEN and NAME
query the file. The OPEN text supplies the image capacity. Text can wrap
to a new image. A numeric field must fit one image and moves to the next
record when space runs out. CLOSE sends pending sequential output.

```simula
begin
    ref(infile) src;
    ref(outfile) dst;
    src :- new infile("values.txt");
    dst :- new outfile("values.dat");
    src.open(blanks(80));
    dst.setaccess("EBCDIC");
    dst.open(blanks(12));
    while not src.lastitem do begin
        dst.outfix(src.inreal,2,12);
        dst.outimage
    end;
    src.close;
    dst.close
end
```

Default text input consumes host lines. MORE tests remaining characters
in the actual record, while IMAGE pads to capacity. LASTITEM skips blanks
and advances across records. ENDFILE uses physical lookahead, so it can
be true while the final image still has characters. Explicit INIMAGE
past EOF supplies the IBM `/*` marker. INBYTEFILE and OUTBYTEFILE use
INBYTE and OUTBYTE with values 0 through 255.

## Printer controls

PRINTFILE supports LINE, PAGE, SPACING(0..3), LINESPERPAGE and EJECT.
Named printers start with 66 lines per page. Host output uses carriage
returns, newlines and form feeds. ASA mode prefixes records with
`+`, blank, `0` or `-` according to spacing, or `1` at a new page.
Arbitrary vertical channel positioning and physical printer behavior
are approximate.

## Direct files

DIRECTFILE uses consecutive, fixed-width text records without separators.
DIRECTBYTEFILE addresses individual bytes. LOCATION, LASTLOC and MAXLOC
use one-based addressing. LOCATE selects the next position. Successful
operations advance it. DELETEIMAGE overwrites a record with blanks.
A write beyond the current end fills intervening positions with blanks
or zero bytes. Reading a text record past LASTLOC sets ENDFILE.
LOCATE updates ENDFILE for the selected position and rejects locations
outside 1 through MAXLOC. A partial final record makes Boolean OPEN
return false and leaves the file closed. OPEN as a statement raises a
runtime error in that case.

The VM lacks seek instructions. OPEN reads the file into memory and
creates a missing file. **CHECKPOINT, CLOSE and normal program termination
rewrite the entire file if modified**. Use OUTIMAGE to complete a text
record before saving it. The runtime leaves a partially edited image alone.
CHECKPOINT preserves LOCATION, POS and the pending image. A second reader
can open the saved file after a successful checkpoint.

CHECKPOINT is a host extension. Like CLOSE, it can be a statement or
a Boolean expression. If the host reports a save failure, the Boolean
form returns false and keeps the file open for retry. The statement
form raises a runtime error. A clean file needs no write. The
[checkpoint test](../tests/cases/checkpoint.sim) covers both direct
file types and checks the final bytes after program exit.

Writes are not atomic. Close explicitly and avoid concurrent writers.
Abnormal termination can lose changes since the last successful save.
The limit is 16,777,216 characters or bytes. This approach targets small
data sets. It does not reproduce BDAM allocation or space reclamation.

## IBM record options

Call SETACCESS before OPEN, once per option. It returns false for an
unsupported option when used as a Boolean expression. As a statement,
a rejected option raises a range error. These are compiler conventions
for host files. The VM does not process JCL or DD statements.

| Option | Effect |
| --- | --- |
| `FIXED` or `RECFM=F` | Full-width, blank-padded records without line delimiters |
| `VARIABLE` or `RECFM=V` | Four-byte record descriptor followed by the payload. The big-endian length includes the descriptor. The last two descriptor bytes are zero. |
| `EBCDIC` or `CP037` | Convert between Latin-1 characters and IBM code page 037. Select fixed records unless a format was already chosen. |
| `ASCII` | Disable CP037 conversion. Raw records use one byte per Latin-1 character. |
| `ASA` | Add a carriage-control character to PRINTFILE output, outside the image width. |

For a variable EBCDIC printer stream, select VARIABLE, EBCDIC and ASA.
The descriptor counts the control byte. Block descriptor words, spanned
records, device-specific access modes and full IBM error handling remain
outside this implementation.
