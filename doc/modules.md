# Separate compilation

A library is a directory of trusted `.smi` members. The shell driver
and the native compiler accept the same `--module`, `--lib` and
`--relink` options. The native compiler writes to standard output.
The shell driver accepts an output filename and replaces it only after
a successful translation.

## Compile a class and a procedure

Run these commands from the repository root.

```sh
make
mkdir -p build/lib
./simc --module tests/modules/meter.sim build/lib/library.smi
./simc --module tests/modules/fact.sim build/lib/fact.smi
./simc --lib build/lib tests/modules/client.sim build/client.rxas
rxas build/client
rxvm build/client
# 120
```

The [client](../tests/modules/client.sim) declares both imports.

```simula
external class meter=library;
external integer procedure fact;
begin
  ref(meter) m;
  m :- new meter(4);
  outint(fact(m.next),3); outimage
end
```

The optional member name after `=` selects the library file. Without
it, the declared identifier determines the member. Lookup uses a
lowercase filename plus `.smi` under `--lib`, which defaults to the
working directory. Use an explicit output filename when the source
basename differs from the member name. All examples here use the
default arithmetic mode. When selecting `--mode decimal` or
`--mode ibm370`, compile the library and client in the same mode.

## Class images

The IBM guide describes EXTERN=C, SYSPUNCH and SYSLIB in its section
on external classes. The compiler checks the declarations and bodies
before writing a versioned image containing the export directory and
scanner tokens. The client compiler binds the image in the importing
block and generates RXAS with the client's class numbers, storage and
virtual overrides. The original source file is no longer needed.
Recompile clients after replacing a class.

An image can supply several related classes. For example, the Seven
suite builds `animal.smi` containing Animal, Cat, Fish and Dog. Its
clients use `EXTERNAL CLASS Animal, Cat, Fish, Dog;`. Loading a member
introduces all its declarations. Compile dependent class images using
`--module --lib directory` to include their class dependencies.

For a declaration-only, parameterless program prefix containing nested
classes, the compiler exposes its declarations in the prefixed block.
The following example uses two unmodified source files.

```sh
./simc --module tests/compat/sources/avl-tree-1.simula build/lib/avl.smi
./simc --lib build/lib tests/compat/sources/avl-tree-2.simula build/tree.rxas
rxas build/tree
rxvm build/tree
```

## Procedure objects and replacement

A standalone Simula procedure compiles to an interface and RXAS with
private names for its labels and nested routines. The client imports
the interface and links the compiled body into its assembly. To replace
a procedure, rebuild its member and relink the saved RXAS. This step
does not read the main Simula source or the class images.

```sh
./simc --module tests/modules/fact.sim build/lib/fact.smi
./simc --relink --lib build/lib build/client.rxas build/updated.rxas
rxas build/updated
rxvm build/updated
```

The relinker checks the procedure name, types, backend and runtime
requirements recorded in the assembly. It rejects a changed interface.
Keep the generated SIMULA-OBJECT and SIMULA-END comments intact.

## Limits

- These are local compiler formats. IBM binary decks and load modules
  require a different loader. Use trusted libraries because procedure
  members include executable RXAS.
- External names use the compiler's twelve significant characters.
  IBM used seven. Use unique names of seven characters or fewer for
  portability.
- Compile one standalone procedure per object. Simple scalars and
  ordinary value-type array parameters are supported. External NAME,
  VALUE arrays, REF, formal procedure, LABEL and SWITCH parameters,
  procedure objects calling other external procedure objects, and
  coroutine suspension across object boundaries are outside this subset.
- The declaration-only prefix form requires the named prefix directly
  after its import. A nested class can use its enclosing object's fields
  in an ordinary program. The prefix image format still requires a
  declaration-only body.
- The existing [assembly library](external-procedures.md) uses its own
  binding mechanism. No foreign Fortran or assembler loader is supplied.
