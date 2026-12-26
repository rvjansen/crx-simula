# Chapter 6. Procedures and Parameters

*Simula 67 Language Reference* · [Contents](README.md) · [Index](index.md)

## Declaration and invocation

```text
[ result-type ] PROCEDURE identifier [ ( formal-list ) ] ;
    [ mode-clauses ] [ specifications ] statement ;
identifier [ ( actual-list ) ]
```

The heading gives the order of the parameters. Mode clauses and specifications follow it. The body is a single statement or a block. Within a function procedure, assign the result to the procedure identifier. A reference result uses `:-`. Assign a result on every normal path.

```simula
begin
    integer procedure sum(n); integer n;
        if n = 0 then sum := 0 else sum := n + sum(n-1);
    outint(sum(4),2); outimage
end
```

The answer is `10`. Each invocation has a separate `n`. A nested procedure can also refer to the current activation of its enclosing procedure.

## Transmission of parameters

| Formal | Ordinary effect | Explicit choice |
| --- | --- | --- |
| Arithmetic, Boolean, character | Local value | NAME re-evaluates the actual |
| TEXT | Local descriptor sharing the characters | VALUE obtains a separate frame |
| REF(C) | Local reference to the same instance | Assigning the local reference changes which object it denotes locally |
| Array | Shared elements and bounds | VALUE copies supported simple arrays |
| Procedure | A callable operation in its declaring environment | IS specifies the required profile |
| Label or switch | A destination or selection in its declaring environment | NAME LABEL defers evaluation |

### NAME

Each use of a NAME formal evaluates its actual in the caller's environment. If the formal occurs on the left of an assignment the actual must designate a writable location. An unused NAME argument need never be evaluated.

```simula
begin
    integer i;
    integer array a(1:2);
    procedure fill(j,x); name j,x; integer j,x;
    begin j := 1; x := 7; j := 2; x := 9 end;
    fill(i,a(i));
    outint(a(1),1); outint(a(2),1); outimage
end
```

The result is `79`. The two assignments to `x` reach different elements because `j` changes the caller's index. In contrast, evaluation of an ordinary value actual takes place before the body uses it.

### Procedure parameters

The specification `integer procedure f;` calls for an integer-valued procedure. For an explicit profile, `procedure f is procedure f(x); name x; integer x;;` describes an operation with one integer NAME argument. The two final separators close different parts of the specification. An explicit profile is required for NAME or array arguments of a callback. See [forwarding a callback](../../tests/callback.sim).

For separately compiled procedures, the type, modes and profile are part of the interface. See [Modules](modules.md).

---

[Previous](statements.md) · [Contents](README.md) · [Next — Chapter 7. Classes, Objects and Qualification](classes.md)
