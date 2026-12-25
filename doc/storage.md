# Runtime storage management

Recompile existing programs to enable automatic collection. The runtime
uses the cREXX attribute instructions.

    make storage
    ./simc tests/gcload.sim build/customers.rxas
    rxas build/customers
    SIMULA_GC_STATS=1 rxvm build/customers

The environment setting requests one final collection and appends the
statistics to standard output. Leave it unset when comparing application
output. Allocation pressure still triggers collection.

## The BITS enquiry

Declare `external assembly integer procedure bits;` to estimate free
Simula storage in bits. The initial budget defaults to 761,416 bytes,
the free space measured at the start of the [IBM probe](../tests/enquiries/freebits.sim).
The IBM loader's available space varies with the program and job.
Set `SIMULA_STORAGE_BYTES` to a decimal number from 0 to 268435455
to choose a different budget. For example, to model a 512 KiB pool, run

    SIMULA_STORAGE_BYTES=524288 rxvm program.rxbin

The budget affects only the enquiry. Programs can keep allocating after
BITS reaches zero. The result does not measure host memory or VM capacity.

The compiler requests a collection at the safe point before a statement
that evaluates BITS. Multiple enquiries in one statement share that
request. Collection can be deferred in contexts where temporary values
or continuations cannot be traced safely. Allocations made during the
expression can therefore still count toward the result.

The estimate counts each occupied TEXT frame once, including a 16-byte
header and contents rounded up to eight bytes. SUB views share the
charge. Ordinary objects have an eight-byte header plus estimated field
widths rounded to a doubleword. Main-program arrays in lexical scope
include their descriptors and padding, with 40 additional bytes for a
nested block containing arrays. Procedure activations, captured frames,
class-owned array payloads, file buffers and host allocation overhead
are outside this model. Use changes in BITS to compare storage usage
across calls.

## How it works

An object reference is an integer slot shared by its class tag, field
vectors and continuation storage. TEXT descriptors have a separate frame
number, offset and cursor. Neither identifier changes during collection.
Free stacks let later allocations reuse slots without moving live objects.
Vector capacity can remain at its high-water mark.

The first collection becomes due after 256 object, nonempty TEXT or
captured-frame allocations. The next threshold is 256 plus the retained
object and TEXT counts. Checks run between main-program statements,
including loop iterations. Two other execution paths can collect before
returning to main.

