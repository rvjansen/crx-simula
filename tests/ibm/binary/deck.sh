#!/bin/sh
# Generate a SIMCG job with a temporary fixed-record output dataset.
set -eu
case ${1-} in ''|*[!A-Z0-9@#$]*|[0-9]*) echo "Supply an MVS job name" >&2; exit 1;; esac
test "${#1}" -le 8
case ${2-} in
  arrays|mixed) width=80 ;;
  ranks) width=120 ;;
  *) echo "Choose arrays, mixed or ranks" >&2; exit 1 ;;
esac
printf "//%-8s JOB (SIMULA),'CRXCBL',CLASS=A,MSGCLASS=A,\n" "$1"
echo '//             REGION=1M,MSGLEVEL=(1,1),TIME=3'
echo '//BINTEST EXEC SIMCG'
echo '//SIM.SYSIN DD *'
cat "tests/ibm/binary/$2.sim"
echo '/*'
echo '//GO.SYSIN DD DUMMY'
echo '//GO.BIN DD DSN=&&BIN,DISP=(NEW,DELETE),UNIT=SYSDA,'
echo "// SPACE=(TRK,(1,1)),DCB=(RECFM=FB,LRECL=$width,BLKSIZE=${width}0)"
echo '//'
