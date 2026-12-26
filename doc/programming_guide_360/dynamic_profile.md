# Programming considerations

Commencing with release 08.00 there is a built-in facility in the
360/370 Simula System for <!--index-->recording program behaviour during the
execution. A user can obtain useful insight into the program dynamics
by requesting results of various measurements to be output.

In the following the user will be given full orientation about the
tools available for improving <!--index-->performance of the Simula programs. It is
not necessarily intended for a thorough study - on the contrary, it is
hoped that a user interested in using this facility will find all
sufficient information in paragraphs 7.1 and 7.4, eventually supported
by a glimpse of the example. However, should she/he have any enquiries
it should be possible to find full answers in the rest of the text.

## Objectives and design principles

The purpose of this facility (referred to as the tuner in the rest of
this text) is to provide a sufficient insight into the dynamics of
execution in order to reduce its cpu-time and storage requirements. To
this end special focus is put on supervising the two most critical
issues:

- data transmissions realized through various kinds of
assignments (the most frequently encountered operation)

- allocation of data structures (a complex operation dictated by
the dynamic nature of Simula).

The character of this facility, however, suggests that it can also be
useful in the program debugging process.

Since the collection of the various statistics\index{statistics}, collection during the program
execution represents whatever small but nevertheless a certain overhead
the facility has been designed in such a way that its function (and
thus the overhead) can be completely eliminated at the user's will.
Therefore the user should carefully consult paragraph 7.4 below to make
sure of correct activation of the various tuner components.

## Scope of the facility

Even though useful in itself the bulk of this programming aid is just
an offspring of other program development tools `SYMBDUMP` and `TRACE` (see
separate documentation). In particular the latter and specifically its
data flow monitoring subsystem are of primary importance for
understanding the dynamics of the program behaviour. However, since
these tools are basically designed for program debugging, their use for
program tuning can be somewhat cumbersome.

In contrast to these facilities, the tuner concentrates on giving just
the resulting contour of the dynamic profile\index{profile, dynamic} of program execution. This
image is created by several components outlined below.

### Assignment counter

This is a global counter\index{counter, global} which is increased by one for each assignment
Statement carried out by the system

Included here are:

- explicit value and reference-assignments affecting user
declared data items;

- implicit assignments in for-statements and those of parameter
transmission to procedures and classes by value or by
reference,

- text value assignments implicit to text `PUT`-attributes and the
corresponding `GET`-procedures of files (assignments to image
subtexts).

Excluded (i.e. not recorded in the assignment counter) are the
following assignments:

- those leading to alteration of system declared data items e.g.
text position indicator settings manipulation of `SUC` and `PRED`
through `SIMSET` procedures, manipulation of the SQS through
`SIMULATION` utilities and parameter transmission for standard
procedure calls,

- parameter transmission of value and reference parameters to
virtual, formal and external procedures,

- all assignments in \Simula{} program modules which were compiled
with option avoiding assignments recording.

The current value of the global assignment counter is available during
the program execution through use of an external procedure `TRACECNT`
(cf. `TRACE` documentation}. This can be conveniently used for dynamic
initiating/terminating of other program execution supervising
facilities. The final value is output at the end of execution in the
Run Time System trailing line. This value tends to be a fair measure of
the volume of the performed computation.

### Frequency monitor

This is a control flow monitor updating local counters associated with
both explicit and implicit assignment statements. Each time an
assignment statement (of the kind affecting assignment counter, see
above) is executed its local counter is increased by one so that at the
termination of the program the values recorded in the local counters
reflect fairly precisely the dynamic profile of the execution.

The contents of the local counters can be obtained at the end of
execution both in numeric and graphic form. Furthermore indication is
given of the most frequently executed as well as the void assignments.
These tables give a deep insight into the program dynamics and
specifically turn attention to the apparent execution time bottlenecks.
Be aware though that a flat histogram does not necessarily imply the
most efficient algorithm.

### Data structure register

This is a device for recording the number of generated instances of
each data structure defined in the program. These include:

- block instances of various kinds (however, only those which
are user defined appear in the final account).

- user and system generated text objects.

- all declared arrays and arrays passed as parameters by value.

Not counted are:

- system generated control blocks (drivers and event notices
since these are at least partly reused).

- system generated storages for holding temporary results which
may be quite many but are unfortunately not under direct user
control.

- static instances of standard procedures, buffers and other
accessories necessary for the operating system interface
because these do not take space in the working storage.

