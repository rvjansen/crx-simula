# A: Hardware representation of the source language

A Simula program which is to be processed by the compiler should be
contained in the job-input stream or put in a sequential data set\index{dataset, sequential} with
fixed or fixed blocked record format and 80 byte record length. It can
also be a member of a partitioned data set with the same record
characteristics. The program must be contained in <!--index-->columns 1-72 of the
lines, and columns 73-80 may be used for sequence numbers (these
columns will not be processed, but they will appear on the program
listing). The <!--index-->EBCDIC code is used.

\section*{Basic symbols}

A basic symbol\index{symbol} is represented by a keyword, a special
character or a sequence of special characters (Table \ref{tbl:symbols}).

\section*{Identifiers}

Identifiers\index{Identifiers} follow the syntax of ALGOL 60\index{ALGOL}.
The syntactic class `<letter>` includes both upper and lower case letters.
Case is significant only in text and character constants. The first
12 characters of an identifier are significant. An identifier must
not be a keyword used to represent a basic symbol.

\section*{Constants}

Arithmetic constants\index{constants} follow the ALGOL 60 syntax.
An integer constant outside the integer range (Section 3.1) is
treated as a real constant. A hexadecimal constant consists of
1 to 16 hexadecimal digits preceded by `#`. A following `R` denotes
a real constant.

A character constant consists of a character enclosed in single
quotes. A text constant (`<string>`) consists of a sequence of
characters enclosed in double quotes. Two consecutive double quotes
within the string represent one double quote.

A basic symbol, identifier or constant must fit on one line and
contain no interspersed blanks. A text constant may, however, extend
over several lines. Separate adjacent identifiers or keywords by
a line break or at least one blank.

\section*{Comments}

A comment consists of the basic symbol `COMMENT`, a non-alphameric
character and the following characters up to and including the
next semicolon (`;` or `$`).

An end comment extends from the basic symbol `END` up to, but
excluding, the next semicolon, `END`, `ELSE`, `WHEN` or `OTHERWISE`.

The compiler prints comments and end comments on the program
listing. It issues a warning if an end comment contains any of
the basic symbols `:=`, `:-`, `(` or `GOTO`.

| Basic symbol | EBCDIC forms | Basic symbol | EBCDIC forms |
|--------------|--------------|--------------|--------------|
| `=` | `=`, `EQ` | `==` | `==` |
| $\ne$ | `<>`, `NE` | `=/=` | `=/=` |
| `>` | `>`, `GT` | `:` | `:` |
| `<` | `<`, `LT` | `:=` | `:=` |
| $\ge$ | `>=`, `GE` | `.` | `.` |
| $\le$ | `<=`, `LE` | | |
| $\lor$ | `OR` | `;` | `;`, `$` |
| `&` | `AND` | `(` | `(` |
| $\supset$ | `IMP` | `)` | `)` |
| $\equiv$ | `EQV` | `[` | `(` |
| $\neg$ | `¬`, `NOT` | `]` | `)` |
| `+` | `+` | `,` | `,` |
| `-` | `-` | | `&` |
| `*` | `*` | | |
| $\uparrow$ | `**` | | |
| `/` | `/` | | |
| $\div$ | `//` | | |

