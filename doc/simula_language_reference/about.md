# About This Book

*Simula 67 Language Reference* · [Contents](README.md) · [Index](index.md)

This volume describes Simula 67 as accepted by crx-simula **simc**. It is intended for programmers maintaining existing source, authors of new class libraries and people comparing results with an IBM System/360 or System/370 installation. The compiler is called `simc` (simc.exe on the windows operating system). The implementation target is IBM Simula 67 Release 12.

For downloads, installation and a test run, see [Chapter 0, Installing crx-Simula 67](../simula_programming_guide/installation.md), in the Programming Guide. Consult the [Programming Guide](../simula_programming_guide/README.md) for a first program, operating procedures and worked problems. This volume answers questions such as which declaration an identifier denotes, when an actual parameter is evaluated and what a file operation changes.

## Arrangement

Part One defines the source conventions and the execution model. Part Two gives the rules for data, expressions, statements, procedures and classes. Part Three describes the facilities supplied by the system. The appendixes collect implementation limits, terminology and an alphabetical index.

The following distinctions apply throughout.

| Term | Meaning in this book |
| --- | --- |
| Default | The result with no compatibility options |
| IBM option | A selectable rule intended to reproduce a particular Release 12 convention |
| Extension | A facility on which portable historical source should not depend |
| Restriction | A limit or incomplete facility in this compiler or its runtime |

The [IBM comparison records](../../tests/ibm/README.md) identify the jobs used to establish individual results. An observed result for one job does not establish compatibility for all operands or devices. [Appendix C](comparison.md) compares this implementation with the 1970 report. The [Common Base Language tests](../../tests/conformance/README.md) provide a second, independent way of locating small examples.

## How to read a format

`UPPER CASE` denotes a source word. Lower-case names stand for items the programmer supplies. Square brackets enclose an optional part. Braces followed by an ellipsis denote repetition zero or more times. A vertical bar separates alternatives. Parentheses, commas and semicolons in a format are source characters. A period at the end of prose is punctuation.

```text
REF ( class-name ) identifier { , identifier }...
```

For example, `ref(Job) first,last` declares two variables. The brackets and braces of this book are never punched or typed. Formats describe the feature under discussion. For a complete compilation unit use a program or an external module.

**Programming note.** Upper and lower case in the examples distinguish names for the reader. Case has no significance in an identifier. It is significant in quoted data.

---

[Contents](README.md) · [Next — Chapter 0. The invention of object orientation](history.md)
