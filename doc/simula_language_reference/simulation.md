# Chapter 9. Sequencing, SIMSET and SIMULATION

*Simula 67 Language Reference* · [Contents](README.md) · [Index](index.md)

## Coroutines

Execution of `NEW` enters the operation rule. A class body that executes `DETACH` can yield before completion. The suspended point and the local procedure activations leading to it are retained. The next transfer to that object continues after the suspension.

| Operation | Purpose |
| --- | --- |
| `DETACH` | Give up control of the current component |
| `CALL(r)` | Attach a detached component to the caller. Detachment or completion returns control along the call chain. |
| `RESUME(r)` | Transfer control between components of a quasi-parallel system |

A terminated body cannot be restarted by resuming it. A procedure call, a coroutine transfer and an event-list operation have different effects. In particular, DETACH alone assigns no simulated time.

```simula
begin
    class Reader;
    begin
        outtext("A"); detach; outtext("C")
    end;
    ref(Reader) r;
    r :- new Reader;
    outtext("B"); call(r); outimage
end
```

The result is `ABC`. The prefix of a class and the place from which a suspended method is invoked can affect the object detached. `--ibm-scope` selects the lexical IBM rule. Transfers across suspended frames have [compatibility limits](limits.md).

## SIMSET

LINKAGE is the common prefix of HEAD and LINK. A `REF(LINKAGE)` variable can designate either. A `HEAD` anchors an ordered set. A `LINK` object has one membership at a time. Use `LINK CLASS Job` to provide application fields. Keep a second link object if a record must occur independently in two queues.

| Operation | Effect |
| --- | --- |
| `x.INTO(h)` | Move x to the end of h |
| `x.OUT` | Remove x from its set |
| `x.FOLLOW(y)`, `x.PRECEDE(y)` | Place x immediately after or before y |
| `x.SUC`, `x.PRED` | Return a neighbouring link, or NONE at the corresponding end |
| `x.PREV` | Return the predecessor including the head, or NONE if detached from the set |
| `h.FIRST`, `h.LAST` | Return a boundary link, or NONE on an empty set |
| `h.EMPTY`, `h.CARDINAL` | Report emptiness or member count |
| `h.CLEAR` | Disconnect the members |

For a single member a in head h, both `h.SUC` and `h.PRED` designate a. Both `a.SUC` and `a.PRED` yield NONE. By contrast, `a.PREV` designates h. On an empty head `h.PREV` designates h itself. See [the set example](comparison.md#sets-and-processes).

Removing a link changes its neighbours. Save `x.SUC` before removal if traversal is to continue at that link. A reference retained elsewhere remains usable after removal.

## SIMULATION

`SIMULATION` supplies the set facilities and a sequencing set of event notices. Use `PROCESS CLASS` to declare an independently schedulable activity. An instance created by NEW can be scheduled with ACTIVATE. `TIME` is the model clock. `CURRENT` is the executing process and `MAIN` identifies the main program process.

```text
ACTIVATE process [ scheduling-clause ]
REACTIVATE process [ scheduling-clause ]
scheduling-clause = AT time-expression [ PRIOR ]
                  | DELAY interval [ PRIOR ]
                  | BEFORE process | AFTER process
```

ACTIVATE schedules an idle process. REACTIVATE can also replace a pending notice. AT gives an absolute time and DELAY an interval from the present time. A time earlier than TIME is treated as TIME. ACTIVATE leaves a process that already has a notice in its existing position. Use REACTIVATE to change its position. At equal times an ordinary time insertion follows existing notices. PRIOR puts it ahead. BEFORE and AFTER specify a neighbour directly. Immediate activation can interrupt the current process, which retains a notice. See [event order](../../tests/order.sim) and [preemption](../../tests/preempt.sim).

| Operation | Effect |
| --- | --- |
| `HOLD(d)` | Schedule the current continuation after interval d |
| `PASSIVATE` | Remove the current notice until another process schedules this one |
| `WAIT(h)` | Join h and passivate |
| `CANCEL(p)` | Remove p's scheduled notice |
| `p.IDLE` | Test for absence of a notice |
| `p.EVTIME` | Obtain the scheduled time of a scheduled process |
| `p.NEXTEV` | Obtain the next scheduled process, or NONE |
| `p.TERMINATED` | Test whether the operation rule has completed |

The sequencing set and the user's HEAD have distinct purposes. A process waiting in a queue needs a new notice to execute again. See the [print-shop example](../simula_programming_guide/simulation.md).

---

[Previous](modules.md) · [Contents](README.md) · [Next — Chapter 10. Input, Output and External Files](io.md)
