# Chapter 1. Preparing and Running a Program

*Simula 67 Programming Guide* · [Contents](README.md) · [Index](index.md)

## Run your first program in the browser

Open [the browser edition](installation.md#start-in-a-browser). The print
shop has three orders of four, two and one pages. Use the editor to total
the pages and then change the size of one order.

1. Choose **New**. Type `shop.sim` in the filename field and copy Listing 1.1
   below into **Source**. If you already have the listing in a UTF-8 file,
   choose **Open file** and select it instead.
2. Select **Compile & run**. Check **Output** for `Pages  7`. If the compiler
   reports an error, check the indicated line in **Source**, correct it
   and run again.
3. Change `4+2+1` to `4+2+3` and run again. The total should now be 9.
4. Change the filename to `shop9.sim` and choose **Download**. You can also
   press Command-S on a Mac or Ctrl-S on Windows or Linux. The browser
   saves a UTF-8 copy of the source. It adds `.sim` if you omit the extension.
5. Choose **New**, then **Open file**. Select the downloaded copy and run
   it again to verify that the change was saved.

**Open file** reads a copy into the editor. Editing leaves the original
file untouched. Download your changes before closing or reloading the
page. If you select another example with unsaved edits, cancel the
prompt to keep your work and download it first.

For the command-line exercises, put the original `shop.sim` in the
working directory described below.

## Prepare the working directory

The [installation check](installation.md#check-the-installation) leaves you in `shop`. If you start a new session, return to that directory. The examples throughout this book assume that `simc` is on `PATH` and that source files and compiler output share this directory.

## Run your first program

Save the following program as `shop.sim` in your working directory.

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

Compile and run the program with this command.

```sh
simc --run shop.sim
```

**Output**

```text
Pages  7
```

The declaration on line 2 gives the variable `pages` the type `integer`. The assignment forms the total. The next two calls place characters in the same output image. `OUTIMAGE` sends the image. Change the field width from 3 to 5 and run again. The figure moves two positions to the right.

## Program arguments

You can supply values to a program in two ways. The program can read data from standard input while it runs, or you can pass arguments on the command line when you start it.

### Read from standard input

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
echo 10 20 | simc --run sum.sim
```

The shell sends one line to the program, which prints `30`. You can also run `simc --run sum.sim` and type the two numbers. In Bash, Zsh and Command Prompt, `simc --run sum.sim < numbers.txt` reads from a file. In PowerShell, the equivalent is `Get-Content numbers.txt | simc --run sum.sim`.

### Pass command-line arguments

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
simc --run args.sim -- "North Sea" 20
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
simc --native args.sim
./args "North Sea" 20
```

Here `./args` runs the executable you just created in `shop`. On Windows the equivalent is `.\args.exe`. The compiler itself is already on `PATH`.

## Compiler output files

The compiler can produce three kinds of files from `shop.sim`. The choice depends on how you plan to use the result.

| Compiler command | Output file |
| --- | --- |
| `simc --rxas shop.sim` | `shop.rxas` contains the generated assembly instructions. |
| `simc --rxbin shop.sim` | `shop.rxbin` contains bytecode for a cREXX runner. |
| `simc --native shop.sim` | `shop` (`shop.exe` on Windows) runs directly on the host platform. |

The base package runs the saved bytecode with `rxlean shop.rxbin`. The SDK uses `rxvm shop.rxbin`.

The SDK also lets you assemble the `.rxas` file separately with `rxas shop`. This helps identify whether an error occurred during translation or assembly.

Native **arithmetic** is a separate option available for both bytecode and native executables.

## Recognize an unsuccessful translation

If you omit the semicolon after `integer pages` on line 2 of `shop.sim`, the command `simc --run shop.sim` produces this message.

```text
SIM305 E LINE 3: Expected ; near [PAGES]
```

The compiler reports line 3 because it encounters `pages` at the start of the assignment while still expecting a semicolon. The correction belongs at the end of line 2, where the declaration should read `integer pages;`.

The message shows `PAGES` because the compiler converts identifiers to upper case as it reads them. In Simula, `pages`, `Pages` and `PAGES` all name the same variable.

The driver publishes a new output file only after a successful build. A file left after a failed translation may therefore be an older program. In a command procedure use `&&` between compilation and execution, or select `--run`.

**Exercise 1.** Print the total number of pages and the number of orders on a single line. Use a slash between the two numbers. [Answer](answers.md#exercise-1).

---

[Previous](installation.md) · [Contents](README.md) · [Next — Chapter 2. Reading Orders and Preparing a Report](orders.md)
