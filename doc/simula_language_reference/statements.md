# Chapter 5. Statements and Transfers of Control

*Simula 67 Language Reference* · [Contents](README.md) · [Index](index.md)

## Selection and repetition

```text
IF condition THEN statement [ ELSE statement ]
WHILE condition DO statement
FOR variable := element { , element }... DO statement
FOR reference :- object-element { , object-element }... DO statement
object-element = object-expression [ WHILE condition ]
element = expression
        | initial STEP increment UNTIL bound
        | expression WHILE condition
```

A condition is Boolean. Put a group of statements in `BEGIN ... END` to make it one branch or one loop body. A semicolon before `ELSE` ends the preceding statement prematurely.

`WHILE` tests before each execution. A FOR list processes elements in order. A simple expression supplies one control value. A step element moves towards an inclusive bound according to the sign of the increment. A WHILE element assigns the next value before testing its condition. A zero increment may prevent termination.

Use `:-` for an object reference control variable. For example, if a and b refer to objects with an integer attribute n, `for x :- a,b do outint(x.n,1)` visits the two objects in order. With `a while false,b` the loop assigns a, skips the body for that element and proceeds to b. STEP and UNTIL belong to arithmetic elements.

```simula
begin
    integer i;
    for i := 8, 3 step -1 until 1 do outint(i,2);
    outimage
end
```

The values are 8, 3, 2 and 1. Real control values are subject to accumulated rounding. When a prescribed number of repetitions matters, use an integer counter and compute a real value from it.

## Procedure and object statements

A procedure statement invokes a procedure for its effects. A qualified statement such as `q.into(line)` selects an operation on an object. `NEW` may also occur as a statement when the effect of executing the class body is sufficient. A reference is required to reach a detached object again.

## Labels and switches

```text
label-name : statement
SWITCH switch-name := destination { , destination }... ;
GO TO destination
GOTO destination
```

A label identifies a point in a particular activation. A switch is an indexed list of destinations. Selection begins at 1. A conditional destination selects one arm, and only the selected switch entry is evaluated in its declaring environment.

```simula
begin
    switch route := reject,accept;
    goto route(2);
    reject: outtext("R");
    accept: outtext("A"); outimage
end
```

This prints `A`. With an out-of-range index the transfer falls through, so both output statements execute. A label does not end a preceding branch.

A nonlocal transfer may abandon intervening procedure calls. A label belonging to a returned activation is invalid, even when the procedure has since been entered again. An attempt to transfer into a suspended resumer may also fail. See [label lifetime](../../tests/expired.sim) and [the suspended transfer example](../../tests/jumpresume.sim).

**IBM option.** `--ibm-labels` changes the treatment of a bare switch element passed as a default LABEL argument. In the [comparison case](../../tests/ibm/control/switch.sim) the default prints `Y` and the option prints `XY`. An explicit NAME LABEL parameter re-evaluates the index at each use in both modes.

---

[Previous](text.md) · [Contents](README.md) · [Next — Chapter 6. Procedures and Parameters](procedures.md)
