# Chapter 3. Expressions and Arithmetic

*Simula 67 Language Reference* · [Contents](README.md) · [Index](index.md)

## Order of evaluation

The following table gives the binary operators in descending order of binding strength in this compiler. Operators on the same line associate from the left. Parentheses specify a different grouping.

| Level | Operators | Operation |
| --- | --- | --- |
| 8 | `**` | Exponentiation |
| 7 | `*`, `/`, `//` | Product, real division, integer division |
| 6 | `+`, `-`, `&` | Addition, subtraction, TEXT concatenation |
| 5 | `=`, `<>`, `<`, `<=`, `>`, `>=`, `==`, `=/=` | Value comparisons and identity tests |
| 4 | `AND`, `AND THEN` | Conjunction |
| 3 | `OR`, `OR ELSE` | Disjunction |
| 2 | `IMP` | Implication |
| 1 | `EQV` | Equivalence |

A prefix sign admits a following power in its operand. `NOT` admits a comparison. Thus `not x = y` means `not (x = y)`. For clarity write parentheses around a negative base or a relation following `NOT`.

`EQ NE LT LE GT GE` are spellings of `= <> < <= > >=` respectively. The scanner recognizes these words even where a programmer may have intended a short variable name.

## Arithmetic expressions

`/` produces a real result. `//` requires integer operands. In mixed arithmetic the integer operand is converted to the real type. A LONG REAL operand selects the long operation where the implementation distinguishes the two precisions.

| Compiler selection | Effect |
| --- | --- |
| `--mode native` | Binary64 for both real types |
| `--mode decimal` | Decimal arithmetic, initially 34 significant digits. `--digits n` accepts 1 through 1000. |
| `--mode ibm370` | Experimental base-16 arithmetic with six hexadecimal fraction digits for REAL and fourteen for LONG REAL |

In IBM mode a literal in a long context can be loaded at long precision. A short variable widened later carries its already rounded value. Compare `longValue := 0.2` with `shortValue := 0.2; longValue := shortValue`. See the [arithmetic measurements](../floating-point.md) before depending on an exact historical result.

## Boolean expressions

Ordinary `AND`, `OR`, `IMP` and `EQV` evaluate both operands. The extensions `AND THEN` and `OR ELSE` evaluate the right operand only if it can change the result. A test such as `p =/= none and then p.active` is safe for an absent object. Ordinary `AND` would attempt the selection in either case.

## Conditional expressions

```text
IF condition THEN expression ELSE expression
```

Only the selected alternative supplies the value. The alternatives must be compatible. Class references may be combined with `NONE` or with references having a common prefix. The resulting qualification determines the visible attributes.

## Reference comparisons

`==` tests identity and `=/=` tests its converse. For objects the test concerns the instance. For TEXT it concerns the region. Use `=` and `<>` to compare text contents. Class membership and qualification use [IS, IN and QUA](classes.md).

---

[Previous](data.md) · [Contents](README.md) · [Next — Chapter 4. Characters and Text](text.md)
