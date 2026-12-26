# Chapter 10. Passing Control Between Objects

*Simula 67 Programming Guide* · [Contents](README.md) · [Index](index.md)

The shop may receive a batch of orders from a reader that must remember its place between requests. A procedure can keep an index in an enclosing block. A coroutine offers another organization. Let the reader stop at each new order and continue when its customer asks for the next one.

**Listing 10.1 — `batch.sim`**

```simula
begin
    class Batch;
    begin
        integer pages;
        pages := 4; detach;
        pages := 2; detach;
        pages := 1; detach;
        pages := 0
    end;
    ref(Batch) b;
    integer total;
    total := 0;
    b :- new Batch;
    while b.pages > 0 do begin
        total := total+b.pages;
        call(b)
    end;
    outint(total,1); outimage
end
```

The result is `7`. In this example zero is an end signal agreed between the reader and its caller. It is not a special page count supplied by Simula. If zero-page jobs are legitimate, introduce a separate Boolean end indicator.

## Follow control, one transfer at a time

| Transfer | Statement at which the reader gives up control | Pages seen by caller | Total before next call |
| --- | --- | ---: | ---: |
| NEW Batch | First DETACH | 4 | 4 |
| First CALL | Second DETACH | 2 | 6 |
| Second CALL | Third DETACH | 1 | 7 |
| Third CALL | End of class body | 0 | 7 |

Notice the first row. The first request is the generation of the object. If a reader detached before assigning anything, the caller would need a priming call. If the caller made an extra priming call in this version, the first four pages would be lost.

## Choose a transfer mechanism

Use a procedure when a result and a return suffice. Use CALL and DETACH when one component supplies successive results to an identifiable caller. Use RESUME when control must move between cooperating components. For simulated activities separated by a model interval, use the event-list operations of SIMULATION. None of the three page counts above advances a model clock.

The [suspended procedure example](../../tests/continuation.sim) takes this further. A NAME argument can itself invoke a procedure that detaches. Earlier actual parameters must retain their values while the call is suspended. When tracing such a program, record the operation that resumes the component as well as the point at which it stopped.

---

[Previous](diagnosis.md) · [Contents](README.md) · [Next — Chapter 11. Invoking the Compiler and Running a Job](driver.md)
