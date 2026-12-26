# Chapter 16. Tracing and Measuring a Program

*Simula 67 Programming Guide* · [Contents](README.md) · [Index](index.md)

A report shows a wrong total. First find the assignment that last changed it. If the run ends prematurely, save the events leading up to the failure. If the result is correct but takes too long, count how often the program takes each path.

## Follow a value

Run the factorial example from the distribution directory.

```sh
./simc --run --trace --symbdump examples/factorial.sim \
    build/factorial.rxbin 2>build/factorial.log
```

The report still reads `6! = 720`. The last four lines of the log show how the result was obtained.

```text
TRACE line 4 ASSIGN N = 6
TRACE line 4 ASSIGN F = 720
SYMBDUMP
MAIN  F=720  N=7
```

The last trip through the body used 6. The step then advanced the control variable to 7, which failed the limit test. The trace records entry to the loop body with its control value. The dump shows the value after the loop.

The compiler puts the selected facilities in the program. They remain available when you run saved bytecode or a native executable. Supply the switches when compiling the main program. They do not apply to `--module` or `--relink`. A separately compiled procedure keeps its own code. Recompiled Simula class bodies participate in diagnostics. Calls inside a cREXX library remain outside the Simula listing.

## Keep the last events

Save this program as `build/range.sim`.

```simula
begin integer i; integer array a(1:2);
 i := 1; i := 2; i := 3;
 a(i) := 0
end
```

```sh
./simc --trace=2 --symbdump --run build/range.sim
```

The third assignment to I displaces the first in the two-entry buffer. The runtime prints the following lines on standard error before the VM reports the bounds error. The completion code remains 8.

```text
TRACE line 2 ASSIGN I = 2
TRACE line 2 ASSIGN I = 3
SYMBDUMP
MAIN  I=3
```

A successful run discards the buffer. A buffer holds events, so one line of source can occupy several entries. Choose a capacity between 0 and 999999. Zero turns off buffering. Use `--trace=-11` to skip the first eleven recorded assignments and start live output at the next event. On the factorial example this leaves just the two assignments shown above.

## Control tracing from the program

Declare the operations used by the block. The following program selects assignment messages and limits the live listing to two entries.

```simula
begin
 external assembly procedure trace, notrace,
     traceoff, traceon, symbdump;
 external assembly integer procedure tracecnt;
 integer i, total;
 traceoff; traceon(0);
 trace(2);
 for i := 1 step 1 until 4 do total := total+i;
 notrace;
 symbdump(4,"END OF LOOP");
 outint(tracecnt,3); outimage
end
```

The two live messages give I and TOTAL on the first trip. The count is 8. Stopping the listing leaves counting in effect. Compile with `--trace=20` as well if a history is required.

| Operation | Effect |
| --- | --- |
| `TRACE` | Start continuous output. |
| `TRACE(n)` | For positive n, print the next n eligible messages. Zero stops live output. |
| `TRACE(-n)` | Print up to n recent messages, oldest first, and empty the buffer. |
| `NOTRACE` | Stop live output. Keep collecting history. |
| `TRACEOFF` and `TRACEON` | Disable or enable up to 18 event numbers. Omit arguments to select all. |
| `TRACECNT` | Return the cumulative assignment count. An optional first argument sets a limit per assignment site. Negative values leave it unchanged. |
| `TRACETXT(0,"VALUE")` | Replace the assignment label with VALUE. The value follows automatically. |

Declare TRACETXT as an external assembly procedure without a result. The initial per-site limit is unlimited. The IBM column argument of TRACECNT is accepted for source compatibility. Output uses a fixed arrangement. TRACETXT supplies literal labels without IBM substitution characters.

### Select events

The numbers follow the 360/370 guide. The table gives the points observed by this compiler. For example, `TRACEOFF; TRACEON(17,20)` selects requested HOLD times and scheduler clock readings. Use TRACE to start the listing.

| Numbers | Events in numerical order |
| --- | --- |
| 0 | Assignment, including a FOR control value |
| 1 to 3 | Procedure entry, object generation, normal return |
| 4 to 7 | DETACH, RESUME, CALL, GO TO |
| 8 and 9 | Start and completion of a generated thunk |
| 10 to 13 | INNER, prefix start, first statement of a block, termination |
| 14 to 17 | PASSIVATE or WAIT, CANCEL, activation request, HOLD |
| 18 to 20 | AFTER, BEFORE, scheduler clock |
| 21 and 22 | Explicit set removal or clearing, insertion |

The listing records source operations. An activation request can leave the queue unchanged. A clock reading can repeat when processes are due at the same instant. The runtime does not list every internal link update, text edit or intermediate store in a chained assignment.

## Inspect the state

Use `--symbdump` to print the state at completion or on a handled runtime error. Use `SYMBDUMP` within the program to inspect a particular point. The procedure accepts a level and an optional text heading. All levels use the same compact layout.

Read the active procedure frames from the current invocation back to MAIN. Scalar values are snapshots at statement boundaries. A caller's snapshot can precede changes made by a callee. Suspended activations are omitted. The compiler avoids evaluating NAME expressions for display, since that could change the program.

A reference such as `P=#3` identifies an object slot. Look for its class and number below the frames. A subclass entry includes inherited scalar fields. Slots can be reused after collection. The listing omits array contents, private cREXX storage and the VM's internal control structures. Treat logs as program data, since they can contain text read from files.

## Count executions

```sh
./simc --run --profile examples/factorial.sim \
    build/profile.rxbin 2>build/profile.log
```

Find these entries in the profile.

```text
1 line 4 STATEMENT FOR
6 line 4 ASSIGN N
6 line 4 STATEMENT F
6 line 4 ASSIGN F
```

The FOR statement was entered once. Its body ran six times. The last two rows describe the same source operation at entry and after the store. To count statements use STATEMENT rows alone. A WHILE row counts tests, including the final false test. CALLING rows count procedure entries. Sites with zero executions are omitted. Counts measure frequency. They cannot establish elapsed time.

## Run a job deck

In IBM mode the driver recognizes diagnostic settings on EXEC cards and their continuation cards before the source section. This example requests a 200-event history, a symbolic dump and a profile.

```text
//STEP EXEC SIMCG,GOPARM='TRACE=200,SYMBDUMP=4',
//          PARM.SIM='SYMBDUMP=4'
```

GOPARM, PARM.GO and PARM.SIM contribute to one set of compile-time settings. TRACE without a value selects live output. A nonzero SYMBDUMP requests a dump. The value 4 also requests a profile. PROFILE selects the profile independently. Source line numbers count the physical cards. The driver does not run other job steps.

For the original listings and parameter conventions see [Debugging Aids](../programming_guide_360/debugging_aids.md) and [Dynamic Profile](../programming_guide_360/dynamic_profile.md) in the IBM volume.

---

[Previous](integration.md) · [Contents](README.md) · [Next — Appendix A. Answers to Exercises](answers.md)
