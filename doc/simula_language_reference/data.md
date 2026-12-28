# Chapter 2. Data, Assignment and Arrays

*Simula 67 Language Reference* · [Contents](README.md) · [Index](index.md)

## Simple declarations

```text
type identifier { , identifier }... ;
type = INTEGER | SHORT INTEGER | REAL | LONG REAL | BOOLEAN
     | CHARACTER | TEXT | REF ( class-name )
```

A declaration gives a name a type. The type determines which values the name can hold and which operations are available. For example, `integer rows, columns;` declares two variables that hold whole numbers.

A constant declaration fixes the value of a name. In this example the number of rows can change, while the number of columns stays fixed.

```simula
begin
    integer columns = 72;
    integer rows;
    rows := 3;
    outint(rows * columns, 3); outimage
end
```

The program prints `216`. Adding `columns := 80;` after the assignment to `rows` would cause a compilation error.

Each row below gives a declaration and a statement that uses it. The last row assumes the class `Point` defined in the assignment example below.

| Type | Meaning | Declaration | Example of use |
| --- | --- | --- | --- |
| INTEGER | A whole number | `integer pairs;` | `pairs := 7 // 2;` gives 3 complete pairs. |
| SHORT INTEGER | A whole number with the same representation as INTEGER in this compiler | `short integer day;` | `day := 31;` |
| REAL | A number that can have a fractional part | `real half;` | `half := 5 / 2;` gives 2.5. |
| LONG REAL | A real number whose precision depends on the [numeric mode](expressions.md) | `long real ratio;` | `ratio := 1 / 8;` gives 0.125. |
| BOOLEAN | A truth value, TRUE or FALSE | `boolean full;` | `full := 7 > 5;` gives TRUE. |
| CHARACTER | One character, ordered according to the character mode | `character grade;` | `grade := 'A';` |
| TEXT | A reference to a sequence of characters, with a current position | `text word;` | `word :- copy("cat");` gives a writable copy with its position at 1. |
| REF(C) | A reference to an object of class C or a subclass, or NONE if there is no object | `ref(Point) p;` | `p :- new Point(4);` makes `p` refer to a new point. |

## Assignment

```text
variable := expression
reference-variable :- reference-expression
```

### Value assignment

For a number, `:=` stores the result of the expression on the right in the variable on the left. A REAL variable accepts an integer value. Assigning a real value to an INTEGER rounds it to the nearest integer. The function `ENTIER(x)` gives the greatest integer less than or equal to `x`.

```simula
begin
    real x;
    integer nearest;
    x := 7;
    x := x / 4;
    nearest := x;
    outint(nearest, 1);
    outint(entier(x), 2); outimage
end
```

The program prints `2 1`. The value of `x` is 1.75. Its nearest integer is 2, and its floor is 1.

### Object references

A reference tells the program which object to use. The operator `:-` assigns a reference. Here each `Point` has an integer named `x`, and `p.x` denotes the value of `x` in the point to which `p` refers.

```simula
begin
    class Point(x); integer x; begin end;
    ref(Point) p, q;
    p :- new Point(4);
    q :- p;
    q.x := 9;
    outint(p.x, 1);
    q :- none;
    outint(p.x, 2); outimage
end
```

The program prints `9 9`. Only `new Point(4)` creates an object and executes the class body. After `q :- p`, both names refer to that one object, so changing `q.x` also changes what we read through `p.x`. Assigning `NONE` to `q` leaves `p` referring to the point.

### Text assignment

For TEXT, `:-` selects a region of characters and `:=` writes into the selected region. The function `COPY` creates a separate writable region.

```simula
begin
    text first, second;
    first :- copy("cat");
    second :- first;
    second := "dog";
    outtext(first); outimage;
    second :- copy("fox");
    outtext(first); outimage
end
```

Both lines read `dog`. The first assignment to `second` makes it share the characters of `first`. Writing `"dog"` changes those shared characters. The final assignment makes `second` refer to a separate copy of `"fox"`. See [Characters and Text](text.md).

## Arrays

```text
type ARRAY identifier ( lower : upper { , lower : upper }... ) ;
identifier ( subscript { , subscript }... )
```

An array groups elements of the same type under one name. A **subscript** is an integer that selects an element. The **bounds** give the lowest and highest permitted subscripts, both included.

```simula
begin
    integer array score(1:3);
    score(1) := 8;
    score(2) := 6;
    score(3) := 7;
    outint(score(1) + score(3), 2); outimage
end
```

The program prints `15`. The first and last elements hold 8 and 7. Trying to read `score(4)` would cause an error when the program runs.

### Dimensions and bounds

Each pair of bounds defines one dimension. Supply one subscript per dimension in declaration order. For example, `bins(0:3,-1:1)` has four rows numbered 0 through 3 and three columns numbered −1 through 1, for a total of 12 elements.

A bound can use a variable from an enclosing block. Its value when the program enters the declaring block determines the bound.

```simula
begin
    integer n;
    n := 3;
    begin
        integer array bins(0:n,-1:1);
        bins(n,-1) := 7;
        n := 5;
        outint(lowerbound(bins,2),2);
        outint(upperbound(bins,1),2);
        outint(bins(3,-1),2); outimage
    end
end
```

The program prints `-1 3 7`. Dimension numbers start at 1, whatever the subscripts happen to be.

| Expression | Result | Explanation |
| --- | --- | --- |
| `lowerbound(bins,2)` | −1 | The first column number |
| `upperbound(bins,1)` | 3 | The last row number, even after `n := 5` |
| `bins(3,-1)` | 7 | The value stored in the first column of the last row |

**Restrictions.** An array may have at most 10,000,000 elements across all dimensions. For example, `integer array grid(1:1000,1:10000);` reaches the limit. One more row would exceed it. An array declared as part of a class may have only one dimension. For example, a class can declare `integer array scores(1:10);` but cannot declare `integer array scores(1:10,1:2);`.

### Passing an array to a procedure

An ordinary array parameter shares the caller’s elements. For supported array types, a `VALUE` parameter gives the procedure a separate copy with the same bounds.

```simula
begin
    integer array a(0:2);
    procedure shared(x); integer array x;
        x(0) := 7;
    procedure local(x); value x; integer array x;
    begin
        x(0) := 9;
        outint(x(0), 2)
    end;
    a(0) := 1;
    shared(a);
    outint(a(0), 1);
    local(a);
    outint(a(0), 2); outimage
end
```

The program prints `7 9 7`. The call `shared(a)` changes the caller’s first element from 1 to 7. Inside `local`, the copy also starts at subscript 0. The procedure changes that element to 9 and prints it. Back in the caller, `a(0)` still holds 7. See [Procedures and Parameters](procedures.md).

---

[Previous](source.md) · [Contents](README.md) · [Next — Chapter 3. Expressions and Arithmetic](expressions.md)
