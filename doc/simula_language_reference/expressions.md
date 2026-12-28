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

The compiler chooses a result type for each arithmetic operation from the types of its operands. For example, in `total := price * count`, the types of `price` and `count` determine how the multiplication is performed. The type of `total` determines how the result is stored.

| Operation | Both operands INTEGER | At least one REAL, neither LONG REAL | Either operand LONG REAL |
| --- | --- | --- | --- |
| Addition `+`, subtraction `-` | INTEGER | REAL | LONG REAL |
| Multiplication `*` | INTEGER | REAL | LONG REAL |
| Division `/` | REAL | REAL | LONG REAL |
| Integer division `//` | INTEGER | Invalid | Invalid |
| Exponentiation `**` | INTEGER | REAL | LONG REAL |

For example, `7 // 2` gives the integer 3, while `7 / 2` gives the real number 3.5. In a mixed operation the compiler converts the operands to the precision shown in the table before performing the operation.

| Compiler selection | Effect |
| --- | --- |
| `--mode native` | Binary64 for both real types |
| `--mode decimal` | Decimal arithmetic, initially 34 significant digits. `--digits n` accepts 1 through 1000. |
| `--mode ibm370` | Experimental base-16 arithmetic with six hexadecimal fraction digits for REAL and fourteen for LONG REAL |

### Precision in IBM mode

With `--mode ibm370`, REAL uses a 24-bit fraction (short precision) and LONG REAL uses a 56-bit fraction (long precision). A **literal** is a number written directly in the program, such as `0.2`. When you assign `0.2` directly to a LONG REAL variable, the compiler uses the digits written in the program to round the value to long precision.

If you first store the number in a REAL variable, it is rounded to short precision. Copying that value into a LONG REAL variable cannot recover the discarded digits. The same applies when an arithmetic operation has already produced a REAL result.

```simula
begin
    real r;
    long real a, b, c;
    r := 0.2;
    a := 0.2;
    b := r;
    c := 1 / 5;
    outfix(a, 10, 12); outimage;
    outfix(b, 10, 12); outimage;
    outfix(c, 10, 12); outimage;
    c := 1&&0 / 5;
    outfix(c, 10, 12); outimage
end
```

With `--mode ibm370` the program prints the following four lines. Each call to `outfix` displays ten digits after the decimal point.

| Assignment | Printed value | How the value was obtained |
| --- | --- | --- |
| `a := 0.2` | `0.2000000000` | The literal is rounded directly to LONG REAL precision. |
| `b := r` | `0.1999999881` | The earlier assignment `r := 0.2` rounded the literal to REAL precision. |
| `c := 1 / 5` | `0.1999999881` | With two INTEGER operands, `/` produces a REAL quotient. |
| `c := 1&&0 / 5` | `0.2000000000` | `1&&0` means 1 times 10 to the power 0, written as a LONG REAL literal. The division therefore produces a LONG REAL quotient. |

### Generated instructions in IBM mode

The compiler uses cREXX instructions and supporting routines to simulate IBM hexadecimal floating-point arithmetic. The same routines serve both types. The compiler supplies a precision argument for REAL or LONG REAL according to the rules above.

| Operation | Generated code for real operands |
| --- | --- |
| Load a nonzero real literal | `LOAD` followed by `hround` to round to the selected precision |
| Add or subtract | `hadd` for addition. Subtraction first uses `DSUB` to negate the second operand. |
| Multiply, divide or raise to a power | `DMULT`, `DDIV` or `DPOW`, respectively, followed by `hchop` to truncate the result to the selected precision |

The simulation does not reproduce every intermediate result of System/370 hardware. For example, a short multiplication on the hardware can retain a long product. Here `REAL * REAL` produces a REAL result. See the [arithmetic measurements](../floating-point.md).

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