- A call from main to a procedure or function passes a flag after
  evaluating the arguments. The procedure consumes it on entry and can
  pass it to nested and recursive calls, remote methods and callbacks.
  A method keeps its receiver alive even if the caller's last reference
  changes. [P2 procedure objects](modules.md#procedure-object-versions)
  participate in the same checks. P1 calls and delayed NAME evaluations
  stop this propagation.
- When main or an eligible procedure enters the scheduler, it can collect
  after one event returns and before the next process leaves the queue.
  The scheduler also passes permission to the selected process for this
  dispatch only. During the event the collector marks the active process
  directly because it has already left the queue. Calls that may suspend
  inside the process do not inherit that permission.

At statement boundaries the collector traces REF and TEXT parameters,
local variables and arrays in scope. Before handing control to another
procedure or the scheduler, the caller saves references to its variable
cells on a stack. The collector reads each cell's current value, including
updates made by a nested procedure. The caller pops these entries before
handling a nonlocal transfer. Captured frames stay allocated until a
later collection outside the active procedure chain.

## Function calls in expressions

The caller can still need earlier arguments, a partially constructed object
or an operand held only in a temporary register. Each object slot and TEXT
frame records its allocation sequence number, renewed on reuse. A function
call saves the current sequence number. During that call the collector
traces all occupied slots allocated through that number, including any
new references stored in older objects. It also traces the function result
if it is a REF or TEXT. Newer unreachable allocations can be recycled.

Nested calls restore the previous limit on return, before handling a
nonlocal jump. This conservative approach can retain unrelated objects for
the duration of a call. [gcexpression](../tests/gcexpression.sim) exercises
nested function results, constructor arguments and TEXT views.
[gcexit](../tests/gcexit.sim) checks reclamation after a GOTO leaves an
unfinished expression.

## Parameter and receiver lifetimes

For NAME arguments the collector follows the caller's cells without
evaluating the actual expression. A FOR control variable passed by NAME
can refer to a field of an otherwise unreachable object. The loop records
the allocation sequence number after binding the variable. Collection
and nested calls protect allocations through that number while the loop
is active. The limit lives in a local register, so a jump leaving the loop
cannot strand a global limit. [gcnameloop](../tests/gcnameloop.sim)
checks two nested loops with temporary receivers and a procedure call.

LABEL parameters hold activation identifiers.
SWITCH entries and NAME LABEL arguments use their declaration environment.
The collector traces the environment without selecting a target.

INSPECT keeps a copy of the selected reference for the duration of its
branch. A prefixed block keeps its anonymous prefix object. The collector
traces these receivers through nested calls and saves their locations
when a process suspends. Leaving the block ends the receiver's lifetime
as a root.

The collector traces declared main-program references, arrays, TEXT
descriptors and scheduled processes. An iterative worklist follows
reference fields, enclosing objects, SIMSET links and TEXT views.
Unreachable cycles can be reclaimed. Sweeping clears old field values,
saved continuations and dead backing strings. File objects keep their
slots for the lifetime of the program.

Saved VM registers and references into procedure activations can hold
additional pointers. For direct DETACH, HOLD, WAIT or PASSIVATE statements
in class bodies, the compiler records the class, continuation number and
live local REF and TEXT registers when exactly one state is emitted.
This includes suspension inside loops and nested blocks. The collector
traces their saved cells alongside the persistent fields. In
[gcsuspended](../tests/gcsuspended.sim),
the event queue keeps the watcher alive through 4,000 temporary allocations.
The test checks its TEXT and REF fields after resumption.
The [inherited case](../tests/gcinherited.sim) also traces fields initialized
by a process prefix. [gcclass](../tests/gcclass.sim) suspends in the
prefix itself. The saved state belongs to the concrete child class.
Tracing it keeps a TEXT slice and an object parameter alive across
2,000 allocations before CALL, then reclaims them after the last
reference disappears. The test allows at most 300 slots for 4,002
allocations and requires zero deferred sweeps.

Implicit INNER at the end of the prefix leaves no following statements
that could use temporary values. With explicit INNER, a prefix can still
need a temporary after the child returns. [gcinner](../tests/gcinner.sim)
checks that the collector defers while the child is suspended and
reclaims the objects after CALL.

[gcprocedure](../tests/gcprocedure.sim) checks that temporary objects and
TEXT frames are recycled during one procedure call.
[gcrecursive](../tests/gcrecursive.sim) checks five recursive activations
and a nested procedure that replaces two of its caller's variables.
[gccallback](../tests/gccallback.sim) tests a nonlocal GOTO through a
callback followed by another callback that forces collection.
[gcqueue](../tests/gcqueue.sim) runs 4,000 suspensions twice, first during
a main-program HOLD and then during a procedure's HOLD. It checks both
the suspended process and the waiting caller. The tests bound slot counts
so a final collection at program exit alone cannot pass.

[gcname](../tests/gcname.sim) forwards writable NAME arguments recursively
and uses a counter to detect extra evaluations. [gcmethod](../tests/gcmethod.sim)
drops the global receiver reference before calling a virtual procedure
through a callback. [gcbusy](../tests/gcbusy.sim) resumes a process and
allocates 4,000 objects during one event without another HOLD.

[gcdesignators](../tests/gcdesignators.sim) checks normal return, nonlocal
jumps and lazy switch selection through a local index procedure.
[gcconnected](../tests/gcconnected.sim) clears the original reference
inside INSPECT and also tests an anonymous prefix. [gcinspect](../tests/gcinspect.sim)
keeps the selected object alive across a HOLD.

The [storage manifest](../tests/storage.txt) gives the source stem, expected
live object count and maximum object slots for each case. Everything after
`|` is the expected output, including any leading spaces.

If tracing reaches an unrecognized suspended state or an object
with a captured activation, collection defers the sweep of **all** pools.
It retries at up to four following safe points before backing off.
Once no such object is reachable, captured frames can be released as a
group. Long-lived suspended processes, conservative roots for nested
blocks and large live queues can therefore increase storage use.
There is no moving compaction.

## Parameters retained by local classes

A procedure-local class can refer to an argument long after both the
procedure and its caller have returned. The compiler detects local class
declarations while scanning procedure bodies. It conservatively keeps
caller cells for calls that pass NAME arguments, ordinary arrays, switches
or callbacks when those declarations are present. This can retain cells
even if a particular call creates no object.

Each receiving activation takes its own copy of the parameter descriptor.
A NAME descriptor and a nested callback still refer to the original cells.
An ordinary array parameter aliases its array directly. A VALUE array
has independent elements. The [combined regression](../tests/gcparameters.sim)
mutates the same cells through three routes after two calls have returned.
The test forces collection attempts while the workers are live, resumes
them, drops both references and checks that no captured frames remain.

## Reading the counters

* `collections` counts completed sweeps. `deferred` counts skipped sweeps.
* `objects`, `texts` and `frames` count allocations. Object allocations
  exclude the main process and dedicated file slots.
* `object_slots` and `text_slots` are high-water marks. `frame_peak` is
  the largest captured-frame pool observed at collection.
* The three `_live` counts include retained storage. If the last attempt
  deferred, they can include unreachable entries. The main simulation
  process occupies one object slot.
* `threshold` is the next pressure threshold. Zero means an immediate retry.

## Local measurements

The [customer test](../tests/gcload.sim) runs 100 buyers per batch.
Each waits for one simulated minute before paying for one to five packs
of feed. The main program advances three minutes per batch. For the
smaller run the batch count was changed from 1,000 to 100. Both runs
used the default arithmetic mode on macOS ARM64. Peak RSS was measured
with `/usr/bin/time -l` on rxvm, without statistics enabled.

| Buyers | Object slots | Peak RSS in bytes |
|---:|---:|---:|
| 10,000 | 456 | 10,911,744 |
| 100,000 | 456 | 10,944,512 |

These are local workload measurements. The IBM comparison covers the
smaller pet store applications. The storage tests check program output,
survivor counts and allocation bounds independently of IBM runtime details.
