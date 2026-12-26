# Debugging aids

The following utility functions are available for program debugging at
compile or run-time:

- diagnostic messages from the compiler,
- diagnostic messages at execution time,
- identifier cross-reference table from the compiler, see 2.2.1.1
- manipulation of the source listing by improving layout, see 2.2.1.1
- program control and data flow tracing,
- symbolic dump of the environment at a run-time error,
- formatted storage dumps,
- assembly listing of the object code.

The latter two are normally only used in connection with system
maintenance, but users who connect to assembly procedures may think of
these functions as useful.

## Diagnostics

Messages may be issued by all system components involved in the use of
\Simula{}. These messages will appear on the printed output from the job,
or on the console listing. Each message is identified by a three-letter
prefix identifying the system component and a three-digit message
number within the component in the first six positions of the printed
line. An explanatory text will follow the message identification.

Messages are of three kinds:

- Information messages - requiring no response from the user

- Warning messages - should be considered, but no response necessary

- Error messages - requiring correction by user.

The most common messages are issued by the Job Scheduler (`IEF`), the
\Simula{} Compiler (`SIM`), the Linkage Editor (`IEW`), the \Simula{} object
program (`ZYQ`) and the Fortran diagnostic package (`IHC`, in external Fortran procedures).

If a program is aborted by the control program, a system completion
code and an optional abnormal termination dump will be printed.

Completion codes and messages issued by IBM-supplied system components
are listed in (11).

Compiler and object program messages are explained in Appendices B and C.

## Tracing

### Program control flow tracing

The program control flow tracing has been available in the IBM \Simula{}
System from release 07.005; while the data flow has been available from
release 08.00[^release].

[^release]: the current \Simula{} release is \simularelease{}

General description

- The system reports all events causing program control to
change its sequential flows the control switching is indicated
in the form:

	`aaaa*bbbb: mm...m`

	where aaaa is the line number at which the sequential flow was interrupted, bbbb is the line number at which control continues and mm...m is the message giving the explanation.

- There are altogether 22 different events that can be reported.
In order to distinguish tracing messages in the listing from
program output, these are embedded in dots.

- Either implicit or explicit tracing can be required (or both).
The implicit tracing will cause the specified number of
tracing messages to be output in case of a program error
describing the corresponding number of events occurring before
the error occurred. The explicit tracing can be achieved
during program execution via utility procedures `TRACE`, `TRACEON`
etc.

Commencing with release 08.00 of the IBM \Simula{} there exists a
possibility for tracing the flow of data during the program execution.

It is the tracing of events affecting the contents of the user defined
data structures that is covered by this facility (i.e. alterations of
data structures predefined in the system are not traced).

All kinds of data transmissions are monitored whether they are expressed
in the program explicitly as assignment statements or not
(e.g. parameter transmissions, text attributes for editing of numerals etc.).

Means of control

- The control of tracing resides mostly with the RTS. The
following are the only traces whose presence is dependent on
compiler cooperation (SYMBDUMP must be greater than zero):

	- jump from one prefix level to another.
	- jump to first statement within a block.
	- jump to a local label.

- The number of tracing messages required in case of error is to
be specified using the `TRACE` option of the runtime system. (See
2.2.3.1). This activates the tracing facility which then
remains in action behind the scene during the whole program
execution. Be aware of the fact that this degrades program
efficiency. For production programs the normal efficiency is
regained simply by specifying TRACE=0 as the RT option which
is normally a default anyway (check your installation).

	A positive value `n`, if specified, has as a consequence the
allocation of a buffer with `n` entries i.e. up to `n` tracing
messages will be output describing events immediately
preceding a run-time error. The disadvantage of this mechanism is
that maintenance of the buffer alone (i.e. disregarding
overhead due to its final interpretation) deteriorates program
execution considerably (30% - 50% cpu-time can be used for
this activity).

	Therefore it is much more economical to initiate the tracing
activity dynamically at a suitable instant prior to the
RT-error. To this end one can specify a negative integer as a
`TRACE` parameter value. If value `-n` is specified the tracing
activity is started first after `n` assignments were carried out
in the course of the program execution. Consequently one must
know how many assignments were executed at the instant when
the RT-error occurred. This information is given from now on at
the RTS trailing line. Obviously, using this method the program
must be rerun in case of a run-time error.
	
	Finally, one can also use the TRACE option to specify a fill
