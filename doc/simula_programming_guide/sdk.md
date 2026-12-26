# Chapter 14. Calling cREXX Library Classes

*Simula 67 Programming Guide* · [Contents](README.md) · [Index](index.md)

The clerk files instructions by job code. Orders arrive in the sequence B, A. The printer wants the instructions in the sequence A, B. The cREXX class library supplies an ordered map and an iterator for this purpose. This chapter follows a call from the Simula declaration through the compiler to the runtime library.

## Determine what is installed

Start with the compiler installation used for the job. The base package includes a disassembler called `rxdas` in `bin` and the files `classlib.rxbin` and `library.rxbin` beside the driver. On Windows the tool name is `rxdas.exe`. A source build normally finds rxdas through the SDK on PATH. The SDK used for discovery must agree with the libraries available when the program runs.

With the package, inspect the installed library as follows. The output can be large.

```sh
mkdir -p build/guide
./bin/rxdas classlib.rxbin >build/guide/exports.txt
grep -i 'data.stringtreemap.put' build/guide/exports.txt
```

With the full SDK use `rxdas classlib >build/guide/exports.txt`. In Command Prompt, run the following commands from the package directory. Omit the first command if the directory already exists.

```text
mkdir build\guide
bin\rxdas classlib.rxbin >build\guide\exports.txt
findstr /i /l "data.stringtreemap.put" build\guide\exports.txt
```

Look for an exported implementation, its factory and its method signatures. A reference to a symbol elsewhere in the listing does not establish that this library implements it.

The Simula compiler does this inspection on the first cREXX import of a compilation and holds the result for later imports in that compilation. A program with no such imports skips the inspection. The compiler knows how to read the signatures. There is no separate list of map or stack methods to maintain in the Simula source translator.

## Choose local names

```text
EXTERNAL CREXX CLASS namespace.classname [ AS localname ] ;
```

Specify both the namespace and the concrete class. The qualified name identifies the export. The optional alias is the name you write after REF or NEW. Without AS the last component supplies the local name. The compiler matches the qualified name without regard to case. It does not search other namespaces if the stated one fails.

The spelling of a qualified import is preserved for the SDK lookup. The default twelve-character rule still applies to local identifiers and method tokens. For example, StringTreeMap and StringTreeMapIterator have the same first twelve characters. Give both short aliases. For a method longer than twelve characters, the default compiler accepts a unique exported prefix of that length. If more than one method matches, use `--cim` and the complete names.

Only the local class identifier enters the Simula scope. An alias does not introduce a namespace object. Supply a separate import for the iterator because the method returning it has a concrete class result. Importing two different classes under the same local name is an error. Importing the same qualified class twice under distinct aliases in the same scope gives two names for the same type.

## Enter and retrieve instructions

**Listing 14.1 — [tickets.sim](../../examples/guide/tickets.sim)**

```simula
begin
    external crexx class data.StringTreeMap as Tickets;
    external crexx class data.StringTreeMapIterator as Keys;
    ref(Tickets) jobs;
    ref(Keys) it;
    text key, note;
    jobs :- new Tickets;
    note :- copy("fold");
    jobs.put("B","bind");
    jobs.put("A",note);
    note.putchar('X');
    it :- jobs.iterator;
    while it.hasNext = 1 do begin
        key :- it.next;
        outtext(key); outchar(' ');
        outtext(jobs.get(key)); outimage
    end
end
```

```sh
./simc --run examples/guide/tickets.sim build/guide/tickets.rxbin
```

**Expected report**

```text
A fold
B bind
```

Three separate observations can be made from this run.

1. The method put is called for B before A. The map iterator supplies keys in order. The program performs a separate get for each key.
2. PUTCHAR changes the first character in the Simula text variable after the call. The value printed for A remains fold. The SDK received the characters by value.
3. The iterator's hasNext operation returns an integer. The comparison with 1 supplies the Boolean condition required by WHILE. A method declared with a Boolean result can be tested directly.

Use a separate variable for the iterator. `it :- jobs.iterator` obtains the object returned by the method. Issuing another NEW would create a different object. For an empty map the initial hasNext test ends the loop without an attempt to fetch a key.

## Match a call to its signature

| cREXX declaration | Simula operand or use |
| --- | --- |
| `.int` | INTEGER. Inspect the library's convention for status values. |
| `.boolean` | BOOLEAN. Use a Boolean expression as the argument. |
| `.string` | TEXT. The characters of the selected region cross the boundary. |
| `.float` | REAL or LONG REAL converted to binary64. An INTEGER is also accepted. |
| `.decimal` | REAL or LONG REAL converted to cREXX decimal. An INTEGER is also accepted. |
| Concrete class | A reference of the imported class. Import the class named in the signature. |
| `.void` | Issue a procedure statement. There is no value for an assignment. |

NEW calls the public factory. A factory with parameters takes the arguments following the local class name. For example, the [values program](../../tests/crexxvalues.sim) imports time.DateTime as Stamp and constructs `new Stamp(1,0)`. It also imports time.ISO8601 and passes the Stamp object to the formatter's formatDate method. The type needed by an argument can therefore come from a different declaration than the receiving class.

