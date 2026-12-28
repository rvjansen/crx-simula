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

### Putting jobs in order

Three print jobs arrive in the order 1, 3, 2. Job 2 must go immediately before job 3. Each job carries its number in the attribute `id`.

```simula
simset begin
    link class Job(id); integer id; begin end;
    ref(head) line;
    ref(Job) a, b, c;
    ref(link) item, following;
    line :- new head;
    a :- new Job(1);
    c :- new Job(3);
    b :- new Job(2);
    a.into(line);
    c.follow(a);
    b.precede(c);
    outint(line.cardinal, 1); outimage;
    item :- line.first;
    while item =/= none do begin
        following :- item.suc;
        outint(item qua Job.id, 1);
        item.out;
        item :- following
    end;
    outimage;
    if line.empty then outtext("empty");
    outimage
end
```

The program prints

```text
3
123
empty
```

The first line counts the jobs. The second shows the order in which the loop removes them. The expression `item qua Job.id` reads the job number through a reference declared as `ref(link)`. The loop saves the next link in `following` before calling `item.out`. After removal, `item.suc` would give `NONE` even if more jobs remained in the queue.

### Moving a member to another set

A job can move from a waiting queue to a completed queue. Watch what happens to both counts when the same link is inserted a second time.

```simula
simset begin
    ref(head) waiting, completed;
    ref(link) job;
    ref(linkage) previous;
    waiting :- new head;
    completed :- new head;
    job :- new link;
    job.into(waiting);
    previous :- job.prev;
    if previous == waiting and job.pred == none then
        outtext("first");
    outimage;
    job.into(completed);
    outint(waiting.cardinal, 1);
    outint(completed.cardinal, 2); outimage;
    completed.clear;
    if job.prev == none then outtext("detached");
    outimage
end
```

The program prints `first`, `0 1` and `detached` on separate lines. The first member has no preceding member, so `PRED` gives `NONE`. Its `PREV` gives the head. Moving the job to `completed` automatically removes it from `waiting`. After `CLEAR` the variable `job` still refers to the same object.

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

### Running a process over time

A printer starts at time 2 and takes three time units to finish. The main program waits until time 6 to check the result.

```simula
simulation begin
    process class Printer;
    begin
        outtext("start "); outfix(time, 0, 1); outimage;
        hold(3);
        outtext("finish "); outfix(time, 0, 1); outimage
    end;
    ref(Printer) p;
    p :- new Printer;
    activate p at 2;
    hold(6);
    if p.terminated then begin
        outtext("checked "); outfix(time, 0, 1); outimage
    end
end
```

The program prints

```text
start 2
finish 5
checked 6
```

At time 0 the main program schedules the printer and then suspends itself for six time units. The printer starts at time 2. Its own `hold(3)` schedules it to continue at time 5. The main program's notice remains at time 6. The two delays overlap.

### Changing the order of events

Three processes each print one letter. The main program changes their order before any of them runs.

```simula
simulation begin
    process class Letter(ch); character ch;
    begin outchar(ch) end;
    ref(Letter) a, b, c;
    a :- new Letter('A');
    b :- new Letter('B');
    c :- new Letter('C');
    hold(2);
    activate a at 5;
    activate b delay 3;
    activate c at 5 prior;
    reactivate b before a;
    cancel(c);
    if c.idle then activate c after a;
    if b.nextev == a then outfix(b.evtime, 0, 1);
    outimage;
    hold(4); outimage
end
```

The program prints `5` and then `BAC`. At time 2, a delay of 3 reaches the same time as `at 5`. The table shows only the notices for time 5, in execution order.

| Statement | Order | Reason |
| --- | --- | --- |
| `activate a at 5` | A | A gets the first notice. |
| `activate b delay 3` | A B | B follows the existing notice. |
| `activate c at 5 prior` | C A B | PRIOR puts C first. |
| `reactivate b before a` | C B A | B moves immediately before A. |
| `cancel(c)` | B A | C loses its notice and becomes idle. |
| `activate c after a` | B A C | C gets a new notice after A. |

The test `b.nextev == a` confirms that A follows B. The first output line gives B's scheduled time. The final `hold(4)` lets the main program continue at time 6, after all three letters have been printed.

### Waking a process in a queue

A job waits for permission to start. The main program takes it out of the queue at time 2 and then schedules it.

```simula
simulation begin
    ref(head) line;
    process class Job;
    begin
        wait(line);
        outtext("running "); outfix(time, 0, 1); outimage
    end;
    ref(Job) j;
    line :- new head;
    activate new Job;
    hold(2);
    j :- line.first qua Job;
    j.out;
    if line.empty and j.idle then outtext("idle");
    outimage;
    activate j after current;
    hold(1)
end
```

The program prints `idle` and then `running 2`. At time 0 the job executes `wait(line)`, which has the effect of `into(line)` followed by `passivate`. At time 2, `j.out` removes the job from the queue. It still has no event notice. Here `current` is the main program process, so `activate j after current` gives the job the next turn at time 2. It continues at the statement following `wait(line)`.

The sequencing set and the user's HEAD have distinct purposes. A process waiting in a queue needs a new notice to execute again. See the [print-shop example](../simula_programming_guide/simulation.md).

---

[Previous](modules.md) · [Contents](README.md) · [Next — Chapter 10. Input, Output and External Files](io.md)