character which will be used for embedding the tracing message
to distinguish them from normal program output. (The default
value is a dot character). This is convenient in case that
e.g. a default character is not sufficiently represented on
the pointer chain, or to improve the outlook of tracing
messages (underscore may be quite handy) or simply to shorten
the messages to fit on one line on a screen (use blank as the
fill character). All that is required for changing the default
fill character is to indicate the suitable character right
behind the `TRACE` parameter numeric value or next to the equal
sign if no numeric value is specified, e.g.

`TRACE =100_ or TRACE=!`

- It is recommended that only selected events are traced (e.g.
simulation events etc.); for this as well as the total list of
traced events see documentation of the tracing utilities.

The necessary conditions for obtaining data flow tracing message are:

- compilation of the program (module) with the option `SYMBDUMP=4`.

- activating the tracer at execution either through specifying a
non-zero value for the RTS `TRACE` option (see Updates for
tracing control in release 08.00) or explicitly using the
tracing utility `TRACE`.

Since assignments are often the most frequently executed statements in
a program it is arranged so that a particular assignment is traced only
a limited number of times (5 times in default) and further monitoring is
suppressed automatically. It is possible however to obtain further
traces by lifting this limit through use of the tracing utility
`TRACECNT`.

Finally note that the data flow tracing can be switched on and off
using the tracing utilities `TRACEON` and `TRACEOFF` through the message
number `0` used as the parameter value (it is on by default when tracing
commences unless explicitly suppressed).

Format of messages

All data transactions are illustrated in a form of a synthetized
assignment statement. The left hand side is a unique identification
(throughout the whole program) of the location being altered while the
right hand side is the actual value being assigned. The left hand side
usually takes the form of a (subscripted) variable, its declaration
block being identified at the right from the actual assignment image in
a separate column. Exception is a text value assignment where the left
hand side identifies the modified text object directly through its
counter. (Note that `TEXT(1)` stands for the standard `SYSOUT` image and
`TEXT(2)` for the standard `SYSIN` image.)

Finally one should note that each message of course identifies the line
number in the source text where the monitored event is expressed and to
which of its successive executions the message is related (the very
first number on the line followed by a star).

Control procedures for the tracing facility.

The following utility procedures are available for control of the
tracing facility on the IBM 360/370 \Simula{}. The routines have effect
both for the program control-flow and data-flow tracing.

1) TRACE

Motivation
: It should be possible to start output of tracing
messages from any point in the program.

Description
: The procedure can optionally have one parameter.
Depending on whether it is used or not and
whether it is positive or negatives we have the
following cases:

	- No parameter:
	Tracing is wanted from now on.

	- Positive parameter:
   Tracing is wanted from now on, but only given
the number of messages are wanted. If a
RT-parameter `TRACE` was specified,
accumulation of messages in the buffer
continues afterwards. Otherwise the effect is
that of `NOTRACE` after the specified number of
messages is output.

	- Negative parameter:
   The corresponding number of tracing messages
present in the tracing buffer is wanted. This
possibility demands that the RTS-parameter for
trace was specified. The buffer is emptied
after dumping.

2) NOTRACE

Motivation
: It should be possible to stop listing of tracing
messages at any point in the program. The
execution of the following part of the program
should not be affected by the fact that we have
been tracing a previous part of the program.

Description
: The procedure takes no parameters. If the
RT-parameter for tracing was specified, the
accumulation of trace messages continues in the
buffer of course. Otherwise all links to the
tracing routines are removed, and the program
efficiency will hereafter be as if the program
had not been traced at all.

3) TRACEOFF

Motivation
: The number of different trace messages is
relatively high. For a specific application it
might be desirable to use only some of the
messages. Therefore the messages can be turned
off individually.


Description
: The procedure can take up to 18 integer/short
integer parameters. These will refer to a
message number. The specified tracing message
will then no longer be listed, nor collected in
the tracing buffer if the RT-parameter was set.
If the value 0 is used as parameter, the
dataflow tracing will be suppressed. If the
procedure is called without any parameters, then
all tracing messages are suppressed.
 
4) TRACEON

