# Appendix A. Implementation Characteristics

*Simula 67 Language Reference* · [Contents](README.md) · [Index](index.md)

## Selected limits

| Resource | Limit |
| --- | --- |
| Source and linked token stream | Each below 16,777,216 characters |
| Significant identifier length | 12 by default |
| Source card and runtime card | 72 and 80 positions respectively |
| Array | 10,000,000 elements across dimensions |
| BLANKS and INTEXT | 0 through 32,747 characters per call |
| File image at OPEN | 1 through 32,767 characters |
| SYSOUT | 132 positions in IBM mode, otherwise 32,767 |
| Buffered direct file | 16,777,216 characters or bytes |
| Decimal precision | 1 through 1,000 significant digits |

Available storage may impose lower practical bounds. See [Compiler limits](../limits.md) for additional restrictions.

## Lifetime and storage

Leaving a block removes its local names from visibility. It does not by itself reclaim every object allocated there. An object remains accessible through surviving references. TEXT views can retain an entire frame. A local class can retain an enclosing procedure activation. Unreachable cycles can be reclaimed.

The collector operates at selected safe points. Pending arguments, suspended calls and older procedure objects can delay reclamation. File slots have separate lifetime rules. Use CLOSE to complete output. A storage collection is no substitute for CLOSE. The [storage chapter of the guide](../simula_programming_guide/diagnosis.md) explains the execution report.

## Compatibility boundaries

The compiler targets IBM Release 12 source. Hardware exceptions, device channels, blocked data sets and every transfer between suspended components are not fully reproduced. Decimal precision does not determine the accuracy of a separately compiled foreign method. The character option controls character semantics independently of host file encoding.

When reporting a difference, record the source and input, the compiler and SDK build identifiers, selected options, expected and actual output, and whether the difference occurred during translation, assembly, linking or execution. See [IBM differential tests](../../tests/ibm/README.md).

---

[Previous](facilities.md) · [Contents](README.md) · [Next — Appendix B. Glossary](glossary.md)
