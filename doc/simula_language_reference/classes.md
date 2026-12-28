# Chapter 7. Classes, Objects and Qualification

*Simula 67 Language Reference* · [Contents](README.md) · [Index](index.md)

## Class declaration

```text
[ prefix-name ] CLASS class-name [ ( formal-list ) ] ;
    [ parameter-specifications ] [ virtual-part ] class-body ;
REF ( class-name ) variable ;
variable :- NEW class-name [ ( actual-list ) ]
```

A class declaration defines attributes and an operation rule. Each evaluation of `NEW` creates a distinct object. A class parameter belongs to that object. Prefix parameters precede the parameters introduced at the new level. `NONE` denotes absence of an object.

## Concatenation of class bodies

The prefix and subclass share one object. Executable statements of the prefix start first. `INNER` indicates where execution continues at the next level. When that level finishes, control continues after `INNER`. Without an explicit split the prefix operations precede the subclass operations.

```simula
begin
    class Base(x); integer x;
    begin
        integer amount;
        amount := x;
        outtext("open ");
        inner;
        outint(amount,1); outimage
    end;
    Base class Extra(y); integer y;
    begin amount := amount+y end;
    new Extra(2,3)
end
```

The result is `open 5`. The last statement of Base observes the change made by Extra. There is no separate parent object and no `SUPER` instruction.

## Attribute identification

| Form | Meaning |
| --- | --- |
| `r.a` | Select attribute a using the qualification of r |
| `THIS C` | Identify the current object at an applicable class level C |
| `r IS C` | Test for an object of precisely class C |
| `r IN C` | Test for membership in C or its subclasses |
| `r QUA C` | Use C as the qualification of the reference |
| `INSPECT r WHEN C DO statement` | Execute in a connection to a matching object |
| `INSPECT r DO statement` | Make the connected object's attributes available directly |

A qualification changes which attributes can be named. It does not construct an object. Test membership before narrowing a reference. An INSPECT statement may have successive WHEN clauses and an OTHERWISE alternative. For nested connections see [qualification examples](../../tests/qualification.sim).

## Virtual procedures

A **virtual procedure** lets a subclass supply its own version of a procedure named in a prefix class. When the program calls the procedure, the class of the actual object determines which version runs. This also applies to a call made inside the prefix.

### IBM and GNU Cim specifications

Suppose `score` takes one integer argument and returns an integer. Compare the two ways of specifying it in the prefix class.

| IBM System/360 and System/370 | GNU Cim |
| --- | --- |
| `virtual: integer procedure score;` | `virtual: procedure score is integer procedure score(n); integer n;;` |

The **IBM form** gives the name and result type. The declaration that supplies the procedure body gives the parameter list. IBM also accepts `virtual: procedure score;` when the matching declaration supplies the result type. See the [IBM virtual procedure tests](../../tests/ibm/README.md).

The **GNU Cim form** gives the full procedure heading in the virtual specification. The part after `IS` is called the **profile**. It specifies the result type, the name again, and the parameters, including their types and any passing modes. Here `integer procedure score(n);` says that `score` returns an integer and takes one argument. The clause `integer n;` gives that argument its type. The last two semicolons close the parameter specification and the virtual specification respectively.

For a procedure with no arguments, the difference is shorter but still visible. IBM uses `virtual: integer procedure score;` as before. GNU Cim uses `virtual: procedure score is integer procedure score;;`. In this case the first of the two semicolons ends the procedure heading.

### Which procedure runs?

This example uses the short IBM form.

```simula
begin
    class Base;
    virtual: integer procedure score;
    begin
        integer procedure score(n); integer n; score := n;
    end;
    Base class Child;
    begin
        integer procedure score(n); integer n; score := n + 1;
    end;
    ref(Base) x;
    x :- new Child;
    outint(x.score(4),1); outimage
end
```

The program prints `5`. Although `x` is declared as `ref(Base)`, it refers to a `Child` object. The call `x.score(4)` therefore adds 1 to 4. Changing `new Child` to `new Base` makes the program print `4`.

To try the GNU Cim form, replace only the line beginning with `virtual:` with the following specification.

```text
    virtual: procedure score is integer procedure score(n); integer n;;
```

The result is still `5`. This compiler accepts both forms by default and with either `--cim` or `--mode ibm370`. Neither option is required to select a spelling.

If a declaration hides a nonvirtual procedure, `this Child qua Base.display` can select the Base declaration. When `display` is virtual the applicable virtual match still runs. See the [worked dispatch example](../simula_programming_guide/objects.md).

**Restrictions.** Virtual dispatch considers the classes visible in the declaration block. `--ibm-scope` restricts prefixing across block levels and remote access to classes with local classes. The compiler supports procedure-local classes with captured variables. For implementation details see [Inheritance on cREXX](../inheritance.md).

---

[Previous](procedures.md) · [Contents](README.md) · [Next — Chapter 8. External Declarations and Modules](modules.md)