Motivation
: For a limited part of the program it might be
desirable to have a more complete trace of the
control flows without getting an endless tracing
listing. Therefore it should be possible to turn
the messages on and off individually.


Description
: The parameters are specified in the same form as
under TRACEOFF. If the value '0' is used, the
dataflow tracing will be activated.


5) TRACETXT

Motivation
: For some applications the tracing facility may
be more than a debugging tool. It is also a good
general guide to the description of control flow
in \Simula{} programs. For educational purposes it
might be desired to alter the text in some of
the messages. Some may also wish to change the
text to get a better overview of the messages
from the tracing for their special problem.


Description
: The procedure takes two parameters. The first
one is an integer or short integer referring to
a message number. The second one is a text,
specifying the contents of the new message. In
some of the messages there is incorporated
variable information gathered under the flow of
program execution. It should be specified where
in the new text this information should occur.
The three characters &, %, and $ are used to
specify where object 1, object 2 and time is to
be placed, respectively. If any of these are
missing in a message which needs specification,
it is assumed that the information is not
required. However, once dropped this information
cannot be anymore obtained in later tracing
messages.

A list of the default messages with placement of
object 1; object 2 and time is appended.

If any of the procedures is used in conflict with its specifications it
will have no effect.

TRACECNT

function
: Controls the tracing facility.

declaration
: `external assembly integer procedure TRACECNT`

parameters
: Two optional parameters, each a simple variable or literal of
type INTEGER or SHORT INTEGER. The first sets how often to trace each assignment statement. The default
is 5. A negative value leaves the setting unchanged.

    The second parameter selects the column in which the declaration
    block or current process is shown. The range is 0 to 109 and the
    default is 100. Zero suppresses this part of the trace.

result
: The number of assignments recorded so far. The program can use
this count to start or stop debugging printouts. Counting requires
compilation with `SYMBDUMP > 3`.

Tracing messages:

|Nr.| Text:|
|---|------|
|1|CALLING &|
|2|GENERATING &|
|3|EXIT FROM &|
|4|DETACHING &|
|5|RESUMING &|
|6|ATTACHING &|
|7|EXPLICIT GOTO STATEMENT|
|8|NAME PARAMETER OR SWITCH THUNK|
|9|THUNK EVALUATION COMPLETED|
|10|LEAVING PREFIX &|
|11|STARTING BLOCK PREFIX|
|12|JUMP TO FIRST STATEMENT|
|13|& TERMINATED, % BECOMES CURRENT|
|14|&  PASSIVATED, % BECOMES CURRENT|
|15|& CANCELLED|
|16|& SUSPENDED DUE TO ACTIVATION OF %|
|17|& SCHEDULED FOR TIME $, % CONTINUES|
|18|& SCHEDULED FOR TIME %, $ CONTINUES|
|19|& SCHEDULED BEFORE %, $ CONTINUES|
|20|SIMULATION CLOCK IS ADVANCED|
|21|& REMOVED FROM A SET|
|22|& PUT AFTER %|

Messages 18 and 19 identify three objects. The symbol `$` denotes the third.

OBS: Message no. `0` (zero) is used for the data flow tracing.

## The symbolic dump facility

Commencing with release 06.00 the 360/370 \Simula{} System has a provision
for taking a symbolic dump of the program under execution either at
specified points or when an execution error occurs. This facility is
provided in addition to the earlier formatted hexadecimal dumps.

### Design principles

Although the full implementation of this facility requires an extensive
cooperation of many compiler and RT modules, the bulk of the work is
done in the RT-routine `ZYQDEBUG`. By this separation it was possible to
design the debugging system so that

- the incurred overhead in the execution time is negligible unless the dump is really produced, in which case the increase in the execution time is reasonably proportional to the amount of the dump.

- the extra core required by the debugging system is at all times at user control and may be altogether eliminated for production runs where this system is not used.

This, plus the amount of the dump received and its format is controlled
by `SYMBDUMP` options introduced both in the compiler and the runtime
system. (Similar control can be exercised through parameters to the
assembly procedure `SYMBDUMP` which can be used at will for program
debugging).

### Dump format

The symbolic dump uses source language terms.
As with the hexadecimal dump, the user selects the level of detail.
Line numbers refer to the main program listing unless followed
by `IN` and the name of an external module.

