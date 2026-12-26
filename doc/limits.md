# Simula compiler limits

These limits apply to this implementation. Available memory can impose
a lower practical limit. Text lengths count Unicode code points.

| Feature | Limit |
| --- | --- |
| Source and linked token stream | Each must be shorter than 16,777,216 characters |
| Identifiers | ASCII letters, digits and underscore, starting with a letter. Case is ignored. The first 12 characters are significant unless `--cim` is used. |
| Card input | `--cards` keeps 72 source columns. `--sysin-cards` pads or truncates input to 80 columns. |
| Arrays | Up to 10,000,000 elements per array across all dimensions. Array attributes are one-dimensional. |
| `BLANKS(n)` and `INTEXT(n)` | 0–32,747 characters per call |
| Text file image at `OPEN` | 1–32,767 characters |
| SYSOUT image | 132 characters in `ibm370` mode, 32,767 otherwise |
| Direct files | 16,777,216 characters or bytes per file, buffered in memory. Use one writer at a time. |
| Decimal precision | `--digits` accepts 1–1,000 significant digits in decimal mode. Default 34. |
| `MIN` and `MAX` | Up to 18 arguments |

## Compatibility boundaries

- [Unicode mode](utf8.md#character-operations-and-comparisons) accepts
  scalar values through U+10FFFF excluding surrogates. In EBCDIC mode,
  RANK and CHARACTER comparisons require Latin-1 characters and CHAR
  accepts 0–255. LETTER and DIGIT recognize ASCII in both modes.
- [Virtual dispatch](inheritance.md) considers classes visible in the
  declaration block. Procedure parameters with array or NAME arguments
  require an IS profile.
- [Direct files](io.md#direct-files) rewrite the whole file on a dirty
  checkpoint or close. Saves are not atomic.
- [IBM 370 arithmetic](floating-point.md) is experimental. Full IBM
  exception handling, blocked data sets and hardware printer channels
  remain unsupported.

See [compatibility limits](../README.md#compatibility-limits) for
coroutine, storage and separate compilation caveats.
