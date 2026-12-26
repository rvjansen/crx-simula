# Why rxvm needs a file-positioning instruction

A Simula program can change one byte in a direct file. Today that can
require reading the entire file at `OPEN` and writing it all back at
`CHECKPOINT`. The cost comes from the way the generated runtime implements
random access using the sequential file instructions available in rxvm.

The missing operation is **seek on an open file handle**. A positioning
instruction that also returns the resulting byte offset could serve both
the traditional NOTE operation (remember a position) and POINT operation
(return to it). These names describe the two operations here. The Simula
interface uses `LOCATION` and `LOCATE`.

## Where the position lives today

The compiler emits the direct-file runtime as RXAS procedures in
[simula.crexx](../simula.crexx). The file object holds the following
state in VM attributes indexed by object handle.

| Attribute | Meaning |
| --- | --- |
| `g53` | Image width, or one for a byte file |
| `g59` | Logical location of the next transfer |
| `g60` | In-memory contents of the entire file |
| `g67` | Record numbering adjustment for BDAM |
| `g68` | Dirty flag |
| `g69` | Last logical location |

1. [directopen](../simula.crexx#L8864) opens the host file for reading,
   creating it first if necessary. It reads a byte file with `freadb`
   or decodes a text file character by character. It closes the host
   handle before returning to the Simula program.
2. [LOCATE](../simula.crexx#L7440) checks the requested location, stores
   it in `g59` and updates the end-of-file state. No host I/O occurs.
   The runtime can answer `LOCATION` from this same attribute.
3. [directget](../simula.crexx#L8967) selects a record from the in-memory
   contents. [directput](../simula.crexx#L8993) updates those contents.
   The byte-file routines address individual bytes.
4. [directsave](../simula.crexx#L8940) skips clean files. For a dirty
   file it opens the path in `wb` mode, which truncates the file, writes
   the complete contents and closes the handle. A successful save clears
   the dirty flag. Checkpoint, close and normal termination can trigger
   this work.

The in-memory copy gives the runtime a random-access medium. Once loaded,
it can revisit any record without rereading earlier records. The price is
memory proportional to file size, a full initial read and a full rewrite
on every dirty save. The present limit is 16,777,216 bytes for a byte file
or 16,777,216 characters for a text file.

For example, consider an existing 16 MiB `DIRECTBYTEFILE`. Changing one
byte and checkpointing transfers 16 MiB into the runtime and 16 MiB back
to the host. A second one-byte change followed by another checkpoint
writes another 16 MiB. These are application-level transfer counts.
Operating-system caching determines the physical disk traffic.

## Why remembering a position is only half the operation

A tell instruction alone could report the current host offset, but the
next read would still continue from that offset. Reopening and reading
forward can emulate a backward seek for input. It offers no efficient
way to overwrite an earlier record while preserving the rest of the file.
Append mode forces writes to the end, and opening in write mode truncates
the file. Flushing buffered output does not select a new position.

Three positions can coexist even when a host handle stays open.

- `LOCATION` selects the next Simula record or byte.
- `POS` selects a character in the current text image.
- The host stream position counts bytes from the beginning of a binary
  stream. Reading ahead can move it past the data the program is using.

The runtime should continue to track the first two. A VM instruction
would let it control the third when a transfer actually takes place.

## Proposed rxvm operation

One possible RXAS interface is shown below. This is a proposal and
cannot be assembled with the current toolchain.

```text
fseek result, handle, offset, origin
```

Use a signed 64-bit byte offset and three origins. Return the resulting
absolute byte position on success and a negative result on failure.
A successful seek to byte zero must be distinguishable from failure.

| Request | Offset | Origin | Purpose |
| --- | ---: | --- | --- |
| Remember the current position | 0 | CURRENT | Obtain a bookmark |
| Return to a saved position | bookmark | START | Resume a transfer |
| Determine file size | 0 | END | Initialize record count and validate width |
| Select an earlier record | computed offset | START | Read or overwrite that record |

A zero-distance seek on an update stream can flush output, discard
read-ahead and clear EOF. If NOTE must be observational, give the same
opcode a separate tell mode that queries the position without seeking.
Define failure for non-seekable streams, invalid origins, negative target
positions and unrepresentable offsets. Do not silently narrow offsets on
platforms with a 32-bit C `long`. A host implementation can use
`fseeko` and `ftello` with large-file support on POSIX and
`_fseeki64` and `_ftelli64` on Windows.

The VM would provide byte positioning. The assembler, interpreter and
native backend would need matching support. The Simula runtime would
still own record layout, character conversion, bounds and error handling.

## Which files can use it directly?

For fixed-width storage, let `L` be the logical location and `W` the
encoded record width in bytes. Host byte offsets start at zero.

| File layout | Host byte offset | Example |
| --- | --- | --- |
| `DIRECTBYTEFILE` | `L - 1` | Byte 1 starts at offset 0 |
| Ordinary fixed-width `DIRECTFILE` | `(L - 1) × W` | Record 3 of width 80 starts at 160 |
| Preallocated IBM BDAM layout | `L × W` | Record 3 of width 80 starts at 240 |

BDAM has a physical record zero even though open selects location one.
The [direct-file layout](io.md#ibm-direct-record-layout) documents its
allocation rules. Seeking past the allocation must not permit a BDAM
write. For an ordinary file, the runtime must still fill skipped records
with encoded blanks or skipped bytes with zeros.

A fixed number of characters only implies a fixed number of bytes for
a fixed-width encoding. The [text conversion routines](../simula.crexx#L9117)
support single-byte data and variable-width text. In UTF-8, replacing
`A` with `é` adds a byte while preserving the character count. An index
of record offsets could locate the record, but a longer replacement
would still displace the following records. Keep the buffered path for
variable-width text until a separate update strategy is available.

## Preserving checkpoint behavior

A practical first implementation would keep a binary update handle open
for byte files and single-byte fixed records. At open, seek to the end,
validate the length and compute the last location. Seek to each required
offset before transferring a record. Check offset arithmetic for overflow
and distinguish short reads from host errors.

Writing through immediately could expose changes to another reader before
checkpoint. To retain deferred writes, cache completed dirty records by
location and consult that cache before reading the host file. At checkpoint,
write the changed ranges and flush the stream. Keep dirty data available
for retry if a write or flush fails. Memory then scales with the dirty
working set, which can still reach the whole file. Neither approach
guarantees atomic updates or crash recovery.

The [checkpoint test](../tests/cases/checkpoint.sim) illustrates the
distinction between a completed record and an image still being edited.
It writes `ABCD`, starts `XY` in the next image and checkpoints. A second
reader sees only `ABCD`. The writer retains location 2 and image position
3, adds `12` and completes the record. The final file contains `ABCDXY12`.
The byte-file part similarly checks that a reader sees 65 at checkpoint
and that the final bytes are `41 FF` in hexadecimal.

Run `make cases` and `make direct` to exercise the existing behavior.
A positioning implementation should also test offsets above 2 GiB,
seek after EOF, non-seekable handles, failed flushes and an overwrite
that leaves both neighboring records intact. Measure bytes transferred
for a one-byte update to verify that the whole-file copy is gone.
