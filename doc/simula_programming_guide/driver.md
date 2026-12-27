# Chapter 11. Invoking the Compiler and Running a Job

*Simula 67 Programming Guide* · [Contents](README.md) · [Index](index.md)

A shop receives a new file of orders every morning. The program that totals them changes perhaps once a month. During development you may want one command to compile the program and print today's total. In daily operation you want to run the approved program with a new input file. This chapter sets up both jobs.

## Prepare a work directory

Use the directory containing `simc` as the current directory. The supplied [source files](../../examples/guide/README.md) are under `examples/guide` in the checkout. If you have only the base package, create the same directories beside the driver and save the listings under the names shown. The shell commands in Part Four use macOS or Linux. Windows commands below use Command Prompt.

**Listing 11.1 — [batch.sim](../../examples/guide/batch.sim)**

```simula
begin
    integer jobs, pages;
    jobs := inint;
    while jobs > 0 do begin
        pages := pages+inint;
        jobs := jobs-1
    end;
    outtext("Pages"); outint(pages,4); outimage
end
```

The first integer counts the orders. The remaining integers give the page counts. Supply exactly three orders for the first run. A fourth page count would be left unread. A missing count would cause an attempt to read beyond the supplied data.

```sh
mkdir -p build/guide/lib
printf '3 4 2 1\n' >build/guide/orders.dat
./simc --run examples/guide/batch.sim build/guide/batch.rxbin \
    <build/guide/orders.dat >build/guide/report.txt
cat build/guide/report.txt
```

On Windows, start in the directory containing `simc.exe`. Use one line for each command. A caret at the end of a line continues the command in Command Prompt.

```text
mkdir build\guide\lib
>build\guide\orders.dat echo 3 4 2 1
.\simc.exe --run examples\guide\batch.sim build\guide\batch.rxbin ^
    <build\guide\orders.dat >build\guide\report.txt
type build\guide\report.txt
```

**Expected report**

```text
Pages   7
```

There are three spaces before the 7. OUTINT right-adjusts a single digit in a field of four positions. Redirection is performed by the shell. The compiler reads the named source file. The running program receives the orders on standard input and writes its report on standard output.

## Code the command

```text
simc [action] [options] [--] input-file [output-file]
simc --run [options] [--] input-file [output-file] -- [argument ...]
```

Read the brackets as optional items. Enter one action at most. Actions and options may be interspersed before the first filename. The driver accepts one or two hyphens, so `-run` and `--run` have the same effect. Use lower-case option names. A value occupies the next argument. Write `--lib build/guide/lib`, with a space, and quote a path containing blanks as one argument.

