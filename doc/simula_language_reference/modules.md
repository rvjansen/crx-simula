# Chapter 8. External Declarations and Modules

*Simula 67 Language Reference* · [Contents](README.md) · [Index](index.md)

## Simula members

```text
EXTERNAL CLASS identifier [ = member ] ;
EXTERNAL [ result-type ] PROCEDURE identifier [ = member ] ;
```

The identifier is the declared external name. The optional member selects the library file. Omitting it uses the identifier. The compiler folds the member name to lower case and appends `.smi` in the directory named by `--lib`. The default directory is the current one.

A class image supplies checked declarations. Importing it brings the member's declarations into the compilation. Client compilation assigns class tags and binds prefix and virtual relations. Recompile clients after changing a class. A declaration-only prefix containing nested classes can supply the declarations of a prefixed program.

A procedure object contains a checked interface and a compiled body. A compatible replacement may be linked into saved RXAS by `--relink`. Changes to the interface, arithmetic mode or incompatible dependencies require recompilation. Current procedure objects use P2 for collection across module boundaries. See [Member formats and dependencies](../modules.md).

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

The compiler reads `classlib.rxbin` metadata through `rxdas`. Trailing optional arguments may be omitted. Methods returning arrays and parameters passed by reference or EXPOSE are unsupported. An imported class cannot be used directly as a Simula prefix. An ordinary Simula prefix can have a field referencing an imported instance. Declare the import in the surrounding block.

See [Calling cREXX classes](../crexx-classes.md) for numeric conversions, object identity, library loading and signature restrictions.

---

[Previous](classes.md) · [Contents](README.md) · [Next — Chapter 9. Sequencing, SIMSET and SIMULATION](simulation.md)