Table: Basic symbol representations. {#tbl:symbols}

Basic symbols consisting of boldface or underlined keywords in
the reference language are represented as the corresponding word
in capital letters. The basic symbol `go to` can be punched
with or without space(s) between `GO` and `TO`.



# B: Compiler diagnostics

The general format of a compiler diagnostic is:

`SIMhhh c CARD nnnn text`

`hhh` three hexa-digits giving compiler component issuing message (first hexadigit) and message serial within component

|c| severity code|
|-|--------------|
|W| Warnings; the compiler has detected a possibly erroneous construction but compilation and object program generation continue|
|3|Recovery errors; The program contained an error that could be corrected by inserting or changing some symbol(s) in the program|
|7|Severe errors. The compiler had to discard part of the program, but the compilation could continue. Object module output is suppressed|
|B| Severe error; the compilation is terminated after the current scan of the program text|
|E|Severe error; the compilation stops at once|
|F|Internal error. Appendix K describes the historical reporting procedure.|
|nnnn|Card number at which the error was detected|
|text|Message text. Lower-case letters and the sequence XXXX in the message text denote fields that will be filled with relevant information when the message is printed|

Compiler messages:

If an internal error message is given for a compilation, this might be
a result of a bad recovery from another error. Could this be the case,
correct these errors and recompile the program.

If only an internal error is reported, retain the source program and compilation listing for diagnosis.

\twocolumn \smaller \fontspec{Times New Roman}
\raggedright

\textsc{sim}000 f line nnnn
: internal error: program interrupt(n) at 00hhhhhh relative to
linkedit origin

\textsc{sim}001 e line nnnn
: utility file cannot be opened, dd-card may be missing

\textsc{sim}002 e line nnnn
: attempt to write on sysut3 with blksize (nnnn) > limblksz (nnnn)

\textsc{sim}003 f line nnnn
: attempt to read past end of file on syslib - internal compiler error

\textsc{sim}004 f line nnnn
: i/o error

\textsc{sim}005 f line nnnn
: eof on sysutn

\textsc{sim}006 f line nnnn
: i/o error on sysutn

\textsc{sim}007 f line nnnn
: eof on sysin

\textsc{sim}008 b line nnnn
: syspunch could not be opened, 'nodeck' assumed

\textsc{sim}009 b line nnnn
: sysgo could not be opened, 'noload' assumed

\textsc{sim}00a f line nnnn
: i/o error on sysin

\textsc{sim}00b e line nnnn
: attempt to write on sysut1 or sysut2 with blksize (nnnn) > limblksz
(nnnn)

\textsc{sim}00c 0 line nnnn
: maxerror specified too large, nnnn used

\textsc{sim}00d e line nnnn
: estimated number of pages exceeded

\textsc{sim}00e e line nnnn
: estimated compilation time exceeded

\textsc{sim}00f f line nnnn
: internal error in passnn - illegal symbol (hh) detected by outsym

\textsc{sim}010 f line nnnn
: internal error in passnn - illegal symbol (hh) detected by insym

\textsc{sim}0ff f line nnnn
: release nn.nn is out of date and must be replaced

\textsc{sim}101 3 line nnnn
: near column nnnn, excess decimal point

\textsc{sim}102 3 line nnnn
: near column nnnn, missing digit

\textsc{sim}103 7 line nnnn
: near column nnnn, excess exponent

\textsc{sim}104 b line nnnn
: missing text quote

\textsc{sim}105 7 line nnnn
: near column nnnn, missing character quote

\textsc{sim}106 7 line nnnn
: near column nnnn, illegal character: x'hh'

\textsc{sim}107 7 line nnnn
: near column nnnn, go not followed by to

\textsc{sim}108 7 line nnnn
: near column nnnn, 'real' expected after 'long'

\textsc{sim}109 7 line nnnn
: near column nnnn, 'integer' expected after 'short'

\textsc{sim}10a 7 line nnnn
: near column nnnn, '=' expected

\textsc{sim}10b e line nnnn
: more than nnnn differently spelled identifiers, id table full

\textsc{sim}10c 3 line nnnn
: near column nnnn, digit expected after '&'

\textsc{sim}10d 7 line nnnn
: near column nnnn, integer larger than 2**31-1, taken as real

\textsc{sim}10e b line nnnn
: end of file while scanning comment

\textsc{sim}10f 0 line nnnn
: near column nnnn, semicolon may be missing following 'end'

\textsc{sim}110 7 line nnnn
: no source program text

\textsc{sim}111 3 line nnnn
: near column nnnn, number too big

\textsc{sim}112 3 line nnnn
: near column nnnn, number underflow, 0 used as value

\textsc{sim}113 3 line nnnn
: near column nnnn, exponent > 75

\textsc{sim}114 7 line nnnn
: near column nnnn, unmatched 'end'

\textsc{sim}115 3 line nnnn
: near column nnnn, too many bits in a nondecimal constant - truncated

\textsc{sim}116 b line nnnn
: debug code incorrectly specified

\textsc{sim}117 7 line nnnn
: near column nnnn, 'to' not preceded by 'go'

\textsc{sim}118 b line nnnn
: 'extern' not specified - object module output cancelled

\textsc{sim}119 b line nnnn
: 'opy' not followed by valid name, or 'opy' found in copied code

\textsc{sim}11a b line nnnn
: syslib cannot be opened - dd card may be missing

\textsc{sim}11b b line nnnn
: member to be copied not found on syslib

\textsc{sim}11c b line nnnn
: syslib blksize greater than 3200

\textsc{sim}11d b line nnnn
: i/o error on syslib during directory search

\textsc{sim}11e b line nnnn
: i/o error on syslib while reading a member

\textsc{sim}11f 0 line nnnn
: length of text constant > 132 (one printed line)

\textsc{sim}120 b line nnnn
: number of identifiers (including standard identifiers) = nnnn > 3072

\textsc{sim}121 b line nnnn
: 'external class' not followed by valid id

\textsc{sim}122 b line nnnn
: not enough space for treating ids of external class, (nids=nnnn,
nnnn bytes lacking)

\textsc{sim}124 b line nnnn
: external class declaration in copied code - attempt to read from
syslib recursively

\textsc{sim}125 b line nnnn
: unexpected end of file within an external class

\textsc{sim}126 b line nnnn
: incorrect format in external class code

\textsc{sim}127 b line nnnn
: incorrect syntax in external class declaration

\textsc{sim}128 3 line nnnn
: near column nnnn, digit >= radix in a non-decimal constant

\textsc{sim}129 7 line nnnn
: near column nnnn, radix not 2,4,8 or 16

\textsc{sim}12a 7 line nnnn
: external class output suppressed - syspunch cannot be opened

\textsc{sim}12b 0 line nnnn
: near column nnnn, integer less than -2**31, taken as real

\textsc{sim}12c 0 line nnnn
: near column nnnn, too many bits in a nondecimal integer constant,
taken as long real

\textsc{sim}12d 7 line nnnn
: extern specified, but neither procedure nor class supplied

\textsc{sim}12e 0 line nnnn
: 'iiii' is an unknown kind of an external procedure, treated as
'assembly'

\textsc{sim}12f 0 line nnnn
: not exactly complete program, at least 'end' missing

\textsc{sim}130 3 line nnnn
: missing delimiter in external declaration

\textsc{sim}131 0 line nnnn
: hidden/protected feature is not implemented

\textsc{sim}301 3 line nnnn
: the specification of the parameter 'iiii' has been omitted.
'integer' called by 'value'has been assumed.

\textsc{sim}302 3 line nnnn
: the parameter 'iiii' is not in the formal parameter list. an extra
parameter with that identifier has been inserted.

\textsc{sim}303 e line nnnn
: stack overflow : please simplify your program structure.

\textsc{sim}304 b line nnnn
: stack underflow: you probably have too many 'end's

\textsc{sim}305 7 line nnnn
: missing delimiter before 'iiii'

\textsc{sim}306 7 line nnnn
: wrong delimiter: 'iiii' is illegally placed

\textsc{sim}307 7 line nnnn
: semicolon omitted after formal parameter part

\textsc{sim}308 7 line nnnn
: improper qualification : identifier missing in 'ref(identifier)' - a
dummy identifier has been inserted.

\textsc{sim}309 7 line nnnn
: misplaced constant

\textsc{sim}30a 7 line nnnn
: 'iiii' is illegally placed

\textsc{sim}30b 7 line nnnn
: missing class-identifier after 'in'/'is'/'this'/'qua' - a dummy
identifier has been inserted.

\textsc{sim}30c 7 line nnnn
: illegal construction: the clause before 'iiii' is not properly ended

\textsc{sim}30d 7 line nnnn
: improper activation statement

\textsc{sim}30e 3 line nnnn
: illegal use of 'prior': may only be used with 'at' or 'delay'

\textsc{sim}30f 3 line nnnn
: the formal parameter 'iiii' is specified more than once. the first
specification has been taken.

\textsc{sim}310 3 line nnnn
: a switch, label, ref quantity or procedure parameter - such as
'iiii' - may not be passed by value: the default mode is set

\textsc{sim}311 3 line nnnn
: the formal parameter 'iiii' has duplicate name/value modes. the
first mode has been accepted.

\textsc{sim}312 7 line nnnn
: illegal specification: 'virtual' must be followed by a colon. an
extra colon (':') has been inserted.

\textsc{sim}313 f line nnnn
: internal error-contact a systems programmer

\textsc{sim}314 3 line nnnn
: duplicate 'inner': at most one inner may appear per class body, the
later one is ignored.

\textsc{sim}315 3 line nnnn
: misplaced 'inner': inner must appear as a statement on its own at
the outermost level of a class body. this occurrence has been
ignored.

\textsc{sim}316 7 line nnnn
: illegal when branch: the identifier is missing in 'when `<identifier>`
do' - a dummy identifier has been inserted.

\textsc{sim}317 7 line nnnn
: illegal when branch: the 'do' is missing in 'when `<identifier>`
do'-an extra 'do' has been inserted.

\textsc{sim}318 b line nnnn
: unbalanced program: a further 'begin' has been found after the 'end'
matching the initial 'begin'

\textsc{sim}319 3 line nnnn
: unbalanced program due to insufficient 'end's: extra 'end's have
been inserted at the finish of your program

\textsc{sim}31a 7 line nnnn
: unbalanced parentheses before ':=' or ':-'

\textsc{sim}31b 7 line nnnn
: a bracketed expression is not a legal statement

\textsc{sim}31c 3 line nnnn
: misplaced name/value part - the default mode has been taken. replace
it before the specifications.

\textsc{sim}31d 3 line nnnn
: pass 3 recovery has inserted a 'begin' here. this changes in scope
may give rise to spurious error messages in later passes.

\textsc{sim}31e 7 line nnnn
: the program text stopped in the middle of a construction - probably
due to missing cards.

\textsc{sim}31f 3 line nnnn
: no semi-colon found after a parenthesized formal-parameter-list. an
extra ';' has been inserted.

\textsc{sim}320 3 line nnnn
: the construction 'if ... then inspect/for/while else' is illegal.
wrap the statement following the 'then' in a 'begin - end' pair.

\textsc{sim}321 7 line nnnn
: missing identifier after the key word 'class/procedure'.

\textsc{sim}322 7 line nnnn
: missing attribute identifier after a dot ('.').

\textsc{sim}323 7 line nnnn
: text constants are not allowed to the immediate left or right of
reference comparators ('==' or '=/=').

\textsc{sim}324 b line nnnn
: label, switch or procedure may not be used as a class parameter
specifier

\textsc{sim}325 3 line nnnn
: left parenthesis omitted in 'ref(identifier)'. an extra '(' has been
inserted.

\textsc{sim}326 3 line nnnn
: right parenthesis omitted in 'ref(identifier)'. an extra ')' has
been inserted.

\textsc{sim}401 f line nnnn
: internal error - improper block nesting

\textsc{sim}402 e line nnnn
: stack overflow in nnstack (nnnn entries were allocated)

\textsc{sim}403 f line nnnn
: internal error - stack underflow in nnstack

\textsc{sim}404 f line nnnn
: internal error - misplaced symbol 'hh'

\textsc{sim}405 7 line nnnn
: number of parameters to proc/class exceeds 127

\textsc{sim}406 7 line nnnn
: number of virtual specifications exceeds 255

\textsc{sim}407 7 line nnnn
: for-statement nesting level exceeds 30

\textsc{sim}408 7 line nnnn
: number of designational expressions in switch exceeds 127

\textsc{sim}409 7 line nnnn
: array dimension exceeds 127

\textsc{sim}40a 7 line nnnn
: more than 127 identifiers in identifier list

\textsc{sim}40b f line nnnn
: stack index (nnnn) out of range

\textsc{sim}40c 7 line nnnn
: label 'iiii' in for- or inspect-statement is multiply defined - last
declaration was on line nnnn

\textsc{sim}501 f line nnnn
: internal error - 'hh' was read instead of 'sublql' symbol

\textsc{sim}502 f line nnnn
: internal error - 'hh' was read instead of 'lqlend' symbol

\textsc{sim}503 7 line nnnn
: class 'iiii' has undeclared prefix 'iiii'

\textsc{sim}504 7 line nnnn
: illegal prefix to class 'iiii', 'iiii' is not a class

\textsc{sim}505 7 line nnnn
: class 'iiii', declared at block level nn, is used as prefix at level
nn

\textsc{sim}506 7 line nnnn
: illegal prefix to class 'iiii', 'iiii' became visible through
connection

\textsc{sim}507 7 line nnnn
: class 'iiii' occurs in its own prefix chain

\textsc{sim}508 7 line nnnn
: ambiguous identifier 'iiii' (this declaration of 'iiii' replaces the
last made on line nnnn)

\textsc{sim}509 7 line nnnn
: conflicting virtual specification of 'iiii' in class 'iiii'

\textsc{sim}50a b line nnnn
: qualifying class 'iiii' of reference quantity 'iiii' is undeclared
('iiii' is requalified by class *dummy*)

\textsc{sim}50b b line nnnn
: qualifier 'iiii' of reference quantity 'iiii' is not a class ('iiii'
is requalified by class *dummy*)

\textsc{sim}50c 7 line nnnn
: matching quantity 'iiii' in class 'iiii' is of improper kind

\textsc{sim}50d 7 line nnnn
: matching quantity 'iiii' in class 'iiii' is of improper type

\textsc{sim}50e 7 line nnnn
: matching procedure 'iiii' in class 'iiii' is not subordinate

\textsc{sim}50f e line nnnn
: capacity error - allocate stack overflow: try declaring subclasses
before their prefixes

\textsc{sim}510 e line nnnn
: illegal prefix 'iiii' - prefix level exceeds 62

\textsc{sim}511 b line nnnn
: undeclared block prefix 'iiii'

\textsc{sim}512 e line nnnn
: static block level greater than 15

\textsc{sim}513 0 line nnnn
: qualifications 'iiii' and 'iiii' have incompatible block levels

\textsc{sim}514 b line nnnn
: qualifications 'iiii' and 'iiii' are incompatible

\textsc{sim}515 f line nnnn
: internal error - 'hh' is unknown key symbol

\textsc{sim}516 7 line nnnn
: system class 'iiii' cannot be used for prefixing

\textsc{sim}517 7 line nnnn
: 'iiii' is an illegal block prefix (due to local object(s) in class
'iiii')

\textsc{sim}518 b line nnnn
: misplaced text expression before 'iiii'

\textsc{sim}519 b line nnnn
: misplaced object expression before 'iiii'

\textsc{sim}51a b line nnnn
: misplaced value expression before 'iiii'

\textsc{sim}51b b line nnnn
: misplaced non-object expression before 'iiii'

\textsc{sim}51c b line nnnn
: misplaced non-reference expression after 'iiii'

\textsc{sim}51d b line nnnn
: misplaced non-arithmetic expression after 'iiii'

\textsc{sim}51e e line nnnn
: operand stack capacity exceeded - simplify expression

\textsc{sim}51f f line nnnn
: internal error - operand stack underflow

\textsc{sim}520 7 line nnnn
: attempt to match virtual specification 'iiii' of 'iiii' by a formal
parameter

\textsc{sim}521 b line nnnn
: identifier 'iiii' in object generator is not a class identifier

\textsc{sim}522 f line nnnn
: internal error - symbol 'sublql' scanned in 5b

\textsc{sim}523 f line nnnn
: internal error - opstack data entry 'hhhh' unstacked

\textsc{sim}524 f line nnnn
: internal error - symbol 'othr' scanned in 5b

\textsc{sim}525 7 line nnnn
: identifier 'iiii' is undeclared

\textsc{sim}526 b line nnnn
: misplaced text or reference expression after 'iiii'

\textsc{sim}527 b line nnnn
: improper type in 'iiii' relation

\textsc{sim}528 b line nnnn
: dynamic qualifications 'iiii' and 'iiii' in reference relation
disagree

\textsc{sim}529 f line nnnn
: internal error - 'hhhh' is invalid control table index

\textsc{sim}52a f line nnnn
: internal error - 'hhhh' follows class id in object generator

\textsc{sim}52b b line nnnn
: number of actual parameters (nn) not equal to number of formal
parameters (nn) of 'iiii'

\textsc{sim}52c 3 line nnnn
: match to virtual ref specification 'iiii' in class 'iiii' is
incorrectly qualified - specified qualification assumed

\textsc{sim}52d b line nnnn
: 'this iiii' is an invalid local object

\textsc{sim}52e 7 line nnnn
: illegal use of local object ('this iiii') in a block prefixed by
'iiii'

\textsc{sim}52f b line nnnn
: incompatible true/false clauses in a conditional expression

\textsc{sim}530 b line nnnn
: 'iiii' is not a class identifier

\textsc{sim}531 7 line nnnn
: illegal use of dot notation, class 'iiii' contains local classes

\textsc{sim}532 b line nnnn
: 'iiii' is not an attribute of class 'iiii'

\textsc{sim}533 b line nnnn
: 'iiii' is not a text attribute identifier

\textsc{sim}534 e line nnnn
: internal error - redeclaration stack overflow

\textsc{sim}535 e line nnnn
: class 'iiii' has more then 127 parameters (including those in
prefixes)

\textsc{sim}536 e line nnnn
: class 'iiii' has more than 255 virtual specifications (including
those in prefixes)

\textsc{sim}537 b line nnnn
: block prefix 'iiii' is not a class

\textsc{sim}538 0 line nnnn
: matching quantity 'iiii' in class 'iiii' has inconsistent number of
parameters or subscripts

\textsc{sim}539 0 line nnnn
: inconsistency between actual parm count (nn) and formal parm count
(nn) in match to virtual proc 'iiii'

\textsc{sim}53a b line nnnn
: mixed types in reference assignment

\textsc{sim}53b 0 line nnnn
: call on unmatched virtual procedure 'iiii'

\textsc{sim}53c 7 line nnnn
: a non-process object (of class 'iiii') in activation statement

\textsc{sim}53d e line nnnn
: dynamic block level greater than 15

\textsc{sim}53e 7 line nnnn
: matching quantity 'iiii' in block prefixed by 'iiii' is of improper
kind

\textsc{sim}53f 7 line nnnn
: matching quantity 'iiii' in block prefixed by 'iiii' is of improper
type

\textsc{sim}540 7 line nnnn
: matching quantity 'iiii' in block prefixed by 'iiii' is not
subordinate

\textsc{sim}541 7 line nnnn
: illegal block prefix - 'iiii' contains local objects (in class
'iiii' amongst others)

\textsc{sim}542 7 line nnnn
: match 'iiii' in class 'iiii' rejected due to redeclaration of
specified qualifying class

\textsc{sim}543 7 line nnnn
: incorrectly qualified match 'iiii' in class 'iiii' (note that virt
spec 'iiii' is unmatchable)

\textsc{sim}544 b line nnnn
: misplaced class identifier 'iiii'

\textsc{sim}545 b line nnnn
: actual parm to proc/class 'iiii' has type incompatible with that of
corresp formal parm 'iiii'

\textsc{sim}546 7 line nnnn
: class simset/ simulation used as a prefix within a block or class
prefixed by simset/ simulation

\textsc{sim}547 7 line nnnn
: block prefix 'iiii' became visible through connection

\textsc{sim}548 3 line nnnn
: match to virt ref spec 'iiii' in block prefixed by 'iiii' is wrongly
qualified - specified qual assumed

\textsc{sim}549 7 line nnnn
: match 'iiii' in block prefixed by 'iiii' is rejected due to
redeclaration of specified qualifying class

\textsc{sim}54a 7 line nnnn
: incorrectly qualified match 'iiii' in block prefixed by 'iiii' (note
that virt spec 'iiii' is unmatchable)

\textsc{sim}54b 0 line nnnn
: matching quantity 'iiii' in block prefixed by 'iiii' has
inconsistent number of parameters or subscripts

\textsc{sim}54c 7 line nnnn
: matching procedure 'iiii' in class 'iiii' is not subordinate
(probably due to a prefix loop)

\textsc{sim}54d 0 line nnnn
: compatibility of qualifications 'iiii' and 'iiii' must be checked at
run-time

\textsc{sim}54e 7 line nnnn
: matching procedure 'iiii' in class 'iiii' is not subordinate
(probably due to use of undeclared prefix)

\textsc{sim}54f 7 line nnnn
: (in lower bound of array 'iiii' decln) - identifier  'iiii' is
undeclared

\textsc{sim}550 7 line nnnn
: matching procedure 'iiii' in class 'iiii' is not subordinate
(probably due to use of non-class prefix)

\textsc{sim}551 7 line nnnn
: (in upper bound of array 'iiii' decln) - identifier  'iiii' is
undeclared

\textsc{sim}552 b line nnnn
: misplaced object expression after ':='

\textsc{sim}553 b line nnnn
: misplaced value expression after ':-'

\textsc{sim}554 e line nnnn
: capacity error - free storage area too small to contain dictionary

\textsc{sim}555 b line nnnn
: (in lower array bound)-no. actual parms (nn) not equal to no. formal
parms (nn) of 'iiii'

\textsc{sim}556 b line nnnn
: (in upper array bound)-no. actual parms (nn) not equal to no. formal
parms (nn) of 'iiii'

\textsc{sim}557 b line nnnn
: (in lower bound nnnn of array 'iiii' decln) - misplaced text
expression

\textsc{sim}558 b line nnnn
: (in upper bound nnnn of array 'iiii' decln) - misplaced text
expression

\textsc{sim}559 b line nnnn
: (in lower bound nnnn of array 'iiii' decln) - misplaced object
expression

\textsc{sim}55a b line nnnn
: (in upper bound nnnn of array 'iiii' decln) - misplaced object
expression

\textsc{sim}55b 0 line nnnn
: (in lower array bound)-match to virt proc 'iiii' has inconsistent
actual/formal parm counts (nn/nn)

\textsc{sim}55c 0 line nnnn
: (in upper array bound)-match to virt proc 'iiii' has inconsistent
actual/formal parm counts (nn/nn)

\textsc{sim}55d 0 line nnnn
: (in lower bound of array 'iiii' decln) - call on unmatched virtual
procedure 'iiii'

\textsc{sim}55e 0 line nnnn
: (in upper bound of array 'iiii' decln) - call on unmatched virtual
procedure 'iiii'

\textsc{sim}55f b line nnnn
: actual parm to standard proc/class 'iiii' has type incompatible with
that of corresp formal parm

\textsc{sim}560 b line nnnn
: (in array 'iiii' bounds) - identifier 'iiii' is invalid: declared at
same block level as array 'iiii'

\textsc{sim}561 b line nnnn
: actual parm to proc/class 'iiii', corrg to formal parm 'iiii',
should not include parms/subscripts/indices

\textsc{sim}562 b line nnnn
: actual parm to standard proc/class 'iiii' should not include
parms/subscripts/indices

\textsc{sim}563 b line nnnn
: misplaced text expression after 'goto'

\textsc{sim}564 b line nnnn
: misplaced object expression after 'goto'

\textsc{sim}565 e line nnnn
: block size exceeds 4096 bytes

\textsc{sim}566 0 line nnnn
: further occurrence of identifier 'iiii' (previously undeclared and
given a dummy declaration)

\textsc{sim}567 0 line nnnn
: further occurrence of identifier 'iiii' (previously undeclared) -
further warnings for this id are supressed

\textsc{sim}568 f line nnnn
: paging error - sysut4 i/o error

\textsc{sim}569 f line nnnn
: paging error - sysut4 dd card missing

\textsc{sim}56a f line nnnn
: paging error - wrong page loaded from sysut4

\textsc{sim}56b f line nnnn
: paging error - invalid load from virtual memory, virtual address =
'hhhh'

\textsc{sim}56c e line nnnn
: paging error - core storage too small: compilation terminated

\textsc{sim}56d f line nnnn
: paging error - virtual address 'hhhh' out of range

\textsc{sim}56e f line nnnn
: paging error - attempt to store into fixed part of virtual memory at
address 'hhhh'

\textsc{sim}56f b line nnnn
: misplaced non-procedure identifier 'iiii'

\textsc{sim}570 0 line nnnn
: inconsistency between parameter/subscript counts in occurrences of
procedure/array 'iiii' called by name

\textsc{sim}571 7 line nnnn
: inconsistency between parameter/subscript counts in occurrences of
procedure/array 'iiii'

\textsc{sim}572 3 line nnnn
: standard procedure 'iiii' may not be passed as a parameter to
procedure 'iiii'

\textsc{sim}700 f line nnnn
: internal error hhhh

\textsc{sim}701 3 line nnnn
: non-boolean operand 'iiii' in boolean expression

\textsc{sim}702 3 line nnnn
: operand 'iiii' not simple

\textsc{sim}703 3 line nnnn
: left ('iiii') and right ('iiii') part of assignment incompatible

\textsc{sim}704 7 line nnnn
: assignment right hand side illegal

\textsc{sim}705 3 line nnnn
: improper type of operand ('iiii') in arithmetic expression

\textsc{sim}706 3 line nnnn
: improper type of operand ('iiii') in value relation

\textsc{sim}707 3 line nnnn
: boolean operand ('iiii') in value relation

\textsc{sim}708 3 line nnnn
: improper type of operand ('iiii') in reference relation

\textsc{sim}709 3 line nnnn
: mixed types in reference relation

\textsc{sim}70a b line nnnn
: controlled variable ('iiii') not of value type

\textsc{sim}70b b line nnnn
: controlled variable ('iiii') was not ref

\textsc{sim}70c e line nnnn
: constant table overflow - simplify source code

\textsc{sim}70d f line nnnn
: feature not implemented hhhh

\textsc{sim}70e 3 line nnnn
: a text value is being assigned to a non-text variable 'iiii'

\textsc{sim}70f 3 line nnnn
: go to operand ('iiii') not simple

\textsc{sim}710 3 line nnnn
: go to operand ('iiii') is not of type label

\textsc{sim}711 3 line nnnn
: types in denotes are incompatible

\textsc{sim}712 3 line nnnn
: left side of denotes ('iiii') is not ref or text

\textsc{sim}713 3 line nnnn
: switch element is not simple

\textsc{sim}714 3 line nnnn
: switch element ('iiii') is not of type label

\textsc{sim}715 3 line nnnn
: operand succeding while ('iiii') was not boolean

\textsc{sim}716 3 line nnnn
: operand succeding while ('iiii') was not simple

\textsc{sim}717 3 line nnnn
: improper use of array identifier 'iiii'

\textsc{sim}718 3 line nnnn
: expression between if and then was not boolean

\textsc{sim}719 3 line nnnn
: expression following 'not ' was not boolean

\textsc{sim}71a 3 line nnnn
: parameter to 'outchar' was not of character type

\textsc{sim}71b 3 line nnnn
: first parameter to 'discrete' or 'histd' was not array

\textsc{sim}71c 3 line nnnn
: array parameter ('iiii') to 'discrete' or 'histd' was not of type
real

\textsc{sim}71d 3 line nnnn
: the last parameter to a random drawing procedure was incorrect

\textsc{sim}71e 3 line nnnn
: the last parameter ('iiii') to a random drawing procedure was not simple

\textsc{sim}71f 3 line nnnn
: the last parameter ('iiii') to a random drawing procedure was not of
type integer

\textsc{sim}720 3 line nnnn
: improper parameter ('iiii') to entier

\textsc{sim}721 0 line nnnn
: parameter 'iiii' to entier was integer

\textsc{sim}722 3 line nnnn
: actual parameter to procedure 'iiii' is not of type character

\textsc{sim}723 3 line nnnn
: non-arithmetic parameter (iiii) to 'sign'

\textsc{sim}724 3 line nnnn
: parameter 'iiii' to mathematical function was not arithmetic

\textsc{sim}725 3 line nnnn
: parameter 'iiii' to 'outchar' was not simple

\textsc{sim}726 3 line nnnn
: improper text reference

\textsc{sim}727 3 line nnnn
: a result is being used as a text reference

\textsc{sim}728 3 line nnnn
: type of actual constant parameter corresponding to formal 'iiii' was
boolean or character

\textsc{sim}729 0 line nnnn
: zero constant step in step-until clause

\textsc{sim}72a 3 line nnnn
: text constant illegal as name parameter

\textsc{sim}72b 3 line nnnn
: improper parameter 'iiii' to fortran procedure

\textsc{sim}74e 3 line nnnn
: improper use of notype procedure 'iiii'

\textsc{sim}74f f line nnnn
: register nnn not released - internal error

\textsc{sim}750 3 line nnnn
: simplify statement, too many formal parameters

\textsc{sim}751 3 line nnnn
: simplify expression, too many reference quantities

\textsc{sim}752 3 line nnnn
: simplify statement, too many text quantities

\textsc{sim}753 3 line nnnn
: \textsc{sim}plify expression, too many nested value quantities

\textsc{sim}755 3 line nnnn
: i greater than 30 in constant expression 2**i

\textsc{sim}756 0 line nnnn
: x**1 is x

\textsc{sim}757 0 line nnnn
: equality/inequality relation containing real quantities may not be
meaningful

\textsc{sim}75b f line nnnn
: operand stack underflow - internal error

\textsc{sim}75c e line nnnn
: external symbol table overflow - capacity error

\textsc{sim}75d 3 line nnnn
: illegal value assignment of 'iiii' to 'iiii'

\textsc{sim}75e 3 line nnnn
: illegal reference relation - 'iiii' cannot be compared with 'iiii'

\textsc{sim}75f 3 line nnnn
: attempt to assign a value to procedure identifier 'iiii' outside the
body of 'iiii'

\textsc{sim}760 3 line nnnn
: attempt to assign a reference to procedure identifier 'iiii' outside
the body of 'iiii'

\textsc{sim}761 3 line nnnn
: wrong number of subscripts (nn) of array 'iiii' - 'iiii' was
declared as a nn-dimensional array

\textsc{sim}762 3 line nnnn
: too many indices (nnnn) for switch 'iiii' - a switch may only have
one index

\textsc{sim}763 3 line nnnn
: external fortran procedure 'iiii' cannot be of text type

\textsc{sim}764 3 line nnnn
: illegal occurrence of a label/switch identifier 'iiii' at the left
hand side of an assignment

\textsc{sim}765 3 line nnnn
: type of actual array parameter 'iiii' is not identical to the type
of the corresponding formal array 'iiii'

\textsc{sim}766 3 line nnnn
: formal text parameter 'iiii' of procedure/class 'iiii' may not have
a string as actual parameter in default mode

\textsc{sim}767 3 line nnnn
: illegal occurrence of a non-arithmetic constant

\textsc{sim}768 3 line nnnn
: actual parameter 'iiii' is not an array,but the corresponding formal
parameter 'iiii' was specified as an array

\textsc{sim}769 3 line nnnn
: formal parameter 'iiii' and actual parameter 'iiii' in value/default
mode are of incompatible types

\textsc{sim}76a e line nnnn
: too many nested procedure calls - capacity error

\textsc{sim}76b 3 line nnnn
: label/switch 'iiii' may not be used remotely

\textsc{sim}76c 3 line nnnn
: formal parameter 'iiii' and actual parameter 'iiii' are of
incompatible kinds

\textsc{sim}76d 3 line nnnn
: formal parameter 'iiii' and actual parameter 'iiii' are of
incompatible types

\textsc{sim}76e 3 line nnnn
: remote call on external procedure 'iiii'

\textsc{sim}76f 7 line nnnn
: misplaced subscript expression following simple operand 'iiii'

\textsc{sim}770 f line nnnn
: program compilation improperly ended - internal error

\textsc{sim}771 f line nnnn
: external symbol 'iiii' not found in esd - internal error

\textsc{sim}772 7 line nnnn
: first two parameters to histo must be of kind array

\textsc{sim}773 7 line nnnn
: last two parameters to histo must be simple operands

\textsc{sim}774 7 line nnnn
: first two parameters to histo may only be of integer,short integer
or real type

\textsc{sim}775 7 line nnnn
: last two parameters to histo must be of arithmetic type

\textsc{sim}776 7 line nnnn
: the type of the actual array 'iiii' is not identical with that of
the formal array

\textsc{sim}777 7 line nnnn
: 'iiii' is illegal controlled variable

\textsc{sim}778 3 line nnnn
: constant arithmetic error : n

\textsc{sim}779 0 line nnnn
: 'iiii' is too long for an external name, only seven characters were
accepted

\textsc{sim}77a 0 line nnnn
: actual parameter number nnnn of external assembly/fortran procedure
'iiii' is an expression. this may cause error zyq062 under
execution.

\textsc{sim}77b 3 line nnnn
: jjjj cannot be converted to jjjj because it is out of jjjj range

\textsc{sim}77c 0 line nnnn
: was use of the connected label 'iiii' intended ?

\textsc{sim}77d 0 line nnnn
: symbdump value too high with respect to core available. increase
sysfree subparameter of size (and region?) by nnnnk.

\textsc{sim}7ff b line nnnn
: reg and regflag incompatible hhhh - internal error

\textsc{sim}77e 3 line nnnn
: due to a string in one of branches, the conditional text value
cannot be used in a reference context

\textsc{sim}800 f line nnnn
: non-existent fixup - internal error

\textsc{sim}801 e line nnnn
: discrepancy of nnnn bytes between the size of the fixup table and
the amount of storage available - capacity error

\textsc{sim}802 e line nnnn
: insufficient work area (lack of min. nnnn bytes of core) - capacity
error

\onecolumn
\large

# C: Run-time diagnostics

\section*{Messages}

Information messages have numbers 900 through 999.

\textsc{zyq}999 PSW = hhhhhhhh hhhhhhhh
: The first line after a program interruption gives the old Program
Status Word at the interrupt. The next line gives the reason for the
interruption.

\textsc{zyq}998 DDNAME = cccccccc
: The error on the preceding line occurred on this file.

\textsc{zyq}997 LENGTH = dddd POS = dddd
: **CONTENTS: /\*cccc…\*/**
  A local standard procedure failed. This line gives the length,
position and first characters of the text. The preceding line
identifies the error.

\textsc{zyq}996W dddd EDIT OVERFLOWS
: **HAVE OCCURRED**
  At the end of execution, this message reports the number of edit
overflows if any occurred.

\textsc{zyq}995 SYNAD MESSAGE cccc…
: The control program supplies the reason for the I/O error (see
(8)).

\twocolumn \smaller \fontspec{Times New Roman}
\raggedright

\section*{Diagnostics}

\textsc{zyq}000 INTERNAL ERROR
: An unexpected error occurred, possibly in the compiler or run-time
system. **User response.** Check any non-Simula external procedures
carefully. Retain the compilation listing and the dump for diagnosis.

\textsc{zyq}001 CALL VIRTUAL PRO
: A virtual procedure called in the class body had no match in the
calling object.

\textsc{zyq}002 CON. VIRT. PROC.
: A virtual procedure called in a connection block had no match in
the connected object.

\textsc{zyq}003 REM. VIRT. PROC.
: A virtual procedure called by remote referencing had no match.

\textsc{zyq}004 RESUME TERMINATE
: The parameter of RESUME was a terminated object.

\textsc{zyq}005 NO VIRTUAL MATCH
: A virtual quantity other than those covered by ZYQ001 through ZYQ004 and
ZYQ009 had no match in the referenced object.

\textsc{zyq}006 CALL TERMINATED
: The parameter of CALL was a terminated object.

\textsc{zyq}007 UNDEFINED GOTO
: A GOTO statement led into an object outside the operating chain.
This can happen when a procedure called by remote referencing or
connection transfers control to the class object.

\textsc{zyq}008 ILLEGAL GOTO
: A GOTO statement led out of a detached object but stayed within
its quasi-parallel system (see (12)).

\textsc{zyq}009 VIRTUAL LABEL
: A virtual label in a GOTO statement had no match in the object.

\textsc{zyq}010 QUA ERROR
: An instantaneous qualification failed. The object's class was
neither the class named after QUA nor a subclass of it.

\textsc{zyq}011 REF ASSIGNMENT
: An implicit QUA check failed in a reference assignment.

\textsc{zyq}012 CHAR OUT OF RANG
: The argument of CHAR was outside the character range 0 to 255.

\textsc{zyq}013 ARRAY DECL. L>U
: The upper bound in an array declaration was less than the lower
bound.

\textsc{zyq}014 ARRAY BOUNDS ERR
: One or more subscripts were out of range and referred to an
address outside the array.

\textsc{zyq}015 CONVERSION RANGE
: A real value lay outside the integer range and could not be
converted to an integer.

\textsc{zyq}016 TEXT VALUE ASSGN
: In a text value assignment, the right-hand side was longer than
the left-hand side.

\textsc{zyq}017 STORAGE EXHAUSTD
: The program requested more Simula working storage than the limit
q(3) allowed (2.2.3.1). **User response.** Check that the program
ran correctly. If so, reduce q(2) or request a larger partition with
the REGION operand of the JOB or EXEC statement (MVT, MFT). Reducing
q(2) may require smaller or fewer I/O buffers.

\textsc{zyq}018 DATA LIMIT
: The total size of the declared quantities exceeded the limit q(1)
specified for the object program.

\textsc{zyq}019 FILES NOT CLOSED
: One or more files other than sysout and sysin remained open at
program termination. The last image of a sequential output file may
be lost.

\textsc{zyq}020 NUMB OF PARAMS
: The number of actual parameters in a call to a formal, external or
virtual procedure differed from the number of formal parameters in
the corresponding procedure or virtual match.

\textsc{zyq}021 TEXT LENGTH
: The argument of BLANKS or INTEXT was negative or exceeded the
maximum text length of $2^{15} - 20$.

\textsc{zyq}022 PARAM KINDS 1
: In a call to a formal, virtual or external procedure, the actual
parameter was a typed procedure and the formal parameter was
specified as ARRAY, LABEL or SWITCH.

\textsc{zyq}023 PARAM KINDS 2
: In a call to a formal, virtual or external procedure, the actual
parameter was not a typed procedure and its kind was incompatible
with the formal parameter.

\textsc{zyq}024 ACT.TYPE NONARIT
: The formal parameter was arithmetic and the actual parameter was
non-arithmetic.

\textsc{zyq}025 PARAM TYPE
: The formal and actual parameter types were incompatible.

\textsc{zyq}026 ARRAY TYPES
: The types of the formal and actual arithmetic arrays differed, or
the qualifications of the REF arrays differed.

\textsc{zyq}027 ACT.NOT SUBORD.
: For a REF (…) PROCEDURE parameter, the actual type was not
subordinate to the formal type.

\textsc{zyq}028 PARAM QUALIF.
: The qualifications of the actual and formal parameters were
incompatible.

\textsc{zyq}029 EXTERNAL TYPE
: The declared type of an external procedure differed from its
actual type.

\textsc{zyq}030 NOTEXT EDIT
: The text of a number editing procedure was NOTEXT.

\textsc{zyq}031 NUMB. OF SUBSCR.
: The number of subscripts in a reference to a formal or virtual
array differed from that of the actual array or virtual match.

\textsc{zyq}032 DDCARD MISSING
: The job step lacked a DD statement for a file being opened. **User
response.** Add the missing statement or check the spelling of its
DDNAME. On PCP, check that the statement precedes any DD * data set.

\textsc{zyq}033 FILE WAS OPEN
: The file passed to OPEN was already open.

\textsc{zyq}034 FILE CLOSED
: The file passed to CLOSE was already closed.

\textsc{zyq}035 FILE NOT OPEN
: An input or output request referred to a file that was not open.

\textsc{zyq}036 IMAGE.LENGTH>256
: The image of a printfile exceeded 256 characters.

\textsc{zyq}037 I/O ERROR
: A permanent I/O error occurred. The preceding line identifies the
error. **User response.** Check the data set characteristics against
the request, then check the DD statement operands. If you find no
error, consult a systems programmer.

\textsc{zyq}038 IMAGE TOO SHORT
: The image of an infile or directfile was shorter than the record
to be transmitted.

\textsc{zyq}039 END OF FILE
: The program read past the end of an infile or made two successive
calls to OUTIMAGE or INIMAGE with LOC out of range on a directfile.

\textsc{zyq}040 FIELD ERROR
: The field length of an output procedure was non-positive or
exceeded the image length.

\textsc{zyq}041 EOF IN ININT
: ININT reached the end of the file before finding a non-blank
character.

\textsc{zyq}042 EOF IN INFRAC
: Same as ZYQ041 for INFRAC.

\textsc{zyq}043 EOF IN INREAL
: Same as ZYQ041 for INREAL.

\textsc{zyq}044 IMAGE NOTEXT
: The file operation failed because the image was NOTEXT.

\textsc{zyq}045 IMAGE TOO LONG
: OUTIMAGE found an image longer than the fixed record length of an
outfile or the block size of a directfile.

\textsc{zyq}046 RECORD FORMAT
: A directfile was connected to a data set with an illegal record
format.

\textsc{zyq}047 SPACING ERROR
: SPACING was called with a negative parameter.

\textsc{zyq}048 POS ERR IN GETCH
: GETCHAR was called with POS = LENGTH + 1.

\textsc{zyq}049 POS ERR PUTCHAR
: Same as ZYQ048 for PUTCHAR.

\textsc{zyq}050 NO DIGITS:GETINT
: The first non-blank character found by GETINT or ININT was not a
digit.

\textsc{zyq}051 INT RANGE:GETINT
: GETINT or ININT scanned more than 15 significant digits.

\textsc{zyq}052 NO DIGIT:GETFRAC
: The first non-blank character found by GETFRAC or INFRAC was not a
digit.

\textsc{zyq}053 ILL N: PUTFRAC
: The parameter n of PUTFRAC was outside the range 0 to 12.

\textsc{zyq}054 SHORT FIELD
: The parameters of PUTFRAC, OUTFRAC, PUTFIX or OUTFIX placed the
decimal point outside the text.

\textsc{zyq}055 ILL. N : PUTFIX
: Same as ZYQ058 for PUTFIX or OUTFIX.

\textsc{zyq}056 LENGTH ERR: SUB
: SUB specified a subtext outside the original text or a negative
length.

\textsc{zyq}057 ILLEG I:SUB
: The starting position passed to SUB was non-positive.

\textsc{zyq}058 ILLEG N:PUTREAL
: The parameter n of PUTREAL was outside the range 0 to 15.

\textsc{zyq}059 NO DIGIT:GETREAL
: GETREAL or INREAL found no digit.

\textsc{zyq}060 FORT/ASS PRM KND
: A Fortran or assembly procedure received a PROCEDURE or SWITCH
parameter (Section 4.16).

\textsc{zyq}061 NON-LOCAL LABEL
: An assembly procedure received a non-local label as a parameter
(Section 4.16).

\textsc{zyq}062 PARAMETER FORM
: A parameter to a Fortran or assembly procedure had an illegal form
(Section 4.16).

\textsc{zyq}063 TOO MANY PARAMS
: More than 18 parameters were passed to a Fortran or assembly
procedure (Section 3.3).

\textsc{zyq}064 EVT OF TERM OBJ
: In a call to Z.EVTIME, Z was a terminated object.

\textsc{zyq}065 EVT OF PASS OBJ
: In a call to Z.EVTIME, Z was a passive object.

\textsc{zyq}066 PARAMETER TYPE
: A Fortran procedure received a parameter of an illegal type
(Section 4.16).

\textsc{zyq}067 PASSIV SQS.LAST
: An attempt was made to passivate the last member of the SQS.

\textsc{zyq}068 REMOVE SQS.LAST
: An attempt was made to remove the last member of the SQS.

\textsc{zyq}069 RE/ACT NON PROC
: The object to be activated or reactivated was not a PROCESS
object.

\textsc{zyq}070 BEF/AFT NON PROC
: The object in the BEFORE or AFTER clause of an activation
statement was not qualified by PROCESS.

\textsc{zyq}071 WAIT: NON HEAD
: The object H in WAIT(H) was not qualified by HEAD.

\textsc{zyq}072 CANCEL: NON PROC
: The object P in CANCEL(P) was not qualified by PROCESS.

\textsc{zyq}073 RANDINT B<A
: The upper bound passed to RANDINT was less than the lower bound.

\textsc{zyq}074 ERLANG A<=0
: The first parameter of ERLANG was non-positive.

\textsc{zyq}075 ERLANG B<=0
: The second parameter of ERLANG was non-positive.

\textsc{zyq}076 LINEAR:ARRAYS
: LINEAR requires two one-dimensional REAL arrays with identical
subscript bounds.

\textsc{zyq}077 INTERRUPT CAUSE
: A program interrupt occurred. For an addressing interrupt, the
message reads “OBJECT NONE”.

\textsc{zyq}078 INT RANG:GETFRAC
: GETFRAC encountered a value outside the integer range.

\textsc{zyq}079 ILLEGAL ASSGN
: An illegal assignment was attempted.

\textsc{zyq}080 POWER OP, BASE=0
: The base was zero and the exponent non-positive in INTEGER to
INTEGER exponentiation.

\textsc{zyq}081 POWER OP, BASE=0
: Same as ZYQ080 for REAL to REAL exponentiation.

\textsc{zyq}082 POWER OP, BASE=0
: Same as ZYQ080 for LONG REAL to LONG REAL exponentiation.

\textsc{zyq}083 POWER OP, BASE=0
: Same as ZYQ080 for REAL to INTEGER exponentiation.

\textsc{zyq}084 POWER OP, BASE=0
: Same as ZYQ080 for LONG REAL to INTEGER exponentiation.

\textsc{zyq}085 ARCSIN/COS |X|>1
: The double precision argument of ARCSIN or ARCCOS had an absolute
value greater than 1.

\textsc{zyq}086 SINH/COSH X>MAX
: The double precision argument of SINH or COSH was too large for
the result to be represented (Section 3.1).

\textsc{zyq}087 SQRT NEG ARG
: The double precision argument of SQRT was negative.

\textsc{zyq}088 TAN/COT |X|>MAX
: The double precision argument of TAN or COT was too large for
accurate computation.

\textsc{zyq}089 TAN/COT INFINITE
: The result of TAN or COT with a double precision argument was too
large or infinite (Section 3.1).

\textsc{zyq}090 ARCSIN/COS |X|>1
: Same as ZYQ085 with a single precision argument.

\textsc{zyq}091 SINH/COSH X>MAX
: Same as ZYQ086 with a single precision argument.

\textsc{zyq}092 SQRT NEG ARG
: Same as ZYQ087 with a single precision argument.

\textsc{zyq}093 TAN/COT |X|>MAX
: Same as ZYQ088 with a single precision argument.

\textsc{zyq}094 TAN/COT INFINITE
: Same as ZYQ089 with a single precision argument.

\textsc{zyq}095 EXP ARG>174.673
: The result of EXP with a double precision argument could not be
represented (Section 3.1).

\textsc{zyq}096 LOG ARG<=0
: The double precision argument of LOG was non-positive.

\textsc{zyq}097 SIN/COS |X|>MAX
: The double precision argument of SIN or COS was too large for
computation.

\textsc{zyq}098 EXP ARG>174.673
: Same as ZYQ095 with a single precision argument.

\textsc{zyq}099 LOG ARG<=0
: Same as ZYQ096 with a single precision argument.

\textsc{zyq}100 SIN/COS |X|>MAX
: Same as ZYQ097 with a single precision argument.

\textsc{zyq}101 ACT.PARAM STRING
: A formal text parameter passed by name occurred in a reference
context and the actual parameter was a string.

\textsc{zyq}102 UNIFORM LB > UB
: The lower bound passed to UNIFORM exceeded the upper bound.

\textsc{zyq}103 TIME LIMIT OVFLW
: The program exceeded its time limit.

\textsc{zyq}104 FORCED ERROR
: The program forced an error.

\textsc{zyq}105 POWER OP, BASE<0
: The base was negative in real or long real exponentiation with a
real or long real exponent.

\textsc{zyq}106 MAXPAGES LIMIT
: **User response.** Increase the run-time parameter MAXPAGES if
more printed output is required.

\textsc{zyq}107 EJECT PARM LE 0
: EJECT was called with a non-positive parameter.

\textsc{zyq}108 INVALID DDNAME
: A file object's text parameter did not conform to the operating
system conventions for a DDNAME. The most likely value is NOTEXT.

\textsc{zyq}109 TRANSPLANTATION
: The qualifying class of a reference argument to a virtual, formal
or external procedure was declared in a different block instance
from the corresponding formal parameter specification.

\textsc{zyq}110 NEGEXP : A<=0
: The first parameter of the standard random drawing procedure
NEGEXP was non-positive.

\textsc{zyq}111 RANDOM SEED IS 0
: The last parameter of a random drawing procedure was zero and
could not serve as a random stream seed.

\textsc{zyq}112 DETACH INACTIVE
: DETACH was called on behalf of a class object outside the
operating chain.

\textsc{zyq}113 CALL OPERATING
: CALL received a reference to an operating class object.

\textsc{zyq}114 NESTED SIMSET
: Dynamic nesting of procedure calls created SIMSET or SIMULATION
environments at several block levels simultaneously. This
implementation supports only one such context at a time, a
restriction permitted by the Common Base.

\onecolumn
\large

# D: Sizes of run-time library elements

\begingroup
\setstretch{1}
\setlength{\parindent}{0pt}
\fontsize{9}{9.6}\selectfont
\setlength{\tabcolsep}{6pt}
\renewcommand{\arraystretch}{1.0}
\begin{tabularx}{\linewidth}{@{}>{\ttfamily}l >{\ttfamily}r l X@{}}
\toprule
\multicolumn{1}{@{}l}{\textbf{Name}} &
\multicolumn{1}{r}{\textbf{Size (hex)}} & & \textbf{When present} \\
\midrule
ZYQACC & 8 &  & Logging support \\
ZYQACCUM & 110 &  & Accum \\
ZYQACTIV & 3E8 &  & Scheduling statement \\
ZYQARRAY & 270 &  & Arrays \\
ZYQATTAC & 48 &  & CALL \\
\addlinespace[1.5pt]
ZYQATTN & 128 &  & When running the interact.deb.sys. \\
ZYQBC & 90 &  & Object generator \\
ZYQBSC & 1B10 & \textsuperscript{1} & Always \\
ZYQBLANK & 110 &  & BLANKS \\
ZYQBPB & A8 &  & Prefixed block \\
\addlinespace[1.5pt]
ZYQCALL & E0 &  & Call \\
ZYQCANCE & A8 &  & Simulation block \\
ZYQCCP & 38 &  & Call on connected procedure \\
ZYQCCVP & 60 &  & Call on connected virtual procedure \\
ZYQCDGEN & 38 &  & Connected or remote procedure passed as a parameter \\
\addlinespace[1.5pt]
ZYQCDP & 38 &  & Call on remote procedure \\
ZYQCDVP & 58 &  & Call on remote virtual procedure \\
ZYQCEP & 48 &  & Call on external procedure \\
ZYQCFP & 80 &  & Call on formal procedure \\
ZYQCLOSE & 1B10 & \textsuperscript{1} & Always \\
\addlinespace[1.5pt]
ZYQCOM & E20 &  & Always \\
ZYQCOMUN & 98 &  & Always \\
ZYQCONNE & 68 &  & Connection block \\
ZYQCOPY & C8 &  & COPY \\
ZYQCSW & 90 &  & Switch \\
\addlinespace[1.5pt]
ZYQCURRE & 10 &  & CURRENT \\
ZYQCVP & 40 &  & Call virtual procedure \\
ZYQDATE & 68 &  & Always \\
ZYQDBGDT & AF8 &  & SYMBDUMP compile parm $>$ 0 \\
ZYQDEBUG & FC8 &  & SYMBDUMP compile parm $>$ 0 \\
\addlinespace[1.5pt]
ZYQDEFLT & 60 &  & Always \\
ZYQDETAC & 170 &  & DETACH \\
ZYQDFTRC & 818 &  & SYMBDUMP compile parm $>$ 0 \\
ZYQDIREC & 580 &  & DIRECTFILE \\
ZYQDISCR & A8 &  & DISCRETE \\
\addlinespace[1.5pt]
ZYQDRAW & 40 &  & DRAW \\
ZYQDUMP & 380 &  & Always, DUMP $>$ 3 \\
ZYQDXPD & 54 &  & Exponentiation real to real (long) \\
ZYQDXPI & 70 &  & Exponentiation real to integer \\
ZYQECB & F0 &  & Always \\
\addlinespace[1.5pt]
ZYQEJECT & 7C &  & EJECT, LINE, LINESPERPAGE, SPACING \\
ZYQENT & 1B10 & \textsuperscript{1} & Always (program entry point) \\
\bottomrule
\end{tabularx}
\par
\smallskip
\noindent\textsuperscript{1} Size includes all parts of the resident RTS.
\clearpage
\begin{tabularx}{\linewidth}{@{}>{\ttfamily}l >{\ttfamily}r l X@{}}
\toprule
\multicolumn{1}{@{}l}{\textbf{Name}} &
\multicolumn{1}{r}{\textbf{Size (hex)}} & & \textbf{When present} \\
\midrule
ZYQENTVI & 5D0 &  & Formal, virtual or external procedure \\
ZYQEPBPA & 50 &  & Prefixed block with parameter(s) \\
ZYQERLAN & D8 &  & ERLANG \\
ZYQERR & BB8 &  & Always, error exit routine, DUMP $>$ 0 \\
ZYQERRDP & 20C &  & Always, error exit routine, DUMP $>$ 0 \\
\addlinespace[1.5pt]
ZYQERREX & 38 &  & Always, error exit routine, DUMP $>$ 0 \\
ZYQEVD & 60 &  & Same as ZYQENTVI \\
ZYQEVTIM & 30 &  & EVTIME \\
ZYQFILE & 1B10 & \textsuperscript{1} & Always \\
ZYQFIXPI & 78 &  & Exponentiation integer to integer \\
\addlinespace[1.5pt]
ZYQFORT & 308 &  & Call on external assembly or Fortran procedure \\
ZYQFSA & 1B10 & \textsuperscript{1} & Always (RTS, Fixed Storage Area) \\
ZYQGC6 & 200 &  & Always \\
ZYQGETCH & 28 &  & GETCHAR \\
ZYQGETFR & 188 &  & GETFRAC, INFRAC \\
\addlinespace[1.5pt]
ZYQGETIN & 130 &  & GETINT, ININT \\
ZYQGETRE & 2A0 &  & GETREAL, INREAL \\
ZYQGL & 190 &  & Goto statement \\
ZYQGVL & 38 &  & Goto statement with virtual label \\
ZYQHISTD & 90 &  & HISTD \\
\addlinespace[1.5pt]
ZYQHISTO & 140 &  & HISTO \\
ZYQHOLD & E0 &  & HOLD \\
ZYQIDLE & 28 &  & IDLE \\
ZYQIFEX & 1B10 & \textsuperscript{1} & Always \\
ZYQINCHA & 4C &  & INCHAR, OUTCHAR \\
\addlinespace[1.5pt]
ZYQINFIL & 1B10 & \textsuperscript{1} & Always \\
ZYQINFRA & 48 &  & INFRAC \\
ZYQININT & 48 &  & ININT \\
ZYQINIT & B90 &  & Always \\
ZYQINREA & 48 &  & INREAL \\
\addlinespace[1.5pt]
ZYQINTEX & 208 &  & INTEXT \\
ZYQLACOS & 140 &  & ARCCOS (long) \\
ZYQLASIN & 138 &  & ARCSIN (long) \\
ZYQLASTI & 288 &  & LASTITEM, LETTER, DIGIT, INREAL, INFRAC \\
ZYQLATAN & 128 &  & ARCTAN (long) \\
\addlinespace[1.5pt]
ZYQLCOS & 158 &  & COS (long) \\
ZYQLCOSH & 108 &  & COSH (long) \\
ZYQLCOTN & 158 &  & COT (long) \\
ZYQLDIG & 104 &  & Always \\
ZYQLEXP & 1B8 &  & EXP (long) \\
\addlinespace[1.5pt]
ZYQLINEA & D0 &  & LINEAR \\
ZYQLLG10 & 140 &  & LOG (long) \\
ZYQLLN & 40 &  & Always \\
ZYQLLOG & 140 &  & LN (long) \\
ZYQLNMAP & 158 &  & Always, DUMP $>$ 1 \\
\addlinespace[1.5pt]
ZYQLNO & 210 &  & Always, DUMP $>$ 1 \\
ZYQLNODT & 50 &  & Always, DUMP $>$ 1 \\
ZYQLSIN & 158 &  & SIN (long) \\
ZYQLSINH & 108 &  & SINH (long) \\
ZYQLSQRT & 84 &  & SQRT (long) \\
\bottomrule
\end{tabularx}
\par
\smallskip
\noindent\textsuperscript{1} Size includes all parts of the resident RTS.
\clearpage
\begin{tabularx}{\linewidth}{@{}>{\ttfamily}l >{\ttfamily}r l X@{}}
\toprule
\multicolumn{1}{@{}l}{\textbf{Name}} &
\multicolumn{1}{r}{\textbf{Size (hex)}} & & \textbf{When present} \\
\midrule
ZYQLTAN & 158 &  & TAN (long) \\
ZYQLTANH & E0 &  & TANH (long) \\
ZYQMAINT & 30 &  & MAIN (text procedure) \\
ZYQMAP & 478 &  & Always, DUMP $>$ 1 \\
ZYQMAPTR & 190 &  & Always, DUMP $>$ 1 \\
\addlinespace[1.5pt]
ZYQMVCL & 68 &  & Always \\
ZYQNEGEX & 70 &  & NEGEXP \\
ZYQNEXTE & 78 &  & NEXTEV \\
ZYQNORMA & E8 &  & NORMAL \\
ZYQODDNM & 70 &  & SYMBDUMP compile parm $>$ 0 \\
\addlinespace[1.5pt]
ZYQOPEN & 1B10 & \textsuperscript{1} & Always \\
ZYQOUTAR & 4F0 &  & SYMBDUMP compile parm $>$ 0 \\
ZYQOUTBL & 530 &  & SYMBDUMP compile parm $>$ 0 \\
ZYQOUTCH & 70 &  & OUTCHAR \\
ZYQOUTFR & 28 &  & OUTFRAC \\
\addlinespace[1.5pt]
ZYQOUTFX & 28 &  & OUTFIX \\
ZYQOUTIM & 2A8 &  & Always \\
ZYQOUTIN & 28 &  & OUTINT \\
ZYQOUTIO & 168 &  & SYMBDUMP compile parm $>$ 0 \\
ZYQOUTOC & 170 &  & SYMBDUMP compile parm $>$ 0 \\
\addlinespace[1.5pt]
ZYQOUTPO & 108 &  & SYMBDUMP compile parm $>$ 0 \\
ZYQOUTRE & 28 &  & OUTREAL \\
ZYQOUTSQ & 2E8 &  & SYMBDUMP compile parm $>$ 0 \\
ZYQOUTTE & 90 &  & OUTTEXT \\
ZYQOUTVI & 280 &  & SYMBDUMP compile parm $>$ 0 \\
\addlinespace[1.5pt]
ZYQPAGE & 1B10 & \textsuperscript{1} & Always \\
ZYQPASSI & 98 &  & PASSIVATE \\
ZYQPFD & 68 &  & OUTFRAC, PUTFRAC \\
ZYQPOISS & 158 &  & POISSON \\
ZYQPRD & 98 &  & OUTFIX, OUTREAL, PUTFIX, PUTREAL \\
\addlinespace[1.5pt]
ZYQPRED & 28 &  & SIMSET/SIMULATION \\
ZYQPRINT & 1B10 & \textsuperscript{1} & Always \\
ZYQPUTCH & 68 &  & PUTCHAR \\
ZYQPUTFI & 320 &  & PUTFIX, OUTFIX \\
ZYQPUTFR & 250 &  & PUTFRAC, OUTFRAC \\
\addlinespace[1.5pt]
ZYQPUTIN & 228 &  & PUTINT, OUTINT \\
ZYQPUTRE & 338 &  & Always \\
ZYQQUA & 30 &  & Parameter of type REF \\
ZYQRANDI & 48 &  & RANDINT \\
ZYQRDAT & 38 &  & All drawing procedures \\
\addlinespace[1.5pt]
ZYQREFER & 4A8 &  & Logging support \\
ZYQRESET & 1B10 &  & Always \\
ZYQRESUM & C8 &  & RESUME \\
ZYQRTSCM & C40 &  & Always \\
ZYQRXPI & 40 &  & Exponentiation real to real (short) \\
\addlinespace[1.5pt]
ZYQSACOS & D8 &  & ARCCOS (short) \\
ZYQSASIN & D8 &  & ARCSIN (short) \\
ZYQSATAN & C0 &  & ARCTAN (short) \\
ZYQSCALE & C0 &  & Always \\
ZYQSCOS & F0 &  & COS (short) \\
\addlinespace[1.5pt]
ZYQSCOSH & C0 &  & COSH (short) \\
ZYQSCOTN & 110 &  & COT (short) \\
ZYQSETPO & 20 &  & SETPOS \\
\bottomrule
\end{tabularx}
\par
\smallskip
\noindent\textsuperscript{1} Size includes all parts of the resident RTS.
\clearpage
\begin{tabularx}{\linewidth}{@{}>{\ttfamily}l >{\ttfamily}r l X@{}}
\toprule
\multicolumn{1}{@{}l}{\textbf{Name}} &
\multicolumn{1}{r}{\textbf{Size (hex)}} & & \textbf{When present} \\
\midrule
ZYQSEXP & F0 &  & EXP (short) \\
ZYQSIMSC & 438 &  & SIMSET/SIMULATION \\
ZYQSIMUC & 404 &  & SIMULATION \\
ZYQSIMUL & 30 &  & SIMULATION \\
ZYQSIMUP & 180 &  & SIMULATION \\
\addlinespace[1.5pt]
ZYQSLG10 & E0 &  & LOG(10) (short) \\
ZYQSLOG & E0 &  & LN (short) \\
ZYQSNAP & 30 &  & Always \\
ZYQSSIN & F0 &  & SIN (short) \\
ZYQSSINH & C0 &  & SINH (short) \\
\addlinespace[1.5pt]
ZYQSSQRT & 88 &  & SQRT (short) \\
ZYQSTAN & 110 &  & TAN, COT (short) \\
ZYQSTANH & A0 &  & TANH (short) \\
ZYQSTCDA & 128 &  & Always \\
ZYQSTCNT & 1B10 & \textsuperscript{1} & Always \\
\addlinespace[1.5pt]
ZYQSTORE & F18 &  & Always \\
ZYQSTRIP & 60 &  & STRIP \\
ZYQSUB & 58 &  & SUB \\
ZYQSYN & 1B10 & \textsuperscript{1} & Always \\
ZYQTERM & 460 &  & Always \\
\addlinespace[1.5pt]
ZYQTERMI & 18 &  & TERMINATED \\
ZYQTERMS & 450 &  & SYMBDUMP compile parm $>$ 0 \\
ZYQTIME & 18 &  & TIME \\
ZYQTIMEX & 70 &  & Always, Time exit routine \\
ZYQTRACD & 5F0 &  & Tracing is specified \\
\addlinespace[1.5pt]
ZYQTRACE & E10 &  & Tracing is specified \\
ZYQTSPIE & 28 &  & Always, Time exit routine \\
ZYQTVASS & C0 &  & Text value assignment \\
ZYQTVREL & 50 &  & Text value relation \\
ZYQTXTCM & 98 &  & Always \\
\addlinespace[1.5pt]
ZYQUNIFO & 48 &  & UNIFORM \\
ZYQUSERX & 8 &  & Always, User exit routine \\
ZYQWAIT & C0 &  & WAIT \\
ZYQWRITE & 1B10 & \textsuperscript{1} & Always \\
\bottomrule
\end{tabularx}
\par
\smallskip
\noindent\textsuperscript{1} Size includes all parts of the resident RTS.
\endgroup

# E: How to design an overlay structure

The size of the object program load module can be decreased
significantly if it is edited as an overlay program. Routines used to
start and finish the object programs as well as diagnostic routines and
card number tables, are not needed during execution and they can be put
in a segment parallel to the object code.

In order to get an overlay, the parameter `OVLY` must be specified to the
linkage editor and the structure of overlays is defined by control
cards:

```JCL <!--overlay.jcl-->
//BUILD EXEC SIMCL,PARM.LKED='MAP,LET,OVLY'
//SIM.SYSIN DD *
<program>

/*
//LKED.SYSIN DD *
   OVERLAY X TRANSIENT SEGMENT
   INSERT (ZYQERROR,ZYQCOM,ZYQINIT,ZYQTERM,ZYQCNT)
   INSERT (ZYQMAP,ZYQMAPTR,ZYQDUMP)
   OVERLAY X OBJECT CODE SEGMENT
   INSERT ZYQMAIN
/*
```

For each external procedure, let `EP` stand for the first seven
characters of its name, or the whole name if it is shorter. The
control card `INSERT EP#` can be placed in the transient segment
and `INSERT EP$` in the object code segment.

# F: Internal representation of data structures

In order to use Assembly or Fortran procedures in a SIMULA program one
must know how data and data structures are represented internally.
Variables of type `INTEGER`, `SHORT INTEGER`, `REAL`, `LONG REAL`, and
`CHARACTER` have their obvious internal representations: fullword,
halfword, single precision floating point, double precision floating
point and EBCDIC character.

A `BOOLEAN` is `X'00'` for `FALSE` and `X'01'` for `TRUE`.

A `REF` (...) variable is the fullword block instance address, or, if
none, `X'00FF0000'`, and an array is the fullword array object address.

A text variable is represented within a block as a 3-word text
descriptor. The first word is the address of the text storage block
(text object), the second is the address of the first byte of the text
-1. The third word is divided into two halfwords: the first is the
length of the text and the second is the position indicator.

In a block the quantities are allocated in the same sequence as they
are declared, with the spaces and alignments given in Table \ref{tbl:storage}. The
first quantity of a block is allocated at the displacement 8 from the
block's starting address.

\clearpage
\section*{Array object format}

\begin{center}
\renewcommand{\arraystretch}{1.2}
\begin{tabular}{rr|wc{3em}|wc{3em}|wc{7em}|}
\cline{3-5}
 0 & (0)  & \multicolumn{3}{c|}{$-1$} \\ \cline{3-5}
 4 & (4)  & \multicolumn{3}{c|}{0} \\ \cline{3-5}
 8 & (8)  & \multicolumn{3}{c|}{OL} \\ \cline{3-5}
12 & (C)  & \multicolumn{3}{c|}{BA} \\ \cline{3-5}
16 & (10) & \multicolumn{3}{c|}{QUALIF} \\ \cline{3-5}
20 & (14) & \multicolumn{3}{c|}{LIND} \\ \cline{3-5}
24 & (18) & \multicolumn{3}{c|}{UIND} \\ \cline{3-5}
28 & (1C) & $n$ & type & $d_1$ \\ \cline{3-5}
   &      & \multicolumn{3}{c|}{$\cdots$} \\ \cline{3-4}
   &      & \multicolumn{2}{c|}{$d_{n-1}$} & \\ \cline{3-4}
   &      & \multicolumn{3}{c|}{array elements} \\ \cline{3-5}
\end{tabular}
\end{center}

\begin{description}[leftmargin=6em,style=multiline]
\item[$-1$] In the first word, this indicates that this is an array object.
\item[OL] The array object length.
\item[BA] The address of the element $A(0,0,\ldots,0)$.
\item[QUALIF] A word identifying the qualification of a REF array, or unused.
\item[$n$] Number of subscripts.
\item[$d$] Dope vector.
\item[LIND] Lower index.
\item[UIND] Upper index.
\item[type] Array type code (App. G).
\end{description}

\clearpage
\section*{Dope vector and index checking}

Assume the array declaration

\begin{Verbatim}
A (l(1) : u(1), ... , l(n) : u(n));
\end{Verbatim}

Then

\begin{Verbatim}
d(1) = u(1) - l(1) + 1
d(i) = d(i-1)*(u(i) - l(i) + 1), i = 2, ..., n - 1
d(0) = 1 (not present in object)

LIND := 0;
for i := 1 step 1 until n do LIND := LIND + l(i)*d(i-1);
UIND := 0;
for i := 1 step 1 until n do UIND := UIND + u(i)*d(i-1);
\end{Verbatim}

The computation of the address of $A(i(1),\ldots,i(n))$ is described by the
following algorithm:

\begin{Verbatim}
t := 0;
for k := 1 step 1 until n do t := t + i(k)*d(k-1);
if t < LIND or t > UIND then error ("subscriptbounds");
address := t * elementlength + BA;
\end{Verbatim}

\clearpage
\section*{Text object format}

\begin{center}
\renewcommand{\arraystretch}{1.2}
\begin{tabular}{r|wc{7em}|wc{7em}|}
\cline{2-3}
0 & \multicolumn{2}{c|}{$-2$} \\ \cline{2-3}
4 & \multicolumn{2}{c|}{0} \\ \cline{2-3}
8 & CL & OL \\ \cline{2-3}
  & \multicolumn{2}{c|}{text contents} \\ \cline{2-3}
\end{tabular}
\end{center}

\begin{description}[leftmargin=4em,style=multiline]
\item[$-2$] Indicates that this is a text object.
\item[CL] The length of the text contents.
\item[OL] The text object length.
\end{description}

\begin{Verbatim}
OL = (CL + 12 + 7)// 8 * 8
\end{Verbatim}

# G: How to write an external assembly or Fortran procedure

Parameters to assembly and Fortran procedures are passed in the
standard OS way: a list of the parameter addresses is formed, and the
address of this list is passed in register 1. The uppermost bit of the
last parameter address word is set to indicate the end of the list.
When the procedure is entered, R14 holds the return address, R15 has
the address of the entry point (to the procedure), and R13 has the
address of a save area, into which the values of the registers should
be saved.

In a call on an assembly procedure, the type of each parameter is
indicated by the upper byte of the parameter address word:

`INTEGER : 1`, `REAL : 2`, `SHORT INTEGER : 3`, `LONG REAL : 4`,
`TEXT : 6`, `REF(...) : 7`, `CHARACTER : 8`, `BOOLEAN : 9`, `LABEL : 10`.

If the parameter is an array the type code is OR'ed with `X'10'` and if
it is the last parameter it is OR'ed with `X'80'`. It is thus possible,
within the assembly procedure, to check that the parameters are
correct.

The parameter address is the variable address, the array object address
(App. F), or the object code label address.

For an `EXTERNAL <type> ASSEMBLY PROCEDURE`, the resulting value should
be loaded into register 0 (INTEGER, SHORT INTEGER, CHARACTER, BOOLEAN),
floating point register 0 (REAL, LONG REAL), register 1 (REF(...)), or
registers 0-2 (TEXT).

When a branch is made to a label parameter, the label address must be
loaded to register 14.

An assembly procedure must always restore registers 3-14 before
returning or exiting.

For a Fortran procedure call there is no type and end of parameter list
indication, so it is always the responsibility of the programmer
writing the call to check that the parameter list is correct. For an
array parameter the address of the first element is put in the
parameter list.

# H: Specifying user exits

In a program it is possible to specify your own user exit routine. The
run-time element `ZYQUSERX` is defined for this purpose.

The routine is called after `sysin` and `sysout` have been opened, but
before the first i/o has been performed.

The `DCB` addresses of `sysin` and `sysout` are passed as parameters in the
standard OS manner.

In the default case, the routine is only a dummy routine.

# I: Sample job listing

The following job builds an alphabetical index. Each input card gives
a word in columns 1–40, a part number in column 41 and a section
number in columns 43–72. Repeated words share one entry. Their
references appear in input order.

The job uses the TK5 version of SIMCG shown in Appendix J. The SIM
step compiles the program and prints a cross-reference listing. The
GO step loads and runs the program. The input cards have been
reconstructed from the index in the original guide.

\section*{Job control statements}

\begin{Verbatim}[fontsize=\small]
//AB2217#  JOB (SIMULA),'APPENDIX I',CLASS=A,MSGCLASS=A,
//             REGION=1M,MSGLEVEL=(1,1),TIME=3
//INDEX    EXEC SIMCG,GOPARM='LINECNT=40,TRACE=200',
//             PARM.SIM='LINECNT=40,XREF'
//SIM.SYSIN DD *
\end{Verbatim}

The source deck follows the SIM.SYSIN statement. The line numbers
at the left of the listing refer to the compiler cross-reference.
They are omitted from the source cards.

\section*{Compiler options}

\begin{Verbatim}[fontsize=\small]
NOLIST  NODECK  LOAD  WARN  SUBCHK  XREF  SOURCE
NOTERM  NOSYMBDUMP
LINECNT=40  MAXERROR=50  INDENT=0  RESWD=0  EXTERN=0
\end{Verbatim}

\clearpage
\section*{Source program}

\begin{Verbatim}[fontsize=\small]
01  SIMSET
02  BEGIN CLASS RUNE(T,PART,SECTION); VALUE T; INTEGER PART;
03                     REAL SECTION; TEXT T;
04    BEGIN REF(RUNE) LL,RL;
05       REF(HEAD) PTR;
06       PROCEDURE RANK;
07       BEGIN REF(RUNE) NODE;
08             NODE:-ROOT;
09       SCAN: IF NODE.T=T THEN NEW PAGE(PART,SECTION).INTO(NODE.PTR)
10             ELSE BEGIN IF NODE.T>T THEN
11               BEGIN IF NODE.LL==NONE THEN
12                 BEGIN NODE.LL:-THIS RUNE;
13                       NEW PAGE(PART,SECTION)
14                         .INTO(PTR);
15                 END ELSE
16                 BEGIN NODE:-NODE.LL;
17                       GOTO SCAN;
18                 END
19               END
20               ELSE
21               BEGIN IF NODE.RL==NONE THEN
22                 BEGIN NODE.RL:-THIS RUNE;
23                       NEW PAGE(PART,SECTION)
24                         .INTO(PTR);
25                 END ELSE
26                 BEGIN NODE:-NODE.RL;
27                       GOTO SCAN;
28                 END
29               END
30             END
31             END***RANK***;
32             PTR:-NEW HEAD;
33       END***RUNE***;
\end{Verbatim}

\clearpage
\section*{Source program (continued)}

\begin{Verbatim}[fontsize=\small]
34       PROCEDURE TRAVERSE(Z); REF(RUNE) Z;
35       BEGIN REF(LINK) X;
36             INSPECT Z DO
37             BEGIN TRAVERSE(LL);
38                   OUTTEXT(T); SETPOS(40);
39                   X:-PTR.FIRST;
40                   WHILE X=/=NONE DO
41                   BEGIN OUTINT(X QUA PAGE.PART,1);
42                         OUTCHAR(':');
43                         OUTFIX(X QUA PAGE.SECTION,1,3);
44                         OUTCHAR(',');
45                         X:-X.SUC;
46                   END;
47                   OUTIMAGE;
48                   TRAVERSE(RL);
49             END;
50       END***TRAVERSE***;
51       LINK CLASS PAGE(PART,SECTION); INTEGER PART; REAL SECTION;
52       BEGIN
53       END***PAGE***;
54       TEXT WORD,PARTNO,SECTIONNO;
55       REF(RUNE) ROOT;
56       ROOT:-NEW RUNE("**********",0,0.0);
57       INSPECT SYSIN DO
58       BEGIN WORD:-IMAGE.SUB(1,40);
59             PARTNO:-IMAGE.SUB(41,1);
60             SECTIONNO:-IMAGE.SUB(43,30);
61       END**SUB-FIELDS;
62       INIMAGE;
63       WHILE NOT ENDFILE DO
64       BEGIN NEW RUNE(WORD.STRIP,PARTNO.GETINT,
65             SECTIONNO.GETREAL).RANK; INIMAGE;
66       END;
67       TRAVERSE(ROOT);
68  END;
\end{Verbatim}

\clearpage
\section*{Input to the GO step}

\begin{Verbatim}[fontsize=\small]
/*
//GO.SYSIN DD *
KEY WORD                                2 2.0
BASIC SYMBOL                            2 2.0
BASIC SYMBOL                            2 3.0
BRACES                                  2 3.0
BRACES                                  2 4.0
BRACKET                                 2 3.0
CLASS-IDENTIFIER                        2 5.0
DIGIT                                   2 1.0
IN                                      2 5.0
IS                                      2 5.0
LETTER                                  2 3.0
OBJECT-RELATION                         2 5.0
SIMPLE-OBJECT-EXPRESSION                2 5.0
SYNTACTIC UNIT                          2 3.0
SYNTACTIC UNIT                          2 5.0
SYNTACTIC VARIABLE                      2 1.0
SYNTACTIC VARIABLE                      2 3.0
**********                              0 0.0
/*
//
\end{Verbatim}

The first delimiter ends the source deck. The GO.SYSIN statement
introduces the data cards. The final card supplies the reference
for the root of the tree.

\clearpage
\section*{Compiler cross-reference}

\begin{Verbatim}[fontsize=\small]
IDENTIFIER        LINE
ENDFILE             63
FIRST               39
GETINT              64
GETREAL             65
HEAD                 5    32
IMAGE               58    59   60
INIMAGE             62    65
INTO                 9    14   24
LINK                35    51
LL                   4    11   12    16    37
NODE                 7     8    9*   10    11   12    16*   21   22   26*
OUTCHAR             42    44
OUTFIX              43
OUTIMAGE            47
OUTINT              41
OUTTEXT             38
PAGE                 9    13   23    41    43   51
PART                 2*    9   13    23    41   51*
PARTNO              54    59   64
PTR                  5     9   14    24    32   39
RANK                 6    65
RL                   4    21   22    26    48
ROOT                 8    55   56    67
RUNE                 2     4    7    12    22   34    55    56   64
SCAN                 9    17   27
SECTION              2     3    9    13    23   43    51*
SECTIONNO           54    60   65
SETPOS              38
SIMSET               1
STRIP               64
SUB                 58    59   60
SUC                 45
SYSIN               57
T                    2*    3    9*   10*   38
TRAVERSE            34    37   48    67
WORD                54    58   64
X                   35    39   40   41   43   45*
Z                   34*   36
\end{Verbatim}

The compiler reported 129 differently spelled identifiers available in the program and no diagnostics.

\clearpage
\section*{Program output}

\begin{Verbatim}[fontsize=\small]
**********                             0:0.0,
BASIC SYMBOL                           2:2.0,2:3.0,
BRACES                                 2:3.0,2:4.0,
BRACKET                                2:3.0,
CLASS-IDENTIFIER                       2:5.0,
DIGIT                                  2:1.0,
IN                                     2:5.0,
IS                                     2:5.0,
KEY WORD                               2:2.0,
LETTER                                 2:3.0,
OBJECT-RELATION                        2:5.0,
SIMPLE-OBJECT-EXPRESSION               2:5.0,
SYNTACTIC UNIT                         2:3.0,2:5.0,
SYNTACTIC VARIABLE                     2:1.0,2:3.0,
\end{Verbatim}

Both steps completed with condition code 0000. In the first line,
the asterisks identify the root. The remaining lines give the words
in alphabetical order, followed by their part and section references.

# J: Catalogued procedures

The following procedures are the versions installed in
\texttt{SYS2.PROCLIB} on TK5. They use \texttt{SIMULA.LINKLIB}
for the compiler and run-time library. Library names, work units
and output classes may differ at other installations.

\section*{SIMC}

SIMC compiles the source program and writes the object module to
the temporary data set LOADSET.

\begin{Verbatim}[fontsize=\small]
//SIMC     PROC SOUT='*'
//SIM      EXEC PGM=SIMULA
//STEPLIB DD DSN=SIMULA.LINKLIB,DISP=SHR
//SYSPRINT DD SYSOUT=&SOUT
//SYSUT1   DD UNIT=SYSDA,SPACE=(2000,(20,20))
//SYSUT2   DD UNIT=(SYSDA,SEP=SYSUT1),SPACE=(2000,(20,20))
//SYSUT3   DD UNIT=(SYSDA,SEP=(SYSUT1,SYSUT2)),SPACE=(2000,(20,10))
//SYSUT4   DD UNIT=(SYSDA,SEP=(SYSUT1,SYSUT2)),SPACE=(1032,256),
//         DCB=DSORG=DA
//SYSGO    DD DSN=&&LOADSET,DISP=(MOD,PASS),UNIT=(SYSDA,SEP=SYSUT1),
//         SPACE=(1600,(30,30)),DCB=BLKSIZE=1600
\end{Verbatim}

\clearpage
\section*{SIMCL}

Compile the source and link the object module into the library member named by LIB and PROG.

\begin{Verbatim}[fontsize=\small]
//SIMCL    PROC PROG=GO,LIB='&GOSET',
//         EXLIB='SIMULA.LINKLIB',LDISP=MOD,SOUT='*'
//SIM      EXEC PGM=SIMULA
//STEPLIB DD DSN=SIMULA.LINKLIB,DISP=SHR
//SYSPRINT DD SYSOUT=&SOUT
//SYSUT1   DD UNIT=SYSDA,SPACE=(2000,(20,20))
//SYSUT2   DD UNIT=(SYSDA,SEP=SYSUT1),SPACE=(2000,(20,20))
//SYSUT3   DD UNIT=(SYSDA,SEP=(SYSUT1,SYSUT2)),SPACE=(2000,(20,10))
//SYSUT4   DD UNIT=(SYSDA,SEP=(SYSUT1,SYSUT2)),SPACE=(1032,256),
//         DCB=DSORG=DA
//SYSGO    DD DSN=&&LOADSET,DISP=(MOD,PASS),UNIT=(SYSDA,SEP=SYSUT1),
//         SPACE=(1600,(30,30)),DCB=BLKSIZE=1600
//LKED     EXEC PGM=IEWL,PARM='MAP,LIST,LET',COND=(4,LT,SIM)
//SYSPRINT DD SYSOUT=&SOUT
//SYSLIB   DD DSN=&EXLIB,DISP=SHR
//         DD DSN=SIMULA.LINKLIB,DISP=SHR
//SYSUT1   DD UNIT=SYSDA,SPACE=(1000,100)
//SYSLMOD DD DSN=&LIB.(&PROG),DISP=(&LDISP,PASS),UNIT=SYSDA,
//         SPACE=(1024,(400,50,1))
//SYSLIN   DD DSN=&&LOADSET,DISP=(OLD,PASS)
//         DD DDNAME=SYSIN
\end{Verbatim}

\clearpage
\section*{SIMCLG}

Compile, link into a temporary library and execute the program.

\begin{Verbatim}[fontsize=\small]
//SIMCLG   PROC EXLIB='SIMULA.LINKLIB',SOUT='*'
//SIM      EXEC PGM=SIMULA
//STEPLIB DD DSN=SIMULA.LINKLIB,DISP=SHR
//SYSPRINT DD SYSOUT=&SOUT
//SYSUT1   DD UNIT=SYSDA,SPACE=(2000,(20,20))
//SYSUT2   DD UNIT=(SYSDA,SEP=SYSUT1),SPACE=(2000,(20,20))
//SYSUT3   DD UNIT=(SYSDA,SEP=(SYSUT1,SYSUT2)),SPACE=(2000,(20,10))
//SYSUT4   DD UNIT=(SYSDA,SEP=(SYSUT1,SYSUT2)),SPACE=(1032,256),
//         DCB=DSORG=DA
//SYSGO    DD DSN=&&LOADSET,DISP=(MOD,PASS),UNIT=(SYSDA,SEP=SYSUT1),
//         SPACE=(1600,(30,30)),DCB=BLKSIZE=1600
//LKED     EXEC PGM=IEWL,PARM='MAP,LIST,LET',COND=(4,LT,SIM)
//SYSPRINT DD SYSOUT=&SOUT
//SYSLIB   DD DSN=&EXLIB,DISP=SHR
//         DD DSN=SIMULA.LINKLIB,DISP=SHR
//SYSUT1   DD UNIT=SYSDA,SPACE=(1000,100)
//SYSLMOD DD DSN=&&GOSET(GO),DISP=(MOD,PASS),UNIT=SYSDA,
//         SPACE=(1024,(400,50,1))
//SYSLIN   DD DSN=&&LOADSET,DISP=(OLD,PASS)
//         DD DDNAME=SYSIN
//GO       EXEC PGM=*.LKED.SYSLMOD,COND=((4,LT,SIM),(4,LT,LKED))
//SYSOUT   DD SYSOUT=&SOUT
\end{Verbatim}

\clearpage
\section*{SIMCG}

Compile and execute the program using the loader. GOPARM supplies the run-time parameters in Appendix I.

\begin{Verbatim}[fontsize=\small]
//SIMCG    PROC EXLIB='SIMULA.LINKLIB',GOPARM=,SOUT='*'
//SIM      EXEC PGM=SIMULA
//STEPLIB DD DSN=SIMULA.LINKLIB,DISP=SHR
//SYSPRINT DD SYSOUT=&SOUT
//SYSUT1   DD UNIT=SYSDA,SPACE=(2000,(20,20))
//SYSUT2   DD UNIT=(SYSDA,SEP=SYSUT1),SPACE=(2000,(20,20))
//SYSUT3   DD UNIT=(SYSDA,SEP=(SYSUT1,SYSUT2)),SPACE=(2000,(20,10))
//SYSUT4   DD UNIT=(SYSDA,SEP=(SYSUT1,SYSUT2)),SPACE=(1032,256),
//         DCB=DSORG=DA
//SYSGO    DD DSN=&&LOADSET,DISP=(MOD,PASS),UNIT=(SYSDA,SEP=SYSUT1),
//         SPACE=(1600,(30,30)),DCB=BLKSIZE=1600
//GO       EXEC PGM=LOADER,PARM='MAP,PRINT,LET,EP=ZYQENT/&GOPARM',
//         COND=(4,LT,SIM)
//SYSLIN   DD DSN=&&LOADSET,DISP=(OLD,PASS)
//SYSLIB   DD DSN=&EXLIB,DISP=SHR
//         DD DSN=SIMULA.LINKLIB,DISP=SHR
//SYSLOUT DD SYSOUT=&SOUT
//SYSOUT   DD SYSOUT=&SOUT
\end{Verbatim}

\clearpage
\section*{SIM}

Execute a sequence of Simula programs under the control of SIMCNT.

\begin{Verbatim}[fontsize=\small]
//SIM      PROC SOUT='*',P=,CP=,LP=,RP=,GP=
//GO       EXEC PGM=SIMCNT,COND=EVEN,
//         PARM='&P/&CP/&LP/TIME=1000,&RP/&GP'
//STEPLIB DD DSN=SIMULA.LINKLIB,DISP=SHR
//SIMLIB   DD DSN=SIMULA.LINKLIB,DISP=SHR
//SYSPRINT DD SYSOUT=&SOUT
//SYSUT1   DD UNIT=SYSDA,SPACE=(2048,(20,20))
//SYSUT2   DD UNIT=SYSDA,SPACE=(2048,(20,20))
//SYSUT3   DD UNIT=SYSDA,SPACE=(1632,(30,15))
//SYSUT4   DD UNIT=SYSDA,SPACE=(1032,256),DCB=DSORG=DA
//SYSGO    DD UNIT=SYSDA,SPACE=(1600,(100,50)),
//         DCB=(LRECL=80,RECFM=FB,BLKSIZE=1600)
\end{Verbatim}

\clearpage
\section*{Listing the procedures}

This job prints the five members without changing the procedure library. Each step sends one member to the printer.

\begin{Verbatim}[fontsize=\small]
//AB2217#  JOB (SIMULA),'APPENDIX J',CLASS=A,MSGCLASS=A,
//             REGION=1M,MSGLEVEL=(1,1),TIME=1
//SIMC     EXEC PGM=IEBGENER
//SYSPRINT DD SYSOUT=A
//SYSUT1   DD DSN=SYS2.PROCLIB(SIMC),DISP=SHR
//SYSUT2   DD SYSOUT=A,DCB=(RECFM=F,LRECL=80,BLKSIZE=80)
//SYSIN    DD DUMMY
//SIMCL    EXEC PGM=IEBGENER
//SYSPRINT DD SYSOUT=A
//SYSUT1   DD DSN=SYS2.PROCLIB(SIMCL),DISP=SHR
//SYSUT2   DD SYSOUT=A,DCB=(RECFM=F,LRECL=80,BLKSIZE=80)
//SYSIN    DD DUMMY
//SIMCLG   EXEC PGM=IEBGENER
//SYSPRINT DD SYSOUT=A
//SYSUT1   DD DSN=SYS2.PROCLIB(SIMCLG),DISP=SHR
//SYSUT2   DD SYSOUT=A,DCB=(RECFM=F,LRECL=80,BLKSIZE=80)
//SYSIN    DD DUMMY
//SIMCG    EXEC PGM=IEBGENER
//SYSPRINT DD SYSOUT=A
//SYSUT1   DD DSN=SYS2.PROCLIB(SIMCG),DISP=SHR
//SYSUT2   DD SYSOUT=A,DCB=(RECFM=F,LRECL=80,BLKSIZE=80)
//SYSIN    DD DUMMY
//SIM      EXEC PGM=IEBGENER
//SYSPRINT DD SYSOUT=A
//SYSUT1   DD DSN=SYS2.PROCLIB(SIM),DISP=SHR
//SYSUT2   DD SYSOUT=A,DCB=(RECFM=F,LRECL=80,BLKSIZE=80)
//SYSIN    DD DUMMY
//
\end{Verbatim}

# K: Report procedure

**For historical reference only.** The 1983 error reporting procedure
is obsolete. Do not use it to report faults or send reports to the
address on the form.

If a fault is found, or is believed to be found, in the SIMULA system,
it should be reported to the Norwegian Computing Center on a standard
error report form provided for this purpose. Care should be taken to
describe the error and its context correctly, and it is preferable to
send the program listing with the error report form.

Reported errors will always be dealt with in their order of arrival at
the Norwegian Computing Center.

The layout of the error report form is shown on the next page.

\clearpage
\section*{Error report form}

**Historical form. Do not use or submit.**

\begingroup
\small
\setlength{\tabcolsep}{6pt}
\noindent
\begin{tabularx}{\linewidth}{|X|X|}
\hline
Customer's name & Release no. \\[1.6em] \hline
Location & Date compiled \\[1.6em] \hline
Project leader & Reference no. \\[1.6em] \hline
\multicolumn{2}{|l|}{This report should be sent to} \\
\multicolumn{2}{|l|}{Norwegian Computing Center, Forskningsveien 1b} \\
\multicolumn{2}{|l|}{Postboks 335, Blindern, Oslo 3, Norway} \\[0.5em] \hline
\multicolumn{2}{|l|}{Description of problem} \\[10em] \hline
\multicolumn{2}{|l|}{Enclosures} \\
\multicolumn{2}{|l|}{Compilation listing \quad Console listing \quad Source} \\
\multicolumn{2}{|l|}{Object program \qquad Test material \qquad Dump} \\[0.4em] \hline
\multicolumn{2}{|c|}{\textbf{For use by NCC}} \\ \hline
Analysis of problem & Corrective action taken \\[8em] \hline
\multicolumn{2}{|l|}{Registration no.} \\[1.6em] \hline
\end{tabularx}
\endgroup
