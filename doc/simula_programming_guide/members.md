# Chapter 13. Building and Using Simula Class Libraries

*Simula 67 Programming Guide* · [Contents](README.md) · [Index](index.md)

In Chapter 4 the prices of ordinary and rush orders were declared in one program. Now suppose that two programs must use the same pricing rules. One prints quotations. The other prepares invoices. The application programmer must be able to replace a tariff and determine exactly which programs incorporate the replacement.

The following job builds an ordinary tariff, derives a rush tariff in a second compilation and makes both available to one client. Each part is a separate file. The examples use short member names so that the default identifier rules suffice.

## Distinguish the names on the job

| Name | Function in this job |
| --- | --- |
| `examples/guide/tariff.sim` | Source file containing the class declaration |
| `Tariff` | Simula identifier used in a declaration, prefix, REF or NEW |
| `prices` | Library member selected by the external declaration |
| `build/guide/lib` | Directory given to the compiler by `--lib` |
| `build/guide/lib/prices.smi` | Complete path used to retrieve the class image |

In `external class Tariff=prices;` the name to the left of the equals sign must occur in the export directory of the member. The name to the right selects the member. The equals sign does not rename Tariff. A declaration of `external class Price=prices;` would ask for a different class. The AS clause used with a cREXX import is described in [Chapter 14](sdk.md).

The member operand is an identifier. Omit the directory, quotes and suffix. The compiler folds the member name to lower case and appends `.smi`. If the member operand is omitted, the class identifier supplies it. Thus `external class Tariff;` selects `tariff.smi`. A default output from a file called `Tariff.sim` may retain the capital T. Give the output explicitly to avoid depending on a case-insensitive file system.

## Search several libraries

For each external class or procedure, the compiler searches for the lowercase `.smi` filename in this order.

1. The working directory from which you invoked `simc`.
2. Each `--lib` directory, from left to right.
3. Each directory in `SIMULA_PATH`, from left to right.

For example, to look for project members before shared ones, use the following shell commands on macOS or Linux.

```sh
export SIMULA_PATH="$HOME/simula/lib:/usr/local/lib/simula"
./simc --lib build/guide/lib --lib "shared members" --run examples/guide/quote.sim build/guide/quote.rxbin
```

On Windows use a semicolon between directories, for example `set "SIMULA_PATH=C:\Simula\lib;D:\shared"` in Command Prompt. Empty entries are ignored. Quote each command-line path containing spaces.