With `--run`, a second use of `--` is available after the filenames. It introduces [program arguments](running.md#pass-program-arguments).

The first ordinary operand ends option processing. For example, in `simc job.sim --run` the second operand names an output file. The driver can therefore write assembly to a file literally named `--run`. Put the action first. To translate a file named `-trial.sim`, issue `./simc --rxas -- -trial.sim trial.rxas`. The double hyphen by itself ends option processing.

Use `./simc --help` to list the actions and options of the installed driver. The option list is particularly useful when the development machine and the machine running the job were installed at different times.

## Select the stopping point

For input `src/job.sim` and no output operand the following names apply. On Windows the native program normally has the suffix `.exe`.

| Action | Last operation and retained product |
| --- | --- |
| `--rxas` or no action | Translate to `src/job.rxas`. Stop before assembly. |
| `--rxbin` | Assemble and retain `src/job.rxbin`. No input records are read by the application. |
| `--run` | Publish `src/job.rxbin`, then execute it with the lean runner. |
| `--native` | Assemble and link `src/job`. Run it in a separate step. |
| `--module` | Translate a library member to `src/job.smi`. The source must describe a member. |
| `--crexx` | Export `src/job.smi` as `src/job.rxbin` for cREXX import. The output basename supplies the namespace. |
| `--relink` | For input `src/job.rxas`, replace linked procedure bodies and write `src/job.linked.rxas`. |

The default stem is obtained by removing the final extension of the input filename. Thus `today.v2.sim` gives `today.v2.rxbin` with `--rxbin`. If the default native output would have the same name as the source, the driver adds `.out`. An explicit output operand supplies the complete filename. Its suffix has no effect on the action. Create the parent directory first.

Do not combine `--rxbin` with `--run`. The latter already keeps the bytecode. To retain both assembly and bytecode, translate twice with distinct output names or assemble the saved RXAS with the SDK.

## Separate translation from execution

Compile once and use a different input file for the second day.

```sh
./simc --rxbin examples/guide/batch.sim build/guide/batch.rxbin
printf '2 6 5\n' >build/guide/tomorrow.dat
./rxlean build/guide/batch.rxbin <build/guide/orders.dat
./rxlean build/guide/batch.rxbin <build/guide/tomorrow.dat
```

The packaged runner prints totals 7 and 11. In a source checkout use `rxlean` from PATH in place of `./rxlean`. On Windows use `.\rxlean.exe` from the package. The runner needs the bytecode, its runtime dependencies and the data. A change to `batch.sim` has no effect on these runs until a successful translation replaces the bytecode.

To inspect the boundary between the translator and the assembler, issue the following with a full SDK on PATH.

```sh
./simc --rxas examples/guide/batch.sim build/guide/batch.rxas
rxas build/guide/batch
rxvm build/guide/batch.rxbin <build/guide/orders.dat
```

RXAS contains generated VM instructions, procedure entries and runtime support. The assembler resolves instruction operands and emits bytecode. The VM executes that bytecode. An assembler diagnostic referring to a line of RXAS therefore uses a different line count from a Simula diagnostic. Keep the matching assembly when reporting a failure.

## Produce a host executable

```sh
./simc --native examples/guide/batch.sim build/guide/batch
build/guide/batch <build/guide/orders.dat
```

The driver first assembles the program. It then invokes `rxforge` with the lean runtime and a host C toolchain. On macOS and Linux the default compiler is `cc`. For example, prefix the first command with `CC=clang` to select clang. Supply an executable name in CC. The Windows driver uses `cl` in a configured x64 developer environment. See [Add native linking](installation.md#add-native-linking).

Two uses of the word native are easily confused. The action `--native` selects the deliverable. The option `--mode native` selects arithmetic. A native executable can use decimal arithmetic. For example, `./simc --native --mode decimal --digits 34 examples/guide/batch.sim build/guide/day` links an executable with decimal operations wherever the program uses real arithmetic. The integer page total is unchanged.

## Locate the component that failed

The driver invokes its own compiler stage using the original executable name. For assembly it checks for `bin/rxas-boot` relative to the installed driver. When that tool is present, the packaged runner belongs beside the driver and the native linker under `forge`. Otherwise the driver looks for the three tools on PATH. An incomplete installation can consequently select tools from another SDK. Keep the package together.

| Symptom | Action |
| --- | --- |
| Usage displayed before translation | Check the action count, spelling, missing values and number of file operands. |
| Cannot read the source | Check the current directory, quoting and input filename. |
| Cannot create a temporary directory | Create the output directory and check that it permits new files and directories. |
| Bytecode builds but execution fails | Run the saved bytecode directly with the same input. Check runtime libraries and the program's data. |
| Only native linking fails | Check the matching forge package, target architecture, C compiler and development libraries. |

## Use completion status in a batch job

A successful build returns zero. Invalid driver syntax normally returns 2. File and translation failures normally return 1. The assembler or runner can return another nonzero status. With `--run` a successful build is followed by execution and the final status comes from the program or runner. An application can itself return 1 or 2. Keep the failing step and its messages with the status.

The driver builds under a temporary directory beside the requested output and renames the product after a successful build. It checks for a directory as destination and protects the source and driver paths. If translation fails, yesterday's bytecode may still exist. An execution failure occurs after publication and can leave today's bytecode in place.

```sh
if ./simc --rxbin examples/guide/batch.sim build/guide/day.rxbin \
    2>build/guide/compile.log
then
    rxlean build/guide/day.rxbin <build/guide/orders.dat \
        >build/guide/day.new &&
        mv build/guide/day.new build/guide/day.txt
else
    cat build/guide/compile.log >&2
    exit 1
fi
```

This source-checkout job tests the build status before running the program. It publishes the report only after the runner succeeds. A shell opens a redirected output before starting the command, so redirecting straight to yesterday's report could destroy it even if compilation failed. For an unattended job, retain the input, source revision, exact command and standard error for each step.

---

[Previous](coroutines.md) · [Contents](README.md) · [Next — Chapter 12. Selecting Compiler and Runtime Options](options.md)