#### Blocks

The dump identifies each block instance by the procedure or class
identifier, the first source line of the block, or both. A prefixed
block is identified by its prefix. Where relevant, the dump also
shows the state of the instance, for example, detached or inspected.

Objects are numbered as they are generated, separately for each
class. The number in parentheses after a class name identifies the
same object throughout its lifetime.

Hexadecimal addresses normally identify arrays and text objects.
The system also uses addresses when object counters are unavailable
or when the user requests them. Garbage collection can change an
object's address between dumps.

#### Local quantities


The respective quantities declared/specified in a block instance occur
in the dump after the block heading in the order of their definition.
Note particularly that:

- in case that its current value is identical to the initial
value the quantity does not appear at all.

- an attempt is made to identify actual parameters to formal
parameters called by name. However, in case that this would
entail an evaluation of an expression only an indication of a
thunk presence is given.

- matches are shown for virtual specifications.

- in default one and only one quant is output on a line.

However, the dump can be compressed by putting as many quants
per line as possible when required (e.g. when `SYSOUT` is
connected to a display screen).

#### Arrays

Arrays form a specific kind of RT data structure which is also
reflected in their dump:

- arrays are always mentioned in the dump together with their
bounds. However, only non-default valued elements appear.

- as many as possible array elements are output on a line.

- respective array elements are identified by the true subscript
(in parentheses) in case of one dimensional arrays or by
ordinal numbers (commencing with 1) enclosed in a single
apostrophe in case of multidimensional arrays. The mapping
between the ordinal numbers and the full subscripts is
obtained by counting the array elements varying the first
subscript most frequently, then the next, etc.


#### Text object


Similarly text objects, mostly due to their reference/ value
properties, require a special treatment:

- the reference part of text objects signifies whether the
object in question is a subtext, and in all cases the current
position indicator value and length are shown.

- if the text value in its entirety can be placed on the current
line it appears within a pair of double quotes. Otherwise only
the stripped value is shown, possibly continued - rightly
aligned after its first character - on one or more lines in
which case the closing double quote appears only in case the
last non-blank character comes on the same line of dump as the
very last character of this text does.

### System overhead

The execution time overhead caused by this facility is hardly of
relevances however one should realise that the following overheads are
inflicted in space requirements:

- the prototype section of the compiled program is expanded when
dump of individual quants is required.

- all objects are expanded by a minimum of one fullword when
object counts are required.

- the size of the loaded program is increased by `ZYQDEBUG` length
when its services are potentially required.

### System control

In the sequel there is a detailed description of the compiler and RT
option SYMBDUMP. Note that unless locally changed at system
installation (using SIMCDF and SIMRDF macros), their default values are
0 (=`NONSYMBDUMP`) In case of compiler and 1 in case of RTS. Also note
that the following overrides take place automatically:

Compiler `SYMBDUMP` is forced to 3 for separate compilation of
classes and procedures.

RTS `SYMBDUMP` is forced to 1 in case of an error or time limit
overflow in garbage collection.

RTS `SYMBDUMP` is suitably reduced when the program was compiled
with SYMBDUMP<3 and dump of local block quantities is required
through the initial RTS SYMBDUMP setting.


#### Compiler {#symbdump-compiler}

`SYMBDUMP=3` 
: causes extension of compiler generated
prototypes by local quantity lists in addition
to all below.

`SYMBDUMP=2`
: causes extension of object lengths to encompass
object counts which identify individual
instances in the dump (hexadecimal addresses
used otherwise).

`SYMBDUMP=1`
: (equivalent to SYMBDUMP) causes the RTS `ZYQDEBUG`
routines producing the dump to be automatically
linked in.

`SYMBDUMP=0`
: (equivalent to NOSYMBDUMP) has the effect of
avoiding the linkage of the above routine to the
programs thus limiting the dump possibilities to
the formatted hexadecimal dump (convenient for
production runs).


#### RTS

`SYMBDUMP<=1`
: no dump produced in case of error.

`SYMBDUMP=2` 
: headings of blocks on the operation chain appear.

`SYMBDUMP=3`
: above plus the symbolic dump of the local
quantities of the involved blocks.

