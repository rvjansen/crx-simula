# Chapter 10. Input, Output and External Files

*Simula 67 Language Reference* · [Contents](README.md) · [Index](index.md)

## Images

An image is the region in which the program assembles or examines one record. POS is relative to that image. A position of 1 denotes its first character. Unqualified input and output operations use SYSIN and SYSOUT.

| Purpose | Operations |
| --- | --- |
| Read an image or send a completed image | `INIMAGE`, `OUTIMAGE` |
| Character transfer | `INCHAR`, `INTEXT(n)`, `OUTCHAR(c)`, `OUTTEXT(t)` |
| Position and state | `IMAGE`, `POS`, `SETPOS(i)`, `MORE`, `LENGTH` |
| End tests | `ENDFILE` for images, `LASTITEM` for item input |
| Send a prompt without a line ending | `BREAKOUT` |

Normal termination sends pending SYSOUT characters without an extra newline. A saved SYSIN card view inside `INSPECT SYSIN DO` can be used to examine the same columns on successive cards. For ordinary named files, obtain the current image again after input. See [Images and cursors](../io.md#images-and-cursors).

## Numeric fields

| Image input | Image output | TEXT editing |
| --- | --- | --- |
| `ININT` | `OUTINT(i,w)` | `GETINT`, `PUTINT(i)` |
| `INREAL` | `OUTFIX(x,n,w)` | `GETREAL`, `PUTFIX(x,n)` |
| `INREAL` | `OUTREAL(x,n,w)` | `GETREAL`, `PUTREAL(x,n)` |
| `INFRAC` | `OUTFRAC(i,n,w)` | `GETFRAC`, `PUTFRAC(i,n)` |

Width w equal to zero requests unpadded image output. For fixed output n specifies decimal places. For fractional output n locates the decimal point in an integer quantity. `LOWTEN(c)` changes the exponent marker. A PUT field occupies the available text region.

**Exception.** A constrained numeric field too small for the result fills with asterisks and contributes a warning increment of 4 at normal termination. A positive image width constrains IBM mode. Native and decimal image output use minimum widths.

## File objects

Create a file object with a host path. Set access options before opening it. For image files the TEXT supplied to OPEN specifies the image capacity. Test the Boolean result when an unavailable file is an anticipated condition. Sequential output OPEN truncates an existing file.

| Class | Access and positioning |
| --- | --- |
| INFILE | Each INIMAGE reads the next record, left adjusted and blank filled |
| OUTFILE | OUTIMAGE sends a record. CLOSE sends pending output. |
| PRINTFILE | Adds page and line position, spacing and ejection |
| INBYTEFILE, OUTBYTEFILE | Sequential byte transfers |
| DIRECTFILE | Fixed-width text images at explicit locations |
| DIRECTBYTEFILE | Directly addressed bytes |

For a named INFILE the last data image still has ENDFILE false. The next INIMAGE sets ENDFILE and supplies the end marker. A further read is erroneous. In a read-ahead loop perform the first read before the test and the next read at the end of the body.

A DIRECTFILE starts with location 1 under ordinary access. `LOCATE(i)` selects the next position. Successful transfers advance LOCATION. `LASTLOC` reports the last location in use. `DELETEIMAGE` writes blanks. CHECKPOINT and CLOSE can rewrite the complete file. Use a single writer.

## IBM record selections

`SETACCESS` takes one option at a time. FIXED specifies full images without line delimiters. VARIABLE uses a four-byte descriptor whose length includes the descriptor. EBCDIC selects CP037 conversion. ASA adds printer carriage control outside the image. BDAM selects a preallocated direct layout with physical origin zero. See [Record layouts and restrictions](../io.md#ibm-record-options) for combinations and [binary transfers](../io.md#binary-transfers) for the assembly library.

**Compatibility note.** On a closed printer this implementation reports initial LINE zero. Two Release 12 probes reported 256. See [Printer controls](../io.md#printer-controls).

---

[Previous](simulation.md) · [Contents](README.md) · [Next — Chapter 11. Standard Procedures and Enquiries](facilities.md)
