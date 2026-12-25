#!/bin/sh
set -eu
case ${1-} in ''|*[!A-Z0-9@#$]*|[0-9]*) echo "Supply an MVS job name" >&2; exit 1;; esac
test "${#1}" -le 8
printf "//%-8s JOB (SIMULA),'CRXGET',CLASS=A,MSGCLASS=A,\n" "$1"
echo '//             REGION=1M,MSGLEVEL=(1,1),TIME=3'
case ${2-declared} in
  declared) cases='BOUNDS SHAPE COUNT RANK TYPE SIZE' ;;
  source) cases='BOUNDS SHAPE COUNT' ;;
  alias) cases='BOUNDS' ;;
  *) echo "Choose declared, source or alias" >&2; exit 1 ;;
esac
for test in $cases; do
  case $test in
    BOUNDS) decl='integer array b(0:1,4:6)' ;;
    SHAPE) decl='integer array b(0:2,4:5)' ;;
    COUNT) decl='integer array b(1:1,1:5)' ;;
    RANK) decl='integer array b(1:6)' ;;
    TYPE) decl='real array b(1:2,1:3)' ;;
    SIZE) decl='integer array b(1:2,1:2)' ;;
  esac
  echo "//$test EXEC SIMCG"
  echo "//SIM.SYSGO DD DSN=&&O$test"
  echo '//SIM.SYSIN DD *'
  case ${2-declared}.$test in
    declared.BOUNDS) edit='' ;;
    declared.SHAPE) edit='s/j:=4,5,6 do for i:=0,1/j:=4,5 do for i:=0,1,2/' ;;
    declared.*) edit='/outint(b/d' ;;
    source.*) edit='s/j:=4,5,6 do for i:=0,1/j:=1,2,3 do for i:=1,2/' ;;
    alias.*) edit='s/for j:=4,5,6 do for i:=0,1 do outint(b(i,j),3);/outint(b(3,1),3); outint(b(-1,3),3);/' ;;
  esac
  sed -e "s/integer array b(0:1,4:6)/$decl/" -e "$edit" tests/ibm/binary/get.sim
  echo '/*'
  echo "//GO.SYSLIN DD DSN=&&O$test"
  echo '//GO.SYSIN DD DUMMY'
  echo "//GO.BIN DD DSN=&&B$test,DISP=(NEW,DELETE),UNIT=SYSDA,"
  echo '// SPACE=(TRK,(1,1)),DCB=(RECFM=FB,LRECL=80,BLKSIZE=800)'
done
echo '//'
