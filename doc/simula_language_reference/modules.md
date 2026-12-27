# Chapter 8. External Declarations and Modules

*Simula 67 Language Reference* · [Contents](README.md) · [Index](index.md)

## Simula members

```text
EXTERNAL CLASS identifier [ = member ] ;
EXTERNAL [ result-type ] PROCEDURE identifier [ = member ] ;
```

The identifier is the declared external name. The optional member selects the library file. Omitting it uses the identifier. The compiler folds the member name to lower case and appends `.smi` to form the filename. The first matching file in the working directory, successive `--lib` directories and finally `SIMULA_PATH` determines the member.

A class image supplies checked declarations. Importing it brings the member's declarations into the compilation. Client compilation assigns class tags and binds prefix and virtual relations. Recompile clients after changing a class. A declaration-only prefix containing nested classes can supply the declarations of a prefixed program.

A procedure object contains a checked interface and a compiled body. A compatible replacement may be linked into saved RXAS by `--relink`. Changes to the interface, arithmetic mode or incompatible dependencies require recompilation. Current procedure objects use P2 for collection across module boundaries. See [Member formats and dependencies](../modules.md).

## Export to cREXX

The `--crexx` extension converts native-arithmetic class images and P2 procedure objects to cREXX libraries. A class exposes a factory and methods. A standalone procedure exposes a namespace function. Scalar arguments and results cross the boundary by value. Exported instances retain their Simula identity and remain live for the lifetime of the loaded library. See [Call Simula from cREXX](../simula_programming_guide/integration.md#call-simula-from-crexx) for the interface restrictions.

## External assembly procedures

`EXTERNAL ASSEMBLY INTEGER PROCEDURE MAX;` names an implemented library operation. `%COPY OSSIMULA` installs the supported group in the current block. These declarations select compiler-supplied operations. The [external procedure catalogue](../external-procedures.md) gives argument restrictions, environment settings and return codes.

## cREXX classes — extension

```text
EXTERNAL CREXX CLASS namespace.class-name [ AS local-name ] ;
```

Only the local name enters the Simula scope. Without AS it derives from the class name. The qualified external name is checked in full. Ordinary identifier rules apply to the local name. Import each concrete class that occurs in an object argument or result.

| cREXX | Simula |
| --- | --- |
| `.int`, `.boolean` | INTEGER, BOOLEAN |
| `.string` | TEXT copied at the boundary |
| `.float`, `.decimal` | Numeric arguments and real results under the active mode |
| Concrete class | REF to the imported type |
| `.void` | Procedure statement only |

The compiler looks for a public factory in `classlib.rxbin` first and then in `classlib_native.rxbin`. If neither exports the class, the compiler searches the Simula member directories for the lowercase namespace followed by `.rxbin`. For example, `accounting.Invoice` selects `accounting.rxbin`. Only the first matching file is examined. The same signature checks apply to all three sources. Trailing optional arguments may be omitted. Methods returning arrays and parameters passed by reference or EXPOSE are unsupported. An imported class cannot be used directly as a Simula prefix. An ordinary Simula prefix can have a field referencing an imported instance. Declare the import in the surrounding block.

See [Calling cREXX classes](../crexx-classes.md) for numeric conversions, object identity, library loading and signature restrictions.

---

[Previous](classes.md) · [Contents](README.md) · [Next — Chapter 9. Sequencing, SIMSET and SIMULATION](simulation.md)
