# Chapter 2. Data, Assignment and Arrays

*Simula 67 Language Reference* · [Contents](README.md) · [Index](index.md)

## Simple declarations

```text
type identifier { , identifier }... ;
type = INTEGER | SHORT INTEGER | REAL | LONG REAL | BOOLEAN
     | CHARACTER | TEXT | REF ( class-name )
```

A declaration establishes the interpretation of a name. The type determines the operations on its values. A constant declaration such as `integer columns = 72;` supplies a fixed value. Attempting to assign to the constant is a compilation error.

| Type | Operations and representation |
| --- | --- |
| INTEGER | Counting, subscripts, integer division and arithmetic. SHORT INTEGER uses the VM integer representation. |
| REAL, LONG REAL | Arithmetic under the selected numeric mode |
| BOOLEAN | Logical operations and conditions |
| CHARACTER | Single character, with ordering selected by the character mode |
| TEXT | Reference to a character region, with a position |
| REF(C) | Reference to an object belonging to C or to a subclass, or NONE |

## Assignment

```text
variable := expression
reference-variable :- reference-expression
```

Value assignment replaces the value of the designated variable. A real destination accepts an integer. Assigning a real to an integer requires attention to rounding. Use `ENTIER` when the mathematical floor is required.

Reference assignment associates the destination with an object or text region. Assignment of a class reference does not execute the class body or duplicate an object. Assignment of a TEXT value edits the destination region. The [TEXT chapter](text.md) describes the difference.

## Arrays

```text
type ARRAY identifier ( lower : upper { , lower : upper }... ) ;
identifier ( subscript { , subscript }... )
```

Bounds are inclusive. Supply one integer subscript for each dimension in declaration order. A bound can depend on an enclosing variable. Set that variable before entering the declaring block. Changing it subsequently does not resize the array.

```simula
begin
    integer n;
    n := 3;
    begin
        integer array bins(0:n,-1:1);
        bins(n,-1) := 7;
        outint(lowerbound(bins,2),2);
        outint(upperbound(bins,1),2);
        outint(bins(3,-1),2); outimage
    end
end
```

The line is `-1 3 7`. Dimension numbers in `LOWERBOUND(a,d)` and `UPPERBOUND(a,d)` begin at 1 even when the lower subscript of the array is zero or negative.

**Restriction.** All dimensions together may specify at most 10,000,000 elements. An array attribute of a class has one dimension. Subscripts are checked at execution. Do not rely on an out-of-range element being adjacent to another variable.

An array passed as an ordinary array parameter shares its elements with the caller. A supported `VALUE` array parameter obtains independent elements and preserves the bounds. See [Procedures](procedures.md).

---

[Previous](source.md) · [Contents](README.md) · [Next — Chapter 3. Expressions and Arithmetic](expressions.md)
