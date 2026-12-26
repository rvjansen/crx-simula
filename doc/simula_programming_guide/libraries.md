# Chapter 7. Combining Separately Compiled Programs

*Simula 67 Programming Guide* · [Contents](README.md) · [Index](index.md)

Part Four gives the full procedures for [building class images](members.md), [calling SDK methods](sdk.md) and [combining the two libraries](integration.md).

## Make a small library

A member name identifies a file. An external identifier identifies a declaration in that file. Keep these two names separate when deciding how to organize a library.

The checkout contains a [class](../../tests/modules/meter.sim), a [recursive procedure](../../tests/modules/fact.sim) and a [client](../../tests/modules/client.sim). From the repository root, issue the following commands with the SDK installed.

```sh
mkdir -p build/booklib
./simc --module tests/modules/meter.sim build/booklib/library.smi
./simc --module tests/modules/fact.sim build/booklib/fact.smi
./simc --lib build/booklib tests/modules/client.sim build/bookclient.rxas
rxas build/bookclient
rxvm build/bookclient.rxbin
```

The result is `120`. The client declares `external class meter=library;`. The compiler looks in `library.smi` for Meter. The declaration `external integer procedure fact;` selects `fact.smi` by default. Meter takes 4 as its parameter, its NEXT operation supplies 5, and the procedure evaluates the factorial of 5.

## Replace a procedure

Save the client assembly. After compiling a replacement procedure with an unchanged interface into the same library, issue

```sh
./simc --relink --lib build/booklib build/bookclient.rxas build/revised.rxas
rxas build/revised
rxvm build/revised.rxbin
```

The relinker locates the procedure by the identifying comments in the assembly. Preserve those comments. If the interface has changed, return to client compilation. A class change also requires client compilation because its layout and virtual bindings are fixed there.

## Select a class from cREXX

Suppose a shop stores the customer's instructions under a job name. The keys must be printed in their natural order. The SDK provides an ordered map. Give the imported class a short local name to avoid conflict with the Simula library.

**Listing 7.1 — `instructions.sim`**

```simula
begin
    external crexx class data.StringTreeMap as JobMap;
    ref(JobMap) instructions;
    instructions :- new JobMap;
    instructions.put("B","bind");
    instructions.put("A","fold");
    outtext(instructions.get(instructions.firstKey));
    outimage
end
```

The result is `fold` although B was inserted first. The factory creates a cREXX instance. The TEXT arguments cross the interface by value. For iteration, also import the concrete iterator class. The [binding guide](../crexx-classes.md) shows a complete loop.

**Extension.** This import is specific to crx-simula. Put it in the block surrounding a Simula class that needs the map. A Simula subclass can inherit a field containing the reference and the procedures that use it. It cannot prefix its declaration with JobMap.

## Compare two implementations

```sh
./simc --module examples/stringtreemap.sim build/treemap.smi
./simc --lib build --run tests/crexxmap.sim build/bookmaps.rxbin
```

The expected line is `maps agree`. The [Simula map](../../examples/stringtreemap.sim) uses an AVL tree. The [test](../../tests/crexxmap.sim) checks both maps after insertions and deletions as well as the contents of an earlier iterator. This is a useful pattern for replacing one module at a time in a running application. Keep the same data and compare the observable results before comparing [execution costs](../stringtreemap.md#comparison).

---

[Previous](simulation.md) · [Contents](README.md) · [Next — Chapter 8. Converting a Card Program](migration.md)
