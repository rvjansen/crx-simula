# Chapter 3. Working with Fixed Fields and Files

*Simula 67 Programming Guide* · [Contents](README.md) · [Index](index.md)

## Use one buffer for a complete line

The clerk wants a ticket containing an order number and a page count. Draw a ruler before writing the editing instructions.

```text
123456789012345
Job  12  Pg   4
    ---     ---
```

**Listing 3.1 — `ticket.sim`**

```simula
begin
    text ticket,number,pages;
    ticket :- copy("Job      Pg    ");
    number :- ticket.sub(5,3);
    pages :- ticket.sub(13,3);
    number.putint(12);
    pages.putint(4);
    outtext(ticket); outimage;
    number.putint(13);
    pages.putint(2);
    outtext(ticket); outimage
end
```

**Output**

```text
Job  12  Pg   4
Job  13  Pg   2
```

The two SUB operations are outside the editing sequence. Each field continues to denote characters in the original ticket. Reassigning `ticket` with `:-` would leave those fields referring to the old frame. To retain a completed ticket independently, use `saved :- copy(ticket)` before preparing the next one.

## Read a named file

Place the two output lines in `tickets.txt` in the directory from which you run the program. The input file in the next example contains characters and line endings. There are no binary record descriptors.

**Listing 3.2 — `readtickets.sim`**

```simula
begin
    ref(infile) source;
    integer total;
    source :- new infile("tickets.txt");
    if source.open(blanks(15)) then begin
        total := 0;
        source.inimage;
        while not source.endfile do begin
            total := total + source.image.sub(13,3).getint;
            source.inimage
        end;
        source.close;
        outtext("Pages"); outint(total,3); outimage
    end else begin
        outtext("Cannot open tickets.txt"); outimage
    end
end
```

Expect `Pages  6`. The first read precedes the loop. The read at the bottom determines whether to make another pass. A short physical line is padded, so its image length alone cannot establish that the quantity field contains digits.

## Choose a record organization

Use sequential files when every record is processed in order. Use DIRECTFILE when the record number itself is meaningful. For instance, record 12 of an ordinary direct file with 15-byte records starts 165 bytes from the beginning. There are eleven earlier records and no line separators. The calculation changes for other layouts.

**Attention.** Opening an OUTFILE for output truncates the named file. During conversion use a different pathname for the result. Keep a copy of a direct file before updating it. The runtime can rewrite the whole file at checkpoint or close.

See [Input, output and external files](../simula_language_reference/io.md) for field widths and [record options](../io.md#ibm-record-options) for fixed, variable and CP037 files.

---

[Previous](orders.md) · [Contents](README.md) · [Next — Chapter 4. Defining an Order Class](objects.md)
