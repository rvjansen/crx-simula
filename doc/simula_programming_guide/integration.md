# Chapter 15. Combining and Installing Class Libraries

*Simula 67 Programming Guide* · [Contents](README.md) · [Index](index.md)

An installation already has a Simula map. A new component needs the cREXX map. There are two separate decisions. The first is how to name both classes in one program. The second is how much of the cREXX interface the application should use directly.

## Give the two maps distinct names

**Listing 15.1 — [both.sim](../../examples/guide/both.sim)**

```simula
external class StringTreeMap=treemap;
begin
    external crexx class data.StringTreeMap as RexxMap;
    ref(StringTreeMap) local;
    ref(RexxMap) sdk;
    local :- new StringTreeMap;
    sdk :- new RexxMap;
    local.put("A","proof");
    sdk.put("A","final");
    outtext(local.get("A")); outchar('/');
    outtext(sdk.get("A")); outimage
end
```

```sh
mkdir -p build/guide/lib
./simc --module examples/stringtreemap.sim build/guide/lib/treemap.smi
./simc --run --lib build/guide/lib examples/guide/both.sim \
    build/guide/both.rxbin
```

The report reads `proof/final`. Both objects use key A. The different values show which map each operation reached. The local name StringTreeMap denotes the Simula class exported by treemap. RexxMap denotes the SDK export data.StringTreeMap. The type of the receiver determines how the compiler translates get.

Remove `as RexxMap` in a working copy and translate again. The second declaration now tries to introduce another StringTreeMap into the same scope. The duplicate is detected before execution. Changing the order of the imports cannot establish a preference between the two classes. Restore the alias.

The two maps provide several operations of the same name. That does not make their reference types interchangeable. To migrate a collection, create a destination and transfer the key and value pairs. Compare sizes, missing keys, empty values, iteration order and behaviour after removal. The [map comparison program](../../tests/crexxmap.sim) performs these checks and verifies that the Simula AVL tree remains balanced.

## Place a cREXX object in a Simula prefix

The counter clerk needs only two operations, record an instruction and look it up. Declare them on a Simula class called Desk. Keep the map in a reference field and initialize it before control reaches INNER. A subclass can then add a printing operation without knowing how to construct an iterator or how the map reports membership.

**Listing 15.2 — [desk.sim](../../examples/guide/desk.sim)**

```simula
external crexx class data.StringTreeMap as Notes;
class Desk;
begin
    ref(Notes) entries;
    procedure record(key,note); text key,note;
        entries.put(key,note);
    text procedure lookup(key); text key;
        lookup :- entries.get(key);
    entries :- new Notes;
    inner
end;
```

Place the external declaration before the class in this member. The local SDK name Notes must already be visible when the compiler reads the declaration of entries. Putting the EXTERNAL declaration just inside the class body is rejected by this implementation. The import belongs to the surrounding declaration scope.

**Listing 15.3 — [front.sim](../../examples/guide/front.sim)**

```simula
external class Desk;
begin
    Desk class Counter;
    begin
        procedure print(key); text key;
        begin
            outtext(lookup(key)); outimage
        end;
        record("A","fold")
    end;
    ref(Counter) service;
    service :- new Counter;
    service.print("A");
    service.record("A","bind");
    service.print("A")
end
```

Compile the library and then the main program.

```sh
./simc --module examples/guide/desk.sim build/guide/lib/desk.smi
./simc --lib build/guide/lib --run examples/guide/front.sim \
    build/guide/front.rxbin
```

**Expected report**

```text
fold
bind
```

Follow the first NEW through the two class bodies.

1. The Counter object contains the Desk field entries. Desk creates a fresh Notes object and assigns its reference to that field.
2. INNER passes control to the statements of Counter. The inherited record procedure enters the instruction fold against A. The map already exists when the call is made.
3. The Counter statements finish. Execution returns to the end of Desk. The reference assigned to service keeps the object and its map accessible.
4. The print procedure calls the inherited lookup procedure. The later call of record replaces the value for A, so the second print reports bind.

A second `new Counter` would execute the Desk initialization again and obtain its own map. To share the same instructions between counters, arrange for a common object to be supplied explicitly. Prefixing alone does not share the state of separate instances.

The inheritance relation here is between Counter and Desk. The field entries refers to an SDK object. Counter inherits the field and the Simula procedures. It cannot call a map operation as `service.put` merely because Desk has a map. An SDK class cannot itself serve as a Simula prefix. If additional operations are needed, declare the corresponding procedures on Desk.

## Inspect the two interfaces

Use an ordinary text viewer to examine the first line of desk.smi. In this example it is

```text
SIMULA67-1 native C:DESK C:NOTES
```

The alias Notes is included among the declarations supplied by the member. A client declaring another Notes in the same scope risks a duplicate declaration. Choose distinctive aliases for reusable members, even when a client will use only the procedures of Desk. The class image contains the import declaration. The cREXX implementation is still supplied by classlib.

To inspect the second interface, save the client assembly.

```sh
./simc --lib build/guide/lib examples/guide/front.sim \
    build/guide/front.rxas
grep -i autoload build/guide/front.rxas
```

Look for the factory, put and get entries of data.stringtreemap. The generated metadata associates those symbols with classlib. A missing Simula member is detected while translating the EXTERNAL declaration. A missing SDK export can be detected during the same translation. A missing runtime library may first become apparent when the VM loads the resulting program.

## Install the job for execution

Choose the delivery method according to the receiving machine. First run the two-line acceptance test above on the build machine. Keep a copy of the expected report with the job.

