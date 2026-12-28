# SIMULA 67 diagnostics for IBM System 360/370

[Programmer’s Guide](programming_guide_360/README.md) · [Current simc catalogue](simc-messages.md) · [Appendix B](#appendix-b) · [Appendix C](#appendix-c)

The cross-reference covers all 216 current message templates. **Match** identifies the same condition or message number. **Related** identifies a possible case or historical analogue. A dash means no reliable counterpart was identified. The associations are editorial. Follow each code to read the guide’s wording and each source line to see the original context.

The guide lists 323 compiler entries and 120 runtime entries, including informational messages. Historical recovery actions and severity codes describe the IBM implementation. This document does not change compiler behavior.

## Cross-reference


### Runtime

| simc message | Relationship | Guide entries |
|---|---|---|
| `ZYQ104 <message from ERROR>` | Related | [ZYQ104](#zyq104) |
| `ZYQ800 Expected integer input` | Related | [ZYQ050](#zyq050), [ZYQ041](#zyq041) |
| `ZYQ007 Inactive label activation` | Related | [ZYQ007](#zyq007) |
| `ZYQ010 Invalid object qualification` | Match | [ZYQ010](#zyq010) |
| `ZYQ801 Invalid real input` | Related | [ZYQ059](#zyq059), [ZYQ043](#zyq043) |
| `ZYQ077 Object NONE` | Match | [ZYQ077](#zyq077) |
| `ZYQ802 Object has no operating rule` | — |  |
| `ZYQ803 Object is not detached` | Related | [ZYQ004](#zyq004), [ZYQ006](#zyq006), [ZYQ113](#zyq113) |
| `ZYQ804 Procedure signature mismatch` | Related | [ZYQ020](#zyq020), [ZYQ022](#zyq022), [ZYQ023](#zyq023), [ZYQ025](#zyq025), [ZYQ027](#zyq027), [ZYQ028](#zyq028) |
| `ZYQ996W SIMULA edit overflow` | Related | [ZYQ996W](#zyq996w) |
| `ZYQ805 Unmatched virtual procedure` | Related | [ZYQ001](#zyq001), [ZYQ002](#zyq002), [ZYQ003](#zyq003) |
| `ZYQ077 OPERATION` | Match | [ZYQ077](#zyq077) |
| `ZYQ077 PROTECTION` | Match | [ZYQ077](#zyq077) |
| `ZYQ077 SPECIFICATION` | Match | [ZYQ077](#zyq077) |
| `ZYQ104 <message>` | Match | [ZYQ104](#zyq104) |

The guide gives ZYQ077 as INTERRUPT CAUSE and specifies OBJECT NONE for an addressing interrupt. The three file interrupt suffixes in simc are absent from the entry. ZYQ104 defaults to FORCED ERROR. A plain ERROR call prints user text. ZYQ996W summarizes edit overflows at termination, whereas simc reports each occurrence. For input, distinguish missing digits from end of file. For virtual calls, distinguish class body, connection block and remote access.


### Driver

| simc message | Relationship | Guide entries |
|---|---|---|
| `SIMA00 E Cannot create temporary directory beside <output>` | — |  |
| `SIMA01 E Cannot isolate the bundled linker` | — |  |
| `SIMA02 E Cannot launch <tool>` | — |  |
| `SIMA03 E Cannot publish <output>` | — |  |
| `SIMA04 E Cannot read <source>` | — |  |
| `SIMA05 E Cannot read or write files for <output>` | — |  |
| `SIMA06 E Expected namespace.rxbin output` | — |  |
| `SIMA07 E Install the matching rxforge add-on beside simc` | — |  |
| `SIMA08 E Invalid library name <lib>` | — |  |
| `SIMA09 E Malformed library name` | — |  |
| `SIMA0A E Missing cREXX library <lib>` | — |  |
| `SIMA0B E Native linking failed. Check that <cc> is on PATH and configured.` | — |  |
| `SIMA0C E Output is a directory: <output>` | — |  |
| `SIMA0D E Output would overwrite library <file>` | — |  |
| `SIMA0E E Output would overwrite simc` | — |  |
| `SIMA0F E Output would overwrite source` | — |  |
| `SIMA10 E Unknown source encoding: <encoding>` | — |  |

### Compiler

| simc message | Relationship | Guide entries |
|---|---|---|
| `SIM900 Ambiguous cREXX method, use --cim <attr>` | — |  |
| `SIM901 Arithmetic mode mismatch in <path>` | — |  |
| `SIM902 At most 17 binary data arguments` | — |  |
| `SIM903 At most 18 arguments to MIN or MAX` | — |  |
| `SIM904 At most 18 free-format arguments` | — |  |
| `SIM905 Cannot assign to constant` | — |  |
| `SIM906 Cannot export NAME parameters` | — |  |
| `SIM907 Cannot export a reference result` | — |  |
| `SIM908 Cannot launch rxdas from the cREXX SDK` | — |  |
| `SIM909 Cannot prefix with a cREXX class` | — |  |
| `SIM90A Cannot read <library>.rxbin with rxdas` | — |  |
| `SIM90B Compile one external procedure at a time` | — |  |
| `SIM90C Conflicting external procedure <key>` | — |  |
| `SIM90D Conflicting parameter modes` | Related | [SIM30F](#sim30f), [SIM31C](#sim31c) |
| `SIM90E Diagnostics require an instrumented main program` | — |  |
| `SIM508 Duplicate declaration` | Related | [SIM508](#sim508) |
| `SIM508 Duplicate declaration <key>` | Related | [SIM508](#sim508) |
| `SIM508 Duplicate label` | Related | [SIM508](#sim508) |
| `SIM508 Duplicate label <previous>` | Related | [SIM508](#sim508) |
| `SIM508 Duplicate nested class` | Related | [SIM508](#sim508) |
| `SIM914 Empty external member <key>` | — |  |
| `SIM915 / SIM305 Expected <expected>` | Related | [SIM305](#sim305), [SIM306](#sim306), [SIM307](#sim307), [SIM317](#sim317), [SIM325](#sim325), [SIM326](#sim326) |
| `SIM916 Expected AS or ; after cREXX class` | — |  |
| `SIM917 Expected BEGIN after system prefix` | — |  |
| `SIM918 Expected DO or WHEN` | Related | [SIM317](#sim317) |
| `SIM109 Expected INTEGER` | Match | [SIM109](#sim109) |
| `SIM91A / SIM108 Expected REAL` | Related | [SIM108](#sim108) |
| `SIM91B Expected Simula class or P2 procedure image` | — |  |
| `SIM91C Expected Simula module image` | — |  |
| `SIM91D Expected array bounds` | — |  |
| `SIM91E Expected binary variable` | — |  |
| `SIM91F Expected cREXX class name` | — |  |
| `SIM920 Expected cREXX namespace` | — |  |
| `SIM921 Expected class body` | — |  |
| `SIM321 Expected class name` | Related | [SIM321](#sim321), [SIM121](#sim121) |
| `SIM923 Expected end of switch declaration` | — |  |
| `SIM10C Expected exponent` | Related | [SIM10C](#sim10c) |
| `SIM925 Expected expression` | — |  |
| `SIM926 Expected external class or procedure <exported>` | Related | [SIM12D](#sim12d) |
| `SIM927 Expected external identifier` | Related | [SIM121](#sim121), [SIM127](#sim127) |
| `SIM928 Expected external procedure without result` | — |  |
| `SIM929 Expected external result qualification` | — |  |
| `SIM92A Expected file argument` | — |  |
| `SIM92B Expected file variable` | — |  |
| `SIM92C Expected identifier` | — |  |
| `SIM92D Expected input file` | — |  |
| `SIM92E Expected label or switch` | Related | [SIM710](#sim710) |
| `SIM92F Expected library member` | — |  |
| `SIM930 Expected linkage` | — |  |
| `SIM931 Expected local class name` | — |  |
| `SIM932 Expected module declarations only` | Related | [SIM12D](#sim12d) |
| `SIM933 Expected number` | — |  |
| `SIM934 Expected numbers` | — |  |
| `SIM935 Expected numeric argument` | Related | [SIM724](#sim724), [SIM55F](#sim55f) |
| `SIM936 Expected numeric cREXX argument` | — |  |
| `SIM937 Expected numeric external result` | — |  |
| `SIM938 Expected numeric loop variable` | Related | [SIM70A](#sim70a), [SIM777](#sim777) |
| `SIM705 Expected numeric operands` | Match | [SIM705](#sim705) |
| `SIM93A Expected object references for == or =/=` | Related | [SIM708](#sim708), [SIM709](#sim709) |
| `SIM93B Expected one character` | — |  |
| `SIM93C Expected one-dimensional array attribute` | — |  |
| `SIM93D Expected output file` | — |  |
| `SIM93E Expected parameter type` | Related | [SIM301](#sim301) |
| `SIM93F Expected procedure body` | — |  |
| `SIM321 Expected procedure name` | Related | [SIM321](#sim321) |
| `SIM941 Expected procedure result type` | — |  |
| `SIM942 Expected real array` | — |  |
| `SIM943 Expected scalar constant` | — |  |
| `SIM944 Expected scalar loop variable` | Related | [SIM70A](#sim70a), [SIM777](#sim777) |
| `SIM305 Expected semicolon` | Related | [SIM305](#sim305) |
| `SIM305 Expected semicolon after class body` | Related | [SIM305](#sim305) |
| `SIM305 Expected semicolon after method` | Related | [SIM305](#sim305) |
| `SIM305 Expected semicolon after procedure` | Related | [SIM305](#sim305) |
| `SIM949 Expected single program prefix` | — |  |
| `SIM94A Expected standalone classes or procedures` | Related | [SIM12D](#sim12d) |
| `SIM94B Expected switch` | — |  |
| `SIM94C Expected switch identifier` | — |  |
| `SIM94D Expected value` | — |  |
| `SIM94E Expected variable` | — |  |
| `SIM94F Expected virtual procedure name` | Related | [SIM312](#sim312), [SIM321](#sim321) |
| `SIM950 Expected virtual result type` | — |  |
| `SIM951 External declaration mismatch for <key>` | — |  |
| `SIM952 GETID requires an input file` | — |  |
| `SIM953 HOLD requires a process` | — |  |
| `SIM315 INNER outside class body` | Match | [SIM315](#sim315) |
| `SIM955 Incompatible cREXX object argument` | — |  |
| `SIM956 Incompatible classes` | Related | [SIM514](#sim514), [SIM528](#sim528) |
| `SIM957 Incompatible procedure dependency <dependency>` | — |  |
| `SIM958 Incompatible procedure object` | — |  |
| `SIM959 Incompatible reference alternatives` | Related | [SIM52F](#sim52f), [SIM514](#sim514) |
| `SIM95A Incompatible virtual override` | Related | [SIM50C](#sim50c), [SIM50D](#sim50d), [SIM50E](#sim50e), [SIM538](#sim538), [SIM543](#sim543) |
| `SIM95B Incompatible virtual parameter modes` | Related | [SIM50E](#sim50e) |
| `SIM95C Incomplete cREXX import` | — |  |
| `SIM95D Incorrect external procedure type` | — |  |
| `SIM52D Invalid THIS qualifier` | Match | [SIM52D](#sim52d) |
| `SIM95F Invalid VALUE array type` | Related | [SIM310](#sim310) |
| `SIM960 Invalid VALUE parameter` | Related | [SIM310](#sim310) |
| `SIM961 Invalid array field` | — |  |
| `SIM962 Invalid class VALUE parameter` | Related | [SIM310](#sim310) |
| `SIM963 Invalid class parameter` | — |  |
| `SIM964 Invalid class prefix` | — |  |
| `SIM965 Invalid dependency name` | — |  |
| `SIM966 Invalid diagnostic argument count` | — |  |
| `SIM967 Invalid external image <path>` | — |  |
| `SIM968 Invalid external token` | — |  |
| `SIM969 Invalid external token kind` | — |  |
| `SIM96A Invalid field` | — |  |
| `SIM96B Invalid free-format argument` | — |  |
| `SIM96C Invalid image line number` | — |  |
| `SIM96D Invalid member name` | — |  |
| `SIM96E Invalid parameter` | — |  |
| `SIM96F Invalid parameter specification` | Related | [SIM301](#sim301), [SIM302](#sim302), [SIM30F](#sim30f) |
| `SIM970 Invalid procedure interface` | — |  |
| `SIM971 Invalid procedure interface <key>` | — |  |
| `SIM972 Invalid reference declaration` | — |  |
| `SIM973 Linked token stream too large` | — |  |
| `SIM305 Missing array declaration terminator` | Related | [SIM305](#sim305) |
| `SIM975 Missing cREXX argument <formal>` | — |  |
| `SIM976 Missing external member <member>` | Related | [SIM11B](#sim11b) |
| `SIM977 Missing external result class` | — |  |
| `SIM978 Missing parameter type` | Related | [SIM301](#sim301) |
| `SIM979 Missing procedure dependency <dependency>` | — |  |
| `SIM97A Missing procedure object` | — |  |
| `SIM104/SIM105 Newline in literal` | Related | [SIM104](#sim104), [SIM105](#sim105) |
| `SIM97C No linked procedure objects` | — |  |
| `SIM97D No module exports` | Related | [SIM12D](#sim12d) |
| `SIM97E Procedure dependencies require a procedure object` | — |  |
| `SIM74E Procedure has no result` | Match | [SIM74E](#sim74e) |
| `SIM980 Procedure mode mismatch` | — |  |
| `SIM981 Procedure parameter name mismatch` | — |  |
| `SIM982 Procedure qualification mismatch` | — |  |
| `SIM983 Procedure result mismatch` | — |  |
| `SIM984 Procedure signature mismatch` | Related | [SIM52B](#sim52b), [SIM545](#sim545), [SIM76C](#sim76c), [SIM76D](#sim76d) |
| `SIM985 Reserved external class name <blockname>` | — |  |
| `SIM986 Reserved external class name <exported>` | — |  |
| `SIM987 Reserved external procedure name <exported>` | — |  |
| `SIM505 Prefix declared at another block level` | Match | [SIM505](#sim505) |
| `SIM531 Remote access to class with local classes` | Match | [SIM531](#sim531) |
| `SIM98A Suspension requires a class body` | — |  |
| `SIM52D THIS outside class` | Match | [SIM52D](#sim52d) |
| `SIM98C Too many diagnostic arguments` | — |  |
| `SIM98D Trailing declarations after prefix class` | — |  |
| `SIM98E Truncated external image` | — |  |
| `SIM98F Type mismatch, expected <typ>` | Related | [SIM703](#sim703), [SIM705](#sim705), [SIM545](#sim545), [SIM55F](#sim55f), [SIM76D](#sim76d) |
| `SIM525 Undefined label <key>` | Match | [SIM525](#sim525) |
| `SIM991 Unexpected trailing input` | — |  |
| `SIM992 Unknown cREXX class <qualified>` | — |  |
| `SIM993 Unknown cREXX method <symbol>` | — |  |
| `SIM302 Unknown class parameter` | Match | [SIM302](#sim302) |
| `SIM525 Unknown identifier or unsupported construct` | Related | [SIM525](#sim525) |
| `SIM532 Unknown member` | Related | [SIM532](#sim532) |
| `SIM302 Unknown parameter` | Match | [SIM302](#sim302) |
| `SIM50A Unknown reference class <class>` | Match | [SIM50A](#sim50a) |
| `SIM533 Unknown text attribute` | Match | [SIM533](#sim533) |
| `SIM525 Unresolved declaration <key>` | Related | [SIM525](#sim525) |
| `SIM99B Unsupported binary variable` | — |  |
| `SIM99C Unsupported byte file attribute <attr>` | Related | [SIM532](#sim532) |
| `SIM99D Unsupported cREXX export type <t>` | — |  |
| `SIM99E Unsupported cREXX parameter <formal>` | — |  |
| `SIM99F Unsupported cREXX parameter mode <symbol>` | — |  |
| `SIM9A0 Unsupported cREXX type <spec>` | — |  |
| `SIM9A1 Unsupported class export <key>` | — |  |
| `SIM9A2 Unsupported external assembly procedure` | — |  |
| `SIM9A3 Unsupported external callback qualification` | — |  |
| `SIM9A4 Unsupported external parameter type` | — |  |
| `SIM9A5 Unsupported external procedure environment` | — |  |
| `SIM9A6 Unsupported file attribute <attr>` | Related | [SIM532](#sim532) |
| `SIM9A7 Unsupported file operation <operation>` | Related | [SIM532](#sim532) |
| `SIM9A8 Unsupported runtime service in cREXX export` | — |  |
| `SIM9A9 Unsupported text operation` | Related | [SIM533](#sim533) |
| `SIM9AA Unsupported type or missing cREXX import for <target>` | — |  |
| `SIM319 Unterminated class` | Related | [SIM319](#sim319), [SIM31E](#sim31e) |
| `SIM10E Unterminated comment` | Match | [SIM10E](#sim10e) |
| `SIM104/SIM105 Unterminated literal` | Related | [SIM104](#sim104), [SIM105](#sim105) |
| `SIM319 Unterminated procedure` | Related | [SIM319](#sim319), [SIM31E](#sim31e) |
| `SIM9AF Unterminated procedure object` | — |  |
| `SIM31E Unterminated switch declaration` | Related | [SIM31E](#sim31e) |
| `SIM9B1 Use == or =/= for object references` | Related | [SIM527](#sim527), [SIM706](#sim706) |
| `SIM9B2 Virtual procedure name mismatch` | — |  |
| `SIM50D Virtual result type mismatch` | Match | [SIM50D](#sim50d) |
| `SIM9B4 WAIT requires a process` | — |  |
| `SIM9B5 Wrong binary file direction` | — |  |
| `SIM9B6 cREXX export requires native arithmetic` | — |  |
| `SIM9FF Source too large` | — |  |

## Appendix B

The guide introduces the format as `SIMhhh c CARD nnnn text`. Its individual entries use LINE. The first hexadecimal digit identifies the compiler component. The next two give the message number. The key lists W for warnings. Some entries print 0. The remaining codes are 3 for recovery, 7 for severe errors suppressing object output, B for termination after the scan, E for immediate termination and F for internal errors. Identifiers, severity and LINE are capitalized here. Placeholder spelling and message text follow the local transcription.

### SIM000

`SIM000 F LINE nnnn internal error: program interrupt(n) at 00hhhhhh relative to linkedit origin`

[Guide line 115](programming_guide_360/appendices.md#L115)

### SIM001

`SIM001 E LINE nnnn utility file cannot be opened, dd-card may be missing`

[Guide line 119](programming_guide_360/appendices.md#L119)

### SIM002

`SIM002 E LINE nnnn attempt to write on sysut3 with blksize (nnnn) > limblksz (nnnn)`

[Guide line 122](programming_guide_360/appendices.md#L122)

### SIM003

`SIM003 F LINE nnnn attempt to read past end of file on syslib - internal compiler error`

[Guide line 125](programming_guide_360/appendices.md#L125)

### SIM004

`SIM004 F LINE nnnn i/o error`

[Guide line 128](programming_guide_360/appendices.md#L128)

### SIM005

`SIM005 F LINE nnnn eof on sysutn`

[Guide line 131](programming_guide_360/appendices.md#L131)

### SIM006

`SIM006 F LINE nnnn i/o error on sysutn`

[Guide line 134](programming_guide_360/appendices.md#L134)

### SIM007

`SIM007 F LINE nnnn eof on sysin`

[Guide line 137](programming_guide_360/appendices.md#L137)

### SIM008

`SIM008 B LINE nnnn syspunch could not be opened, 'nodeck' assumed`

[Guide line 140](programming_guide_360/appendices.md#L140)

### SIM009

`SIM009 B LINE nnnn sysgo could not be opened, 'noload' assumed`

[Guide line 143](programming_guide_360/appendices.md#L143)

### SIM00A

`SIM00A F LINE nnnn i/o error on sysin`

[Guide line 146](programming_guide_360/appendices.md#L146)

### SIM00B

`SIM00B E LINE nnnn attempt to write on sysut1 or sysut2 with blksize (nnnn) > limblksz (nnnn)`

[Guide line 149](programming_guide_360/appendices.md#L149)

### SIM00C

`SIM00C 0 LINE nnnn maxerror specified too large, nnnn used`

[Guide line 153](programming_guide_360/appendices.md#L153)

### SIM00D

`SIM00D E LINE nnnn estimated number of pages exceeded`

[Guide line 156](programming_guide_360/appendices.md#L156)

### SIM00E

`SIM00E E LINE nnnn estimated compilation time exceeded`

[Guide line 159](programming_guide_360/appendices.md#L159)

### SIM00F

`SIM00F F LINE nnnn internal error in passnn - illegal symbol (hh) detected by outsym`

[Guide line 162](programming_guide_360/appendices.md#L162)

### SIM010

`SIM010 F LINE nnnn internal error in passnn - illegal symbol (hh) detected by insym`

[Guide line 165](programming_guide_360/appendices.md#L165)

### SIM0FF

`SIM0FF F LINE nnnn release nn.nn is out of date and must be replaced`

[Guide line 168](programming_guide_360/appendices.md#L168)

### SIM101

`SIM101 3 LINE nnnn near column nnnn, excess decimal point`

[Guide line 171](programming_guide_360/appendices.md#L171)

### SIM102

`SIM102 3 LINE nnnn near column nnnn, missing digit`

[Guide line 174](programming_guide_360/appendices.md#L174)

### SIM103

`SIM103 7 LINE nnnn near column nnnn, excess exponent`

[Guide line 177](programming_guide_360/appendices.md#L177)

### SIM104

`SIM104 B LINE nnnn missing text quote`

[Guide line 180](programming_guide_360/appendices.md#L180)

### SIM105

`SIM105 7 LINE nnnn near column nnnn, missing character quote`

[Guide line 183](programming_guide_360/appendices.md#L183)

### SIM106

`SIM106 7 LINE nnnn near column nnnn, illegal character: x'hh'`

[Guide line 186](programming_guide_360/appendices.md#L186)

### SIM107

`SIM107 7 LINE nnnn near column nnnn, go not followed by to`

[Guide line 189](programming_guide_360/appendices.md#L189)

### SIM108

`SIM108 7 LINE nnnn near column nnnn, 'real' expected after 'long'`

[Guide line 192](programming_guide_360/appendices.md#L192)

### SIM109

`SIM109 7 LINE nnnn near column nnnn, 'integer' expected after 'short'`

[Guide line 195](programming_guide_360/appendices.md#L195)

### SIM10A

`SIM10A 7 LINE nnnn near column nnnn, '=' expected`

[Guide line 198](programming_guide_360/appendices.md#L198)

### SIM10B

`SIM10B E LINE nnnn more than nnnn differently spelled identifiers, id table full`

[Guide line 201](programming_guide_360/appendices.md#L201)

### SIM10C

`SIM10C 3 LINE nnnn near column nnnn, digit expected after '&'`

[Guide line 204](programming_guide_360/appendices.md#L204)

### SIM10D

`SIM10D 7 LINE nnnn near column nnnn, integer larger than 2**31-1, taken as real`

[Guide line 207](programming_guide_360/appendices.md#L207)

### SIM10E

`SIM10E B LINE nnnn end of file while scanning comment`

[Guide line 210](programming_guide_360/appendices.md#L210)

### SIM10F

`SIM10F 0 LINE nnnn near column nnnn, semicolon may be missing following 'end'`

[Guide line 213](programming_guide_360/appendices.md#L213)

### SIM110

`SIM110 7 LINE nnnn no source program text`

[Guide line 216](programming_guide_360/appendices.md#L216)

### SIM111

`SIM111 3 LINE nnnn near column nnnn, number too big`

[Guide line 219](programming_guide_360/appendices.md#L219)

### SIM112

`SIM112 3 LINE nnnn near column nnnn, number underflow, 0 used as value`

[Guide line 222](programming_guide_360/appendices.md#L222)

### SIM113

`SIM113 3 LINE nnnn near column nnnn, exponent > 75`

[Guide line 225](programming_guide_360/appendices.md#L225)

### SIM114

`SIM114 7 LINE nnnn near column nnnn, unmatched 'end'`

[Guide line 228](programming_guide_360/appendices.md#L228)

### SIM115

`SIM115 3 LINE nnnn near column nnnn, too many bits in a nondecimal constant - truncated`

[Guide line 231](programming_guide_360/appendices.md#L231)

### SIM116

`SIM116 B LINE nnnn debug code incorrectly specified`

[Guide line 234](programming_guide_360/appendices.md#L234)

### SIM117

`SIM117 7 LINE nnnn near column nnnn, 'to' not preceded by 'go'`

[Guide line 237](programming_guide_360/appendices.md#L237)

### SIM118

`SIM118 B LINE nnnn 'extern' not specified - object module output cancelled`

[Guide line 240](programming_guide_360/appendices.md#L240)

### SIM119

`SIM119 B LINE nnnn 'opy' not followed by valid name, or 'opy' found in copied code`

[Guide line 243](programming_guide_360/appendices.md#L243)

### SIM11A

`SIM11A B LINE nnnn syslib cannot be opened - dd card may be missing`

[Guide line 246](programming_guide_360/appendices.md#L246)

### SIM11B

`SIM11B B LINE nnnn member to be copied not found on syslib`

[Guide line 249](programming_guide_360/appendices.md#L249)

### SIM11C

`SIM11C B LINE nnnn syslib blksize greater than 3200`

[Guide line 252](programming_guide_360/appendices.md#L252)

### SIM11D

`SIM11D B LINE nnnn i/o error on syslib during directory search`

[Guide line 255](programming_guide_360/appendices.md#L255)

### SIM11E

`SIM11E B LINE nnnn i/o error on syslib while reading a member`

[Guide line 258](programming_guide_360/appendices.md#L258)

### SIM11F

`SIM11F 0 LINE nnnn length of text constant > 132 (one printed line)`

[Guide line 261](programming_guide_360/appendices.md#L261)

### SIM120

`SIM120 B LINE nnnn number of identifiers (including standard identifiers) = nnnn > 3072`

[Guide line 264](programming_guide_360/appendices.md#L264)

### SIM121

`SIM121 B LINE nnnn 'external class' not followed by valid id`

[Guide line 267](programming_guide_360/appendices.md#L267)

### SIM122

`SIM122 B LINE nnnn not enough space for treating ids of external class, (nids=nnnn, nnnn bytes lacking)`

[Guide line 270](programming_guide_360/appendices.md#L270)

### SIM124

`SIM124 B LINE nnnn external class declaration in copied code - attempt to read from syslib recursively`

[Guide line 274](programming_guide_360/appendices.md#L274)

### SIM125

`SIM125 B LINE nnnn unexpected end of file within an external class`

[Guide line 278](programming_guide_360/appendices.md#L278)

### SIM126

`SIM126 B LINE nnnn incorrect format in external class code`

[Guide line 281](programming_guide_360/appendices.md#L281)

### SIM127

`SIM127 B LINE nnnn incorrect syntax in external class declaration`

[Guide line 284](programming_guide_360/appendices.md#L284)

### SIM128

`SIM128 3 LINE nnnn near column nnnn, digit >= radix in a non-decimal constant`

[Guide line 287](programming_guide_360/appendices.md#L287)

### SIM129

`SIM129 7 LINE nnnn near column nnnn, radix not 2,4,8 or 16`

[Guide line 290](programming_guide_360/appendices.md#L290)

### SIM12A

`SIM12A 7 LINE nnnn external class output suppressed - syspunch cannot be opened`

[Guide line 293](programming_guide_360/appendices.md#L293)

### SIM12B

`SIM12B 0 LINE nnnn near column nnnn, integer less than -2**31, taken as real`

[Guide line 296](programming_guide_360/appendices.md#L296)

### SIM12C

`SIM12C 0 LINE nnnn near column nnnn, too many bits in a nondecimal integer constant, taken as long real`

[Guide line 299](programming_guide_360/appendices.md#L299)

### SIM12D

`SIM12D 7 LINE nnnn extern specified, but neither procedure nor class supplied`

[Guide line 303](programming_guide_360/appendices.md#L303)

### SIM12E

`SIM12E 0 LINE nnnn 'iiii' is an unknown kind of an external procedure, treated as 'assembly'`

[Guide line 306](programming_guide_360/appendices.md#L306)

### SIM12F

`SIM12F 0 LINE nnnn not exactly complete program, at least 'end' missing`

[Guide line 310](programming_guide_360/appendices.md#L310)

### SIM130

`SIM130 3 LINE nnnn missing delimiter in external declaration`

[Guide line 313](programming_guide_360/appendices.md#L313)

### SIM131

`SIM131 0 LINE nnnn hidden/protected feature is not implemented`

[Guide line 316](programming_guide_360/appendices.md#L316)

### SIM301

`SIM301 3 LINE nnnn the specification of the parameter 'iiii' has been omitted. 'integer' called by 'value'has been assumed.`

[Guide line 319](programming_guide_360/appendices.md#L319)

### SIM302

`SIM302 3 LINE nnnn the parameter 'iiii' is not in the formal parameter list. an extra parameter with that identifier has been inserted.`

[Guide line 323](programming_guide_360/appendices.md#L323)

### SIM303

`SIM303 E LINE nnnn stack overflow : please simplify your program structure.`

[Guide line 327](programming_guide_360/appendices.md#L327)

### SIM304

`SIM304 B LINE nnnn stack underflow: you probably have too many 'end's`

[Guide line 330](programming_guide_360/appendices.md#L330)

### SIM305

`SIM305 7 LINE nnnn missing delimiter before 'iiii'`

[Guide line 333](programming_guide_360/appendices.md#L333)

### SIM306

`SIM306 7 LINE nnnn wrong delimiter: 'iiii' is illegally placed`

[Guide line 336](programming_guide_360/appendices.md#L336)

### SIM307

`SIM307 7 LINE nnnn semicolon omitted after formal parameter part`

[Guide line 339](programming_guide_360/appendices.md#L339)

### SIM308

`SIM308 7 LINE nnnn improper qualification : identifier missing in 'ref(identifier)' - a dummy identifier has been inserted.`

[Guide line 342](programming_guide_360/appendices.md#L342)

### SIM309

`SIM309 7 LINE nnnn misplaced constant`

[Guide line 346](programming_guide_360/appendices.md#L346)

### SIM30A

`SIM30A 7 LINE nnnn 'iiii' is illegally placed`

[Guide line 349](programming_guide_360/appendices.md#L349)

### SIM30B

`SIM30B 7 LINE nnnn missing class-identifier after 'in'/'is'/'this'/'qua' - a dummy identifier has been inserted.`

[Guide line 352](programming_guide_360/appendices.md#L352)

### SIM30C

`SIM30C 7 LINE nnnn illegal construction: the clause before 'iiii' is not properly ended`

[Guide line 356](programming_guide_360/appendices.md#L356)

### SIM30D

`SIM30D 7 LINE nnnn improper activation statement`

[Guide line 359](programming_guide_360/appendices.md#L359)

### SIM30E

`SIM30E 3 LINE nnnn illegal use of 'prior': may only be used with 'at' or 'delay'`

[Guide line 362](programming_guide_360/appendices.md#L362)

### SIM30F

`SIM30F 3 LINE nnnn the formal parameter 'iiii' is specified more than once. the first specification has been taken.`

[Guide line 365](programming_guide_360/appendices.md#L365)

### SIM310

`SIM310 3 LINE nnnn a switch, label, ref quantity or procedure parameter - such as 'iiii' - may not be passed by value: the default mode is set`

[Guide line 369](programming_guide_360/appendices.md#L369)

### SIM311

`SIM311 3 LINE nnnn the formal parameter 'iiii' has duplicate name/value modes. the first mode has been accepted.`

[Guide line 373](programming_guide_360/appendices.md#L373)

### SIM312

`SIM312 7 LINE nnnn illegal specification: 'virtual' must be followed by a colon. an extra colon (':') has been inserted.`

[Guide line 377](programming_guide_360/appendices.md#L377)

### SIM313

`SIM313 F LINE nnnn internal error-contact a systems programmer`

[Guide line 381](programming_guide_360/appendices.md#L381)

### SIM314

`SIM314 3 LINE nnnn duplicate 'inner': at most one inner may appear per class body, the later one is ignored.`

[Guide line 384](programming_guide_360/appendices.md#L384)

### SIM315

`SIM315 3 LINE nnnn misplaced 'inner': inner must appear as a statement on its own at the outermost level of a class body. this occurrence has been ignored.`

[Guide line 388](programming_guide_360/appendices.md#L388)

### SIM316

`SIM316 7 LINE nnnn illegal when branch: the identifier is missing in 'when `<identifier>` do' - a dummy identifier has been inserted.`

[Guide line 393](programming_guide_360/appendices.md#L393)

### SIM317

`SIM317 7 LINE nnnn illegal when branch: the 'do' is missing in 'when `<identifier>` do'-an extra 'do' has been inserted.`

[Guide line 397](programming_guide_360/appendices.md#L397)

### SIM318

`SIM318 B LINE nnnn unbalanced program: a further 'begin' has been found after the 'end' matching the initial 'begin'`

[Guide line 401](programming_guide_360/appendices.md#L401)

### SIM319

`SIM319 3 LINE nnnn unbalanced program due to insufficient 'end's: extra 'end's have been inserted at the finish of your program`

[Guide line 405](programming_guide_360/appendices.md#L405)

### SIM31A

`SIM31A 7 LINE nnnn unbalanced parentheses before ':=' or ':-'`

[Guide line 409](programming_guide_360/appendices.md#L409)

### SIM31B

`SIM31B 7 LINE nnnn a bracketed expression is not a legal statement`

[Guide line 412](programming_guide_360/appendices.md#L412)

### SIM31C

`SIM31C 3 LINE nnnn misplaced name/value part - the default mode has been taken. replace it before the specifications.`

[Guide line 415](programming_guide_360/appendices.md#L415)

### SIM31D

`SIM31D 3 LINE nnnn pass 3 recovery has inserted a 'begin' here. this changes in scope may give rise to spurious error messages in later passes.`

[Guide line 419](programming_guide_360/appendices.md#L419)

### SIM31E

`SIM31E 7 LINE nnnn the program text stopped in the middle of a construction - probably due to missing cards.`

[Guide line 423](programming_guide_360/appendices.md#L423)

### SIM31F

`SIM31F 3 LINE nnnn no semi-colon found after a parenthesized formal-parameter-list. an extra ';' has been inserted.`

[Guide line 427](programming_guide_360/appendices.md#L427)

### SIM320

`SIM320 3 LINE nnnn the construction 'if ... then inspect/for/while else' is illegal. wrap the statement following the 'then' in a 'begin - end' pair.`

[Guide line 431](programming_guide_360/appendices.md#L431)

### SIM321

`SIM321 7 LINE nnnn missing identifier after the key word 'class/procedure'.`

[Guide line 435](programming_guide_360/appendices.md#L435)

### SIM322

`SIM322 7 LINE nnnn missing attribute identifier after a dot ('.').`

[Guide line 438](programming_guide_360/appendices.md#L438)

### SIM323

`SIM323 7 LINE nnnn text constants are not allowed to the immediate left or right of reference comparators ('==' or '=/=').`

[Guide line 441](programming_guide_360/appendices.md#L441)

### SIM324

`SIM324 B LINE nnnn label, switch or procedure may not be used as a class parameter specifier`

[Guide line 445](programming_guide_360/appendices.md#L445)

### SIM325

`SIM325 3 LINE nnnn left parenthesis omitted in 'ref(identifier)'. an extra '(' has been inserted.`

[Guide line 449](programming_guide_360/appendices.md#L449)

### SIM326

`SIM326 3 LINE nnnn right parenthesis omitted in 'ref(identifier)'. an extra ')' has been inserted.`

[Guide line 453](programming_guide_360/appendices.md#L453)

### SIM401

`SIM401 F LINE nnnn internal error - improper block nesting`

[Guide line 457](programming_guide_360/appendices.md#L457)

### SIM402

`SIM402 E LINE nnnn stack overflow in nnstack (nnnn entries were allocated)`

[Guide line 460](programming_guide_360/appendices.md#L460)

### SIM403

`SIM403 F LINE nnnn internal error - stack underflow in nnstack`

[Guide line 463](programming_guide_360/appendices.md#L463)

### SIM404

`SIM404 F LINE nnnn internal error - misplaced symbol 'hh'`

[Guide line 466](programming_guide_360/appendices.md#L466)

### SIM405

`SIM405 7 LINE nnnn number of parameters to proc/class exceeds 127`

[Guide line 469](programming_guide_360/appendices.md#L469)

### SIM406

`SIM406 7 LINE nnnn number of virtual specifications exceeds 255`

[Guide line 472](programming_guide_360/appendices.md#L472)

### SIM407

`SIM407 7 LINE nnnn for-statement nesting level exceeds 30`

[Guide line 475](programming_guide_360/appendices.md#L475)

### SIM408

`SIM408 7 LINE nnnn number of designational expressions in switch exceeds 127`

[Guide line 478](programming_guide_360/appendices.md#L478)

### SIM409

`SIM409 7 LINE nnnn array dimension exceeds 127`

[Guide line 481](programming_guide_360/appendices.md#L481)

### SIM40A

`SIM40A 7 LINE nnnn more than 127 identifiers in identifier list`

[Guide line 484](programming_guide_360/appendices.md#L484)

### SIM40B

`SIM40B F LINE nnnn stack index (nnnn) out of range`

[Guide line 487](programming_guide_360/appendices.md#L487)

### SIM40C

`SIM40C 7 LINE nnnn label 'iiii' in for- or inspect-statement is multiply defined - last declaration was on line nnnn`

[Guide line 490](programming_guide_360/appendices.md#L490)

### SIM501

`SIM501 F LINE nnnn internal error - 'hh' was read instead of 'sublql' symbol`

[Guide line 494](programming_guide_360/appendices.md#L494)

### SIM502

`SIM502 F LINE nnnn internal error - 'hh' was read instead of 'lqlend' symbol`

[Guide line 497](programming_guide_360/appendices.md#L497)

### SIM503

`SIM503 7 LINE nnnn class 'iiii' has undeclared prefix 'iiii'`

[Guide line 500](programming_guide_360/appendices.md#L500)

### SIM504

`SIM504 7 LINE nnnn illegal prefix to class 'iiii', 'iiii' is not a class`

[Guide line 503](programming_guide_360/appendices.md#L503)

### SIM505

`SIM505 7 LINE nnnn class 'iiii', declared at block level nn, is used as prefix at level nn`

[Guide line 506](programming_guide_360/appendices.md#L506)

### SIM506

`SIM506 7 LINE nnnn illegal prefix to class 'iiii', 'iiii' became visible through connection`

[Guide line 510](programming_guide_360/appendices.md#L510)

### SIM507

`SIM507 7 LINE nnnn class 'iiii' occurs in its own prefix chain`

[Guide line 514](programming_guide_360/appendices.md#L514)

### SIM508

`SIM508 7 LINE nnnn ambiguous identifier 'iiii' (this declaration of 'iiii' replaces the last made on line nnnn)`

[Guide line 517](programming_guide_360/appendices.md#L517)

### SIM509

`SIM509 7 LINE nnnn conflicting virtual specification of 'iiii' in class 'iiii'`

[Guide line 521](programming_guide_360/appendices.md#L521)

### SIM50A

`SIM50A B LINE nnnn qualifying class 'iiii' of reference quantity 'iiii' is undeclared ('iiii' is requalified by class *dummy*)`

[Guide line 524](programming_guide_360/appendices.md#L524)

### SIM50B

`SIM50B B LINE nnnn qualifier 'iiii' of reference quantity 'iiii' is not a class ('iiii' is requalified by class *dummy*)`

[Guide line 528](programming_guide_360/appendices.md#L528)

### SIM50C

`SIM50C 7 LINE nnnn matching quantity 'iiii' in class 'iiii' is of improper kind`

[Guide line 532](programming_guide_360/appendices.md#L532)

### SIM50D

`SIM50D 7 LINE nnnn matching quantity 'iiii' in class 'iiii' is of improper type`

[Guide line 535](programming_guide_360/appendices.md#L535)

### SIM50E

`SIM50E 7 LINE nnnn matching procedure 'iiii' in class 'iiii' is not subordinate`

[Guide line 538](programming_guide_360/appendices.md#L538)

### SIM50F

`SIM50F E LINE nnnn capacity error - allocate stack overflow: try declaring subclasses before their prefixes`

[Guide line 541](programming_guide_360/appendices.md#L541)

### SIM510

`SIM510 E LINE nnnn illegal prefix 'iiii' - prefix level exceeds 62`

[Guide line 545](programming_guide_360/appendices.md#L545)

### SIM511

`SIM511 B LINE nnnn undeclared block prefix 'iiii'`

[Guide line 548](programming_guide_360/appendices.md#L548)

### SIM512

`SIM512 E LINE nnnn static block level greater than 15`

[Guide line 551](programming_guide_360/appendices.md#L551)

### SIM513

`SIM513 0 LINE nnnn qualifications 'iiii' and 'iiii' have incompatible block levels`

[Guide line 554](programming_guide_360/appendices.md#L554)

### SIM514

`SIM514 B LINE nnnn qualifications 'iiii' and 'iiii' are incompatible`

[Guide line 557](programming_guide_360/appendices.md#L557)

### SIM515

`SIM515 F LINE nnnn internal error - 'hh' is unknown key symbol`

[Guide line 560](programming_guide_360/appendices.md#L560)

### SIM516

`SIM516 7 LINE nnnn system class 'iiii' cannot be used for prefixing`

[Guide line 563](programming_guide_360/appendices.md#L563)

### SIM517

`SIM517 7 LINE nnnn 'iiii' is an illegal block prefix (due to local object(s) in class 'iiii')`

[Guide line 566](programming_guide_360/appendices.md#L566)

### SIM518

`SIM518 B LINE nnnn misplaced text expression before 'iiii'`

[Guide line 570](programming_guide_360/appendices.md#L570)

### SIM519

`SIM519 B LINE nnnn misplaced object expression before 'iiii'`

[Guide line 573](programming_guide_360/appendices.md#L573)

### SIM51A

`SIM51A B LINE nnnn misplaced value expression before 'iiii'`

[Guide line 576](programming_guide_360/appendices.md#L576)

### SIM51B

`SIM51B B LINE nnnn misplaced non-object expression before 'iiii'`

[Guide line 579](programming_guide_360/appendices.md#L579)

### SIM51C

`SIM51C B LINE nnnn misplaced non-reference expression after 'iiii'`

[Guide line 582](programming_guide_360/appendices.md#L582)

### SIM51D

`SIM51D B LINE nnnn misplaced non-arithmetic expression after 'iiii'`

[Guide line 585](programming_guide_360/appendices.md#L585)

### SIM51E

`SIM51E E LINE nnnn operand stack capacity exceeded - simplify expression`

[Guide line 588](programming_guide_360/appendices.md#L588)

### SIM51F

`SIM51F F LINE nnnn internal error - operand stack underflow`

[Guide line 591](programming_guide_360/appendices.md#L591)

### SIM520

`SIM520 7 LINE nnnn attempt to match virtual specification 'iiii' of 'iiii' by a formal parameter`

[Guide line 594](programming_guide_360/appendices.md#L594)

### SIM521

`SIM521 B LINE nnnn identifier 'iiii' in object generator is not a class identifier`

[Guide line 598](programming_guide_360/appendices.md#L598)

### SIM522

`SIM522 F LINE nnnn internal error - symbol 'sublql' scanned in 5b`

[Guide line 601](programming_guide_360/appendices.md#L601)

### SIM523

`SIM523 F LINE nnnn internal error - opstack data entry 'hhhh' unstacked`

[Guide line 604](programming_guide_360/appendices.md#L604)

### SIM524

`SIM524 F LINE nnnn internal error - symbol 'othr' scanned in 5b`

[Guide line 607](programming_guide_360/appendices.md#L607)

### SIM525

`SIM525 7 LINE nnnn identifier 'iiii' is undeclared`

[Guide line 610](programming_guide_360/appendices.md#L610)

### SIM526

`SIM526 B LINE nnnn misplaced text or reference expression after 'iiii'`

[Guide line 613](programming_guide_360/appendices.md#L613)

### SIM527

`SIM527 B LINE nnnn improper type in 'iiii' relation`

[Guide line 616](programming_guide_360/appendices.md#L616)

### SIM528

`SIM528 B LINE nnnn dynamic qualifications 'iiii' and 'iiii' in reference relation disagree`

[Guide line 619](programming_guide_360/appendices.md#L619)

### SIM529

`SIM529 F LINE nnnn internal error - 'hhhh' is invalid control table index`

[Guide line 623](programming_guide_360/appendices.md#L623)

### SIM52A

`SIM52A F LINE nnnn internal error - 'hhhh' follows class id in object generator`

[Guide line 626](programming_guide_360/appendices.md#L626)

### SIM52B

`SIM52B B LINE nnnn number of actual parameters (nn) not equal to number of formal parameters (nn) of 'iiii'`

[Guide line 629](programming_guide_360/appendices.md#L629)

### SIM52C

`SIM52C 3 LINE nnnn match to virtual ref specification 'iiii' in class 'iiii' is incorrectly qualified - specified qualification assumed`

[Guide line 633](programming_guide_360/appendices.md#L633)

### SIM52D

`SIM52D B LINE nnnn 'this iiii' is an invalid local object`

[Guide line 637](programming_guide_360/appendices.md#L637)

### SIM52E

`SIM52E 7 LINE nnnn illegal use of local object ('this iiii') in a block prefixed by 'iiii'`

[Guide line 640](programming_guide_360/appendices.md#L640)

### SIM52F

`SIM52F B LINE nnnn incompatible true/false clauses in a conditional expression`

[Guide line 644](programming_guide_360/appendices.md#L644)

### SIM530

`SIM530 B LINE nnnn 'iiii' is not a class identifier`

[Guide line 647](programming_guide_360/appendices.md#L647)

### SIM531

`SIM531 7 LINE nnnn illegal use of dot notation, class 'iiii' contains local classes`

[Guide line 650](programming_guide_360/appendices.md#L650)

### SIM532

`SIM532 B LINE nnnn 'iiii' is not an attribute of class 'iiii'`

[Guide line 653](programming_guide_360/appendices.md#L653)

### SIM533

`SIM533 B LINE nnnn 'iiii' is not a text attribute identifier`

[Guide line 656](programming_guide_360/appendices.md#L656)

### SIM534

`SIM534 E LINE nnnn internal error - redeclaration stack overflow`

[Guide line 659](programming_guide_360/appendices.md#L659)

### SIM535

`SIM535 E LINE nnnn class 'iiii' has more then 127 parameters (including those in prefixes)`

[Guide line 662](programming_guide_360/appendices.md#L662)

### SIM536

`SIM536 E LINE nnnn class 'iiii' has more than 255 virtual specifications (including those in prefixes)`

[Guide line 666](programming_guide_360/appendices.md#L666)

### SIM537

`SIM537 B LINE nnnn block prefix 'iiii' is not a class`

[Guide line 670](programming_guide_360/appendices.md#L670)

### SIM538

`SIM538 0 LINE nnnn matching quantity 'iiii' in class 'iiii' has inconsistent number of parameters or subscripts`

[Guide line 673](programming_guide_360/appendices.md#L673)

### SIM539

`SIM539 0 LINE nnnn inconsistency between actual parm count (nn) and formal parm count (nn) in match to virtual proc 'iiii'`

[Guide line 677](programming_guide_360/appendices.md#L677)

### SIM53A

`SIM53A B LINE nnnn mixed types in reference assignment`

[Guide line 681](programming_guide_360/appendices.md#L681)

### SIM53B

`SIM53B 0 LINE nnnn call on unmatched virtual procedure 'iiii'`

[Guide line 684](programming_guide_360/appendices.md#L684)

### SIM53C

`SIM53C 7 LINE nnnn a non-process object (of class 'iiii') in activation statement`

[Guide line 687](programming_guide_360/appendices.md#L687)

### SIM53D

`SIM53D E LINE nnnn dynamic block level greater than 15`

[Guide line 690](programming_guide_360/appendices.md#L690)

### SIM53E

`SIM53E 7 LINE nnnn matching quantity 'iiii' in block prefixed by 'iiii' is of improper kind`

[Guide line 693](programming_guide_360/appendices.md#L693)

### SIM53F

`SIM53F 7 LINE nnnn matching quantity 'iiii' in block prefixed by 'iiii' is of improper type`

[Guide line 697](programming_guide_360/appendices.md#L697)

### SIM540

`SIM540 7 LINE nnnn matching quantity 'iiii' in block prefixed by 'iiii' is not subordinate`

[Guide line 701](programming_guide_360/appendices.md#L701)

### SIM541

`SIM541 7 LINE nnnn illegal block prefix - 'iiii' contains local objects (in class 'iiii' amongst others)`

[Guide line 705](programming_guide_360/appendices.md#L705)

### SIM542

`SIM542 7 LINE nnnn match 'iiii' in class 'iiii' rejected due to redeclaration of specified qualifying class`

[Guide line 709](programming_guide_360/appendices.md#L709)

### SIM543

`SIM543 7 LINE nnnn incorrectly qualified match 'iiii' in class 'iiii' (note that virt spec 'iiii' is unmatchable)`

[Guide line 713](programming_guide_360/appendices.md#L713)

### SIM544

`SIM544 B LINE nnnn misplaced class identifier 'iiii'`

[Guide line 717](programming_guide_360/appendices.md#L717)

### SIM545

`SIM545 B LINE nnnn actual parm to proc/class 'iiii' has type incompatible with that of corresp formal parm 'iiii'`

[Guide line 720](programming_guide_360/appendices.md#L720)

### SIM546

`SIM546 7 LINE nnnn class simset/ simulation used as a prefix within a block or class prefixed by simset/ simulation`

[Guide line 724](programming_guide_360/appendices.md#L724)

### SIM547

`SIM547 7 LINE nnnn block prefix 'iiii' became visible through connection`

[Guide line 728](programming_guide_360/appendices.md#L728)

### SIM548

`SIM548 3 LINE nnnn match to virt ref spec 'iiii' in block prefixed by 'iiii' is wrongly qualified - specified qual assumed`

[Guide line 731](programming_guide_360/appendices.md#L731)

### SIM549

`SIM549 7 LINE nnnn match 'iiii' in block prefixed by 'iiii' is rejected due to redeclaration of specified qualifying class`

[Guide line 735](programming_guide_360/appendices.md#L735)

### SIM54A

`SIM54A 7 LINE nnnn incorrectly qualified match 'iiii' in block prefixed by 'iiii' (note that virt spec 'iiii' is unmatchable)`

[Guide line 739](programming_guide_360/appendices.md#L739)

### SIM54B

`SIM54B 0 LINE nnnn matching quantity 'iiii' in block prefixed by 'iiii' has inconsistent number of parameters or subscripts`

[Guide line 743](programming_guide_360/appendices.md#L743)

### SIM54C

`SIM54C 7 LINE nnnn matching procedure 'iiii' in class 'iiii' is not subordinate (probably due to a prefix loop)`

[Guide line 747](programming_guide_360/appendices.md#L747)

### SIM54D

`SIM54D 0 LINE nnnn compatibility of qualifications 'iiii' and 'iiii' must be checked at run-time`

[Guide line 751](programming_guide_360/appendices.md#L751)

### SIM54E

`SIM54E 7 LINE nnnn matching procedure 'iiii' in class 'iiii' is not subordinate (probably due to use of undeclared prefix)`

[Guide line 755](programming_guide_360/appendices.md#L755)

### SIM54F

`SIM54F 7 LINE nnnn (in lower bound of array 'iiii' decln) - identifier 'iiii' is undeclared`

[Guide line 759](programming_guide_360/appendices.md#L759)

### SIM550

`SIM550 7 LINE nnnn matching procedure 'iiii' in class 'iiii' is not subordinate (probably due to use of non-class prefix)`

[Guide line 763](programming_guide_360/appendices.md#L763)

### SIM551

`SIM551 7 LINE nnnn (in upper bound of array 'iiii' decln) - identifier 'iiii' is undeclared`

[Guide line 767](programming_guide_360/appendices.md#L767)

### SIM552

`SIM552 B LINE nnnn misplaced object expression after ':='`

[Guide line 771](programming_guide_360/appendices.md#L771)

### SIM553

`SIM553 B LINE nnnn misplaced value expression after ':-'`

[Guide line 774](programming_guide_360/appendices.md#L774)

### SIM554

`SIM554 E LINE nnnn capacity error - free storage area too small to contain dictionary`

[Guide line 777](programming_guide_360/appendices.md#L777)

### SIM555

`SIM555 B LINE nnnn (in lower array bound)-no. actual parms (nn) not equal to no. formal parms (nn) of 'iiii'`

[Guide line 780](programming_guide_360/appendices.md#L780)

### SIM556

`SIM556 B LINE nnnn (in upper array bound)-no. actual parms (nn) not equal to no. formal parms (nn) of 'iiii'`

[Guide line 784](programming_guide_360/appendices.md#L784)

### SIM557

`SIM557 B LINE nnnn (in lower bound nnnn of array 'iiii' decln) - misplaced text expression`

[Guide line 788](programming_guide_360/appendices.md#L788)

### SIM558

`SIM558 B LINE nnnn (in upper bound nnnn of array 'iiii' decln) - misplaced text expression`

[Guide line 792](programming_guide_360/appendices.md#L792)

### SIM559

`SIM559 B LINE nnnn (in lower bound nnnn of array 'iiii' decln) - misplaced object expression`

[Guide line 796](programming_guide_360/appendices.md#L796)

### SIM55A

`SIM55A B LINE nnnn (in upper bound nnnn of array 'iiii' decln) - misplaced object expression`

[Guide line 800](programming_guide_360/appendices.md#L800)

### SIM55B

`SIM55B 0 LINE nnnn (in lower array bound)-match to virt proc 'iiii' has inconsistent actual/formal parm counts (nn/nn)`

[Guide line 804](programming_guide_360/appendices.md#L804)

### SIM55C

`SIM55C 0 LINE nnnn (in upper array bound)-match to virt proc 'iiii' has inconsistent actual/formal parm counts (nn/nn)`

[Guide line 808](programming_guide_360/appendices.md#L808)

### SIM55D

`SIM55D 0 LINE nnnn (in lower bound of array 'iiii' decln) - call on unmatched virtual procedure 'iiii'`

[Guide line 812](programming_guide_360/appendices.md#L812)

### SIM55E

`SIM55E 0 LINE nnnn (in upper bound of array 'iiii' decln) - call on unmatched virtual procedure 'iiii'`

[Guide line 816](programming_guide_360/appendices.md#L816)

### SIM55F

`SIM55F B LINE nnnn actual parm to standard proc/class 'iiii' has type incompatible with that of corresp formal parm`

[Guide line 820](programming_guide_360/appendices.md#L820)

### SIM560

`SIM560 B LINE nnnn (in array 'iiii' bounds) - identifier 'iiii' is invalid: declared at same block level as array 'iiii'`

[Guide line 824](programming_guide_360/appendices.md#L824)

### SIM561

`SIM561 B LINE nnnn actual parm to proc/class 'iiii', corrg to formal parm 'iiii', should not include parms/subscripts/indices`

[Guide line 828](programming_guide_360/appendices.md#L828)

### SIM562

`SIM562 B LINE nnnn actual parm to standard proc/class 'iiii' should not include parms/subscripts/indices`

[Guide line 832](programming_guide_360/appendices.md#L832)

### SIM563

`SIM563 B LINE nnnn misplaced text expression after 'goto'`

[Guide line 836](programming_guide_360/appendices.md#L836)

### SIM564

`SIM564 B LINE nnnn misplaced object expression after 'goto'`

[Guide line 839](programming_guide_360/appendices.md#L839)

### SIM565

`SIM565 E LINE nnnn block size exceeds 4096 bytes`

[Guide line 842](programming_guide_360/appendices.md#L842)

### SIM566

`SIM566 0 LINE nnnn further occurrence of identifier 'iiii' (previously undeclared and given a dummy declaration)`

[Guide line 845](programming_guide_360/appendices.md#L845)

### SIM567

`SIM567 0 LINE nnnn further occurrence of identifier 'iiii' (previously undeclared) - further warnings for this id are supressed`

[Guide line 849](programming_guide_360/appendices.md#L849)

### SIM568

`SIM568 F LINE nnnn paging error - sysut4 i/o error`

[Guide line 853](programming_guide_360/appendices.md#L853)

### SIM569

`SIM569 F LINE nnnn paging error - sysut4 dd card missing`

[Guide line 856](programming_guide_360/appendices.md#L856)

### SIM56A

`SIM56A F LINE nnnn paging error - wrong page loaded from sysut4`

[Guide line 859](programming_guide_360/appendices.md#L859)

### SIM56B

`SIM56B F LINE nnnn paging error - invalid load from virtual memory, virtual address = 'hhhh'`

[Guide line 862](programming_guide_360/appendices.md#L862)

### SIM56C

`SIM56C E LINE nnnn paging error - core storage too small: compilation terminated`

[Guide line 866](programming_guide_360/appendices.md#L866)

### SIM56D

`SIM56D F LINE nnnn paging error - virtual address 'hhhh' out of range`

[Guide line 869](programming_guide_360/appendices.md#L869)

### SIM56E

`SIM56E F LINE nnnn paging error - attempt to store into fixed part of virtual memory at address 'hhhh'`

[Guide line 872](programming_guide_360/appendices.md#L872)

### SIM56F

`SIM56F B LINE nnnn misplaced non-procedure identifier 'iiii'`

[Guide line 876](programming_guide_360/appendices.md#L876)

### SIM570

`SIM570 0 LINE nnnn inconsistency between parameter/subscript counts in occurrences of procedure/array 'iiii' called by name`

[Guide line 879](programming_guide_360/appendices.md#L879)

### SIM571

`SIM571 7 LINE nnnn inconsistency between parameter/subscript counts in occurrences of procedure/array 'iiii'`

[Guide line 883](programming_guide_360/appendices.md#L883)

### SIM572

`SIM572 3 LINE nnnn standard procedure 'iiii' may not be passed as a parameter to procedure 'iiii'`

[Guide line 887](programming_guide_360/appendices.md#L887)

### SIM700

`SIM700 F LINE nnnn internal error hhhh`

[Guide line 891](programming_guide_360/appendices.md#L891)

### SIM701

`SIM701 3 LINE nnnn non-boolean operand 'iiii' in boolean expression`

[Guide line 894](programming_guide_360/appendices.md#L894)

### SIM702

`SIM702 3 LINE nnnn operand 'iiii' not simple`

[Guide line 897](programming_guide_360/appendices.md#L897)

### SIM703

`SIM703 3 LINE nnnn left ('iiii') and right ('iiii') part of assignment incompatible`

[Guide line 900](programming_guide_360/appendices.md#L900)

### SIM704

`SIM704 7 LINE nnnn assignment right hand side illegal`

[Guide line 903](programming_guide_360/appendices.md#L903)

### SIM705

`SIM705 3 LINE nnnn improper type of operand ('iiii') in arithmetic expression`

[Guide line 906](programming_guide_360/appendices.md#L906)

### SIM706

`SIM706 3 LINE nnnn improper type of operand ('iiii') in value relation`

[Guide line 909](programming_guide_360/appendices.md#L909)

### SIM707

`SIM707 3 LINE nnnn boolean operand ('iiii') in value relation`

[Guide line 912](programming_guide_360/appendices.md#L912)

### SIM708

`SIM708 3 LINE nnnn improper type of operand ('iiii') in reference relation`

[Guide line 915](programming_guide_360/appendices.md#L915)

### SIM709

`SIM709 3 LINE nnnn mixed types in reference relation`

[Guide line 918](programming_guide_360/appendices.md#L918)

### SIM70A

`SIM70A B LINE nnnn controlled variable ('iiii') not of value type`

[Guide line 921](programming_guide_360/appendices.md#L921)

### SIM70B

`SIM70B B LINE nnnn controlled variable ('iiii') was not ref`

[Guide line 924](programming_guide_360/appendices.md#L924)

### SIM70C

`SIM70C E LINE nnnn constant table overflow - simplify source code`

[Guide line 927](programming_guide_360/appendices.md#L927)

### SIM70D

`SIM70D F LINE nnnn feature not implemented hhhh`

[Guide line 930](programming_guide_360/appendices.md#L930)

### SIM70E

`SIM70E 3 LINE nnnn a text value is being assigned to a non-text variable 'iiii'`

[Guide line 933](programming_guide_360/appendices.md#L933)

### SIM70F

`SIM70F 3 LINE nnnn go to operand ('iiii') not simple`

[Guide line 936](programming_guide_360/appendices.md#L936)

### SIM710

`SIM710 3 LINE nnnn go to operand ('iiii') is not of type label`

[Guide line 939](programming_guide_360/appendices.md#L939)

### SIM711

`SIM711 3 LINE nnnn types in denotes are incompatible`

[Guide line 942](programming_guide_360/appendices.md#L942)

### SIM712

`SIM712 3 LINE nnnn left side of denotes ('iiii') is not ref or text`

[Guide line 945](programming_guide_360/appendices.md#L945)

### SIM713

`SIM713 3 LINE nnnn switch element is not simple`

[Guide line 948](programming_guide_360/appendices.md#L948)

### SIM714

`SIM714 3 LINE nnnn switch element ('iiii') is not of type label`

[Guide line 951](programming_guide_360/appendices.md#L951)

### SIM715

`SIM715 3 LINE nnnn operand succeding while ('iiii') was not boolean`

[Guide line 954](programming_guide_360/appendices.md#L954)

### SIM716

`SIM716 3 LINE nnnn operand succeding while ('iiii') was not simple`

[Guide line 957](programming_guide_360/appendices.md#L957)

### SIM717

`SIM717 3 LINE nnnn improper use of array identifier 'iiii'`

[Guide line 960](programming_guide_360/appendices.md#L960)

### SIM718

`SIM718 3 LINE nnnn expression between if and then was not boolean`

[Guide line 963](programming_guide_360/appendices.md#L963)

### SIM719

`SIM719 3 LINE nnnn expression following 'not ' was not boolean`

[Guide line 966](programming_guide_360/appendices.md#L966)

### SIM71A

`SIM71A 3 LINE nnnn parameter to 'outchar' was not of character type`

[Guide line 969](programming_guide_360/appendices.md#L969)

### SIM71B

`SIM71B 3 LINE nnnn first parameter to 'discrete' or 'histd' was not array`

[Guide line 972](programming_guide_360/appendices.md#L972)

### SIM71C

`SIM71C 3 LINE nnnn array parameter ('iiii') to 'discrete' or 'histd' was not of type real`

[Guide line 975](programming_guide_360/appendices.md#L975)

### SIM71D

`SIM71D 3 LINE nnnn the last parameter to a random drawing procedure was incorrect`

[Guide line 979](programming_guide_360/appendices.md#L979)

### SIM71E

`SIM71E 3 LINE nnnn the last parameter ('iiii') to a random drawing procedure was not simple`

[Guide line 982](programming_guide_360/appendices.md#L982)

### SIM71F

`SIM71F 3 LINE nnnn the last parameter ('iiii') to a random drawing procedure was not of type integer`

[Guide line 985](programming_guide_360/appendices.md#L985)

### SIM720

`SIM720 3 LINE nnnn improper parameter ('iiii') to entier`

[Guide line 989](programming_guide_360/appendices.md#L989)

### SIM721

`SIM721 0 LINE nnnn parameter 'iiii' to entier was integer`

[Guide line 992](programming_guide_360/appendices.md#L992)

### SIM722

`SIM722 3 LINE nnnn actual parameter to procedure 'iiii' is not of type character`

[Guide line 995](programming_guide_360/appendices.md#L995)

### SIM723

`SIM723 3 LINE nnnn non-arithmetic parameter (iiii) to 'sign'`

[Guide line 998](programming_guide_360/appendices.md#L998)

### SIM724

`SIM724 3 LINE nnnn parameter 'iiii' to mathematical function was not arithmetic`

[Guide line 1001](programming_guide_360/appendices.md#L1001)

### SIM725

`SIM725 3 LINE nnnn parameter 'iiii' to 'outchar' was not simple`

[Guide line 1004](programming_guide_360/appendices.md#L1004)

### SIM726

`SIM726 3 LINE nnnn improper text reference`

[Guide line 1007](programming_guide_360/appendices.md#L1007)

### SIM727

`SIM727 3 LINE nnnn a result is being used as a text reference`

[Guide line 1010](programming_guide_360/appendices.md#L1010)

### SIM728

`SIM728 3 LINE nnnn type of actual constant parameter corresponding to formal 'iiii' was boolean or character`

[Guide line 1013](programming_guide_360/appendices.md#L1013)

### SIM729

`SIM729 0 LINE nnnn zero constant step in step-until clause`

[Guide line 1017](programming_guide_360/appendices.md#L1017)

### SIM72A

`SIM72A 3 LINE nnnn text constant illegal as name parameter`

[Guide line 1020](programming_guide_360/appendices.md#L1020)

### SIM72B

`SIM72B 3 LINE nnnn improper parameter 'iiii' to fortran procedure`

[Guide line 1023](programming_guide_360/appendices.md#L1023)

### SIM74E

`SIM74E 3 LINE nnnn improper use of notype procedure 'iiii'`

[Guide line 1026](programming_guide_360/appendices.md#L1026)

### SIM74F

`SIM74F F LINE nnnn register nnn not released - internal error`

[Guide line 1029](programming_guide_360/appendices.md#L1029)

### SIM750

`SIM750 3 LINE nnnn simplify statement, too many formal parameters`

[Guide line 1032](programming_guide_360/appendices.md#L1032)

### SIM751

`SIM751 3 LINE nnnn simplify expression, too many reference quantities`

[Guide line 1035](programming_guide_360/appendices.md#L1035)

### SIM752

`SIM752 3 LINE nnnn simplify statement, too many text quantities`

[Guide line 1038](programming_guide_360/appendices.md#L1038)

### SIM753

`SIM753 3 LINE nnnn simplify expression, too many nested value quantities`

[Guide line 1041](programming_guide_360/appendices.md#L1041)

### SIM755

`SIM755 3 LINE nnnn i greater than 30 in constant expression 2**i`

[Guide line 1044](programming_guide_360/appendices.md#L1044)

### SIM756

`SIM756 0 LINE nnnn x**1 is x`

[Guide line 1047](programming_guide_360/appendices.md#L1047)

### SIM757

`SIM757 0 LINE nnnn equality/inequality relation containing real quantities may not be meaningful`

[Guide line 1050](programming_guide_360/appendices.md#L1050)

### SIM75B

`SIM75B F LINE nnnn operand stack underflow - internal error`

[Guide line 1054](programming_guide_360/appendices.md#L1054)

### SIM75C

`SIM75C E LINE nnnn external symbol table overflow - capacity error`

[Guide line 1057](programming_guide_360/appendices.md#L1057)

### SIM75D

`SIM75D 3 LINE nnnn illegal value assignment of 'iiii' to 'iiii'`

[Guide line 1060](programming_guide_360/appendices.md#L1060)

### SIM75E

`SIM75E 3 LINE nnnn illegal reference relation - 'iiii' cannot be compared with 'iiii'`

[Guide line 1063](programming_guide_360/appendices.md#L1063)

### SIM75F

`SIM75F 3 LINE nnnn attempt to assign a value to procedure identifier 'iiii' outside the body of 'iiii'`

[Guide line 1066](programming_guide_360/appendices.md#L1066)

### SIM760

`SIM760 3 LINE nnnn attempt to assign a reference to procedure identifier 'iiii' outside the body of 'iiii'`

[Guide line 1070](programming_guide_360/appendices.md#L1070)

### SIM761

`SIM761 3 LINE nnnn wrong number of subscripts (nn) of array 'iiii' - 'iiii' was declared as a nn-dimensional array`

[Guide line 1074](programming_guide_360/appendices.md#L1074)

### SIM762

`SIM762 3 LINE nnnn too many indices (nnnn) for switch 'iiii' - a switch may only have one index`

[Guide line 1078](programming_guide_360/appendices.md#L1078)

### SIM763

`SIM763 3 LINE nnnn external fortran procedure 'iiii' cannot be of text type`

[Guide line 1082](programming_guide_360/appendices.md#L1082)

### SIM764

`SIM764 3 LINE nnnn illegal occurrence of a label/switch identifier 'iiii' at the left hand side of an assignment`

[Guide line 1085](programming_guide_360/appendices.md#L1085)

### SIM765

`SIM765 3 LINE nnnn type of actual array parameter 'iiii' is not identical to the type of the corresponding formal array 'iiii'`

[Guide line 1089](programming_guide_360/appendices.md#L1089)

### SIM766

`SIM766 3 LINE nnnn formal text parameter 'iiii' of procedure/class 'iiii' may not have a string as actual parameter in default mode`

[Guide line 1093](programming_guide_360/appendices.md#L1093)

### SIM767

`SIM767 3 LINE nnnn illegal occurrence of a non-arithmetic constant`

[Guide line 1097](programming_guide_360/appendices.md#L1097)

### SIM768

`SIM768 3 LINE nnnn actual parameter 'iiii' is not an array,but the corresponding formal parameter 'iiii' was specified as an array`

[Guide line 1100](programming_guide_360/appendices.md#L1100)

### SIM769

`SIM769 3 LINE nnnn formal parameter 'iiii' and actual parameter 'iiii' in value/default mode are of incompatible types`

[Guide line 1104](programming_guide_360/appendices.md#L1104)

### SIM76A

`SIM76A E LINE nnnn too many nested procedure calls - capacity error`

[Guide line 1108](programming_guide_360/appendices.md#L1108)

### SIM76B

`SIM76B 3 LINE nnnn label/switch 'iiii' may not be used remotely`

[Guide line 1111](programming_guide_360/appendices.md#L1111)

### SIM76C

`SIM76C 3 LINE nnnn formal parameter 'iiii' and actual parameter 'iiii' are of incompatible kinds`

[Guide line 1114](programming_guide_360/appendices.md#L1114)

### SIM76D

`SIM76D 3 LINE nnnn formal parameter 'iiii' and actual parameter 'iiii' are of incompatible types`

[Guide line 1118](programming_guide_360/appendices.md#L1118)

### SIM76E

`SIM76E 3 LINE nnnn remote call on external procedure 'iiii'`

[Guide line 1122](programming_guide_360/appendices.md#L1122)

### SIM76F

`SIM76F 7 LINE nnnn misplaced subscript expression following simple operand 'iiii'`

[Guide line 1125](programming_guide_360/appendices.md#L1125)

### SIM770

`SIM770 F LINE nnnn program compilation improperly ended - internal error`

[Guide line 1128](programming_guide_360/appendices.md#L1128)

### SIM771

`SIM771 F LINE nnnn external symbol 'iiii' not found in esd - internal error`

[Guide line 1131](programming_guide_360/appendices.md#L1131)

### SIM772

`SIM772 7 LINE nnnn first two parameters to histo must be of kind array`

[Guide line 1134](programming_guide_360/appendices.md#L1134)

### SIM773

`SIM773 7 LINE nnnn last two parameters to histo must be simple operands`

[Guide line 1137](programming_guide_360/appendices.md#L1137)

### SIM774

`SIM774 7 LINE nnnn first two parameters to histo may only be of integer,short integer or real type`

[Guide line 1140](programming_guide_360/appendices.md#L1140)

### SIM775

`SIM775 7 LINE nnnn last two parameters to histo must be of arithmetic type`

[Guide line 1144](programming_guide_360/appendices.md#L1144)

### SIM776

`SIM776 7 LINE nnnn the type of the actual array 'iiii' is not identical with that of the formal array`

[Guide line 1147](programming_guide_360/appendices.md#L1147)

### SIM777

`SIM777 7 LINE nnnn 'iiii' is illegal controlled variable`

[Guide line 1151](programming_guide_360/appendices.md#L1151)

### SIM778

`SIM778 3 LINE nnnn constant arithmetic error : n`

[Guide line 1154](programming_guide_360/appendices.md#L1154)

### SIM779

`SIM779 0 LINE nnnn 'iiii' is too long for an external name, only seven characters were accepted`

[Guide line 1157](programming_guide_360/appendices.md#L1157)

### SIM77A

`SIM77A 0 LINE nnnn actual parameter number nnnn of external assembly/fortran procedure 'iiii' is an expression. this may cause error zyq062 under execution.`

[Guide line 1161](programming_guide_360/appendices.md#L1161)

### SIM77B

`SIM77B 3 LINE nnnn jjjj cannot be converted to jjjj because it is out of jjjj range`

[Guide line 1166](programming_guide_360/appendices.md#L1166)

### SIM77C

`SIM77C 0 LINE nnnn was use of the connected label 'iiii' intended ?`

[Guide line 1169](programming_guide_360/appendices.md#L1169)

### SIM77D

`SIM77D 0 LINE nnnn symbdump value too high with respect to core available. increase sysfree subparameter of size (and region?) by nnnnk.`

[Guide line 1172](programming_guide_360/appendices.md#L1172)

### SIM7FF

`SIM7FF B LINE nnnn reg and regflag incompatible hhhh - internal error`

[Guide line 1176](programming_guide_360/appendices.md#L1176)

### SIM77E

`SIM77E 3 LINE nnnn due to a string in one of branches, the conditional text value cannot be used in a reference context`

[Guide line 1179](programming_guide_360/appendices.md#L1179)

### SIM800

`SIM800 F LINE nnnn non-existent fixup - internal error`

[Guide line 1183](programming_guide_360/appendices.md#L1183)

### SIM801

`SIM801 E LINE nnnn discrepancy of nnnn bytes between the size of the fixup table and the amount of storage available - capacity error`

[Guide line 1186](programming_guide_360/appendices.md#L1186)

### SIM802

`SIM802 E LINE nnnn insufficient work area (lack of min. nnnn bytes of core) - capacity error`

[Guide line 1190](programming_guide_360/appendices.md#L1190)


## Appendix C

The first five entries supply additional information. Diagnostics follow in numerical order.

### ZYQ999

`ZYQ999 PSW = hhhhhhhh hhhhhhhh`

The first line after a program interruption gives the old Program Status Word at the interrupt. The next line gives the reason for the interruption.
[Guide line 1203](programming_guide_360/appendices.md#L1203)

### ZYQ998

`ZYQ998 DDNAME = cccccccc`

The error on the preceding line occurred on this file.
[Guide line 1208](programming_guide_360/appendices.md#L1208)

### ZYQ997

`ZYQ997 LENGTH = dddd POS = dddd CONTENTS: /*cccc…*/`

A local standard procedure failed. This line gives the length, position and first characters of the text. The preceding line identifies the error.
[Guide line 1211](programming_guide_360/appendices.md#L1211)

### ZYQ996W

`ZYQ996W dddd EDIT OVERFLOWS HAVE OCCURRED`

At the end of execution, this message reports the number of edit overflows if any occurred.
[Guide line 1217](programming_guide_360/appendices.md#L1217)

### ZYQ995

`ZYQ995 SYNAD MESSAGE cccc…`

The control program supplies the reason for the I/O error (see (8)).
[Guide line 1222](programming_guide_360/appendices.md#L1222)

### ZYQ000

`ZYQ000 INTERNAL ERROR`

An unexpected error occurred, possibly in the compiler or run-time system. User response. Check any non-Simula external procedures carefully. Retain the compilation listing and the dump for diagnosis.
[Guide line 1231](programming_guide_360/appendices.md#L1231)

### ZYQ001

`ZYQ001 CALL VIRTUAL PRO`

A virtual procedure called in the class body had no match in the calling object.
[Guide line 1236](programming_guide_360/appendices.md#L1236)

### ZYQ002

`ZYQ002 CON. VIRT. PROC.`

A virtual procedure called in a connection block had no match in the connected object.
[Guide line 1240](programming_guide_360/appendices.md#L1240)

### ZYQ003

`ZYQ003 REM. VIRT. PROC.`

A virtual procedure called by remote referencing had no match.
[Guide line 1244](programming_guide_360/appendices.md#L1244)

### ZYQ004

`ZYQ004 RESUME TERMINATE`

The parameter of RESUME was a terminated object.
[Guide line 1247](programming_guide_360/appendices.md#L1247)

### ZYQ005

`ZYQ005 NO VIRTUAL MATCH`

A virtual quantity other than those covered by ZYQ001 through ZYQ004 and ZYQ009 had no match in the referenced object.
[Guide line 1250](programming_guide_360/appendices.md#L1250)

### ZYQ006

`ZYQ006 CALL TERMINATED`

The parameter of CALL was a terminated object.
[Guide line 1254](programming_guide_360/appendices.md#L1254)

### ZYQ007

`ZYQ007 UNDEFINED GOTO`

A GOTO statement led into an object outside the operating chain. This can happen when a procedure called by remote referencing or connection transfers control to the class object.
[Guide line 1257](programming_guide_360/appendices.md#L1257)

### ZYQ008

`ZYQ008 ILLEGAL GOTO`

A GOTO statement led out of a detached object but stayed within its quasi-parallel system (see (12)).
[Guide line 1262](programming_guide_360/appendices.md#L1262)

### ZYQ009

`ZYQ009 VIRTUAL LABEL`

A virtual label in a GOTO statement had no match in the object.
[Guide line 1266](programming_guide_360/appendices.md#L1266)

### ZYQ010

`ZYQ010 QUA ERROR`

An instantaneous qualification failed. The object's class was neither the class named after QUA nor a subclass of it.
[Guide line 1269](programming_guide_360/appendices.md#L1269)

### ZYQ011

`ZYQ011 REF ASSIGNMENT`

An implicit QUA check failed in a reference assignment.
[Guide line 1273](programming_guide_360/appendices.md#L1273)

### ZYQ012

`ZYQ012 CHAR OUT OF RANG`

The argument of CHAR was outside the character range 0 to 255.
[Guide line 1276](programming_guide_360/appendices.md#L1276)

### ZYQ013

`ZYQ013 ARRAY DECL. L>U`

The upper bound in an array declaration was less than the lower bound.
[Guide line 1279](programming_guide_360/appendices.md#L1279)

### ZYQ014

`ZYQ014 ARRAY BOUNDS ERR`

One or more subscripts were out of range and referred to an address outside the array.
[Guide line 1283](programming_guide_360/appendices.md#L1283)

### ZYQ015

`ZYQ015 CONVERSION RANGE`

A real value lay outside the integer range and could not be converted to an integer.
[Guide line 1287](programming_guide_360/appendices.md#L1287)

### ZYQ016

`ZYQ016 TEXT VALUE ASSGN`

In a text value assignment, the right-hand side was longer than the left-hand side.
[Guide line 1291](programming_guide_360/appendices.md#L1291)

### ZYQ017

`ZYQ017 STORAGE EXHAUSTD`

The program requested more Simula working storage than the limit q(3) allowed (2.2.3.1). User response. Check that the program ran correctly. If so, reduce q(2) or request a larger partition with the REGION operand of the JOB or EXEC statement (MVT, MFT). Reducing q(2) may require smaller or fewer I/O buffers.
[Guide line 1295](programming_guide_360/appendices.md#L1295)

### ZYQ018

`ZYQ018 DATA LIMIT`

The total size of the declared quantities exceeded the limit q(1) specified for the object program.
[Guide line 1302](programming_guide_360/appendices.md#L1302)

### ZYQ019

`ZYQ019 FILES NOT CLOSED`

One or more files other than sysout and sysin remained open at program termination. The last image of a sequential output file may be lost.
[Guide line 1306](programming_guide_360/appendices.md#L1306)

### ZYQ020

`ZYQ020 NUMB OF PARAMS`

The number of actual parameters in a call to a formal, external or virtual procedure differed from the number of formal parameters in the corresponding procedure or virtual match.
[Guide line 1311](programming_guide_360/appendices.md#L1311)

### ZYQ021

`ZYQ021 TEXT LENGTH`

The argument of BLANKS or INTEXT was negative or exceeded the maximum text length of $2^{15} - 20$.
[Guide line 1316](programming_guide_360/appendices.md#L1316)

### ZYQ022

`ZYQ022 PARAM KINDS 1`

In a call to a formal, virtual or external procedure, the actual parameter was a typed procedure and the formal parameter was specified as ARRAY, LABEL or SWITCH.
[Guide line 1320](programming_guide_360/appendices.md#L1320)

### ZYQ023

`ZYQ023 PARAM KINDS 2`

In a call to a formal, virtual or external procedure, the actual parameter was not a typed procedure and its kind was incompatible with the formal parameter.
[Guide line 1325](programming_guide_360/appendices.md#L1325)

### ZYQ024

`ZYQ024 ACT.TYPE NONARIT`

The formal parameter was arithmetic and the actual parameter was non-arithmetic.
[Guide line 1330](programming_guide_360/appendices.md#L1330)

### ZYQ025

`ZYQ025 PARAM TYPE`

The formal and actual parameter types were incompatible.
[Guide line 1334](programming_guide_360/appendices.md#L1334)

### ZYQ026

`ZYQ026 ARRAY TYPES`

The types of the formal and actual arithmetic arrays differed, or the qualifications of the REF arrays differed.
[Guide line 1337](programming_guide_360/appendices.md#L1337)

### ZYQ027

`ZYQ027 ACT.NOT SUBORD.`

For a REF (…) PROCEDURE parameter, the actual type was not subordinate to the formal type.
[Guide line 1341](programming_guide_360/appendices.md#L1341)

### ZYQ028

`ZYQ028 PARAM QUALIF.`

The qualifications of the actual and formal parameters were incompatible.
[Guide line 1345](programming_guide_360/appendices.md#L1345)

### ZYQ029

`ZYQ029 EXTERNAL TYPE`

The declared type of an external procedure differed from its actual type.
[Guide line 1349](programming_guide_360/appendices.md#L1349)

### ZYQ030

`ZYQ030 NOTEXT EDIT`

The text of a number editing procedure was NOTEXT.
[Guide line 1353](programming_guide_360/appendices.md#L1353)

### ZYQ031

`ZYQ031 NUMB. OF SUBSCR.`

The number of subscripts in a reference to a formal or virtual array differed from that of the actual array or virtual match.
[Guide line 1356](programming_guide_360/appendices.md#L1356)

### ZYQ032

`ZYQ032 DDCARD MISSING`

The job step lacked a DD statement for a file being opened. User response. Add the missing statement or check the spelling of its DDNAME. On PCP, check that the statement precedes any DD * data set.
[Guide line 1360](programming_guide_360/appendices.md#L1360)

### ZYQ033

`ZYQ033 FILE WAS OPEN`

The file passed to OPEN was already open.
[Guide line 1365](programming_guide_360/appendices.md#L1365)

### ZYQ034

`ZYQ034 FILE CLOSED`

The file passed to CLOSE was already closed.
[Guide line 1368](programming_guide_360/appendices.md#L1368)

### ZYQ035

`ZYQ035 FILE NOT OPEN`

An input or output request referred to a file that was not open.
[Guide line 1371](programming_guide_360/appendices.md#L1371)

### ZYQ036

`ZYQ036 IMAGE.LENGTH>256`

The image of a printfile exceeded 256 characters.
[Guide line 1374](programming_guide_360/appendices.md#L1374)

### ZYQ037

`ZYQ037 I/O ERROR`

A permanent I/O error occurred. The preceding line identifies the error. User response. Check the data set characteristics against the request, then check the DD statement operands. If you find no error, consult a systems programmer.
[Guide line 1377](programming_guide_360/appendices.md#L1377)

### ZYQ038

`ZYQ038 IMAGE TOO SHORT`

The image of an infile or directfile was shorter than the record to be transmitted.
[Guide line 1383](programming_guide_360/appendices.md#L1383)

### ZYQ039

`ZYQ039 END OF FILE`

The program read past the end of an infile or made two successive calls to OUTIMAGE or INIMAGE with LOC out of range on a directfile.
[Guide line 1387](programming_guide_360/appendices.md#L1387)

### ZYQ040

`ZYQ040 FIELD ERROR`

The field length of an output procedure was non-positive or exceeded the image length.
[Guide line 1391](programming_guide_360/appendices.md#L1391)

### ZYQ041

`ZYQ041 EOF IN ININT`

ININT reached the end of the file before finding a non-blank character.
[Guide line 1395](programming_guide_360/appendices.md#L1395)

### ZYQ042

`ZYQ042 EOF IN INFRAC`

Same as ZYQ041 for INFRAC.
[Guide line 1399](programming_guide_360/appendices.md#L1399)

### ZYQ043

`ZYQ043 EOF IN INREAL`

Same as ZYQ041 for INREAL.
[Guide line 1402](programming_guide_360/appendices.md#L1402)

### ZYQ044

`ZYQ044 IMAGE NOTEXT`

The file operation failed because the image was NOTEXT.
[Guide line 1405](programming_guide_360/appendices.md#L1405)

### ZYQ045

`ZYQ045 IMAGE TOO LONG`

OUTIMAGE found an image longer than the fixed record length of an outfile or the block size of a directfile.
[Guide line 1408](programming_guide_360/appendices.md#L1408)

### ZYQ046

`ZYQ046 RECORD FORMAT`

A directfile was connected to a data set with an illegal record format.
[Guide line 1412](programming_guide_360/appendices.md#L1412)

### ZYQ047

`ZYQ047 SPACING ERROR`

SPACING was called with a negative parameter.
[Guide line 1416](programming_guide_360/appendices.md#L1416)

### ZYQ048

`ZYQ048 POS ERR IN GETCH`

GETCHAR was called with POS = LENGTH + 1.
[Guide line 1419](programming_guide_360/appendices.md#L1419)

### ZYQ049

`ZYQ049 POS ERR PUTCHAR`

Same as ZYQ048 for PUTCHAR.
[Guide line 1422](programming_guide_360/appendices.md#L1422)

### ZYQ050

`ZYQ050 NO DIGITS:GETINT`

The first non-blank character found by GETINT or ININT was not a digit.
[Guide line 1425](programming_guide_360/appendices.md#L1425)

### ZYQ051

`ZYQ051 INT RANGE:GETINT`

GETINT or ININT scanned more than 15 significant digits.
[Guide line 1429](programming_guide_360/appendices.md#L1429)

### ZYQ052

`ZYQ052 NO DIGIT:GETFRAC`

The first non-blank character found by GETFRAC or INFRAC was not a digit.
[Guide line 1432](programming_guide_360/appendices.md#L1432)

### ZYQ053

`ZYQ053 ILL N: PUTFRAC`

The parameter n of PUTFRAC was outside the range 0 to 12.
[Guide line 1436](programming_guide_360/appendices.md#L1436)

### ZYQ054

`ZYQ054 SHORT FIELD`

The parameters of PUTFRAC, OUTFRAC, PUTFIX or OUTFIX placed the decimal point outside the text.
[Guide line 1439](programming_guide_360/appendices.md#L1439)

### ZYQ055

`ZYQ055 ILL. N : PUTFIX`

Same as ZYQ058 for PUTFIX or OUTFIX.
[Guide line 1443](programming_guide_360/appendices.md#L1443)

### ZYQ056

`ZYQ056 LENGTH ERR: SUB`

SUB specified a subtext outside the original text or a negative length.
[Guide line 1446](programming_guide_360/appendices.md#L1446)

### ZYQ057

`ZYQ057 ILLEG I:SUB`

The starting position passed to SUB was non-positive.
[Guide line 1450](programming_guide_360/appendices.md#L1450)

### ZYQ058

`ZYQ058 ILLEG N:PUTREAL`

The parameter n of PUTREAL was outside the range 0 to 15.
[Guide line 1453](programming_guide_360/appendices.md#L1453)

### ZYQ059

`ZYQ059 NO DIGIT:GETREAL`

GETREAL or INREAL found no digit.
[Guide line 1456](programming_guide_360/appendices.md#L1456)

### ZYQ060

`ZYQ060 FORT/ASS PRM KND`

A Fortran or assembly procedure received a PROCEDURE or SWITCH parameter (Section 4.16).
[Guide line 1459](programming_guide_360/appendices.md#L1459)

### ZYQ061

`ZYQ061 NON-LOCAL LABEL`

An assembly procedure received a non-local label as a parameter (Section 4.16).
[Guide line 1463](programming_guide_360/appendices.md#L1463)

### ZYQ062

`ZYQ062 PARAMETER FORM`

A parameter to a Fortran or assembly procedure had an illegal form (Section 4.16).
[Guide line 1467](programming_guide_360/appendices.md#L1467)

### ZYQ063

`ZYQ063 TOO MANY PARAMS`

More than 18 parameters were passed to a Fortran or assembly procedure (Section 3.3).
[Guide line 1471](programming_guide_360/appendices.md#L1471)

### ZYQ064

`ZYQ064 EVT OF TERM OBJ`

In a call to Z.EVTIME, Z was a terminated object.
[Guide line 1475](programming_guide_360/appendices.md#L1475)

### ZYQ065

`ZYQ065 EVT OF PASS OBJ`

In a call to Z.EVTIME, Z was a passive object.
[Guide line 1478](programming_guide_360/appendices.md#L1478)

### ZYQ066

`ZYQ066 PARAMETER TYPE`

A Fortran procedure received a parameter of an illegal type (Section 4.16).
[Guide line 1481](programming_guide_360/appendices.md#L1481)

### ZYQ067

`ZYQ067 PASSIV SQS.LAST`

An attempt was made to passivate the last member of the SQS.
[Guide line 1485](programming_guide_360/appendices.md#L1485)

### ZYQ068

`ZYQ068 REMOVE SQS.LAST`

An attempt was made to remove the last member of the SQS.
[Guide line 1488](programming_guide_360/appendices.md#L1488)

### ZYQ069

`ZYQ069 RE/ACT NON PROC`

The object to be activated or reactivated was not a PROCESS object.
[Guide line 1491](programming_guide_360/appendices.md#L1491)

### ZYQ070

`ZYQ070 BEF/AFT NON PROC`

The object in the BEFORE or AFTER clause of an activation statement was not qualified by PROCESS.
[Guide line 1495](programming_guide_360/appendices.md#L1495)

### ZYQ071

`ZYQ071 WAIT: NON HEAD`

The object H in WAIT(H) was not qualified by HEAD.
[Guide line 1499](programming_guide_360/appendices.md#L1499)

### ZYQ072

`ZYQ072 CANCEL: NON PROC`

The object P in CANCEL(P) was not qualified by PROCESS.
[Guide line 1502](programming_guide_360/appendices.md#L1502)

### ZYQ073

`ZYQ073 RANDINT B<A`

The upper bound passed to RANDINT was less than the lower bound.
[Guide line 1505](programming_guide_360/appendices.md#L1505)

### ZYQ074

`ZYQ074 ERLANG A<=0`

The first parameter of ERLANG was non-positive.
[Guide line 1508](programming_guide_360/appendices.md#L1508)

### ZYQ075

`ZYQ075 ERLANG B<=0`

The second parameter of ERLANG was non-positive.
[Guide line 1511](programming_guide_360/appendices.md#L1511)

### ZYQ076

`ZYQ076 LINEAR:ARRAYS`

LINEAR requires two one-dimensional REAL arrays with identical subscript bounds.
[Guide line 1514](programming_guide_360/appendices.md#L1514)

### ZYQ077

`ZYQ077 INTERRUPT CAUSE`

A program interrupt occurred. For an addressing interrupt, the message reads “OBJECT NONE”.
[Guide line 1518](programming_guide_360/appendices.md#L1518)

### ZYQ078

`ZYQ078 INT RANG:GETFRAC`

GETFRAC encountered a value outside the integer range.
[Guide line 1522](programming_guide_360/appendices.md#L1522)

### ZYQ079

`ZYQ079 ILLEGAL ASSGN`

An illegal assignment was attempted.
[Guide line 1525](programming_guide_360/appendices.md#L1525)

### ZYQ080

`ZYQ080 POWER OP, BASE=0`

The base was zero and the exponent non-positive in INTEGER to INTEGER exponentiation.
[Guide line 1528](programming_guide_360/appendices.md#L1528)

### ZYQ081

`ZYQ081 POWER OP, BASE=0`

Same as ZYQ080 for REAL to REAL exponentiation.
[Guide line 1532](programming_guide_360/appendices.md#L1532)

### ZYQ082

`ZYQ082 POWER OP, BASE=0`

Same as ZYQ080 for LONG REAL to LONG REAL exponentiation.
[Guide line 1535](programming_guide_360/appendices.md#L1535)

### ZYQ083

`ZYQ083 POWER OP, BASE=0`

Same as ZYQ080 for REAL to INTEGER exponentiation.
[Guide line 1538](programming_guide_360/appendices.md#L1538)

### ZYQ084

`ZYQ084 POWER OP, BASE=0`

Same as ZYQ080 for LONG REAL to INTEGER exponentiation.
[Guide line 1541](programming_guide_360/appendices.md#L1541)

### ZYQ085

`ZYQ085 ARCSIN/COS |X|>1`

The double precision argument of ARCSIN or ARCCOS had an absolute value greater than 1.
[Guide line 1544](programming_guide_360/appendices.md#L1544)

### ZYQ086

`ZYQ086 SINH/COSH X>MAX`

The double precision argument of SINH or COSH was too large for the result to be represented (Section 3.1).
[Guide line 1548](programming_guide_360/appendices.md#L1548)

### ZYQ087

`ZYQ087 SQRT NEG ARG`

The double precision argument of SQRT was negative.
[Guide line 1552](programming_guide_360/appendices.md#L1552)

### ZYQ088

`ZYQ088 TAN/COT |X|>MAX`

The double precision argument of TAN or COT was too large for accurate computation.
[Guide line 1555](programming_guide_360/appendices.md#L1555)

### ZYQ089

`ZYQ089 TAN/COT INFINITE`

The result of TAN or COT with a double precision argument was too large or infinite (Section 3.1).
[Guide line 1559](programming_guide_360/appendices.md#L1559)

### ZYQ090

`ZYQ090 ARCSIN/COS |X|>1`

Same as ZYQ085 with a single precision argument.
[Guide line 1563](programming_guide_360/appendices.md#L1563)

### ZYQ091

`ZYQ091 SINH/COSH X>MAX`

Same as ZYQ086 with a single precision argument.
[Guide line 1566](programming_guide_360/appendices.md#L1566)

### ZYQ092

`ZYQ092 SQRT NEG ARG`

Same as ZYQ087 with a single precision argument.
[Guide line 1569](programming_guide_360/appendices.md#L1569)

### ZYQ093

`ZYQ093 TAN/COT |X|>MAX`

Same as ZYQ088 with a single precision argument.
[Guide line 1572](programming_guide_360/appendices.md#L1572)

### ZYQ094

`ZYQ094 TAN/COT INFINITE`

Same as ZYQ089 with a single precision argument.
[Guide line 1575](programming_guide_360/appendices.md#L1575)

### ZYQ095

`ZYQ095 EXP ARG>174.673`

The result of EXP with a double precision argument could not be represented (Section 3.1).
[Guide line 1578](programming_guide_360/appendices.md#L1578)

### ZYQ096

`ZYQ096 LOG ARG<=0`

The double precision argument of LOG was non-positive.
[Guide line 1582](programming_guide_360/appendices.md#L1582)

### ZYQ097

`ZYQ097 SIN/COS |X|>MAX`

The double precision argument of SIN or COS was too large for computation.
[Guide line 1585](programming_guide_360/appendices.md#L1585)

### ZYQ098

`ZYQ098 EXP ARG>174.673`

Same as ZYQ095 with a single precision argument.
[Guide line 1589](programming_guide_360/appendices.md#L1589)

### ZYQ099

`ZYQ099 LOG ARG<=0`

Same as ZYQ096 with a single precision argument.
[Guide line 1592](programming_guide_360/appendices.md#L1592)

### ZYQ100

`ZYQ100 SIN/COS |X|>MAX`

Same as ZYQ097 with a single precision argument.
[Guide line 1595](programming_guide_360/appendices.md#L1595)

### ZYQ101

`ZYQ101 ACT.PARAM STRING`

A formal text parameter passed by name occurred in a reference context and the actual parameter was a string.
[Guide line 1598](programming_guide_360/appendices.md#L1598)

### ZYQ102

`ZYQ102 UNIFORM LB > UB`

The lower bound passed to UNIFORM exceeded the upper bound.
[Guide line 1602](programming_guide_360/appendices.md#L1602)

### ZYQ103

`ZYQ103 TIME LIMIT OVFLW`

The program exceeded its time limit.
[Guide line 1605](programming_guide_360/appendices.md#L1605)

### ZYQ104

`ZYQ104 FORCED ERROR`

The program forced an error.
[Guide line 1608](programming_guide_360/appendices.md#L1608)

### ZYQ105

`ZYQ105 POWER OP, BASE<0`

The base was negative in real or long real exponentiation with a real or long real exponent.
[Guide line 1611](programming_guide_360/appendices.md#L1611)

### ZYQ106

`ZYQ106 MAXPAGES LIMIT`

User response. Increase the run-time parameter MAXPAGES if more printed output is required.
[Guide line 1615](programming_guide_360/appendices.md#L1615)

### ZYQ107

`ZYQ107 EJECT PARM LE 0`

EJECT was called with a non-positive parameter.
[Guide line 1619](programming_guide_360/appendices.md#L1619)

### ZYQ108

`ZYQ108 INVALID DDNAME`

A file object's text parameter did not conform to the operating system conventions for a DDNAME. The most likely value is NOTEXT.
[Guide line 1622](programming_guide_360/appendices.md#L1622)

### ZYQ109

`ZYQ109 TRANSPLANTATION`

The qualifying class of a reference argument to a virtual, formal or external procedure was declared in a different block instance from the corresponding formal parameter specification.
[Guide line 1626](programming_guide_360/appendices.md#L1626)

### ZYQ110

`ZYQ110 NEGEXP : A<=0`

The first parameter of the standard random drawing procedure NEGEXP was non-positive.
[Guide line 1631](programming_guide_360/appendices.md#L1631)

### ZYQ111

`ZYQ111 RANDOM SEED IS 0`

The last parameter of a random drawing procedure was zero and could not serve as a random stream seed.
[Guide line 1635](programming_guide_360/appendices.md#L1635)

### ZYQ112

`ZYQ112 DETACH INACTIVE`

DETACH was called on behalf of a class object outside the operating chain.
[Guide line 1639](programming_guide_360/appendices.md#L1639)

### ZYQ113

`ZYQ113 CALL OPERATING`

CALL received a reference to an operating class object.
[Guide line 1643](programming_guide_360/appendices.md#L1643)

### ZYQ114

`ZYQ114 NESTED SIMSET`

Dynamic nesting of procedure calls created SIMSET or SIMULATION environments at several block levels simultaneously. This implementation supports only one such context at a time, a restriction permitted by the Common Base.
[Guide line 1646](programming_guide_360/appendices.md#L1646)
