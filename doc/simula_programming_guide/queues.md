# Chapter 5. Keeping a Waiting Line

*Simula 67 Programming Guide* · [Contents](README.md) · [Index](index.md)

The print shop needs a rule for choosing the next order. The following program puts three slips in a tray and takes them out in arrival order. It uses no clock. This is a useful intermediate test before adding simulated time.

**Listing 5.1 — `tray.sim`**

```simula
simset begin
    link class Slip(id); integer id; begin end;
    ref(head) tray;
    ref(Slip) s;
    integer i;
    tray :- new head;
    for i := 1 step 1 until 3 do begin
        s :- new Slip(i);
        s.into(tray)
    end;
    while not tray.empty do begin
        s :- tray.first qua Slip;
        s.out;
        outint(s.id,2)
    end;
    outimage
end
```

The line contains ` 1 2 3`. INTO puts the slip at the tail. FIRST selects the oldest slip. OUT disconnects it. The reference `s` still identifies the slip after OUT.

## Why qualification is required

A HEAD accepts links of different subclasses. The result of FIRST consequently does not by itself tell the compiler that the link has an `id`. Here every insertion is a Slip, so qualification by Slip is justified. For a mixed set, use `INSPECT` and a WHEN clause for each kind to be handled.

## Common errors

- Calling OUT before saving the selected reference makes it easy to process the new FIRST by mistake.
- Moving an object into a second HEAD removes it from the first. Keep separate link objects for independent lists.
- Repeating FIRST without removing or advancing leaves a nonempty queue unchanged.

**Exercise 4.** Keep the insertions unchanged but print the slips in reverse order. [Answer](answers.md#exercise-4).

In the next chapter each job will itself join the waiting line. The queue will contain only jobs that have arrived and cannot yet use the printer.

---

[Previous](objects.md) · [Contents](README.md) · [Next — Chapter 6. Simulating the Print Shop](simulation.md)
