# Separate compilation

A library is a directory of trusted `.smi` members. The native
compiler accepts `--module`, `--lib`, `--crexx` and `--relink`. It replaces the
output file only after a successful translation.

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
lowercase filename plus `.smi` in the working directory, then each `--lib` directory
in order, then each directory in `SIMULA_PATH`. The [first match](simula_programming_guide/members.md#search-several-libraries) wins. Use an explicit output filename when the source
basename differs from the member name. All examples here use the
default arithmetic mode. When selecting `--mode decimal` or
`--mode ibm370`, compile the library and client in the same mode.

## Export to cREXX

Use `./simc --crexx build/lib/library.smi build/lib/meter.rxbin` to export
the class above. A cREXX client can then use `import meter` and
`m = .Meter(4)`. Export the recursive function with
`./simc --crexx build/lib/fact.smi build/lib/maths.rxbin` and call
`maths..fact(5)` after `import maths`. See [Call Simula from cREXX](simula_programming_guide/integration.md#call-simula-from-crexx)
for supported signatures, object lifetime and complete builds.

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

## Procedure object versions

The compiler emits `SIMULA67-P2` procedure objects. Callers and callees
cooperate to trace live references and TEXT during collection, including
calls through dependencies and procedure parameters. The
[module storage test](../tests/modules/gcclient.sim) exercises both paths.

The compiler can import and relink existing `SIMULA67-P1` members.
Collection pauses during a P1 call because the callee does not participate
in tracing. When upgrading a member to P2, rebuild its dependents and
recompile the client from source. The relinker rejects a change of
procedure object version. Class images retain their existing format.

## Parameter modes and dependencies

[The parameter client](../tests/modules/parameters.sim) combines scalar
NAME, VALUE array, LABEL and SWITCH arguments with ordinary and profiled
procedure parameters. Each object records its parameter modes and the
dispatch entries the main program must supply. Symbolic entry names
distinguish callbacks and NAME evaluators from different members.

A procedure can import other compiled procedures. For the
[chain example](../tests/modules/chain.sim), build `fact`, `bump`, `twice`
and `via` in that order. Use the same library for each compilation.

```sh
for member in fact bump twice via; do
    ./simc --module --lib build/lib "tests/modules/$member.sim" "build/lib/$member.smi"
done
./simc --lib build/lib tests/modules/chain.sim build/chain.rxas
rxas build/chain
rxvm build/chain
# 486
```

The client gets one copy of FACT even though VIA also reaches it through
TWICE. Dependency names stay private. A changed interface requires
recompiling the dependent objects. Rebuild existing members after a
compiler upgrade before relinking old programs.

A procedure that needs a class qualification can travel in a class image.
[meters.sim](../tests/modules/meters.sim) imports METER and exports two
procedures using it. The [client](../tests/modules/refs.sim) checks the
declared result qualification with `external ref(meter) procedure another=meters;`.
Compile the image using `--module --lib build/lib` after building library.smi.

## Limits

- These are local compiler formats. IBM binary decks and load modules
  require a different loader. Use trusted libraries because procedure
  members include executable RXAS.
- External names use the compiler's twelve significant characters.
  IBM used seven. Use unique names of seven characters or fewer for
  portability.
- Compile one standalone procedure per RXAS object. Use a class image for
  REF arguments or results. A class image cannot embed separately linked
  RXAS procedure objects. Cyclic dependencies require another arrangement.
- [Suspension through an external procedure](../tests/modules/suspend.sim)
  is tested in the default dialect. Compile all members with the intended
  scope settings. Arbitrary suspension through callback chains across
  module boundaries remains unverified.
- The declaration-only prefix form requires the named prefix directly
  after its import. A nested class can use its enclosing object's fields
  in an ordinary program. The prefix image format still requires a
  declaration-only body.
- The existing [assembly library](external-procedures.md) uses its own
  binding mechanism. No foreign Fortran or assembler loader is supplied.
