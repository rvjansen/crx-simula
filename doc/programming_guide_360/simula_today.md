# Simula 67 today

The Simula 67 compiler for the IBM System/360 and System/370 still
runs today, thanks in large part to Peter Sylvester.[^coop] This chapter
describes the changes that made it possible to run Release 12.00 on
MVS 3.8j under Hercules and on a modern IBM mainframe running z/OS.

## The Simula system on IBM mainframes

The compiler and the run-time system (RTS) were written mainly in
PL360.[^pl360] The original PL360 source was missing. Working from
the surviving load modules, Peter Sylvester reconstructed assembler
source for the compiler and run-time system. We can now assemble
them again, as described in Section 9.2.

### The Y2K problem

The historic version of Simula 67 version 12 needed to be run with a date between 1985 and 2000 because otherwise two problems would be encountered:

- the compiler had a startup routine which would fail
- dates would be displayed in the 20th century, with the *19* hardcoded in the PL360 source.

These have been patched by Jürgen Winkelmann and Peter Sylvester, and are no problem in the current distribution until the year 2100 comes around.

### ZYQENT

Where does a Simula program start? In the `SIMCG` procedure in
Appendix J we find `EP=ZYQENT` among the parameters passed to the
loader. This tells the loader to give control first to the run-time
system. Once it has set up the environment for the program, the
run-time system passes control to the compiled main program.

The original compiler put the name `ZYQENT` on the `END` card of the
object deck. This worked with the MVS linkage editor and loader. The
z/OS binder, however, expected the entry point named on that card to
be defined in one of the control sections of the same object module.
The definition of `ZYQENT` came from the run-time library.

Roger Bowler patched the compiler to leave the entry point blank on
the `END` card. With this patch the entry point for a main program
must be supplied separately. The loader accepts `EP=ZYQENT`, as in
our example. For the binder the corresponding control statement is
`ENTRY ZYQENT`. On MVS TK5 the original compiler and loader can be
used together without the patch.[^zyqent]

### Nulls and E1's

An array subscript out of bounds gives rise to message
`ZYQ014 ARRAY BOUNDS ERR` (Appendix C). In the original run-time
system the instruction which signalled this error occupied just two
bytes, `X'E10E'`. The first byte was an invalid operation code on
the System/360. The second was the error number, 14 in decimal.

An attempt to execute this instruction caused a program interruption.
The run-time system had arranged, by means of SPIE (Specify Program
Interruption Exits), to receive control on such an occasion. It could
now pick up the error number and print the diagnostic. A particularly
useful feature of this arrangement was that all the registers were
still available for the post-mortem dump.

In due course IBM assigned `X'E1'` to a six-byte instruction. With
the corresponding facility enabled on Hercules, the processor could
take the next four bytes of the program as part of the instruction.
The result depended on what happened to follow the error number.
In some cases the recovery routine was entered over and over again.

Peter Sylvester replaced the first byte by a null, `X'00'`, and
adapted the interruption handler accordingly. In the reconstructed
assembler source the macro call `XYZZY 14` now generates `X'000E'`.
The error number and the message remain the same.[^xyzzy]

[^zyqent]: Peter Sylvester, Simula 67 distribution notes, member `$$ZYQENT`, in `jan04.xmi`.

[^xyzzy]: Peter Sylvester, “Exception handling”, Simula 67 distribution notes. See also the `XYZZY` macro and the assembler listings of `ZYQENT` and `ZYQERR`.


[^pl360]: A systems programming language by Niklaus Wirth, designed for the implementation of ALGOL W at Stanford University.

[^coop]: Jay Moseley, Roger Bowler and Jürgen Winkelmann also contributed to this work.

## Installing Simula 67 on MVS 3.8j and z/OS

Peter Sylvester's distribution on the CBT Tape offers two ways
to install Release 12.00. One uses the original load library, with
a set of corrections to be applied to it. The other uses the reconstructed
assembler source. We shall first install the load modules. Section 9.2.5
describes how to assemble the system instead.[^cbt]

### Receiving the distribution

Unzip `CBT1061.zip` and transfer `FILE1061.XMI` in binary mode to a
sequential data set with `RECFM=FB` and `LRECL=80`. A translation from
ASCII to EBCDIC would corrupt the file. On MVS 3.8j (Turnkey 5,
Update 6) use `RECV370` to unload it into a partitioned data set.
On z/OS use the TSO/E command `RECEIVE`. For example, if the file was
uploaded to `USER.SIMULA.XMI`, enter

\begin{Verbatim}[fontsize=\small]
RECEIVE INDATASET('USER.SIMULA.XMI')
\end{Verbatim}

and reply to the request for restore parameters with

\begin{Verbatim}[fontsize=\small]
DSNAME('USER.FILE1061.PDS')
\end{Verbatim}

There are two receives involved. The first gives us the distribution
library, which contains the jobs, procedures and source programs.
One of its members, `SIMULA67`, is itself in transmit format. The
installation job performs the second receive, this time into a load
library.

### Preparing the load library

Read member `$$$DOC` and make working copies of the jobs. In the
examples below we use `USER.FILE1061.PDS` for `CBTHLQ.FILE1061.PDS`
and `USER.SIMLIB` for `SIMULA.SIMLIB`. Substitute your own names
throughout, including the control statements and procedure definitions.
Change the JOB cards, unit names and volume serials to suit the
installation.

**Member `$#ALLOC` deletes an existing library of the specified name.**
For a trial installation use a new name. The following allocation
uses the space and record format of Peter's job and leaves any
existing library alone. Supply a volume serial if required.

