# Chapter 1. Preparing and Running a Program

*Simula 67 Programming Guide* · [Contents](README.md) · [Index](index.md)

## Select an installation

With the [binary distribution](../../README.md#run-the-native-compiler), extract the base package and keep its directories together. On Windows use `.\simc.exe` in place of `./simc`. The base package supplies the assembler and lean bytecode runner. A standalone executable also requires the matching forge package and a C compiler.

With a source checkout, put the cREXX SDK tools on PATH and issue `make`. The [build instructions](../../README.md#build-the-native-compiler-from-source) describe the SDK layout. In either installation check `./simc --help`. Create an output directory called `build` if it does not exist.

## Make the first run

**Listing 1.1 — `shop.sim`**

```simula
begin
    integer pages;
    pages := 4+2+1;
    outtext("Pages");
    outint(pages,3);
    outimage
end
```

```sh
./simc --run shop.sim build/shop.rxbin
```

**Output**

```text
Pages  7
```

The declaration gives `pages` a type. The assignment forms the total. The next two calls place characters in the same output image. `OUTIMAGE` sends the image. Change the field width from 3 to 5 and run again. The figure moves two positions to the right.

## Keep the right product

| If you want to… | Issue this command |
| --- | --- |
| Inspect generated instructions | `./simc shop.sim build/shop.rxas` |
| Save bytecode for later | `./simc --rxbin shop.sim build/shop.rxbin` |
| Run saved bytecode with the SDK | `rxvm build/shop.rxbin` |
| Run saved bytecode with the package | `./rxlean build/shop.rxbin` |
| Produce a host executable | `./simc --native shop.sim build/shop` |

With the SDK you may assemble the saved RXAS separately by issuing `rxas build/shop`. This makes it possible to distinguish translation from assembly failures. A native executable is built for the host platform. Native **arithmetic** is a separate choice and applies to either kind of executable.

## Recognize an unsuccessful translation

Remove the separator after `integer pages` and translate again. The diagnostic may identify the next name because that is where the compiler discovers that the declaration cannot continue. Restore the separator before proceeding.

The driver publishes a new output file only after a successful build. A file left after a failed translation may therefore be an older program. In a command procedure use `&&` between compilation and execution, or select `--run`.

**Exercise 1.** Print the total number of pages and the number of orders on a single line. Use a slash between the two numbers. [Answer](answers.md#exercise-1).

---

[Previous](about.md) · [Contents](README.md) · [Next — Chapter 2. Reading Orders and Preparing a Report](orders.md)
