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

A prefix may specify a virtual procedure. A matching declaration at a more specific level supplies the operation for the actual object, including calls made in the prefix. For instance, `virtual: procedure score is integer procedure score;;` specifies an integer-valued operation.

For a nonvirtual procedure hidden by another declaration, `this Child qua Base.display` can select the Base declaration. When `display` is virtual the applicable virtual match still runs. See the [worked dispatch example](../simula_programming_guide/objects.md).

**Restrictions.** Virtual dispatch considers the classes visible in the declaration block. `--ibm-scope` restricts prefixing across block levels and remote access to classes with local classes. The compiler supports procedure-local classes with captured variables. For implementation details see [Inheritance on cREXX](../inheritance.md).

---

[Previous](procedures.md) · [Contents](README.md) · [Next — Chapter 8. External Declarations and Modules](modules.md)
