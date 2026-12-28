# UTF-8 in the Simula compiler

Use **UTF-8 without a byte order mark** for source and ordinary host text
files by default. For IBM-1047 source or job decks, use
`--source-encoding cp1047`. Simula text positions count Unicode code points. Identifiers use
ASCII. The `--charset` option controls `CHAR`, `RANK` and CHARACTER
comparisons. It leaves source encoding, TEXT operations and file
formats unchanged.

This note describes the compiler and its generated runtime with a
UTF-8-enabled cREXX build. The examples were checked on macOS with
`rxvm` reporting `crexx-1.0.0-beta.3+local.gb253b45a08b2`. The compiler
delegates text operations to the VM. Case mappings and diagnostics can
vary with the cREXX build. The probes cover valid text and selected
error cases, not every Unicode scalar value or malformed byte sequence.

## Source and input columns

The [source reader](../simula.crexx#L91) reads text before the
[scanner](../simula.crexx#L656) recognizes Simula tokens.

| Context | Rule |
| --- | --- |
| Identifiers | Start with an ASCII letter. Continue with ASCII letters, digits or underscore. Case is ignored. The default uses the first 12 characters. `--cim` keeps longer names but uses the same alphabet. |
| Separators | The scanner skips ordinary space, tab, CR and LF. A nonbreaking space is not a token separator. |
| Comments | May contain UTF-8 text. The usual Simula comment terminators still apply. |
| Double-quoted text | Preserves case and code points. Double the quote delimiter to include it. A literal cannot cross a line break. |
| Single-quoted character | Exactly one code point after processing doubled delimiters. `'é'`, `'中'` and `'😀'` compile. An e followed by a combining acute accent is two code points and fails this check. |
| Source cards | [`--cards`](../simc.crexx#L151) takes the first 72 code points of each decoded source line. |
| Input cards | [`--sysin-cards`](../simula.crexx#L4752) pads or truncates runtime SYSIN images to 80 code points. It does not change source processing. |

A leading UTF-8 BOM reaches the scanner as U+FEFF. A probe with a BOM
before `BEGIN` failed with `Expected BEGIN`. An invalid byte `FF` inside
a source literal caused `UNICODE_ERROR` during source reading. A literal
containing an actual NUL byte failed during assembly. Use `CHAR(0)` to
construct that character at runtime.

## How text is indexed

The compiler emits `strlen`, `substring`, `strchar` and `appendchar`
for character-oriented operations. The [text attribute code](../simula.crexx#L4410)
converts between one-based Simula positions and zero-based VM indices.
`LENGTH`, `START`, `POS`, `SETPOS` and both arguments of `SUB` use
code points. `GETCHAR` and `PUTCHAR` advance one position. Replacing
one code point can change the encoded byte count without changing
the frame length. A `SUB` view can write through to the parent frame.

| Text | Code points | UTF-8 bytes | Simula length |
| --- | --- | --- | ---: |
| `A` | U+0041 | `41` | 1 |
| `é` | U+00E9 | `C3 A9` | 1 |
| `é` | U+0065 U+0301 | `65 CC 81` | 2 |
| `中` | U+4E2D | `E4 B8 AD` | 1 |
| `😀` | U+1F600 | `F0 9F 98 80` | 1 |

There is no automatic normalization or grapheme segmentation. The two
spellings of é above compare unequal. A substring or card boundary can
separate a combining mark from its base. Display width in a terminal
can differ from the Simula field width.

### Reproduce the text operations

The [example](../examples/utf8.sim) starts with `Aé中😀é`. Its final
accent is deliberately encoded separately. The string occupies six
Simula positions and 13 UTF-8 bytes.

```sh
make
./simc --run examples/utf8.sim build/utf8-example.rxbin
./simc --native examples/utf8.sim build/utf8-example
./build/utf8-example
```

Both executions print

```text
6
é中😀
😀 5
A😀中😀é
233é
```

The third line shows the cursor after reading position 4. The fourth
shows the parent text after assigning a four-byte character to a
one-position view that previously held a two-byte character. The last
line prints the rank of é and converts it back to a character. With
`--charset ebcdic` only that line changes, to `81é`.

## Character operations and comparisons

Native and decimal modes default to Unicode. IBM 370 arithmetic defaults
to EBCDIC. Selecting `--cim` makes Unicode the default even with
`--mode ibm370`. An explicit `--charset` overrides either default.

| Operation | `--charset unicode` | `--charset ebcdic` |
| --- | --- | --- |
| [`RANK(c)`](../simula.crexx#L5108) | Unicode scalar value | IBM CP037 byte for U+0000 through U+00FF |
| [`CHAR(n)`](../simula.crexx#L5122) | U+0000 through U+10FFFF, excluding U+D800–U+DFFF | Decode CP037 byte 0–255 |
| `RANK('é')` | 233 | 81 |
| `CHAR(65)` | A | Nonbreaking space (U+00A0) |
| `RANK('😀')` | 128512 | Range error |
| `'a' < 'A'` | False | True |
| `'😀' = '😀'` | True | Range error |

[CHARACTER comparisons](../simula.crexx#L2045) compare the two ranks,
including for equality. Invalid conversions signal `OUT_OF_RANGE`.
An EBCDIC program can still store and print an emoji. Its rank cannot
be represented in CP037.

### Separate compilation

A [compiled procedure object](modules.md) retains the character semantics
selected when it was built. For example, a procedure compiled with
`--charset ebcdic` that returns `RANK('A')` still returns 193 when called
from a Unicode program. The linker does not check for a charset mismatch.
Class token images are translated in the importing compilation. Rebuild
procedure modules and their clients with the same option when changing
semantics. Relinking alone cannot change already compiled instructions.

### Operations independent of charset

The following operations behave the same in both modes.

| Operation | Behavior |
| --- | --- |
| TEXT value comparisons | The VM compares the encoded byte sequences lexicographically, using length to break a shared-prefix tie. For valid UTF-8 this orders by code point, without locale collation. `"a" < "A"` is false. |
| TEXT reference comparisons | `==` and `=/=` test frame identity and view bounds. Equal contents alone do not establish identity. |
| [`LETTER` and `DIGIT`](../simula.crexx#L4385) | Recognize A–Z, a–z and 0–9 respectively. `LETTER('é')` and `DIGIT('٣')` are false. |
| [`UPCASE` and `LOWCASE`](../simula.crexx#L4370) | Use the VM's simple case mappings. The tested VM returned `AÉßΑЯ中` for `UPCASE("aéßαя中")`. Do not assume multi-character expansions or language-specific casing. |

The choice of arithmetic mode does not select an encoding. The same
three-character text `é中😀` had length 3 in native, decimal and IBM 370
arithmetic.

The [string-length-2 example](../tests/compat/sources/string-length-2.simula)
tries to classify UTF-8 lead and continuation bytes using `RANK(GETCHAR)`.
That algorithm receives an already decoded character and then its
Unicode or CP037 rank. Use `LENGTH` to count code points. Use a byte file to inspect the
encoded octets.

## File boundaries

Ordinary SYSIN and text files use the VM's UTF-8 decoding path.
[SYSIN](../simula.crexx#L4737) reads code points with `freadcdpt`, skips
CR and ends a record at LF. `INTEXT(3)` read all of `é中😀` from one line.
A standalone byte `FF` on SYSIN raised `UNICODE_ERROR` during `INCHAR`.
For arbitrary bytes use INBYTEFILE, OUTBYTEFILE or DIRECTBYTEFILE.

The [access mode](../simula.crexx#L9056) selects a record layout and
optional CP037 conversion. The [transfer routines](../simula.crexx#L9117)
decode or encode each raw character as one byte. Here are the bytes
observed after writing `éAB` to an OUTFILE with `OPEN(BLANKS(3))`,
`OUTTEXT`, `OUTIMAGE` and `CLOSE` on macOS. Reading each file with the
matching options returned `éAB`.

| SETACCESS before OPEN | Host bytes in hexadecimal |
| --- | --- |
| None | `C3 A9 41 42 0A` |
| `ASCII` alone | `C3 A9 41 42 0A` |
| `FIXED` | `E9 41 42` |
| `VARIABLE` | `00 07 00 00 E9 41 42` |
| `CP037` | `51 C1 C2` |

- `ASCII` disables CP037 conversion and leaves the record layout alone.
  On a raw record the resulting mapping is Latin-1. On a fresh ordinary
  text file it leaves UTF-8 active. `SETACCESS("UTF-8")` returns false.
- `FIXED` and `VARIABLE` use one byte per payload character. The latter
  prefixes a four-byte descriptor. `CP037` or `EBCDIC` selects fixed
  records if no raw layout has been selected. Writing `中` to a fixed
  record raised `OUT_OF_RANGE`.
- Default DIRECTFILE records have a fixed number of decoded characters.
  Two records of width 2 containing `é中` and `😀A` occupy ten bytes
  without separators. After reopening, `LASTLOC` was 2 and `LOCATE(2)`
  followed by `INIMAGE` returned `😀A`. Multiplying a character index by
  a constant byte width would give the wrong offset in general.
- DIRECTBYTEFILE locations count bytes. BDAM selects fixed records.
  See [record formats](io.md#ibm-record-options) and the
  [file-positioning note](rxvm-file-positioning.md) for storage details.
