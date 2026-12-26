//AB2217#  JOB (SIMULA),'APPENDIX I',CLASS=A,MSGCLASS=A,
//             REGION=1M,MSGLEVEL=(1,1),TIME=3
//INDEX    EXEC SIMCG,GOPARM='LINECNT=40,TRACE=200',
//             PARM.SIM='LINECNT=40,XREF'
//SIM.SYSIN DD *
SIMSET
BEGIN CLASS RUNE(T,PART,SECTION); VALUE T; INTEGER PART;
                   REAL SECTION; TEXT T;
  BEGIN REF(RUNE) LL,RL;
     REF(HEAD) PTR;
     PROCEDURE RANK;
     BEGIN REF(RUNE) NODE;
           NODE:-ROOT;
     SCAN: IF NODE.T=T THEN NEW PAGE(PART,SECTION).INTO(NODE.PTR)
           ELSE BEGIN IF NODE.T>T THEN
             BEGIN IF NODE.LL==NONE THEN
               BEGIN NODE.LL:-THIS RUNE;
                     NEW PAGE(PART,SECTION)
                       .INTO(PTR);
               END ELSE
               BEGIN NODE:-NODE.LL;
                     GOTO SCAN;
               END
             END
             ELSE
             BEGIN IF NODE.RL==NONE THEN
               BEGIN NODE.RL:-THIS RUNE;
                     NEW PAGE(PART,SECTION)
                       .INTO(PTR);
               END ELSE
               BEGIN NODE:-NODE.RL;
                     GOTO SCAN;
               END
             END
           END
           END***RANK***;
           PTR:-NEW HEAD;
     END***RUNE***;
     PROCEDURE TRAVERSE(Z); REF(RUNE) Z;
     BEGIN REF(LINK) X;
           INSPECT Z DO
           BEGIN TRAVERSE(LL);
                 OUTTEXT(T); SETPOS(40);
                 X:-PTR.FIRST;
                 WHILE X=/=NONE DO
                 BEGIN OUTINT(X QUA PAGE.PART,1);
                       OUTCHAR(':');
                       OUTFIX(X QUA PAGE.SECTION,1,3);
                       OUTCHAR(',');
                       X:-X.SUC;
                 END;
                 OUTIMAGE;
                 TRAVERSE(RL);
           END;
     END***TRAVERSE***;
     LINK CLASS PAGE(PART,SECTION); INTEGER PART; REAL SECTION;
     BEGIN
     END***PAGE***;
     TEXT WORD,PARTNO,SECTIONNO;
     REF(RUNE) ROOT;
     ROOT:-NEW RUNE("**********",0,0.0);
     INSPECT SYSIN DO
     BEGIN WORD:-IMAGE.SUB(1,40);
           PARTNO:-IMAGE.SUB(41,1);
           SECTIONNO:-IMAGE.SUB(43,30);
     END**SUB-FIELDS;
     INIMAGE;
     WHILE NOT ENDFILE DO
     BEGIN NEW RUNE(WORD.STRIP,PARTNO.GETINT,
           SECTIONNO.GETREAL).RANK; INIMAGE;
     END;
     TRAVERSE(ROOT);
END;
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
