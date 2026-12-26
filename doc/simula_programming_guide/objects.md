# Chapter 4. Defining an Order Class

*Simula 67 Programming Guide* · [Contents](README.md) · [Index](index.md)

An array associates one number with a subscript. An order has several quantities that belong together. A class lets the program give those quantities names and supply the operations that use them.

**Listing 4.1 — `prices.sim`**

```simula
begin
    class Order(pages); integer pages;
    virtual: procedure price is integer procedure price;;
    begin
        integer procedure price; price := 10+3*pages;
        procedure print; outint(price,4);
    end;
    Order class Rush;
    begin
        integer procedure price; price := 20+3*pages;
    end;
    ref(Order) regular,urgent;
    regular :- new Order(4);
    urgent :- new Rush(4);
    regular.print;
    urgent.print;
    outimage
end
```

**Output**

```text
  22  32
```

Both references have qualification Order. Both calls enter the same `print` procedure. That procedure uses a virtual quantity. The class of the object determines the price calculation. This permits an order list to contain ordinary and rush orders with a single reporting routine.

## Select the operation at a prefix level

An operation rule can surround the subclass's contribution. In the next program the prefix opens and closes a report line. The subclass supplies its contents.

**Listing 4.2 — `dispatch.sim`**

```simula
begin
    class Base;
    begin
        procedure display; outtext("base");
        outtext("before ");
        inner;
        outtext(" after")
    end;
    Base class Child;
    begin
        procedure display; outtext("child");
        this Child qua Base.display;
        outtext(" ");
        this Child.display
    end;
    new Child;
    outimage
end
```

The line reads `before base child after`. `THIS Child` denotes the object under construction. `QUA Base` selects the prefix view. Change the heading to `class Base; virtual: procedure display;`. The line then reads `before child child after`. The virtual match applies even when the name is reached through the prefix view.

**Programming note.** Use INNER to arrange initialization and final operations. Use a virtual procedure for a decision that must depend on the actual class. Use an ordinary procedure when a fixed operation is required. The [reference chapter](../simula_language_reference/classes.md) distinguishes these cases.

**Exercise 3.** Add a third class of order that charges only three cents per page. Can the existing report procedure print its price? [Answer](answers.md#exercise-3).

---

[Previous](records.md) · [Contents](README.md) · [Next — Chapter 5. Keeping a Waiting Line](queues.md)
