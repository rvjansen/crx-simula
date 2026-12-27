# Chapter 1. Preparing and Running a Program

*Simula 67 Programming Guide* · [Contents](README.md) · [Index](index.md)

## Select an installation

Complete the [installation check](installation.md#check-the-installation) first. Work in the directory containing the driver and create a subdirectory called `build` for the results. On Windows substitute `.\simc.exe` for `./simc` in the examples.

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

## Read standard input

Save this program as `sum.sim`. Each call of ININT reads the next integer from SYSIN.

```simula
begin
    integer a, b;
    a := inint;
    b := inint;
    outint(a + b, 0);
    outimage
end;
```

```sh
echo "10 20" | ./simc --run sum.sim
```

The shell sends one line to the program, which prints `30`. You can also run `./simc --run sum.sim` and type the two numbers, or redirect a file with `< numbers.txt`.

## Pass program arguments

Use the crx-simula extensions ARGCOUNT and ARGUMENT when each value should keep its position on the command line. Save this example as `args.sim`.

```simula
begin
    integer i;
    for i := 1 step 1 until argcount do begin
        outtext(argument(i));
        outimage
    end
end;
```

```sh
./simc --run args.sim -- "North Sea" 20
```

Place `--` after the source and optional output filename. The shell quotes keep `North Sea` together. ARGCOUNT is 2 and ARGUMENT(2) returns the text `20`. The program prints two lines.

```text
North Sea
20
```

With no arguments the loop runs zero times. Keep indices between 1 and ARGCOUNT. These procedures leave SYSIN available for data.

To run the saved bytecode, use the runner's `-a` separator. A native executable takes its arguments directly.

```sh
rxlean args.rxbin -a "North Sea" 20
./simc --native args.sim build/args
./build/args "North Sea" 20
```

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

[Previous](installation.md) · [Contents](README.md) · [Next — Chapter 2. Reading Orders and Preparing a Report](orders.md)
