# Calling cREXX classes from Simula

Use `EXTERNAL CREXX CLASS namespace.ClassName AS LocalName;` before
the main block or among its declarations. The namespace is required.
The alias is optional. Only the local class name enters the Simula
scope, so a Simula class and an SDK class can share a name.

```simula
begin
    external crexx class data.StringTreeMap as Map;
    external crexx class data.StringTreeMapIterator as Keys;
    ref(Map) m;
    ref(Keys) it;
    m :- new Map;
    m.put("b", "two");
    m.put("a", "one");
    it :- m.iterator;
    while it.hasNext = 1 do begin
        outtext(m.get(it.next));
        outimage
    end
end
```

This prints `one` and `two` on separate lines. The iterator is a
separate object, so it needs its own import. Returning an iterator
does not invoke its constructor a second time.

## Names and types

The compiler resolves the full external name case-insensitively.
Without an alias, the class name after the dot becomes the local name.
Repeated imports under different aliases in the same scope refer to
the same type. Duplicate local names are errors. There is no wildcard
import or implicit fallback to another namespace.

In IBM mode only 12 characters of a local identifier are significant.
Use short aliases to distinguish long names. A method with a longer
name is callable if its first 12 characters identify it uniquely.
Use `--cim` for full method and local names.

| cREXX signature | Simula interface |
| --- | --- |
| `.string` | TEXT, copied by value |
| `.int` | INTEGER |
| `.float` | REAL or LONG REAL, converted to binary64 for the call |
| `.decimal` | REAL or LONG REAL, converted to cREXX decimal for the call |
| `.boolean` | BOOLEAN |
| `.void` | Call as a statement |
| Imported concrete class | REF to the corresponding local class |

Use the declared result type. For example, `StringTreeMap.containsKey`
returns an INTEGER, so test `m.containsKey("a") = 1`. A cREXX
`.boolean` result can be used directly in an IF condition.

Supply arguments in order. You can omit trailing optional arguments.
For example, `items.indexOf("first")` uses the library's default start
position. For a parameterless call, both `items.size` and
`items.size()` work. NEW follows the same convention.

The [collections test](../tests/crexxclasses.sim) covers lists, stacks,
two aliases for one map and an iterator. The [values test](../tests/crexxvalues.sim)
uses a constructor with arguments and passes an object between classes
in the `time` namespace. It also calls `rexx.Rexx`.

## Floating-point and decimal methods

A class can mix `.float` and `.decimal` methods. The declared signature
determines the representation at each call. Both types also accept
INTEGER arguments. Conversion takes place in temporary registers, so
passing a variable preserves its original value.

For example, the [numeric test class](../tests/crexxnumeric.crexx)
takes a decimal offset, multiplies two floats in `scale` and adds the
offset to a decimal in `shift`. The [Simula test](../tests/crexxnumeric.sim)
uses both methods in one expression.

```simula
begin
    external crexx class math.NumericProbe as Probe;
    ref(Probe) p;
    long real x;
    p :- new Probe(0.25);
    x := p.scale(p.shift(-1), 2.0);
    if x = -1.5 then outtext("ok");
    outimage
end
```

`NumericProbe` is a test fixture. The regression suite compiles it as
a private `classlib.rxbin` in a temporary directory. To try it from the
repository root with a source build, run

```sh
mkdir -p build/numeric-demo
(
    cd build/numeric-demo
    rxc -o classlib ../../tests/crexxnumeric
    rxas classlib
    ../../simc --run --mode decimal ../../tests/crexxnumeric.sim probe.rxbin
)
```

| Simula mode | How results enter Simula |
| --- | --- |
| `native` | Binary64. Decimal results can lose precision when converted. |
| `decimal` | Decimal. Decimal results stay decimal. Float results retain only the precision available from binary64. |
| `ibm370` | Rounded to LONG REAL (14 hexadecimal digits). Storing into REAL narrows to 6 hexadecimal digits. |

A plain real literal passed directly in IBM mode uses long precision.
Widening an existing REAL cannot recover digits already discarded.
The called method runs with its own cREXX numeric settings. Simula's
`--digits` controls Simula arithmetic and cannot increase the precision
of operations inside the method. For an all-decimal calculation, use
`--mode decimal` and choose methods with decimal arguments and results.

## SDK and runtime

The compiler runs `rxdas` on `classlib.rxbin` at the first import. If a
factory is missing, it also inspects `classlib_native.rxbin`. Each library
is inspected at most once per compilation. Calls carry an autoload entry
for the library that exports the class. If both SDK libraries lack the
factory, the compiler checks the lowercase namespace file, for example
`accounting.rxbin` for `accounting.Invoice`. It searches the working
directory, repeated `--lib` directories and `SIMULA_PATH` in order.
See the [application example](simula_programming_guide/sdk.md#use-a-newly-exported-numeric-class).

A source build uses the matching SDK on PATH. The base package includes
`bin/rxdas`, both class libraries, `library.rxbin`, and the dynamic providers
`rxid`, `rxfs`, `rxplatform` and `rx_keyaccess` under `providers/`.
For calls into `classlib_native` or application libraries, `simc --run` selects `rxvm`. Other
programs continue to use `rxlean`. Run saved plugin-dependent bytecode
with `rxvm` and the matching libraries and providers.

With `--native`, the compiler passes the referenced libraries to `rxforge`.
The linker resolves provider metadata using the base package and links
static archives from `forge/providers/`. The resulting executable can
run without the SDK or plugin files. See the [UUID example](simula_programming_guide/sdk.md#use-a-class-with-native-plugins).

The collector clears each imported object's VM storage when it
reclaims the Simula instance. Ordinary Simula reference assignment
shares that instance. Object results are wrapped in a new Simula
instance. Do not rely on Simula identity comparisons to detect whether
two separate calls returned the same underlying SDK object.

## Limits

Only concrete classes exported by a class library with a public factory
are importable. Imports do not support inheritance from an SDK class,
interface dispatch, arrays, binary values,
or parameters passed by reference or EXPOSE. Importing a class does
not require every method to be supported. The compiler checks the
signature when you use a method or constructor.

Library operations still depend on runtime services. For example, the
lean runtime in the tested SDK lacks clock services. Use explicit
values such as `new Stamp(1,0)` for `time.DateTime` on that runtime,
or run the bytecode with a full RXVM for clock-dependent operations.
