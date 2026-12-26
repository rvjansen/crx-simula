# Chapter 4. Characters and Text

*Simula 67 Language Reference* · [Contents](README.md) · [Index](index.md)

## Character values

`CHAR(i)` constructs a CHARACTER and `RANK(c)` returns an integer. The same selection governs character ordering. In Unicode mode the integer is a scalar value in 0 through 1,114,111, excluding surrogate values. In EBCDIC mode `CHAR` accepts a code in 0 through 255 and `RANK` requires a Latin-1 character. `LETTER` and `DIGIT` recognize ASCII letters and decimal digits in either mode.

`--charset ebcdic` does not convert the program source or select the encoding of a file. TEXT ordering follows the VM. For the bytes written to a particular device see [UTF-8 and file boundaries](../utf8.md).

## Text frames

A TEXT variable describes a region of a frame of characters. Its attributes are a starting position, length and current position. Several descriptors can refer to overlapping regions. Each descriptor has its own cursor.

| Expression | Result or effect |
| --- | --- |
| `BLANKS(n)` | A writable region initialized to spaces |
| `COPY(t)` | A separate copy of the characters |
| `t.SUB(i,n)` | A view of n characters starting at relative position i |
| `t.STRIP` | A view with trailing blanks removed |
| `t.MAIN` | View of the entire containing frame with position 1 |
| `t.START` | Starting position in the original frame |
| `t.LENGTH` | Number of characters in the region |
| `t.POS` | Position of the next character relative to the region |
| `t.MORE` | True when a character remains |
| `t.SETPOS(i)` | Positions the cursor |
| `t.GETCHAR`, `t.PUTCHAR(c)` | Read or replace a character and advance |
| `UPCASE(t)`, `LOWCASE(t)` | Case conversion |

A new SUB view begins at position 1 even if the original cursor is elsewhere. For example, take a writable copy of `"ABCDE"`, set its position to 4 and select `SUB(2,2)`. Writing X through the view changes the original to `"AXCDE"`. The original cursor stays at 4.

Positions begin at 1. After the last character, `POS` is `LENGTH+1`. A composed character represented by two Unicode code points occupies two positions.

For a text variable, SETPOS accepts 1 through LENGTH+1. A position outside that interval sets POS to LENGTH+1, so MORE becomes false. GETCHAR and PUTCHAR still require an available character.

MAIN recovers the containing frame even from a nested SUB. Its characters are shared. Its cursor is independent of the original cursor. `NOTEXT.MAIN` yields NOTEXT. See [the cursor example](comparison.md#text-positions).

## Transfer of characters

```simula
begin
    text line,field,saved;
    line :- copy("ABCDEF");
    field :- line.sub(2,3);
    saved :- copy(field);
    field := "xy";
    outtext(line); outchar('/'); outtext(saved); outimage
end
```

The result is `Axy EF/BCD`. Reference assignment makes `field` a view. Value assignment replaces its characters and pads the unused position. The copy still holds the old characters. Allocate a suitable destination before value assignment. Use `:-` to associate a variable with a newly constructed text.

**Identity.** Two views with the same frame and region can be identical although their cursors differ. Equal characters in separate frames establish value equality only. A zero-length view compares identical to `NOTEXT`. See the [overlapping-field test](../../tests/textframes.sim).

For numeric conversion use `GETINT`, `GETREAL` and `GETFRAC` or the corresponding [editing operations](io.md).

---

[Previous](expressions.md) · [Contents](README.md) · [Next — Chapter 5. Statements and Transfers of Control](statements.md)