While the current value of a particular object counter serves at each
time as a unique identification of the next generated instance of this
kind, the final list of these counters is most valuable information for
the assessment of program storage requirements. In addition the ratio
of the respective data structures in the total program storage demand
is estimated. Obviously, this kind of information is a more direct hint
on how to improve program performance than just a number of store
collapses.

With the considerable overhead of Simula storage management in mind,
one can achieve drastic reductions of cpu-time usage by minimizing e.g.
the number of generated procedure instances. However, one more aspect
which must be considered here is the prevailing way in which a
procedure is invoked (direct or remote calls, virtual, formal procedure
etc.).

## Output format of the respective components

All the information provided by this facility appears on the standard
printfile `SYSOUT` appended to the user program produced printout. With
the exception of the histogram part of the frequently monitor the
output can be intercepted also on a teletype compatible device with
line length of 80 characters.

With the exception of the global assignment count the output is
organised by modules: the first come execution frequency counters and
the list of allocated data structures concerning the main program alone
and then follow corresponding tables for the separately compiled
modules used in the program (if any) in turn.

When organizing the output modulewise the following rules are observed:

- it is the maximum assignment frequency within a particular
module that is used for forming out the histogram and for
Marking the lines of specific interest in the module.

- the data structure counts indicate the outcome of the complete
program execution. Consequently also the logical partitioning
of all allocated storage on the fragments taken by the
respective data structures shown in the last (%) column is
related to the complete execution.

- Obviously text and array objects may be allocated in the
course of execution of any module. However their statistics
are only given globally and appear together with the dynamic
profile of the main program.

As regards the particular format of the respective tuner components see
the illustration in paragraph 5 and also consider the remarks below.


### Final assignment count

Final assignment count appears (if requested, see par. 4) at the RTS
trailing line in the form:

`<count> ASSIGNMENTS RECORDED`

Be aware that the true value can be greater than the figure given in
case that one or more separately compiled modules used in the program
had assignment counting suppressed.

### Assignment frequencies

Assignment frequencies (if registered) appear under the title:

`DYNAMIC PROFILE OF THE PROGRAM EXECUTION BASED
ON DATA FLOW MONITORING`

The output consists basically of two parts:

- a numeric table of absolute frequencies given for the
respective assignments in the given module,

- a histogram (adjacent to the table) showing schematically
the relation between the maximum frequency on a line and the
maximum frequency within the module.

Note that the original source text is not reproduced as is sometimes
customary in these reports. Instead references are made to its
respective lines through the line numbers.

Several further details may be of interest:

- respective frequencies for up to 7 (first) assignments are
registered on each line - the user must alone match the
figures given with the corresponding source listing
(identified in the report),

- the maximum frequency on a line appears in a clearly marked
column next to the line number,

- the maximum frequency over the whole module is marked by a
sequence of exclamation marks at the left of the line number.

Finally note that the following convention is used when generating
these tables: in default only lines where there has been at least one
assignment executed appear in the table. Optionally however, the user
can require a report on every single line. If this is the case the
following rules apply:

- just the line number alone is given for lines without any
executable code,

- the line number followed by a colon with the rest of the line
blank signifies a line with executable code not containing any
assignment.

- all lines containing assignment statements of which none was
performed in the course of the program execution are marked by
a sequence of question marks to the left of the line number.

### Generated data structures

List of the generated data structures appears under the title:

`USER GENERATED DATA STRUCTURES`

Listed in the table are various block patterns defined in the module in
question, some instances of which were generated during the program
execution. For each block patterns the following information is given:

- pattern identification (its kind and commencing line number tn
the source (text)),

- total number of generated instances,

- size (in bytes) of instance. Note that this is the true size
i.e. includes space for user datas the necessary system
overheads, block counter location plus eventual padding to meet
the storage alignment requirements (if any),

- share of the total program storage demand attributed to this
particular block kind (in percent rounded to the nearest
integer).

Following the table the total sum of all generated block instances Is
given together with an indication of how large a portion of the total
storage used this represented. (Note that when estimating total storage
use only true store collapses are considered i.e. the effect of garbage
collections occurring as a side effect e.g. various program development
utilities are disregarded.)

If the related module is the main program the total number of generated
text and array objects together with the indication of how large a
portion of the total storage used these represented is also given in
percent.

Note that the percent figures will not sum up to 100%: the discrepancy
is accounted for by the system generated data structures (drivers,
event notices and temporary and standard objects) which do not appear
anywhere in this table.

