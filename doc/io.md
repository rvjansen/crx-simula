# Image and record I/O

The [I/O tests](../tests/cases/manifest.txt) compile Simula programs, assemble
the RXAS, run in temporary directories and compare output and file bytes.
Run `make compat` or `make cases` after building the compiler.
Use a recent matching rxas and rxvm for file programs. The pinned beta.3
SDK can build the compiler and run the recursive smoke test. Its assembler
lacks the typed attribute instructions used for file objects. The local
tests used cREXX 1.0.0-beta.3+local.g309f8b0562d8.

See [UTF-8 file boundaries](utf8.md#file-boundaries) for the exact bytes
written by ordinary, fixed, variable and CP037 output.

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

Before OPEN and after CLOSE, a sequential file has POS 1, LENGTH 0,
an empty IMAGE and MORE false. A closed INFILE reports ENDFILE and
LASTITEM true. A failed Boolean OPEN leaves the image empty. Reading
or writing a closed INFILE or OUTFILE raises ZYQ077 PROTECTION.
Closing one again raises ZYQ077 SPECIFICATION. Both errors return status 8.

For a named INFILE, OPEN initializes a blank image with POS at LENGTH+1
and ENDFILE false. INIMAGE left-adjusts each record and fills the remainder
with blanks. MORE, INCHAR and INTEXT include that padding. This follows
the [Common Base Language specification](91ni00345.pdf), PDF pages 95–97.

ENDFILE stays false while the last data image is current. The next
INIMAGE sets ENDFILE and supplies the IBM `/*` marker, truncated to fit
a one-character image. A further INIMAGE raises a runtime error. To read
every record exactly once, including a final line without a newline, use
the following pattern after OPEN.

```simula
src.inimage;
while not src.endfile do begin
    outtext(src.image); outimage;
    src.inimage
end
```

LASTITEM skips blanks across images and returns true at EOF. It leaves
the marker available to INCHAR. Numeric input past the final item on
an INFILE raises ZYQ077 PROTECTION. The [EOF test](../tests/cases/eof.sim)
checks positioning, padding, the marker and reopening. INBYTEFILE and
OUTBYTEFILE use INBYTE and OUTBYTE with values 0 through 255.

For programs that copy host lines verbatim, set `SIMULA_HOST_LINES=1`
when running the generated bytecode. Plain INFILE then exposes physical
lookahead through ENDFILE, and MORE and INCHAR use the actual line length.
IMAGE still returns a padded snapshot. This option leaves SYSIN and fixed
and variable IBM record formats unchanged. The
[Seven Obscure Languages tests](../tests/seven/README.md) use it for the
publisher's text-copy example.

## Printer controls

The [Common Base Language specification](91ni00345.pdf), PDF pages
103–106, defines LINE as the next line to print. LINE is zero while
closed. POS is 1 before OPEN. Release 12 reported LINE 256 before the
first OPEN in two [IBM probes](../tests/ibm/README.md#printer-controls).
The local implementation keeps the Common Base value of zero. OPEN
starts at page 1, line 1. OUTIMAGE advances LINE by the
spacing, so LINE can exceed the page length. In that case the next
OUTIMAGE starts a new page before printing.

Named printers and SYSOUT default to 60 lines per page, matching the
Release 12 LINECNT setting in IBM jobs 574 and 575.
LINESPERPAGE(0) restores the default. A negative argument selects 32,767
lines. SPACING accepts nonnegative values even if the advance exceeds
the page length. ASA output has a separate limit of three.
Zero overprints the current line. Both settings
can be supplied before OPEN. CLOSE prints the pending image if POS differs
from 1 and resets the spacing to 1 and the page length to its default.

EJECT(n) positions to a later line on the current page or to the same
or an earlier line on the next page. A target past the page length
means EJECT(1). A nonpositive target or CLOSE on a closed printer
raises ZYQ077 SPECIFICATION. EJECT and OUTIMAGE on a closed printer
raise ZYQ077 OPERATION. Negative spacing raises ZYQ077 PROTECTION.
These diagnostics terminate execution with status 8.

Host output uses carriage returns, newlines and form feeds. ASA mode
supports spacing 0 through 3, represented by `+`, blank, `0` or `-`.
It uses `1` at the top of a new page. Arbitrary vertical channels and
physical positioning remain approximate. The [pagination](../tests/cases/pagination.sim)
and [ASA](../tests/cases/printer-asa.sim) tests check both the logical
positions and emitted bytes.

## Direct files

DIRECTFILE uses consecutive, fixed-width text records without separators.
DIRECTBYTEFILE addresses individual bytes. By default LOCATION, LASTLOC
and MAXLOC use one-based addressing. LOCATE selects the next position. Successful
operations advance it. DELETEIMAGE overwrites a record with blanks.
A write beyond the current end fills intervening positions with blanks
or zero bytes. Reading a text record past LASTLOC sets ENDFILE.
LOCATE updates ENDFILE for the selected position and rejects locations
outside 1 through MAXLOC. A partial final record makes Boolean OPEN
return false and leaves the file closed. OPEN as a statement raises a
runtime error in that case.

Before the first OPEN a DIRECTFILE reports LOCATION 0 and ENDFILE true.
CLOSE preserves LOCATION and ENDFILE, clears the image and resets POS
to 1. LOCATE, INIMAGE and OUTIMAGE on a closed file raise ZYQ077
PROTECTION. Closing it again raises ZYQ077 SPECIFICATION.

### IBM direct record layout

Use `f.setaccess("BDAM")` before OPEN for a preallocated DIRECTFILE.
Include a physical record zero in the host file. OPEN selects location
1, the second physical record. LOCATE(0) selects the first. For example,
an 80-byte record layout with locations 0 through 77 requires 6,240
bytes. Select `CP037` as well for EBCDIC character data.

The host file length determines the highest location. The external
MAXLOC(f) enquiry returns this index in BDAM mode. LOCATE can set
ENDFILE by selecting a higher location. Writing outside the allocation
raises ZYQ077 PROTECTION. The runtime does not recreate device geometry
or identify uninitialized tracks. The [IBM tests](../tests/ibm/README.md#direct-files)
use a preallocated host file matching the observed capacity.

### Direct item input and persistence

DIRECTFILE also supports [item input](../tests/cases/direct-items.sim)
with LASTITEM, ININT, INREAL and INFRAC. The scanner skips blank records
and advances LOCATION when it fetches an image. After LOCATE, use INIMAGE
to replace the current image before scanning the selected record.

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

See [Why rxvm needs a file-positioning instruction](rxvm-file-positioning.md)
for the current buffering costs and a proposed seek operation.

## Binary transfers

Declare `external assembly procedure get, put;` and select a fixed
record format before opening the file. Use `setaccess("FIXED")` for
Latin-1 character data or `setaccess("CP037")` for IBM EBCDIC.
Use the same encoding when reading the file.
Use GET with an INFILE, PUT with an OUTFILE, or both with a DIRECTFILE.
Call INIMAGE before the first GET and OUTIMAGE after the last PUT.
Each call starts at the current position. If the group of variables
doesn't fit in the remaining space, the entire group starts in the
next record. A group larger than the image raises a range error.

INTEGER and SHORT INTEGER occupy four and two bytes respectively,
most significant byte first. Boolean values use one byte (0 or 1).
Characters use one byte in the selected encoding. TEXT transfers the
current frame length, so allocate the receiving text before GET.
CP037 conversion applies to CHARACTER and TEXT values, including array
elements, and to blank record padding. Numeric and Boolean values,
array descriptors and internal alignment bytes retain their binary
representation. The file image remains accessible as host characters.

REAL and LONG REAL use four- and eight-byte IBM hexadecimal floating-point
formats in all arithmetic modes. PUT rounds the fraction to 24 or 56 bits,
with ties away from zero. Underflow produces zero and overflow raises a
range error. Native arithmetic uses binary64, so reading a LONG REAL can
lose low fraction bits. Use IBM 370 mode to preserve the full fraction.

Whole arrays count as one argument each. The first subscript varies
fastest. For non-text arrays, PUT includes the IBM Release 12 descriptor
and pads the allocation to a multiple of eight bytes. GET checks the
element type, rank and padded allocation size. Equal allocations can
hold different element counts. GET adopts the stored element count,
strides and linear index range. Subscripts on the loaded array are
checked against that combined range. Ordinary arrays keep per-axis
checks. TEXT arrays have no descriptor. Allocate each receiving frame
to the expected length.

The IBM descriptor does not record individual lower bounds. If the
descriptor differs from the receiver's, the compiler uses one-based
higher dimensions and adjusts the first lower bound to reproduce the
stored linear origin. LOWERBOUND and UPPERBOUND can therefore report
different bounds from those in the original declaration.

The [scalar](../tests/cases/binary.sim) and
[floating-point](../tests/cases/binary-real.sim) tests use local byte
fixtures. The [array fixtures](../tests/ibm/README.md#binary-array-records)
use IBM PUT dumps. The [mixed CP037 test](../tests/cases/binary-037.sim)
checks one fixed record against the occupied bytes from IBM job 570.
These checks cover record contents, not dataset blocking or transport.

## IBM record options

Call SETACCESS before OPEN, once per option. It returns false for an
unsupported option when used as a Boolean expression. As a statement,
a rejected option raises a range error. These are compiler conventions
for host files. The VM does not process JCL or DD statements.

| Option | Effect |
| --- | --- |
| `FIXED` or `RECFM=F` | Full-width, blank-padded records without line delimiters |
| `BDAM` | Preallocated DIRECTFILE with fixed-width records starting at physical location zero |
| `VARIABLE` or `RECFM=V` | Four-byte record descriptor followed by the payload. The big-endian length includes the descriptor. The last two descriptor bytes are zero. |
| `EBCDIC` or `CP037` | Convert between Latin-1 characters and IBM code page 037. Select fixed records unless a format was already chosen. |
| `ASCII` | Disable CP037 conversion. Raw records use one byte per Latin-1 character. |
| `ASA` | Add a carriage-control character to PRINTFILE output, outside the image width. |

For a variable EBCDIC printer stream, select VARIABLE, EBCDIC and ASA.
The descriptor counts the control byte. Block descriptor words, spanned
records, device-specific access modes and full IBM error handling remain
outside this implementation.