| Delivery | Files and checks at the receiving end |
| --- | --- |
| Simula source for recompilation | Supply front.sim, desk.smi or its buildable source, matching compiler options and the SDK class library. The compiler must be able to run rxdas. |
| Bytecode for a VM | Supply front.rxbin and a matching runner installation with classlib.rxbin and library.rxbin available. Test loading from the intended working directory. |
| Host executable | Build for the target system and architecture. Supply the executable and application data. Check any host runtime dependencies on the destination machine. |

For a bytecode installation, use the matching packaged runner or SDK runner. A source build with the SDK on PATH can repeat the test with `rxlean build/guide/front.rxbin`. The program prints fold and bind without reading the Simula class image again. The VM resolves the autoload entries using the available libraries.

For a host executable, issue

```sh
./simc --native --lib build/guide/lib examples/guide/front.sim \
    build/guide/front
build/guide/front
```

The driver detects the classlib autoload records and supplies both classlib.rxbin and library.rxbin to rxforge during linking. The executable contains the linked code. A later replacement of the SDK library files will not update that executable. A change to the SDK used by a bytecode installation can affect the next run. Keep the SDK revision and compiler revision with the issue records.

## Call Simula from cREXX

Use `--module` to compile the Simula declarations and `--crexx` to export the resulting member as a cREXX library. The output basename supplies the namespace. For example, `meter.rxbin` corresponds to `import meter`. Use a lowercase name beginning with a letter, followed by letters, digits or underscores. The default output replaces the source member's `.smi` suffix with `.rxbin`.

**Listing 15.4 — [readmeter.crexx](../../examples/crexx/readmeter.crexx)**

```rexx
options levelb
import meter

m = .Meter(4)
say m.next()
call m.advance(10)
say m.next()
```

The [Simula class](../../examples/crexx/meter.sim) stores the integer supplied at construction. NEXT returns one more than the stored value. ADVANCE changes that value. Use the full cREXX SDK to build and run the caller.

```sh
mkdir -p build/bridge
./simc --module examples/crexx/meter.sim build/bridge/meter.smi
./simc --crexx build/bridge/meter.smi
rxc -i build/bridge -o build/bridge/readmeter examples/crexx/readmeter
rxas build/bridge/readmeter
rxvm build/bridge/readmeter.rxbin build/bridge/meter.rxbin
```

The two lines are `5` and `15`. The client uses the generated factory and methods. Simula fields stay private to the module. Each factory call creates a distinct Simula object. The library keeps those objects alive for its entire lifetime, even after the caller drops its last reference. Reuse objects in long-running jobs.

### Export a procedure

A standalone Simula procedure becomes a namespace function. The [ROT13 procedure](../../examples/crexx/rot13.sim) accepts and returns TEXT. Its [cREXX caller](../../examples/crexx/rotate.crexx) uses ordinary strings. In the same directory as before, issue

```sh
./simc --module examples/crexx/rot13.sim build/bridge/rot13.smi
./simc --crexx build/bridge/rot13.smi
rxc -i build/bridge -o build/bridge/rotate examples/crexx/rotate
rxas build/bridge/rotate
rxvm build/bridge/rotate.rxbin build/bridge/rot13.rxbin
```

The caller prints `Uryyb, Jbeyq!` followed by `Hello, World!`. For a native caller, supply the exported library at link time.

```sh
rxforge --lean --no-stdlib -o build/bridge/rotate \
    build/bridge/rotate.rxbin build/bridge/rot13.rxbin
./build/bridge/rotate
```

### Check the interface

Use native arithmetic and a standalone class image or a P2 procedure object. Supply any procedure dependencies with the usual `--lib` options when exporting. The generated library contains the Simula runtime routines it needs. Keep the original member for Simula clients and for regenerating the library.

| Simula interface | cREXX interface |
| --- | --- |
| INTEGER | `.int` |
| REAL or LONG REAL | `.float` |
| BOOLEAN | `.boolean` |
| TEXT | `.string` copied at the boundary |
| CHARACTER | `.string` containing exactly one character |
| Untyped procedure | `.void` |

The export covers constructors, methods and standalone procedures with supported scalar interfaces. NAME parameters, arrays, references, procedural parameters, labels and switches cannot cross the boundary. Prefix blocks, suspended execution and program argument enquiries are unsupported. For a more complex interface, write a Simula procedure that accepts scalar values and performs the operation inside Simula.

## Diagnose an installation failure

Begin with the first failing step. Repeating a native link cannot repair a member that failed to compile.

| Observation | Isolation test |
| --- | --- |
| The compiler cannot find Desk | Verify the spelling `desk.smi` under the selected `--lib` directory. |
| Desk compiles but the client reports a duplicate | Read the entire export header, including the alias Notes. Check the client's declarations. |
| The client fails on the first imported type | Run the [disassembler check](sdk.md#determine-what-is-installed) on the build machine. |
| The bytecode works only on the build machine | Compare the runner, library versions and actual working directory. Test the same bytecode before recompiling. |
| The bytecode works but native linking fails | Verify the matching forge package and both library files. Try the plain [batch program](driver.md#produce-a-host-executable) to isolate the host toolchain. |
| An old result survives an update | Rebuild the affected class image and dependent images, then the client. Check the path of the file actually launched. |

For an acceptance run, start in a directory separate from the development library. Run the exact executable or bytecode that will be installed. Compare the output, including its order, with the two lines shown above. A successful translation alone cannot establish that the receiver can load the same libraries or that the map was initialized before the subclass used it.

---

[Previous](sdk.md) · [Contents](README.md) · [Next — Chapter 16. Tracing and Measuring a Program](debugging.md)
