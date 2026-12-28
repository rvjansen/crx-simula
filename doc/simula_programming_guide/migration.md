# Chapter 8. Converting a Card Program

*Simula 67 Programming Guide* · [Contents](README.md) · [Index](index.md)

## Separate the three kinds of records

A job listing can contain control statements, program text and data. For a multi-step deck or a translation outside IBM mode, make a separate file for the Simula source. Retain the data records in their original order in another file. Make a note of each DD name, record format and logical record length. Translate the control information into compiler options and host file selections.

For IBM-1047 source, use `./simc --source-encoding cp1047 --run sample.sim`. For a job deck the same encoding applies to JCL, source and in-stream data. If the host already converts the file to UTF-8, use the default. Convert other EBCDIC code pages to UTF-8 before translation. Selecting `--charset ebcdic` alone cannot make an EBCDIC source deck readable.

## Run a job deck directly

In `--mode ibm370` the driver recognizes a decoded deck starting with `//` in columns 1 and 2. Initial empty lines are allowed. The following file, saved as `sample.jcl`, supplies both the source and the input to the program.

```text
//DEMO JOB
//STEP EXEC SIMCG
//SIM.SYSIN DD *
begin outint(inint,2); outimage end
/*
//GO.SYSIN DD *
42
/*
//
```

```sh
./simc --mode ibm370 --run sample.jcl build/sample.rxbin
```

The expected report is 42. The driver extracts one source section introduced by `//SIM.SYSIN DD *` or `//SYSIN DD *`. It keeps the original source line numbers for diagnostics. A card starting with `/*` ends the section. A new `//` control card also ends it. These markers must start in column 1. Indent a Simula integer division operator if it would otherwise begin a source card.

With `--run`, the optional following `//GO.SYSIN DD *` section supplies the program's standard input in place of redirected or terminal input. With no GO section the driver passes through the usual standard input. The data are not stored in the bytecode or executable. To repeat the run with a different value, supply it directly to the runner.

```sh
echo 17 | rxlean build/sample.rxbin
```

Select `--cards` to discard source sequence numbers and `--sysin-cards` to give the running program 80-column images. These are independent choices. For a complete example, run the [Appendix I index builder](../programming_guide_360/jcl/appendix-i.jcl) from the repository root.

```sh
./simc --mode ibm370 --cards --sysin-cards --ibm-scope --run \
    doc/programming_guide_360/jcl/appendix-i.jcl build/index.rxbin
```

Compare the fourteen output lines with the [archived report](../../tests/ibm/appendix-i.txt). The command selects execution. The EXEC card does not start a program. The driver reads [diagnostic parameters](debugging.md#run-a-job-deck) from EXEC cards. Other job controls do not set compiler options or allocate host files. Multiple source sections, repeated GO input and unsupported SYSIN forms such as DD DSN are rejected. For such jobs, separate the steps and supply the files explicitly.

## Make the first comparison

A useful initial run leaves arithmetic and scheduling out of the comparison. The following program counts page quantities punched in columns 4 through 6. The two-character order code occupies columns 1 and 2. Column 3 is blank.

**Listing 8.1 — `cards.sim`**

```simula
begin
    text code,quantity;
    integer total;
    inspect sysin do begin
        code :- image.sub(1,2);
        quantity :- image.sub(4,3)
    end;
    total := 0;
    inimage;
    while not endfile do begin
        outtext(code);
        total := total+quantity.getint;
        inimage
    end;
    outint(total,4); outimage
end
```

```sh
printf 'AA 004\nBB 002\nCC 001\n' | ./simc --cards --sysin-cards --run cards.sim build/cards-book.rxbin
```

Expect `AABBCC   7`. The fields remain attached to the card image when INIMAGE supplies a new card. The 72-column source option and 80-column data option operate at different stages.

## Introduce compatibility options separately

| Observed difference | Trial |
| --- | --- |
| Sequence numbers read as tokens | `--cards` |
| A saved field sees the wrong part of the record | Check its origin and width, then try `--sysin-cards` |
| Two long names coincide | Check the first twelve characters. Use `--cim` for source requiring long names. |
| A character comparison changes a branch | Compare `--charset unicode` with `--charset ebcdic` |
| A loop makes an extra pass | Compare arithmetic modes, retaining the same character mode |
| A prefix is accepted locally but rejected by IBM | Try `--ibm-scope` |
| A switch passed as a label changes the route | Try `--ibm-labels` |

**Note.** IBM arithmetic normally selects EBCDIC character comparisons. Specify the character mode explicitly when investigating only the arithmetic. CIM mode also affects the default character selection.

## Compare a recorded transfer

```sh
./simc --run tests/ibm/control/switch.sim build/default-switch.rxbin
./simc --ibm-labels --run tests/ibm/control/switch.sim build/ibm-switch.rxbin
```

The first line is `Y` and the second is `XY`. Inspect the [source](../../tests/ibm/control/switch.sim). The switch index is 2 in both runs. The difference is the transfer through a default LABEL parameter. An explicit NAME specification makes a different contract with the caller.

## Transfer a data file

For fixed CP037 records choose the access method on the file object before OPEN. Check whether the file contains fixed images, record descriptors, carriage-control bytes or host newline characters. In particular, a variable-length descriptor includes its own four bytes. A file with blocked records needs conversion before use. See [IBM record options](../io.md#ibm-record-options).

Retain a sample of the original bytes and compare at least one short record, one full record and the end condition. A listing that looks correct on a terminal can conceal a wrong record length.

---

[Previous](libraries.md) · [Contents](README.md) · [Next — Chapter 9. Problem Determination and Storage](diagnosis.md)
