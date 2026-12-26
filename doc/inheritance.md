# How the Simula compiler implements inheritance on cREXX

The Simula compiler knows the class hierarchy. The cREXX VM only needs
to store values, compare integers, branch and call procedures. The compiler
uses those operations to answer two different questions about an object.

- **Which field does a name denote?** The compiler follows the prefix
  chain and chooses a storage location when it translates the program.
- **Which implementation of a virtual procedure should run?** The
  generated code reads the object's class tag when the program runs.

A single object reference connects the two mechanisms. The same reference
also travels through the executable bodies of a class and its prefixes.

## Inherited fields and the object reference

Consider [tests/prefix.sim](../tests/prefix.sim). In Simula terminology,
`Base` is the *prefix* of `Child`.

```simula
class Base(x); integer x;
begin
    integer i;
    i := x+1; outtext("A"); inner; outint(i,1)
end;
Base class Child(y); integer y;
begin outtext("B"); i := i+y end;
```

[Class declaration processing](../simula.crexx#L3620) assigns each class
a key, records its parent and builds a descriptor. The compiler's parallel
`names` and `slots` lists associate names with descriptors. A member name
includes its declaring class key, so unrelated classes can both declare
a field called `i`. [Member lookup](../simula.crexx#L5021) starts at the
specified class and walks up the parent chain until it finds a declaration.

The [descriptor for Child](../simula.crexx#L3832) puts the inherited
parameter `x` before the new parameter `y`, followed by the inherited
field `i`. That ordering lets `new Child(2,3)` initialize both parameters.
The inherited field keeps the storage binding allocated by `Base`.

At runtime a reference to an ordinary class instance is an integer
handle. Zero represents `NONE`. Each field has its own attribute storage,
indexed by handle. For an object with handle `h`, the storage looks
conceptually like this just before `INNER`.

| Storage indexed by `h` | Value | Meaning |
| --- | --- | --- |
| `g5[h]` | Tag for Child | Actual class |
| `Base.x[h]` | 2 | Inherited parameter |
| `Child.y[h]` | 3 | New parameter |
| `Base.i[h]` | 3 | Field initialized by Base |

The field names in the table stand for compiler-assigned registers.
[Field reads](../simula.crexx#L5389) use the field's storage and the
receiver handle together. Both bodies therefore read and write the
same `i`. The [runtime storage note](storage.md) describes how the
collector keeps live handles and reclaims unused ones.

## Executable inheritance and INNER

A Simula class body can execute statements when an object is created.
[Operating rules](../simula.crexx#L5715) build an `innerchain` from the
outermost prefix to the most specific class. [nextrule](../simula.crexx#L6705)
translates the next body at `INNER`, then restores the enclosing
compilation context. If a body reaches its end with a remaining suffix,
the compiler continues into that suffix there.

The prefix example prints `AB6 3`. The order explains how the bodies
cooperate.

1. `Base` sets `i` to 3, prints `A` and reaches `INNER`.
2. `Child` prints `B` and adds `y` to the inherited `i`.
3. `Base` resumes after `INNER` and prints the updated value, 6.
4. The caller uses `INSPECT` to access `Child.y` and prints 3 in two columns.

## Virtual procedures and the receiver

The [dogs example](../tests/compat/adapted/dogs.simula) declares
`bark` virtual in `Dog` and overrides it in `Chihuahua`. Its last
three statements make the distinction between declared and actual
class visible.

```simula
Ref (Dog) d;
d :- new Chihuahua;
d.bark;
```

The compiler [collects class headers before compiling bodies](../simula.crexx#L3893).
This lets a base method call an override declared later in the same block.
[Method compilation](../simula.crexx#L6582) turns each implementation
into a procedure with an implicit receiver. The compiler binds `THIS`
and unqualified field names to that receiver.

Here is an excerpt from the assembly generated for the allocation.
Register numbers, procedure labels and class tags can change between builds.

```asm
call r2,gcobject()
minattrs g5,r2
attrseti g5,r2,115
```

[NEW](../simula.crexx#L3982) obtains a handle in `r2`, ensures that
`g5` has room for that handle and stores the Chihuahua tag, 115.
The assignment copies the handle into `g116`, the location for `d`.
The tag stays with the object even though `d` is declared `Ref(Dog)`.

The compiler emits the following dispatch sequence for `d.bark`.

```asm
attrgeti r4,g116,g5
ieq r5,r4,115
brf L12,r5
call1 r3,p2(),g116
br L11
L12:
call1 r3,p1(),g116
L11:
```

The first instruction reads the tag into `r4`. A match with 115 calls
`p2`, the Chihuahua implementation. Otherwise execution branches to
`L12` and calls `p1`, the Dog implementation. Both calls pass the same
receiver, `g116`. The example prints `Yap yap yap yap yap yap`.

[virtualcall](../simula.crexx#L5049) runs after argument evaluation. It
emits a tag comparison for each visible descendant whose resolved method
differs from the fallback. A descendant can inherit an override from
an intermediate class. Ordinary nonvirtual calls go directly to their
target. The generated dispatch sequence grows linearly with the number
of tags it needs to test, and it can only account for classes visible
in the declaration block.

## Qualification and membership

The compiler reuses the [parent chain](../simula.crexx#L5009) and the
runtime class tag for [membership tests](../simula.crexx#L6615) and
[qualification checks](../simula.crexx#L5438). The dogs example illustrates each operation.

| Expression | Result |
| --- | --- |
| `d IS Dog` | False. The exact class is Chihuahua. |
| `d IS Chihuahua` | True. |
| `d IN Dog` | True. Membership includes subclasses. |
| `d QUA Chihuahua` | The same handle qualified as Chihuahua after a successful check. |

The compiler can establish an upcast from the parent chain alone.
A downcast may require a runtime tag check. An incompatible non-null
object fails that check. Both membership tests return false for `NONE`.

## Reproduce the examples

From the repository root with the cREXX toolchain on PATH, run

```sh
make
./simc --run tests/prefix.sim build/note-prefix.rxbin
./simc --run tests/compat/adapted/dogs.simula build/note-dogs.rxbin
./simc tests/compat/adapted/dogs.simula build/note-dogs.rxas
```

Open `build/note-dogs.rxas` and follow the first call to `gcobject()`
through the tag store and the two calls to the bark implementations.