`SYMBDUMP=4` 
: above plus SQS contents (an implicit garbage
collection is forced).

`SYMBDUMP=5`
: above plus headings of all referenceable blocks.

`SYMBDUMP=6`
: above plus full dump of all referenceable blocks.

#### Additional control remarks

Hexadecimal addresses of block instances will appear, in addition to eventual counters, with `SYMBDUMP=7`.

Any of the above `SYMBDUMP` values may be multiplied by 16 to
affect compression of quant dump.

The values recommended for program testing are:

Compiler: `SYMBDUMP=3`

RTS: `SYMBDUMP=3` and `DUMP=1` (default).

The effective length of the lines produced by `ZYQDEBUG` is
directly controlled by `LRECL` subparameter of `SYSOUT DCB`
(maximum). The default value is customarily `132`.

### Example {#symbolic-dump-example}

The following program takes a snapshot before starting a simulation.
Five processes enter WAITQUEUE and schedule their next events. The
main program then calls SNAPSHOT through the last member of the
queue. The call to SYMBDUMP on line 9 lets us inspect the program
while SNAPSHOT is still active.

The compiler and run-time settings are those recommended above.
The input card contains `3SIMPRINT`. ININT reads the seed 3 and
INTEXT reads the eight-character name of the print file. The
listing and selected lines of output below are from the original
demonstration of 17 March 1978.

\begingroup
\setmonofont[Scale=0.82]{IBM Plex Mono}
\begin{Verbatim}[fontsize=\small,numbers=left,numbersep=8pt]
Simulation begin real X; integer U, COUNT;
   ref(Head) WAITQUEUE, OUTQUEUE;

   Process class ENTITY; virtual: procedure SNAPSHOT;
   begin real TIMEUSED;
      procedure SNAPSHOT(TITLE); name TITLE; text TITLE;
      begin external assembly procedure SYMBDUMP;
         TITLE:="DEBUGGING VERSION";
         SYMBDUMP(4,"SITUATION BEFORE START");
      end OF SNAPSHOT;

      TIMEUSED:=Time;
      into(WAITQUEUE);
      reactivate this ENTITY delay Normal(38,3,U);
      TIMEUSED:=Time-TIMEUSED;
      COUNT:=COUNT-1; CHARS(COUNT):='*';
      Wait(OUTQUEUE);
   end OF ENTITY;

   boolean STARTED;
   character array CHARS(0:127);



   U:=Inint;
   WAITQUEUE:-new Head; OUTQUEUE:-new Head;
   for COUNT:=1 step 1 until 5 do activate new ENTITY;

   inspect new Printfile(Intext(8)) do
   begin text SUBTITLE;

      Open(Blanks(80));
      Outtext("SIMULATION PROTOCOL:");
      SUBTITLE:-Image.Sub(Pos+1,Length-Pos);
      WAITQUEUE.Last qua ENTITY.SNAPSHOT(SUBTITLE);
      Close;
   end OF INSPECTION;

   STARTED:=true; Passivate; comment WILL GIVE A RT-ERROR;

end OF PROGRAM
\end{Verbatim}
\endgroup

The operating chain shows that TITLE is another name for SUBTITLE.
The assignment on line 8 has written into the image of SIMPRINT.
The sequencing set (SQS) still contains the main program and all
five processes.

\begin{Verbatim}[fontsize=\small]
--- SYMBDUMP CALLED AT LINE 0009 (SITUATION BEFORE START) ---

PROCEDURE SNAPSHOT ON LINE 0006 (LOCAL TO ENTITY(5) ON LINE 0004),
CALLED FROM LINE 0035:
       TITLE       IS SUBTITLE OF BLOCK ON LINE 0030

SIMULATION BLOCK ON LINE 0001:
       MAIN        ==MAINPROGRAM(1)
       CURRENT     ==MAINPROGRAM(1)
       U           =-1317061513
       COUNT       =6
       WAITQUEUE   ==HEAD(1)
       OUTQUEUE    ==HEAD(2)

SQS :  SCHEDULING TIMES       PROCESSES
       0.0                    MAINPROGRAM(1)
       2.74757251739502E+01   ENTITY(5)
       3.06943817138672E+01   ENTITY(2)
       3.16068038940430E+01   ENTITY(4)
       3.29338769912720E+01   ENTITY(1)
       3.71304626464844E+01   ENTITY(3)