Finally it is worth mentioning that also this table is compressed to
the block patterns of which no instances were generated at all are
suppressed in default. Since their appearance may have some value for
program documentations the user can optionally request them to be
output together with nonempty lines.

## Control

The production of the tuner printouts is under full user control by
means of the compiler and the runtime system options.

The following combinations are required for output of the respective
items:

total number of assignments registered during program execution
will appear if:

- the program was compiled with `SYMBDUMP>3`
- and run with the `TEST` option.

assignment frequency table (and the histogram) will appear if:

- the program (module) was compiled with `SYMBDUMP>3`,

- the program was run with `SYMBDUMP>3`

- and the program terminated with return code zero (i.e. without
any RT-error).

the generated data structures are listed if:

- the program was compiled with `SYMBDUMP>1`
- and run with `SYMBDUMP>3`.

Note that default settings at Simula system distribution are `SYMBDUMP=0`
for compiler and `SYMBDUMP=1` for the runtime system so that they have to
be either permanently reset at the installation or overridden at
individual runs in order to activate the tuner.

As regards the expansion of the tables to their full length (i.e.
including also the void entries which are suppressed in default, see
par. 3) the following conventions apply:

The specification of the RTS option `SYMBDUMP` must be followed
immediately by

- the sequence `AA` to force “All Assignments" to appear, or
by

- the sequence `AB` to force “All Blocks" to appear,
eventually by

- the letter `A` alone to list all assignments and blocks.

For example, the following statement

```JCL <!--symbdump.jcl-->
//TEST EXEC SIMCLG,PARM.SIM='SYMBDUMP=4',PARM.GO='SYMBDUMP=4AB'
```

will cause the full table of user defined block patterns to appear
while the assignment frequency table which will also be generated will
include only non-empty entries.

Note that the best way how to alter default values of the compiler and
the RTS option `SYMBDUMP` is through the use of the macros `SIMCDF` and
`SIMRDF` which are part of the system delivery. This would however not
suffice for the expansion of the tuner tables where the letters `A`, `AA`
or `AB` can only be specified at execution.

## Reading a dynamic profile

The example in the 1983 guide illustrates how to relate the counts
in a profile to individual statements. The program computes successive
generations of a population on a rectangular board. Two instances of
the class LIFE hold the old and new generations. The procedure
NEIGHBOURSOF counts the occupied cells adjoining a given cell.

The main program was compiled with `SYMBDUMP=4` and the external
procedure BALAS with `SYMBDUMP=3`. The run-time options were `TEST`
and `SYMBDUMP=4`. The following extracts are from the listing of
25 November 1980.

\begin{Verbatim}[fontsize=\small]
PROCEDURE PRINT;
FOR I:=0 STEP 1 UNTIL E DO
   BEGIN FOR J:=0 STEP 1 UNTIL F
         DO OUTCHAR(C(I,J));
         OUTIMAGE
   END***PRINT***;
\end{Verbatim}

The assignment frequency table shows its highest count on line 8,
the inner loop of PRINT. The board has four rows and four columns
of cells, with a border one cell wide. Each call of PRINT therefore
visits six rows of six characters. Printing the initial board and
seven subsequent generations accounts for all $8 \times 6 \times 6 = 288$
executions of the inner loop.

\begin{Verbatim}[fontsize=\small]
DATA STORAGE USED : 9184 BYTES
2108 ASSIGNMENTS RECORDED

USER GENERATED DATA STRUCTURES:

      BLOCK PATTERN       LINE    TOTAL    SIZE     %
-------------------------------------------------------
          SUB-BLOCK       0002        1      64     1
    PROCEDURE PRINT       0005        8      24     2
     PROCEDURE READ       0012        1      24     0
         CLASS LIFE       0028        2      48     1
PROCEDURE NEIGHBOURSOF    0029      112      32    39
    PROCEDURE WRITE       0041        7      16     1
     PROCEDURE SWAP       0047        7      16     1
-------------------------------------------------------
TOTAL NUMBER OF BLOCK INSTANCES:    138       -    46
TOTAL NUMBER OF TEXT OBJECTS   :      2       -     3
TOTAL NUMBER OF ARRAY OBJECTS  :      8       -     7
\end{Verbatim}

NEIGHBOURSOF is called once for each of the 16 interior cells in
each of seven generations. Its 112 calls account for 3,584 bytes,
or 39 per cent of the 9,184 bytes reported. The separate profile
for BALAS adds 14 block instances and another 6 per cent to the
46 per cent shown for blocks in the main program. Assignments in
BALAS are excluded from the count of 2,108 because it was compiled
with a lower SYMBDUMP setting.