\begin{Verbatim}[fontsize=\small]
//ALLOC    EXEC PGM=IEFBR14
//SIMLIB   DD DSN=USER.SIMLIB,DISP=(NEW,CATLG,DELETE),
//            UNIT=SYSDA,SPACE=(CYL,(5,2,60)),
//            DCB=(DSORG=PO,RECFM=U,BLKSIZE=19069)
\end{Verbatim}

[^cbt]: Peter Sylvester, Simula 67 for IBM 360/370, CBT Tape File 1061, April 2026 distribution. See [CBT Tape downloads](https://www.cbttape.org/cbtdowns.htm) and [MVS Turnkey 5 Update 6](https://www.prince-webdesign.nl/tk5).

\clearpage

### Restoring Release 12.00

On **MVS 3.8j** submit `$#FRR370`. The SIMULA step calls `RECV370`.
Its XMITIN DD statement names `USER.FILE1061.PDS(SIMULA67)` and
SYSUT2 names the load library just allocated.

On **z/OS** submit `$#FRIDTF` instead. The SIMULA step runs TSO/E
under `IKJEFT1B`. Check that the DSNAME reply in SYSTSIN and the
SIMLIB DD statement name the same load library.

The remaining steps are common to both jobs. TWOLOOSE makes room
for the corrections in SIMCNT and SIMDEBUG. ZAPORISA runs AMASPZAP
with the compiler correction and the patches in member `$COMMONP`.
Check the verification messages before using the library. FIATLUX
compiles a short program. SALABIM uses an in-stream procedure to
run another program, so we can check the installation before putting
any procedures in a procedure library. Look for the line
`That's all, folks.` in the output.

### Selecting the procedures

Copy `SIM`, `SIMC`, `SIMCG`, `SIMCL`, `SIMCLG` and `SIMG` to a
procedure library and adjust the library references. The TK5
procedures reproduced in Appendix J refer to `SIMULA.LINKLIB`.
For this test make sure that the job selects the new procedures
and that their STEPLIB statements refer to `USER.SIMLIB`.

On z/OS put this statement between the JOB and EXEC statements
to try the edited procedures in USER.PROCLIB.

\begin{Verbatim}[fontsize=\small]
//CLLIB    JCLLIB ORDER=USER.PROCLIB
\end{Verbatim}

On MVS 3.8j use a procedure library searched by JES2. In either
case request `MSGLEVEL=(1,1)` on the JOB statement and check the
expanded JCL for the name of the load library. A successful run
with the old compiler proves very little about the new installation.

The choice of loader is important here (see 9.1.2). The CBT version
of SIMCG specifies `LOADER=HEWLDIA` for use on z/OS. On MVS 3.8j
change the default to `LOADER=LOADER` or override it on the EXEC
statement. The first test in member `$@TESTSG` then becomes

\begingroup
\setmonofont[Scale=0.82]{IBM Plex Mono}
\begin{Verbatim}[fontsize=\small]
//HELLO    EXEC SIMCG,LOADER=LOADER
//SIM.SYSIN DD *
begin outtext("Hello, World"); outimage end
/*
\end{Verbatim}
\endgroup

On z/OS omit the override. Look for `Hello, World` in the GO output.
The two remaining programs in `$@TESTSG` should print their own source.

\clearpage

### Assembling from source

Start with an empty load library. On MVS 3.8j use `$#ASFRTS`
and `$#ASFSIM` for Assembler F (`IFOX00`). Check the references to
volumes `TK5RES` and `TK5DLB`. On z/OS use `$#ASHRTS` and
`$#ASHSIM` for the High Level Assembler (`ASMA90`).

Each RTS member contains **two jobs**. Run both in the order given
and check their listings before submitting the SIM member. This
last job builds the compiler, SIMCNT and SIMDEBUG. Install and test
the procedures as described above.

The jobs `$#DEFASF` and `$#DEFASH` allow us to change the compiler
and run-time defaults later, using Assembler F and HLASM respectively.
For an individual application we can also place a private copy of
`ZYQDEFLT` in the library specified by EXLIB on the SIMCL procedure.

### Checking the installation

The following tests exercise different parts of the system. They
apply to either method of installation.

`$@TESTSL`
: The first step invokes SIMCLG. The next two calls separate the
compilation and linkage editing from the execution of the program.

\begingroup
\setmonofont[Scale=0.82]{IBM Plex Mono}
\begin{Verbatim}[fontsize=\small]
//MAIN     EXEC SIMCL,PROG=HELLO
//SIM.SYSIN DD *
begin outtext("Hello, world"); outimage end
/*
//RUN      EXEC SIMG,PROG=HELLO
\end{Verbatim}
\endgroup

SIMCL and SIMCLG call the legacy linkage editor by the name
`HEWLF064` on both systems. If the first greeting appears but the
second does not, check the linkage editor listing and the library
and member names used by MAIN and RUN.

`$@TESTSI`
: This job invokes the SIM procedure with `P=4`. SIMCNT processes
four programs in a single job step. Check that the listing reaches
the fourth program.

`$@TESTSB`
: Some programs in this job deliberately cause run-time errors.
For example, the FIXDIV step tests division by zero. Here we want
to see how the run-time system reports the error (see 9.1.3).

For interactive use the distribution supplies the CLISTs `#SIM` and
`#SIMDBUG`. The IEBCOPY example in `$$$DOC` copies them to a CLIST
library under the names SIM and SIMDEBUG. Adjust their library
references as well. If the TSO logon procedure has a STEPLIB,
check that SIMCNT and SIMDEBUG can load the compiler module SIMULA.
