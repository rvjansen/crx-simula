# simc diagnostics

[IBM 360/370 cross-reference](simc-360-messages.md) · [Guide](programming_guide_360/README.md)

SIM9xx (compiler), SIMAxx (driver) and ZYQ8xx (runtime) are local extensions. Other numbers identify corresponding IBM diagnostic categories. E means compilation stops immediately. The compiler uses SIM305 for a missing semicolon, SIM108 for missing REAL after LONG, and SIM104 or SIM105 for text or character quotes respectively.

Angle brackets mark values filled in at compile time or runtime. Links point to the source that produces each message. Help text, ordinary program output, trace and profile reports, and messages forwarded from external tools or the VM are excluded.

## Runtime

| Message | Exit status | Source |
|---|---|---|
| `ZYQ104 <message from ERROR>` | 1 | [2921](../simula.crexx#L2921) |
| `ZYQ800 Expected integer input` | 1 | [5672](../simula.crexx#L5672) |
| `ZYQ007 Inactive label activation` | 1 | [3682](../simula.crexx#L3682), [3712](../simula.crexx#L3712), [6735](../simula.crexx#L6735) |
| `ZYQ010 Invalid object qualification` | 1 | [6198](../simula.crexx#L6198) |
| `ZYQ801 Invalid real input` | 1 | [5605](../simula.crexx#L5605) |
| `ZYQ077 Object NONE` | 1 | [6703](../simula.crexx#L6703) |
| `ZYQ802 Object has no operating rule` | 1 | [6637](../simula.crexx#L6637) |
| `ZYQ803 Object is not detached` | 1 | [6714](../simula.crexx#L6714) |
| `ZYQ804 Procedure signature mismatch` | 1 | [3492](../simula.crexx#L3492) |
| `ZYQ996W SIMULA edit overflow` | Continues | [9425](../simula.crexx#L9425) |
| `ZYQ805 Unmatched virtual procedure` | 1 | [7555](../simula.crexx#L7555) |
| `ZYQ077 OPERATION` | 8 | [7900](../simula.crexx#L7900) |
| `ZYQ077 PROTECTION` | 8 | [7900](../simula.crexx#L7900) |
| `ZYQ077 SPECIFICATION` | 8 | [7900](../simula.crexx#L7900) |
| `ZYQ104 <message>` | 8 | [2120](../simula.crexx#L2120) |

For external assembly ERROR the ZYQ104 message field is padded or truncated to 16 characters. Plain ERROR prints the complete message. The external default is `FORCED ERROR`. The instrumented runtime also traps these VM signal names for diagnostic reporting ([source](../simula.crexx#L10773)).

`FAILURE`, `ERROR`, `OVERFLOW_UNDERFLOW`, `DIVISION_BY_ZERO`, `CONVERSION_ERROR`, `INVALID_ARGUMENTS`, `OUT_OF_RANGE`, `NOTREADY`, `REFERENCE_INVALID`, `OBJECT_NOT_INITIALIZED`

## Driver

The driver writes these messages to standard error and returns 1.

| Message | Source |
|---|---|
| `SIMA00 E Cannot create temporary directory beside <output>` | [150](../simc.crexx#L150) |
| `SIMA01 E Cannot isolate the bundled linker` | [370](../simc.crexx#L370) |
| `SIMA02 E Cannot launch <tool>` | [194](../simc.crexx#L194), [407](../simc.crexx#L407) |
| `SIMA03 E Cannot publish <output>` | [405](../simc.crexx#L405) |
| `SIMA04 E Cannot read <source>` | [91](../simc.crexx#L91) |
| `SIMA05 E Cannot read or write files for <output>` | [170](../simc.crexx#L170) |
| `SIMA06 E Expected namespace.rxbin output` | [132](../simc.crexx#L132) |
| `SIMA07 E Install the matching rxforge add-on beside simc` | [107](../simc.crexx#L107) |
| `SIMA08 E Invalid library name <lib>` | [332](../simc.crexx#L332) |
| `SIMA09 E Malformed library name` | [329](../simc.crexx#L329) |
| `SIMA0A E Missing cREXX library <lib>` | [335](../simc.crexx#L335) |
| `SIMA0B E Native linking failed. Check that <cc> is on PATH and configured.` | [402](../simc.crexx#L402) |
| `SIMA0C E Output is a directory: <output>` | [126](../simc.crexx#L126) |
| `SIMA0D E Output would overwrite library <file>` | [336](../simc.crexx#L336) |
| `SIMA0E E Output would overwrite simc` | [140](../simc.crexx#L140) |
| `SIMA0F E Output would overwrite source` | [138](../simc.crexx#L138) |
| `SIMA10 E Unknown source encoding: <encoding>` | [52](../simc.crexx#L52) |

## Compiler

The compiler prints `SIMhhh E LINE <number>: <message> near [<token>]` and exits with status 1 ([source](../simula.crexx#L452)). The standalone message [`SIM9FF E Source too large`](../simula.crexx#L123) has no line or token. It applies at 16,777,216 bytes or more.

| Message | Source |
|---|---|
| `SIM900 Ambiguous cREXX method, use --cim <attr>` | [1303](../simula.crexx#L1303) |
| `SIM901 Arithmetic mode mismatch in <path>` | [615](../simula.crexx#L615) |
| `SIM902 At most 17 binary data arguments` | [1685](../simula.crexx#L1685) |
| `SIM903 At most 18 arguments to MIN or MAX` | [4912](../simula.crexx#L4912) |
| `SIM904 At most 18 free-format arguments` | [1854](../simula.crexx#L1854) |
| `SIM905 Cannot assign to constant` | [2942](../simula.crexx#L2942) |
| `SIM906 Cannot export NAME parameters` | [735](../simula.crexx#L735) |
| `SIM907 Cannot export a reference result` | [657](../simula.crexx#L657) |
| `SIM908 Cannot launch rxdas from the cREXX SDK` | [1170](../simula.crexx#L1170) |
| `SIM909 Cannot prefix with a cREXX class` | [4282](../simula.crexx#L4282) |
| `SIM90A Cannot read <library>.rxbin with rxdas` | [1168](../simula.crexx#L1168) |
| `SIM90B Compile one external procedure at a time` | [282](../simula.crexx#L282) |
| `SIM90C Conflicting external procedure <key>` | [540](../simula.crexx#L540) |
| `SIM90D Conflicting parameter modes` | [3811](../simula.crexx#L3811) |
| `SIM90E Diagnostics require an instrumented main program` | [10687](../simula.crexx#L10687) |
| `SIM508 Duplicate declaration` | [1491](../simula.crexx#L1491), [2149](../simula.crexx#L2149), [2187](../simula.crexx#L2187), [2196](../simula.crexx#L2196), [2215](../simula.crexx#L2215), [2236](../simula.crexx#L2236), [2281](../simula.crexx#L2281), [2292](../simula.crexx#L2292) |
| `SIM508 Duplicate declaration <key>` | [1235](../simula.crexx#L1235) |
| `SIM508 Duplicate label` | [2780](../simula.crexx#L2780) |
| `SIM508 Duplicate label <previous>` | [3521](../simula.crexx#L3521) |
| `SIM508 Duplicate nested class` | [4370](../simula.crexx#L4370), [4382](../simula.crexx#L4382) |
| `SIM914 Empty external member <key>` | [625](../simula.crexx#L625) |
| `SIM915 / SIM305 Expected <expected>` | [1091](../simula.crexx#L1091), [1092](../simula.crexx#L1092) |
| `SIM916 Expected AS or ; after cREXX class` | [876](../simula.crexx#L876) |
| `SIM917 Expected BEGIN after system prefix` | [895](../simula.crexx#L895) |
| `SIM918 Expected DO or WHEN` | [7674](../simula.crexx#L7674) |
| `SIM109 Expected INTEGER` | [1467](../simula.crexx#L1467) |
| `SIM91A / SIM108 Expected REAL` | [1471](../simula.crexx#L1471), [3796](../simula.crexx#L3796), [4390](../simula.crexx#L4390) |
| `SIM91B Expected Simula class or P2 procedure image` | [652](../simula.crexx#L652) |
| `SIM91C Expected Simula module image` | [648](../simula.crexx#L648) |
| `SIM91D Expected array bounds` | [4446](../simula.crexx#L4446) |
| `SIM91E Expected binary variable` | [1686](../simula.crexx#L1686) |
| `SIM91F Expected cREXX class name` | [1203](../simula.crexx#L1203) |
| `SIM920 Expected cREXX namespace` | [1199](../simula.crexx#L1199) |
| `SIM921 Expected class body` | [4477](../simula.crexx#L4477) |
| `SIM321 Expected class name` | [4283](../simula.crexx#L4283) |
| `SIM923 Expected end of switch declaration` | [3577](../simula.crexx#L3577) |
| `SIM10C Expected exponent` | [1046](../simula.crexx#L1046) |
| `SIM925 Expected expression` | [2592](../simula.crexx#L2592) |
| `SIM926 Expected external class or procedure <exported>` | [2419](../simula.crexx#L2419) |
| `SIM927 Expected external identifier` | [594](../simula.crexx#L594) |
| `SIM928 Expected external procedure without result` | [2073](../simula.crexx#L2073) |
| `SIM929 Expected external result qualification` | [575](../simula.crexx#L575) |
| `SIM92A Expected file argument` | [1571](../simula.crexx#L1571) |
| `SIM92B Expected file variable` | [1656](../simula.crexx#L1656) |
| `SIM92C Expected identifier` | [2291](../simula.crexx#L2291) |
| `SIM92D Expected input file` | [1898](../simula.crexx#L1898) |
| `SIM92E Expected label or switch` | [3644](../simula.crexx#L3644) |
| `SIM92F Expected library member` | [600](../simula.crexx#L600) |
| `SIM930 Expected linkage` | [6361](../simula.crexx#L6361), [6404](../simula.crexx#L6404) |
| `SIM931 Expected local class name` | [872](../simula.crexx#L872), [1230](../simula.crexx#L1230) |
| `SIM932 Expected module declarations only` | [2380](../simula.crexx#L2380) |
| `SIM933 Expected number` | [2493](../simula.crexx#L2493), [5356](../simula.crexx#L5356) |
| `SIM934 Expected numbers` | [4905](../simula.crexx#L4905) |
| `SIM935 Expected numeric argument` | [8611](../simula.crexx#L8611) |
| `SIM936 Expected numeric cREXX argument` | [1326](../simula.crexx#L1326) |
| `SIM937 Expected numeric external result` | [1487](../simula.crexx#L1487) |
| `SIM938 Expected numeric loop variable` | [3183](../simula.crexx#L3183) |
| `SIM705 Expected numeric operands` | [2677](../simula.crexx#L2677) |
| `SIM93A Expected object references for == or =/=` | [4803](../simula.crexx#L4803) |
| `SIM93B Expected one character` | [1073](../simula.crexx#L1073) |
| `SIM93C Expected one-dimensional array attribute` | [7745](../simula.crexx#L7745) |
| `SIM93D Expected output file` | [1896](../simula.crexx#L1896) |
| `SIM93E Expected parameter type` | [3791](../simula.crexx#L3791) |
| `SIM93F Expected procedure body` | [3850](../simula.crexx#L3850) |
| `SIM321 Expected procedure name` | [3724](../simula.crexx#L3724) |
| `SIM941 Expected procedure result type` | [3373](../simula.crexx#L3373) |
| `SIM942 Expected real array` | [7194](../simula.crexx#L7194) |
| `SIM943 Expected scalar constant` | [2350](../simula.crexx#L2350) |
| `SIM944 Expected scalar loop variable` | [3161](../simula.crexx#L3161) |
| `SIM305 Expected semicolon` | [4563](../simula.crexx#L4563) |
| `SIM305 Expected semicolon after class body` | [4553](../simula.crexx#L4553), [7773](../simula.crexx#L7773) |
| `SIM305 Expected semicolon after method` | [7616](../simula.crexx#L7616) |
| `SIM305 Expected semicolon after procedure` | [3862](../simula.crexx#L3862), [3887](../simula.crexx#L3887) |
| `SIM949 Expected single program prefix` | [618](../simula.crexx#L618) |
| `SIM94A Expected standalone classes or procedures` | [664](../simula.crexx#L664) |
| `SIM94B Expected switch` | [3659](../simula.crexx#L3659) |
| `SIM94C Expected switch identifier` | [2195](../simula.crexx#L2195) |
| `SIM94D Expected value` | [2580](../simula.crexx#L2580) |
| `SIM94E Expected variable` | [2952](../simula.crexx#L2952) |
| `SIM94F Expected virtual procedure name` | [4343](../simula.crexx#L4343) |
| `SIM950 Expected virtual result type` | [7543](../simula.crexx#L7543) |
| `SIM951 External declaration mismatch for <key>` | [624](../simula.crexx#L624) |
| `SIM952 GETID requires an input file` | [1605](../simula.crexx#L1605) |
| `SIM953 HOLD requires a process` | [6781](../simula.crexx#L6781) |
| `SIM315 INNER outside class body` | [7714](../simula.crexx#L7714) |
| `SIM955 Incompatible cREXX object argument` | [1391](../simula.crexx#L1391) |
| `SIM956 Incompatible classes` | [6184](../simula.crexx#L6184) |
| `SIM957 Incompatible procedure dependency <dependency>` | [559](../simula.crexx#L559) |
| `SIM958 Incompatible procedure object` | [519](../simula.crexx#L519) |
| `SIM959 Incompatible reference alternatives` | [4841](../simula.crexx#L4841) |
| `SIM95A Incompatible virtual override` | [5815](../simula.crexx#L5815) |
| `SIM95B Incompatible virtual parameter modes` | [5816](../simula.crexx#L5816) |
| `SIM95C Incomplete cREXX import` | [864](../simula.crexx#L864) |
| `SIM95D Incorrect external procedure type` | [1490](../simula.crexx#L1490) |
| `SIM52D Invalid THIS qualifier` | [6220](../simula.crexx#L6220) |
| `SIM95F Invalid VALUE array type` | [3818](../simula.crexx#L3818) |
| `SIM960 Invalid VALUE parameter` | [3813](../simula.crexx#L3813) |
| `SIM961 Invalid array field` | [4440](../simula.crexx#L4440) |
| `SIM962 Invalid class VALUE parameter` | [4313](../simula.crexx#L4313) |
| `SIM963 Invalid class parameter` | [4299](../simula.crexx#L4299) |
| `SIM964 Invalid class prefix` | [919](../simula.crexx#L919) |
| `SIM965 Invalid dependency name` | [551](../simula.crexx#L551), [553](../simula.crexx#L553) |
| `SIM966 Invalid diagnostic argument count` | [10705](../simula.crexx#L10705) |
| `SIM967 Invalid external image <path>` | [611](../simula.crexx#L611), [614](../simula.crexx#L614) |
| `SIM968 Invalid external token` | [954](../simula.crexx#L954) |
| `SIM969 Invalid external token kind` | [959](../simula.crexx#L959) |
| `SIM96A Invalid field` | [4456](../simula.crexx#L4456) |
| `SIM96B Invalid free-format argument` | [1993](../simula.crexx#L1993) |
| `SIM96C Invalid image line number` | [956](../simula.crexx#L956) |
| `SIM96D Invalid member name` | [510](../simula.crexx#L510), [512](../simula.crexx#L512) |
| `SIM96E Invalid parameter` | [3731](../simula.crexx#L3731) |
| `SIM96F Invalid parameter specification` | [3810](../simula.crexx#L3810) |
| `SIM970 Invalid procedure interface` | [660](../simula.crexx#L660) |
| `SIM971 Invalid procedure interface <key>` | [628](../simula.crexx#L628) |
| `SIM972 Invalid reference declaration` | [2250](../simula.crexx#L2250) |
| `SIM973 Linked token stream too large` | [935](../simula.crexx#L935) |
| `SIM305 Missing array declaration terminator` | [4449](../simula.crexx#L4449) |
| `SIM975 Missing cREXX argument <formal>` | [1377](../simula.crexx#L1377) |
| `SIM976 Missing external member <member>` | [490](../simula.crexx#L490), [609](../simula.crexx#L609) |
| `SIM977 Missing external result class` | [2412](../simula.crexx#L2412) |
| `SIM978 Missing parameter type` | [4353](../simula.crexx#L4353), [4358](../simula.crexx#L4358), [4478](../simula.crexx#L4478) |
| `SIM979 Missing procedure dependency <dependency>` | [557](../simula.crexx#L557) |
| `SIM97A Missing procedure object` | [517](../simula.crexx#L517) |
| `SIM104/SIM105 Newline in literal` | [1068](../simula.crexx#L1068) |
| `SIM97C No linked procedure objects` | [523](../simula.crexx#L523) |
| `SIM97D No module exports` | [280](../simula.crexx#L280) |
| `SIM97E Procedure dependencies require a procedure object` | [309](../simula.crexx#L309) |
| `SIM74E Procedure has no result` | [1358](../simula.crexx#L1358), [1513](../simula.crexx#L1513), [2582](../simula.crexx#L2582), [6262](../simula.crexx#L6262) |
| `SIM980 Procedure mode mismatch` | [3410](../simula.crexx#L3410) |
| `SIM981 Procedure parameter name mismatch` | [3380](../simula.crexx#L3380) |
| `SIM982 Procedure qualification mismatch` | [3415](../simula.crexx#L3415), [3420](../simula.crexx#L3420) |
| `SIM983 Procedure result mismatch` | [3378](../simula.crexx#L3378), [3406](../simula.crexx#L3406) |
| `SIM984 Procedure signature mismatch` | [3408](../simula.crexx#L3408) |
| `SIM985 Reserved external class name <blockname>` | [916](../simula.crexx#L916) |
| `SIM986 Reserved external class name <exported>` | [2386](../simula.crexx#L2386) |
| `SIM987 Reserved external procedure name <exported>` | [2390](../simula.crexx#L2390) |
| `SIM505 Prefix declared at another block level` | [2185](../simula.crexx#L2185) |
| `SIM531 Remote access to class with local classes` | [6245](../simula.crexx#L6245) |
| `SIM98A Suspension requires a class body` | [6601](../simula.crexx#L6601) |
| `SIM52D THIS outside class` | [6219](../simula.crexx#L6219) |
| `SIM98C Too many diagnostic arguments` | [10696](../simula.crexx#L10696) |
| `SIM98D Trailing declarations after prefix class` | [847](../simula.crexx#L847) |
| `SIM98E Truncated external image` | [949](../simula.crexx#L949) |
| `SIM98F Type mismatch, expected <typ>` | [1140](../simula.crexx#L1140) |
| `SIM525 Undefined label <key>` | [3555](../simula.crexx#L3555) |
| `SIM991 Unexpected trailing input` | [278](../simula.crexx#L278) |
| `SIM992 Unknown cREXX class <qualified>` | [1220](../simula.crexx#L1220), [1225](../simula.crexx#L1225) |
| `SIM993 Unknown cREXX method <symbol>` | [1356](../simula.crexx#L1356) |
| `SIM302 Unknown class parameter` | [4458](../simula.crexx#L4458) |
| `SIM525 Unknown identifier or unsupported construct` | [1145](../simula.crexx#L1145) |
| `SIM532 Unknown member` | [5767](../simula.crexx#L5767) |
| `SIM302 Unknown parameter` | [3753](../simula.crexx#L3753) |
| `SIM50A Unknown reference class <class>` | [2373](../simula.crexx#L2373), [2377](../simula.crexx#L2377) |
| `SIM533 Unknown text attribute` | [5130](../simula.crexx#L5130) |
| `SIM525 Unresolved declaration <key>` | [6117](../simula.crexx#L6117) |
| `SIM99B Unsupported binary variable` | [1691](../simula.crexx#L1691) |
| `SIM99C Unsupported byte file attribute <attr>` | [8347](../simula.crexx#L8347) |
| `SIM99D Unsupported cREXX export type <t>` | [673](../simula.crexx#L673) |
| `SIM99E Unsupported cREXX parameter <formal>` | [1374](../simula.crexx#L1374) |
| `SIM99F Unsupported cREXX parameter mode <symbol>` | [1359](../simula.crexx#L1359) |
| `SIM9A0 Unsupported cREXX type <spec>` | [1277](../simula.crexx#L1277) |
| `SIM9A1 Unsupported class export <key>` | [685](../simula.crexx#L685) |
| `SIM9A2 Unsupported external assembly procedure` | [1484](../simula.crexx#L1484) |
| `SIM9A3 Unsupported external callback qualification` | [2396](../simula.crexx#L2396) |
| `SIM9A4 Unsupported external parameter type` | [2393](../simula.crexx#L2393) |
| `SIM9A5 Unsupported external procedure environment` | [283](../simula.crexx#L283) |
| `SIM9A6 Unsupported file attribute <attr>` | [8349](../simula.crexx#L8349), [8354](../simula.crexx#L8354) |
| `SIM9A7 Unsupported file operation <operation>` | [3078](../simula.crexx#L3078), [8596](../simula.crexx#L8596) |
| `SIM9A8 Unsupported runtime service in cREXX export` | [320](../simula.crexx#L320) |
| `SIM9A9 Unsupported text operation` | [5259](../simula.crexx#L5259) |
| `SIM9AA Unsupported type or missing cREXX import for <target>` | [1282](../simula.crexx#L1282) |
| `SIM319 Unterminated class` | [4552](../simula.crexx#L4552) |
| `SIM10E Unterminated comment` | [1011](../simula.crexx#L1011) |
| `SIM104/SIM105 Unterminated literal` | [1061](../simula.crexx#L1061) |
| `SIM319 Unterminated procedure` | [3856](../simula.crexx#L3856) |
| `SIM9AF Unterminated procedure object` | [507](../simula.crexx#L507) |
| `SIM31E Unterminated switch declaration` | [2206](../simula.crexx#L2206) |
| `SIM9B1 Use == or =/= for object references` | [2647](../simula.crexx#L2647) |
| `SIM9B2 Virtual procedure name mismatch` | [7548](../simula.crexx#L7548) |
| `SIM50D Virtual result type mismatch` | [4419](../simula.crexx#L4419) |
| `SIM9B4 WAIT requires a process` | [6755](../simula.crexx#L6755) |
| `SIM9B5 Wrong binary file direction` | [1660](../simula.crexx#L1660) |
| `SIM9B6 cREXX export requires native arithmetic` | [653](../simula.crexx#L653) |