## Profiling a program that stops early {#profile-example}

This version of the program in Section \ref{symbolic-dump-example}
illustrates the profile obtained when execution stops early. The
input card supplies a seed of 5 but no file name for the call to
`Intext(8)`. The trace stops at the attempt to open the print file.
The dump shows an empty DDNAME and five processes still scheduled.
The return code is 8. The profile counts only the work done up to
that point.

For the full simulation use the array bounds and input card given
in Section \ref{symbolic-dump-example} and supply a
`//GO.SIMPRINT DD SYSOUT=*` statement before `//GO.SYSIN`.

```JCL <!--sample1.jcl-->
//AB2217#  JOB (SIMULA),                                  
//             'TEST SIMULA 67',                          
//             CLASS=A,                                   
//             MSGCLASS=A,                                
//             REGION=1M,                                 
//             MSGLEVEL=(1,1),NOTIFY=&SYSUID              
//SIMULA  EXEC SIMCG,                                     
//             GOPARM='TRACE=200,SYMBDUMP=4,DUMP=1',      
//             PARM.SIM='SYMBDUMP=4'                      
//SYSIN   DD *                                            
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
    character array CHARS(8:127);                         
                                                          
    U:=Inint;                                             
    WAITQUEUE:-new Head; OUTQUEUE:-new Head;              
    for COUNT:=1 step 1 until 5 do activate new ENTITY;   
                                                              
   Inspect new Printfile(Intext(8)) do                        
   begin text SUBTITLE;                                       
                                                              
         Open(Blanks(80));                                    
         Outtext("SIMULATION PROTOCOL:");                     
         SUBTITLE:-Image.Sub(Pos+1,Length-Pos);               
         WAITQUEUE.Last qua ENTITY.SNAPSHOT(SUBTITLE);        
         Close;                                               
   end OF INSPECTION;                                         
                                                              
   STARTED:=true; Passivate; comment WILL GIVE A RT-ERROR;    
                                                              
   end OF PROGRAM;                                            
/*
//GO.SYSOUT   DD SYSOUT=*,DCB=(RECFM=FBA,LRECL=132,BLKSIZE=132)
//GO.SYSIN    DD *
 5                                                            
/*
```

\begin{landscape}
\pagestyle{empty}   % removes header and footer
\begin{verbatim}
ZYQ994   SIMULA 67 RUN TIME SYSTEM : VERSION 12.00, DATE OF RELEASE  9 AUG 1985
ZYQ994   SIMULA PROGRAM COMPILED ON 17 NOV 2025 AT 15:58:48.44, START OF EXECUTION ON 17 NOV 2025 AT 15:58:48.44
ZYQ994   PROCESSING OPTIONS : DUMP=1,HIARCHY=0,LINECNT=60,SIZE=730880,TRACE=200,SYMBDUMP=4

 PROGRAM TRACE:

.................00001->00023: Jump to first statement............................................. SIMULATION block on 00001.......
.................    1* 00023: U:=5................................................................ SIMULATION block on 00001.......
.................    1* 00024: WAITQUEUE:-HEAD(1).................................................. SIMULATION block on 00001.......
.................    1* 00024: OUTQUEUE:-HEAD(2)................................................... SIMULATION block on 00001.......
.................    1* 00025: COUNT:=1............................................................ SIMULATION block on 00001.......
 Time 0.0000E+00 00025->00012: MAINPROGRAM(1) suspended due to activation of ENTITY(1).............*ENTITY(1).......................