The first matching file wins. An invalid or incompatible member there causes an error. Check for stale files in the working directory if a new library appears to be ignored. The same rules apply when building a module, resolving its dependencies and relinking a program. The same paths locate [application cREXX classes](sdk.md#use-a-newly-exported-numeric-class) after the SDK libraries have been checked.

## Compile the base class

**Listing 13.1 — [tariff.sim](../../examples/guide/tariff.sim)**

```simula
class Tariff(rate); integer rate;
virtual: procedure charge is integer procedure charge;;
begin
    integer procedure charge(pages); integer pages;
        charge := rate*pages;
    procedure quote(pages); integer pages;
        outint(charge(pages),4);
end;
```

Save the class declaration itself. Do not surround it with a main program. The integer parameter rate belongs to each object. The virtual specification provides a point at which a subclass can supply a different calculation. The procedure quote is common to all tariffs.

```sh
mkdir -p build/guide/lib
./simc --module examples/guide/tariff.sim build/guide/lib/prices.smi
head -n 1 build/guide/lib/prices.smi
```

The first record in this compiler version reads

```text
SIMULA67-1 native C:TARIFF
```

The first field identifies the class image format, the second the arithmetic mode and the third a class export. The remaining records preserve scanner tokens, including source line information. This explains why a member can be checked when built and still participate in declaration binding when used. Treat the record layout as compiler data. Keep the source as the master copy.

The output of this step cannot be run with rxlean. The compiler has checked a class definition. It has not yet been given the main block that creates an object.

## Compile a class with an external prefix

**Listing 13.2 — [rush.sim](../../examples/guide/rush.sim)**

```simula
external class Tariff=prices;
Tariff class Rush;
begin
    integer procedure charge(pages); integer pages;
        charge := 10+rate*pages;
end;
```

The external declaration must precede the use of Tariff as a prefix. It makes the inherited parameter rate and the virtual specification available while the compiler checks Rush.

```sh
./simc --module --lib build/guide/lib examples/guide/rush.sim \
    build/guide/lib/urgent.smi
head -n 1 build/guide/lib/urgent.smi
```

The header now reads

```text
SIMULA67-1 native C:RUSH C:TARIFF
```

The two paths on this command have different jobs. The directory after `--lib` is read to find prices. The final operand is written to install urgent. Specifying a library directory never directs the output there automatically.

The second image contains the declarations it obtained from the first. An installation can supply urgent to the quotation program without supplying prices separately. There is a corresponding maintenance obligation. Replacing prices alone leaves the embedded declaration in urgent unchanged.

## Compile and run the client

**Listing 13.3 — [quote.sim](../../examples/guide/quote.sim)**

```simula
external class Rush=urgent;
begin
    ref(Tariff) job;
    job :- new Tariff(3);
    job.quote(4);
    job :- new Rush(3);
    job.quote(4);
    outimage
end
```

```sh
./simc --lib build/guide/lib --run examples/guide/quote.sim \
    build/guide/quote.rxbin
```

**Expected report**

```text
  12  22
```

Follow the two calls in turn.

1. Loading urgent provides both Rush and Tariff. The compiler can therefore check `ref(Tariff) job` without another EXTERNAL declaration.
2. `new Tariff(3)` supplies the rate. The first call of quote asks for the charge on four pages. The original procedure multiplies three by four.
3. `new Rush(3)` supplies the same inherited parameter. A Rush object qualifies for assignment to the Tariff reference.
4. The second call enters the inherited quote procedure. Its call of charge selects the virtual match in Rush. Ten is added to twelve. The reporting code appears once.

To check the dependency yourself, copy just the derived image into a fresh directory and compile the client against that directory.

```sh
mkdir -p build/guide/issue
cp build/guide/lib/urgent.smi build/guide/issue/
./simc --run --lib build/guide/issue examples/guide/quote.sim \
    build/guide/issue/quote.rxbin
```

The result is unchanged. The client compiler assigns the class tags, storage locations and virtual matches for the resulting program. At execution time a purely Simula client needs neither the image nor the original Simula source. Retain the images for subsequent translations.

## Organize several declarations

A member can contain several related classes. When an image is read, the compiler introduces its declarations into the importing scope. A later name already supplied there need not be fetched from a file of its own. This is why a short helper class name can collide with a client's local class even when the EXTERNAL declaration mentions only the principal class.

For example, the [Simula map](../../examples/stringtreemap.sim) supplies StringTreeMap, MapKeys and MapAVLNode. A client importing `StringTreeMap=treemap` can declare `ref(MapKeys) keys`. Document the entire set of names with the library. Avoid importing independently built images which both include copies of the same base class under different principal names. Arrange a single entry member for that family where practical.

For a declaration-only program prefix, the compiler also recognizes a parameterless outer class containing nested classes. Import the prefix alone and follow it immediately with the prefix name and BEGIN. The start of the [AVL client](../../tests/compat/sources/avl-tree-2.simula) illustrates the order.

```text
external class AVL;
AVL begin
    Key class IntegerKey(i); integer i;
```

The fragment is the start of a prefixed block. To run the complete pair from the repository, issue

```sh
./simc --module tests/compat/sources/avl-tree-1.simula \
    build/guide/lib/avl.smi
./simc --lib build/guide/lib --run tests/compat/sources/avl-tree-2.simula \
    build/guide/tree.rxbin
```

This form introduces the prefix's declarations into the block. Use an ordinary object class for a constructor that executes statements and initializes per-object fields.

## Replace a member safely

Suppose the rush surcharge changes from ten to fifteen. Edit the expression in rush.sim. Rebuild urgent and translate quote again. The corrected report reads 12 and 27. An old copy of quote.rxbin will continue to print 12 and 22. If the change is in tariff.sim, rebuild prices first, then urgent, then every affected client.

| Change | First step to repeat |
| --- | --- |
| Input orders only | Run the existing program with the new file. |
| Main program logic | Translate and assemble the client. |
| Body, attributes or virtual declarations of a class | Rebuild its image, dependent images and clients in that order. |
| Arithmetic mode | Build a new set of members and clients in a separate directory. |
| Compatible body of a standalone procedure | Rebuild its procedure object and relink the retained client assembly. |

Keep a list of the commands used for an issue. In an automated build make `urgent.smi` depend on both `rush.sim` and `prices.smi`. Make `quote.rxbin` depend on `quote.sim` and `urgent.smi`. Recording only the directly named source files misses changes in the base declaration.

## Decide whether relinking applies

A standalone external procedure is a different kind of member. The compiler emits a checked interface with a compiled RXAS body. It records replaceable bodies between SIMULA-OBJECT and SIMULA-END comments in client assembly. Rebuild the procedure member and submit that assembly to `--relink`. The [procedure replacement job](libraries.md#replace-a-procedure) gives the complete commands.

The relinker reads the recorded member names from the assembly and looks them up under `--lib`. It checks the stored interface, arithmetic backend, object format and recorded runtime dependencies. The result is another assembly file. Assemble it before execution. If the interface has changed, recompile the callers. Preserve the identifying comments when archiving assembly.

A class image supplies declarations and bodies that have already been bound into the client. A class-only job has no replaceable procedure records. Attempting to relink its assembly gives `No linked procedure objects`. In a mixed job a successful relink updates eligible procedure bodies while the old class definitions remain in place.

## Diagnose a failed import

| Message or symptom | What to check |
| --- | --- |
| Missing external member | Check the lowercase filename and suffix in each [search directory](#search-several-libraries). |
| External declaration mismatch | Compare the name before the equals sign with the member's exports. Check the declaration kind as well as the spelling. |
| Arithmetic mode mismatch | Rebuild the member and client with the same mode. A decimal directory and a native directory prevent accidental substitution. |
| Invalid external image | Look for a zero-length, truncated or unrelated file. Regenerate the member with the installed compiler. |
| New price absent from the report | Check the issue directory, the order in which the images were rebuilt and the actual program being run. |

Use trusted libraries. Procedure members can supply executable assembly. The local image formats have no binary interchange with IBM object decks. The [member formats and dependency notes](../modules.md) describe procedure versions, parameter transmission and qualified reference results.

---

[Previous](options.md) · [Contents](README.md) · [Next — Chapter 14. Calling cREXX Library Classes](sdk.md)
