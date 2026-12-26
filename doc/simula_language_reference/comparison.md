# Appendix C. The Common Base Language and crx-simula

*Simula 67 Language Reference* · [Contents](README.md) · [Index](index.md)

## Reading the two references

The [scanned report](../91ni00345.pdf) by [Dahl, Myhrhaug and Nygaard (1970)](bibliography.md#cbl1970) is Norsk Regnesentral publication S-22, a revision of S-2. It describes the basis agreed for Simula 67 implementations. It assumes the ALGOL 60 report for parts of the grammar (PDF page 18). The present volume describes the compiler you run. For example, the report defines how processes compete for the next turn. The compiler manual also has to explain which source conventions, arithmetic modes and libraries an IBM job can use.

Use the following table to find the fuller treatment of a rule. Count the cover as PDF page 1. The numbers printed on the leaves differ.

| PDF pages | Subject and corresponding entry in this volume |
| --- | --- |
| 6–18 | Origins, block instances and active phases. See [History](history.md). |
| 20–29 | Prefix levels, concatenation of bodies and virtual quantities. See [Classes](classes.md). |
| 32–46 | Types, expressions, qualification and relations. See [Expressions](expressions.md). |
| 48–63 | Assignment, repetition, remote access and connection blocks. See [Statements](statements.md). |
| 64–68 | Rules for each kind of actual and formal parameter. See [Procedures](procedures.md). |
| 70–76 | Program sequence control, attached and detached objects and jumps. See [Coroutines](simulation.md#coroutines). |
| 78–89 | Text references, cursor movement, numeric scanning and editing. See [Text](text.md). |
| 90–106 | File classes, image transfer, field placement and printers. See [Input and output](io.md). |
| 108–114 | Random streams, distributions and histogram updates. See [Standard procedures](facilities.md). |
| 116–134 | Set links, event notices and sequencing operations. See [Simulation](simulation.md). |
| 136–142 | Optional separate compilation, restrictions, recommended extensions and standards administration. See [Modules](modules.md). |
| 144–150 | References and an index of syntactic units. This book indexes operations and language terms. |

## Repetition and reference assignment

PDF pages 52–54 distinguish value lists from object lists. The distinction affects the assignment performed on each iteration. In the following test the digits identify the objects selected by the loop.

```simula
begin
   class C(n); integer n; begin end;
   ref(C) a,b,x;
   a :- new C(1); b :- new C(2);
   for x :- a,b do outint(x.n,1);
   outimage;
   for x :- a while false,b do outint(x.n,1);
   outimage
end
```

The first line reads 12 and the second reads 2. A false condition ends that list element. It does not discard the rest of the list. The free-standing WHILE statement is a separate issue. It appears among the recommended extensions on PDF page 140 and is available in crx-simula.

## Text positions

PDF pages 79–80 describe both the containing text and the position within a view. In this example the position supplied to SETPOS is outside the view. The containing frame remains accessible.

```simula
begin
   text t,s;
   t :- copy("ABCDE");
   s :- t.sub(2,2);
   s.setpos(0);
   outint(s.pos,1); outint(s.main.pos,1);
   outtext(s.main); outimage
end
```

The output is `31ABCDE`. Position 3 is just past the last character of the two-character view. MAIN supplies a fresh cursor at 1 on the original frame. This rule for text variables is independent of file positioning.

## Distributions and histograms

The [random procedures](facilities.md#random-drawing) use the compiler's existing seed generator. The report permits implementations to choose the generator and the threshold for the normal approximation to POISSON. An identical initial seed alone does not ensure the same series across implementations.

| PDF pages | Operation described in S-22 |
| --- | --- |
| 110–111 | POISSON draws an integer count. ERLANG draws a waiting time. |
| 111–112 | DISCRETE selects an index from cumulative probabilities. |
| 112–113 | LINEAR draws from a piecewise linear distribution. |
| 113 | HISTD selects an index according to histogram weights. |
| 114 | HISTO adds a weight to the bin containing an observation. |

HISTD draws from an existing histogram. HISTO changes one. Replacing either call with a uniform draw would change the model.

## Sets and processes

LINKAGE is the common prefix of LINK and HEAD (PDF page 118). The recommended PREV extension on pages 140–141 exposes the set head. For example, immediately after `a.into(h)` on an empty set, `a.pred` is NONE and `a.prev` is h. After `a.out` both yield NONE. See [the LINKAGE test](../../tests/conformance/extended/linkage.sim).

PDF page 130 gives the scheduling algorithm. To distinguish an earlier time from a replacement notice, advance the clock to 3, activate an idle process AT 1, then activate it again AT 8 before yielding. The first request schedules the process at 3. The second leaves that notice alone. A process that prints TIME when it begins therefore reports 3. Use REACTIVATE for replacement.

## Scope of the checks

Run `make conformance` from the source directory to repeat the [Common Base checks](../../tests/conformance/README.md). These include valid programs, required rejections and runtime failures. The individual comparisons above also use small compiler probes. The suite does not exercise every production, domain restriction or error case in S-22. Use the [IBM comparison records](../../tests/ibm/README.md) for questions about a particular Release 12 job.

---

[Previous](glossary.md) · [Contents](README.md) · [Next — Bibliography](bibliography.md)
