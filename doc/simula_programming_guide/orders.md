# Chapter 2. Reading Orders and Preparing a Report

*Simula 67 Programming Guide* · [Contents](README.md) · [Index](index.md)

The first program built its data into a statement. Put the orders on a separate input line so that the clerk can change them without another compilation. The first number gives the number of orders. The remaining numbers give their page counts.

**Listing 2.1 — `orders.sim`**

```simula
begin
    integer n;
    n := inint;
    if n > 0 then begin
        integer array pages(1:n);
        integer i,total;
        integer procedure charge(p); integer p;
            charge := 10 + 3*p;
        total := 0;
        outtext("Job Pages Cents"); outimage;
        for i := 1 step 1 until n do begin
            pages(i) := inint;
            total := total + charge(pages(i))
        end;
        for i := 1 step 1 until n do begin
            outint(i,3);
            outint(pages(i),6);
            outint(charge(pages(i)),6);
            outimage
        end;
        outtext("Total"); outint(total,10); outimage
    end else begin
        outtext("No orders"); outimage
    end
end
```

```sh
printf '3 4 2 1\n' | ./simc --run orders.sim build/orders.rxbin
```

**Output**

```text
Job Pages Cents
  1     4    22
  2     2    16
  3     1    13
Total        51
```

## Why the inner block is needed

The bounds of `pages` are established on entry to the block declaring the array. First obtain n, then enter that block. With no orders the program avoids the allocation. This example assumes a complete input record and nonnegative page counts.

The second pass over the array demonstrates a useful program check. The charges displayed on the detail lines must add to the total accumulated during input. Keep amounts in cents while doing integer arithmetic.

## Change a rule in one place

The procedure `charge` has one formal parameter. Each call supplies a page count. In the procedure body the name on the left of `:=` designates the result. A new rate can be introduced by changing the expression in this one procedure. The two calls will then agree automatically.

For a parameter whose effect must be visible to the caller, study the [NAME example](../simula_language_reference/procedures.md#name). A NAME expression can be evaluated more than once. Passing `inint` by name to a procedure that reads its argument twice can consume two items.

**Exercise 2.** Run the program with `0`. Then give the shop a minimum charge of 15 cents per order. Calculate the revised total before editing the procedure. [Answer](answers.md#exercise-2).

---

[Previous](running.md) · [Contents](README.md) · [Next — Chapter 3. Working with Fixed Fields and Files](records.md)
