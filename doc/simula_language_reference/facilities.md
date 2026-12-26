# Chapter 11. Standard Procedures and Enquiries

*Simula 67 Language Reference* · [Contents](README.md) · [Index](index.md)

This directory groups operations by the quantity on which they act. Image operations are in [Input and output](io.md). Text attributes are in [Characters and text](text.md). For optional procedures supplied through EXTERNAL ASSEMBLY see the [library catalogue](../external-procedures.md).

## Arithmetic

| Designator | Purpose |
| --- | --- |
| `ABS(x)`, `SIGN(x)` | Magnitude and sign |
| `ENTIER(x)` | Greatest integer less than or equal to x |
| `MOD(i,j)`, `REM(i,j)` | Integer remainders. A nonzero MOD has the sign of j and REM the sign of i. |
| `MIN(a,b,...)`, `MAX(a,b,...)` | Smallest or largest argument, up to 18 arguments |
| `SQRT(x)` | Square root |
| `LN(x)`, `EXP(x)` | Natural logarithm and exponential |
| `SIN(x)`, `COS(x)`, `TAN(x)` | Trigonometric functions with angles in radians |
| `ARCSIN(x)`, `ARCCOS(x)`, `ARCTAN(x)` | Inverse trigonometric functions |
| `SINH(x)`, `COSH(x)`, `TANH(x)` | Hyperbolic functions |

```simula
begin
    outint(entier(-1.25),3);
    outint(mod(-7,3),3);
    outint(rem(-7,3),3); outimage
end
```

Read the fields as −2, 2 and −1. To select a cyclic subscript from 1 through n for a possibly negative integer k, use `mod(k,n)+1` with n positive.

## Random drawing

The last argument u is an integer seed variable. The procedure updates it. Initialize the stream once and record the starting value, arithmetic mode and order of calls when reproducing an experiment.

| Designator | Result |
| --- | --- |
| `RANDINT(a,b,u)` | Integer draw between inclusive limits |
| `UNIFORM(a,b,u)` | Uniform real draw over the specified interval |
| `DRAW(p,u)` | Boolean draw with probability p of true |
| `NEGEXP(a,u)` | Negative exponential draw with rate a |
| `NORMAL(m,s,u)` | Normal draw with mean m and standard deviation s |
| `POISSON(a,u)` | Integer count with mean a, where a is nonnegative |
| `ERLANG(a,b,u)` | Waiting time with mean 1/a for positive rate a and shape b |
| `DISCRETE(A,u)` | First index with cumulative probability greater than the draw, or upper bound plus one |
| `LINEAR(A,B,u)` | Interpolated value of B at the probability drawn on A |
| `HISTD(A,u)` | Index drawn in proportion to the weights in A |

A zero seed starts at one. RANDINT uses multiplier 5 raised to power 13 and modulus 2 raised to power 32. In IBM mode signed 32-bit seeds and the high 24 bits for UNIFORM affect reproduction. The NORMAL calculation also differs between modes. The [dispatch records](../../tests/ibm/dispatch/release12.txt) provide comparison sequences.

POISSON counts exponential waiting times until their sum exceeds a. For a greater than 20 the compiler uses a normal draw with mean a and standard deviation SQRT(a), rounds to the nearest integer and replaces negative counts by zero. ERLANG sums b exponential terms of rate a times b. For a nonintegral b, use the integer part of b for the number of whole terms and its fractional part as the weight of one more term.

## Tabulated distributions and histograms

Use one-dimensional real arrays. Their lower bounds need not be one. DISCRETE takes nondecreasing cumulative probabilities. LINEAR takes strictly increasing probabilities from zero to one in A and corresponding increasing values in B. The two tables must have equal length. HISTD takes nonnegative weights with a positive sum. Each of these functions consumes one basic draw.

`HISTO(A,B,c,d)` is a procedure. It adds weight d to the bin for observation c without drawing a random number. Supply increasing boundaries in B and one more element in A than in B. The first boundary strictly greater than c selects the corresponding bin by offset. If none is greater, use the last bin.

```simula
begin
   real array count(0:2), limit(1:2);
   limit(1) := 5; limit(2) := 10;
   histo(count,limit,4,1);
   histo(count,limit,5,2);
   histo(count,limit,12,3);
   outfix(count(0),0,3); outfix(count(1),0,3);
   outfix(count(2),0,3); outimage
end
```

The weights are 1, 2 and 3. An observation equal to 5 belongs in the second bin. To sample a bin from the resulting weights, use HISTD with count and a seed variable.

## Enquiries

`CLOCKTIME` gives seconds since local midnight. `TIME` in SIMULATION denotes simulated time. Neither is a measure of CPU consumption. For the optional CPU accounting and time-limit operations see [CPU time limits](../external-procedures.md#cpu-time-limits).

`MAXINT` supplies 2147483647 in the compiler's ordinary expression handling. This enquiry does not specify the width of every intermediate VM operation. `LOWERBOUND` and `UPPERBOUND` query array dimensions. `RANK` and `CHAR` depend on the character selection.

## Optional assembly library

For an occasional library call, declare the procedure explicitly. When maintaining an installation program with many such calls, the directive `%COPY OSSIMULA` can introduce the supported group together. Keep the directive among the declarations. The compiler supplies the implementation.

```simula
begin
    external assembly text procedure getid;
    text card;
    card :- copy("  Part32,17");
    outtext(getid(card));
    outchar(card.getchar);
    outint(card.getint,2);
    outimage
end
```

The result is `Part32,17`. GETID skips initial blanks, takes an identifier and leaves the delimiter unread. GETCHAR takes the comma. GETINT can now read the quantity. On failure to find an identifier, GETID returns NOTEXT.

| Group | Entries | Operational note |
| --- | --- | --- |
| Date and time | DATE, CLOCK, TIMEOFDAY, CPUTIME, TIMER, SETTIME | CLOCK and CPUTIME use hundredths. TIMER uses 38,400 units per second. |
| Machine enquiries | BITS, BITSININ, BITSINRE, BITSINSI, BITSINLR, BITSINRF, BITSINCH | The widths describe the IBM model. BITS estimates the available budget. |
| Arithmetic limits | MAXSHORT, MAXINT, SMALLREAL, SMALLONG, MAXREAL, MAXLONGR | Real limits are converted to the selected arithmetic mode. |
| Job communication | PARM, ERROR, SETCC | PARM consumes fields supplied in SIMULA_PARM. ERROR terminates with status 8. SETCC supplies a completion code. |
| File information | FILENAME, LINECNT, MAXLOC | Supply a compatible file object. |
| Data transfer | GET, PUT, READINTO, WRITEOUT | GET and PUT operate on binary records. READINTO and WRITEOUT support whole arrays with the first subscript varying fastest. |

**Restriction.** A host shell may retain only the low eight bits of a completion code. Keep code values below 256 when the caller must distinguish them on such a host. For full operand restrictions see the [external procedure catalogue](../external-procedures.md).

---

[Previous](io.md) · [Contents](README.md) · [Next — Appendix A. Implementation Characteristics](limits.md)
