# Appendix A. Answers to Exercises

*Simula 67 Programming Guide* · [Contents](README.md) · [Index](index.md)

## Exercise 1

Use `outint(pages,1); outchar('/'); outint(3,1); outimage` after computing pages. The line reads `7/3`. OUTCHAR advances the cursor by one. Only the last operation completes the line. [Return to Chapter 1](running.md).

## Exercise 2

With n zero the program prints `No orders`. Change the procedure body to `charge := max(15,10+3*p)`. The detail charges become 22, 16 and 15 cents. Only the last order is affected. The total is 53 cents. [Return to Chapter 2](orders.md).

## Exercise 3

Put the following declaration in the same block as Order, before the reference declarations.

```text
Order class House;
begin
    integer procedure price; price := 3*pages;
end;
```

After printing the first two charges, assign `regular :- new House(4)` and call `regular.print` again before OUTIMAGE. The third charge is 12 cents. No change to Order is required. If PRICE were ordinary, the prefix procedure PRINT would continue to use its own declaration. [Return to Chapter 4](objects.md).

## Exercise 4

Select `tray.last qua Slip` instead of `tray.first qua Slip`. Keep `s.out` and the loop test. Each iteration now removes the most recently inserted remaining slip. The output order is 3, 2, 1. [Return to Chapter 5](queues.md).

## Exercise 5

The revised service intervals are 0–2, 2–4 and 4–5. Waiting times are 0, 1 and 2, totalling 3. At minute 2 Job 2 is already waiting. If Job 3 arrives first it joins the tail. If the completion runs first the printer remains reserved for Job 2. In neither case can Job 3 pass it.

To prove this experimentally, print the job number and time on separate complete lines at arrival and dispatch. Avoid mixing this trace with a report line left open across HOLD. [Return to Chapter 6](simulation.md).

---

[Previous](integration.md) · [Contents](README.md) · [Next — Appendix B. Compiler Command Summary](commands.md)