Supply the explicit arguments in declaration order. The receiver of a method is supplied by the compiler. For a call without explicit arguments, `jobs.size` and `jobs.size()` are equivalent. Trailing optional arguments may be omitted. For the StringArrayList class, `items.indexOf("first")` uses the default starting position. Omitting an optional argument and supplying zero are distinct operations. The compiler marks an omitted argument as absent so the method can apply its own default.

A returned integer can be ignored in a procedure statement. When the result carries information, test it explicitly. An empty text result by itself cannot tell you whether an entry exists with an empty value. For StringTreeMap, test `jobs.containsKey(key) = 1` before retrieving the value when that distinction matters.

## Follow an object across the boundary

The compiler associates an imported class with a Simula class tag and storage for the SDK object. The factory supplies the SDK object. A method call retrieves it using the receiver reference. The compiler checks the exported signature and prepares the operands before it emits the call.

An ordinary Simula reference assignment such as `other :- jobs` shares the existing instance. An update made through other is visible through jobs. When a method returns a concrete object, the compiler allocates a Simula instance to hold the returned SDK value. It does not call the factory again. Two calls can produce two Simula references even if the SDK returns the same underlying object. Use reference identity to answer questions about the Simula instances.

When the collector reclaims an imported instance it clears the storage holding the SDK object. Retain a reachable reference for as long as the application needs it. If a library operation requires an explicit close or release, follow that library's contract.

## Use a newly exported numeric class

Suppose an SDK maintainer adds a public class with a decimal offset and a floating-point multiplication method. Can a Simula program use it without a compiler change? Inspect each signature. For a concrete class exported from classlib with a public factory and supported argument and result types, the existing importer can bind the calls.

The repository supplies [NumericProbe](../../tests/crexxnumeric.crexx) and a [Simula caller](../../tests/crexxnumeric.sim). NumericProbe is a test class. Build it under a private directory with the full SDK and a source-built simc. Start at the repository root. The parentheses confine the directory change to the following commands.

```sh
mkdir -p build/guide/probe
(
    cd build/guide/probe
    rxc -o classlib ../../../tests/crexxnumeric
    rxas classlib
    ../../../simc --mode decimal --run \
        ../../../tests/crexxnumeric.sim probe.rxbin
)
```

This creates a private classlib for the experiment. Keep it separate from the installed library. The packaged driver selects the library beside the executable when its bundled disassembler is present. Pointing `--lib` at this directory will not switch cREXX libraries.

The statements of interest in the caller are

```text
external crexx class math.NumericProbe as Probe;
ref(Probe) p;
long real x;
p :- new Probe(0.25);
x := p.scale(p.shift(-1), 2.0);
```

Trace the inner call first. The factory stores 0.25 as a decimal offset. The shift method accepts a decimal and returns −0.75. The scale method expects two binary64 arguments and returns −1.5. The compiler uses temporaries for conversion. A variable supplied by the caller keeps its original value.

| Client mode | Result handling |
| --- | --- |
| `native` | A decimal result enters binary64 arithmetic. A long decimal fraction can lose significant digits. |
| `decimal` | A decimal result remains decimal. A float result has already been computed in binary64. |
| `ibm370` | A numeric result enters at LONG REAL precision, fourteen hexadecimal digits. Assignment to REAL narrows it to six. |

The decimal run prints `values nested integer unchanged long precise`. Repeat the command with native or ibm370. The final word precise disappears. The test passes a decimal fraction slightly larger than one through echoDecimal. Only the decimal run preserves that particular difference. Increasing `--digits` changes Simula's working precision. It cannot change the arithmetic already performed inside a cREXX method.

## Diagnose an import or call

| Diagnostic | Corrective action |
| --- | --- |
| Cannot launch rxdas | Check the packaged tool or the SDK on PATH. |
| Cannot read classlib.rxbin | Run the disassembler independently against the intended library. |
| Unknown cREXX class | Check the full name and the exported factory. |
| Duplicate declaration | Compare local aliases after case folding and identifier truncation. |
| Unknown or ambiguous method | Check the receiver class, spelling and full method name in CIM mode. |
| Unsupported type or missing import | Import the concrete argument or result class. Inspect the actual signature if the problem persists. |
| Missing cREXX argument | Count required arguments beginning with the first explicit formal parameter. |
| Expected numeric cREXX argument | Supply a numeric expression. A TEXT containing digits still has type TEXT. |

A successful import does not certify every method. Each used signature is checked at the call. The bridge does not supply interface dispatch, arbitrary external library selection, array and binary parameters, or reference and EXPOSE parameter modes. A method may also depend on a service absent from the lean runtime. For example, use the full RXVM for clock-dependent operations when the lean installation lacks a clock service.

For a Simula subclass that uses an SDK object, give a Simula prefix a field holding that object. The [next chapter](integration.md) develops this arrangement and its installation procedure.

---

[Previous](members.md) · [Contents](README.md) · [Next — Chapter 15. Combining and Installing Class Libraries](integration.md)