.................    1* 00012: TIMEUSED:=0.0....................................................... ENTITY(1) on 00004..............
.................     ->00001: ENTITY(1) put after HEAD(1)......................................... SIMULATION block on 00001.......
.................00014->00025: Current scheduled for time 3.7562E+01, MAINPROGRAM(1) continues.....*MAINPROGRAM(1)..................
.................    1* 00025: COUNT:=2............................................................ SIMULATION block on 00001.......
.................00025->00012: MAINPROGRAM(1) suspended due to activation of ENTITY(2).............*ENTITY(2).......................
.................    2* 00012: TIMEUSED:=0.0....................................................... ENTITY(2) on 00004..............
.................     ->00001: ENTITY(2) put after ENTITY(1)....................................... SIMULATION block on 00001.......
.................00014->00025: Current scheduled for time 4.0920E+01, MAINPROGRAM(1) continues.....*MAINPROGRAM(1)..................
.................    2* 00025: COUNT:=3............................................................ SIMULATION block on 00001.......
.................00025->00012: MAINPROGRAM(1) suspended due to activation of ENTITY(3).............*ENTITY(3).......................
.................    3* 00012: TIMEUSED:=0.0....................................................... ENTITY(3) on 00004..............
.................     ->00001: ENTITY(3) put after ENTITY(2)....................................... SIMULATION block on 00001.......
.................00014->00025: Current scheduled for time 3.7782E+01, MAINPROGRAM(1) continues.....*MAINPROGRAM(1)..................
.................    3* 00025: COUNT:=4............................................................ SIMULATION block on 00001.......
.................00025->00012: MAINPROGRAM(1) suspended due to activation of ENTITY(4).............*ENTITY(4).......................
.................    4* 00012: TIMEUSED:=0.0....................................................... ENTITY(4) on 00004..............
.................     ->00001: ENTITY(4) put after ENTITY(3)....................................... SIMULATION block on 00001.......
.................00014->00025: Current scheduled for time 3.8375E+01, MAINPROGRAM(1) continues.....*MAINPROGRAM(1)..................
.................    4* 00025: COUNT:=5............................................................ SIMULATION block on 00001.......
.................00025->00012: MAINPROGRAM(1) suspended due to activation of ENTITY(5).............*ENTITY(5).......................
.................    5* 00012: TIMEUSED:=0.0....................................................... ENTITY(5) on 00004..............
.................     ->00001: ENTITY(5) put after ENTITY(4)....................................... SIMULATION block on 00001.......
.................00014->00025: Current scheduled for time 3.3037E+01, MAINPROGRAM(1) continues.....*MAINPROGRAM(1)..................
.................    5* 00025: COUNT:=6............................................................ SIMULATION block on 00001.......
.................00028->00030: Jump to first statement............................................. Block on 00028..................


 Operating Chain :

  block on Line 00028:

  PRINTFILE(2) on Line 00000 in *SYSTEM*, terminated, visible through inspection:
         IMAGE       ==Text(0)/Pos=1 of 80/="                                                                                "
         DDNAME      :
         LINE        =256
         LINESPERPAGE=60
         SPACING     =1

  SIMULATION block on Line 00001:
         MAIN        ==MAINPROGRAM(1)
         CURRENT     ==MAINPROGRAM(1)
         U           =665782817
         COUNT       =6
         WAITQUEUE   ==HEAD(1)
         OUTQUEUE    ==HEAD(2)
         CHARS         Array(1)/8:127/:

  Sysout inspected at System Level: Image==Text(1)/Pos=1 of 132/="
  Sysin  inspected at System Level: Image==Text(2)/Pos=12 of 80/="  5



 SQS :   Scheduling times      Processes    ( Simulation block al level 1, Time=0.0 )

         0.0                   MAINPROGRAM(1) on Line 00000 in *SYSTEM*, detached at Line 00000 in *SYSTEM*
         3.30367126464844E+01  ENTITY(5) on Line 00004, detached at Line 00014
         3.75622558593750E+01  ENTITY(1) on Line 00004, detached at Line 00014
         3.77823333740234E+01  ENTITY(3) on Line 00004, detached at Line 00014
         3.83750152587891E+01  ENTITY(4) on Line 00004, detached at Line 00014
         4.09200286865234E+01  ENTITY(2) on Line 00004, detached at Line 00014

ZYQ994   END OF SIMULA PROGRAM EXECUTION AT 15:58:48.57   EXECUTION TIME 0.00 SEC.   RETURN CODE IS #00000008
ZYQ994   00000 STORECOLLAPSES, DATA STORAGE USED : 1344 BYTES                         14 ASSIGNMENTS RECORDED

   DYNAMIC PROFILE OF THE PROGRAM EXECUTION


   USER GENERATED DATA STRUCTURES:



          BLOCK PATTERN       LINE     TOTAL    SIZE     %
   ----------------------------------------------------------
     SIMULATION BLOCK         0001         1      64     5
          CLASS ENTITY        0004         5      24     9
                SUB-BLOCK     0028         1      24     2
   ----------------------------------------------------------
   TOTAL NUMBER OF BLOCK INSTANCES:        7       -    15
   TOTAL NUMBER OF TEXT  OBJECTS  :        2       -    19
   TOTAL NUMBER OF ARRAY OBJECTS  :        1       -    12


THE LINE NUMBERS CORRESPOND TO THE SOURCE COMPILED ON 17 NOV 2025 AT 15:58:48.44
\end{verbatim}
\end{landscape}