\end{Verbatim}

On line 39 the main program passivates itself. Each process in turn
resumes, marks one element of CHARS and waits in OUTQUEUE. When
ENTITY(3) reaches line 17 there is no other process left to run.
The second dump identifies the last process and shows how far the
simulation has progressed.

\begin{Verbatim}[fontsize=\small]
ZYQ067****PASSIV SQS.LAST AT LINE 0017

ENTITY(3) ON LINE 0004, DETACHED AT LINE 0017:
       SUC         ==HEAD(2)
       PRED        ==ENTITY(1)
       TIMEUSED    =3.71304626464844E+01

SIMULATION BLOCK ON LINE 0001:
       MAIN        ==MAINPROGRAM(1)
       CURRENT     ==ENTITY(3)
       COUNT       =1
       STARTED     =TRUE
\end{Verbatim}

\clearpage

### External utilities related to the SYMBDUMP facility

SYMBDUMP

function
: prints a symbolic snapshot of the program under
execution. The output format is basically the
same as that used in case of a run-time error
detection with RT option SYMBDUMP > `1`.

declaration
: external assembly procedure SYMBDUMP

parameters
: - (short) integer which determines the extent of the snapshot as follows:
  value    displayed
  <=1 nothing
  2 headings of blocks on the operating chain
  3 above plus the symbolic dump of the involved blocks
  4 above plus SQS contents
  5 above plus headings of all referenceable blocks
  6 above plus full dump of all referenceable blocks

	- a single reference variable (of arbitrary qualification) causing the snapshot to be
limited to the object referenced.

	- a single text variable or a text constant
(string) whose value is used as the snapshot

	- (short) integer from within one of the
following intervals:

	<i : current block level> or
	<1 - current block level : 0O>

	which will cause the snapshot taken to be limited to a single block instance on the static chain counted upwards from the outermost block in case of positive value of backwards from the current block if negative.

result
: no value returned.

notes:

- the order of the parameters is irrelevant with
the exception of the (short) integer parameter
ambiguity implied above.

- in case that a specific block dump is requested
either by a reference parameter specification
or by a display indication, the ordinary dump
(of the operating chain, SQS and pool 1) is
suppressed.

- if the total volume of the dump produced is at
premium rather than its structure (e.g. when
`SYSOUT` is connected to a display screen), the
system may be instructed to output as many
quants on a line as possible by using as the
first parameter a value which is a 16-multiple
of any of the values shown above.

- the length of the lines output `SYMBDUMP` is
directly controlled by the `SYSOUT` setting of
`LRECL`.

ID

function
: object identification through its class
membership.

declaration
: external assembly text procedures ID

parameter
: one and only parameter which must be a simple
reference to an object of arbitrary
qualification.

result
: reference to a text object the value of which is
the identifier of a class which the object passed
as a parameter belongs.

notes
: - the class identifier returned is truncated to
the first 12 characters if necessary.

	- in case that the reference passed as the actual parameter does not currently refer to any objects the value returned is notext.


NO

function
: Identifies an object by its internal count or address.

declaration
: `external assembly integer procedure NO`

parameter
: A single reference to an object of any qualification.

result
: A positive value gives the ordinal number of the object within
its class. Zero means that the reference is `NONE`. If the program
was compiled with `SYMBDUMP < 2`, no internal object counters are
available and the result is the negative of the object's address.

notes
: When a program is executed again without reloading, for example
under the `SIMCNT` monitor, the object counters retain the values
reached in the previous execution.

## Dump

A formatted core dump is optionally printed when an object program is
terminated because of a runtime error. The `DUMP` parameter of the
object program (2.2.3.1) determines the dump level.


0
: No debugging information is provided. The job step
is aborted if a run-time error occurs.

1
: A diagnostic message and a register dump is printed
if a run-time error occurs.

2
: In addition to the information of level 1 the
operation chain is printed.

3
: Prints the information of 2, the sequencing sets of
all `SIMULATION` blocks and the local sequence
controls of all scheduled processes.

4
: Prints the information of 3 and all local sequence
controls of non-terminated objects.

5
: Prints the information of 4 and all referable data
structures in hexadecimal format.
