#!/bin/sh
# Generate a deck only. Submission is a separate, explicit step.
set -eu
case ${1-} in ''|*[!A-Z0-9@#$]*|[0-9]*) echo "Supply an MVS job name" >&2; exit 1;; esac
test "${#1}" -le 8
printf "//%-8s JOB (SIMULA),'CRXCBL',CLASS=A,MSGCLASS=A,\n" "$1"
echo '//             REGION=1M,MSGLEVEL=(1,1),TIME=3'
root=tests/conformance
tag=PDF
if [ "${2-}" = probes ]; then root=tests/ibm/probes; tag=PROBE; fi
if [ "${2-}" = control ]; then root=tests/ibm/control; tag=CONTROL; fi
if [ "${2-}" = designators ]; then root=tests/ibm/designators; tag=DESIGN; fi
if [ "${2-}" = lifetimes ]; then root=tests/ibm/lifetimes; tag=LIFE; fi
if [ "${2-}" = runtime ]; then root=tests/ibm/runtime; tag=RUNTIME; fi
if [ "${2-}" = dispatch ]; then root=tests/ibm/dispatch; tag=DISPATCH; fi
if [ "${2-}" = settime ]; then root=tests/enquiries; tag=SETTIME; fi
if [ "${2-}" = bits ]; then root=tests/enquiries; tag=BITS; fi
if [ "${2-}" = files ]; then root=tests/enquiries/files; tag=FILES; fi
if [ "${2-}" = printers ]; then root=tests/ibm/printers; tag=PRINTER; fi
if [ "${2-}" = sequential ]; then root=tests/ibm/sequential; tag=SEQ; fi
if [ "${2-}" = direct ]; then
    root=tests/ibm/direct
    tag=DIRECT
    cat <<'EOF'
//INIT     EXEC PGM=IEBGENER
//SYSPRINT DD SYSOUT=A
//SYSIN    DD DUMMY
//SYSUT1   DD *
ONE
TWO
THREE
FOUR
/*
//SYSUT2   DD DSN=&&RECS,DISP=(NEW,PASS),UNIT=SYSDA,
// SPACE=(TRK,(1)),DCB=(DSORG=PS,RECFM=F,LRECL=80,BLKSIZE=80)
EOF
fi
manifest=$root/manifest.txt
if [ "$tag" = SETTIME ]; then manifest=$root/settime.txt; fi
if [ "$tag" = BITS ]; then manifest=$root/bits.txt; fi
n=0
while read -r key page rest; do
    n=$((n+1))
    printf '//* %s %s %s\n//CBL%03d   EXEC SIMCG\n' "$key" "$tag" "$page" "$n"
    # SIMCG appends to &&LOADSET. Isolate each program within the job.
    printf '//SIM.SYSGO DD DSN=&&OBJ%03d\n//SIM.SYSIN DD *\n' "$n"
    LC_ALL=C awk 'length>72 || /^\/[*\/]/ {exit 1} {print}' "$root/$key.sim"
    printf '/*\n//GO.SYSLIN DD DSN=&&OBJ%03d\n' "$n"
    if [ "$tag" = SEQ ] && [ -f "$root/$key.in" ]; then
        echo '//GO.SYSIN DD DUMMY'
        echo '//GO.DATA DD *'
        cat "$root/$key.in"
        echo '/*'
    elif [ -f "$root/$key.in" ]; then
        echo '//GO.SYSIN DD *'
        LC_ALL=C awk 'length>80 || /^\/[*\/]/ {exit 1} {print}' "$root/$key.in"
        echo '/*'
    else
        echo '//GO.SYSIN DD DUMMY'
    fi
    if [ "$tag" = DIRECT ] && [ "$rest" = DB ]; then
        echo '//GO.DB DD DSN=&&RECS,DISP=(OLD,PASS),'
        echo '// DCB=(DSORG=DA,RECFM=F,LRECL=80,BLKSIZE=80)'
    fi
    if [ "$tag" = PRINTER ] || { [ "$tag" = FILES ] && [ "$key" = pages ]; }; then
        echo '//GO.PR DD SYSOUT=A,DCB=(RECFM=FBA,LRECL=81,BLKSIZE=810)'
    fi
done < "$manifest"
if [ "$tag" = PROBE ]; then
    cat <<'EOF'
//RAWCASE  EXEC PGM=IEBGENER
//SYSPRINT DD SYSOUT=A
//SYSUT1   DD *
CaseProbe aBc
/*
//SYSUT2   DD SYSOUT=A,DCB=(RECFM=F,LRECL=80,BLKSIZE=80)
//SYSIN    DD DUMMY
EOF
fi
echo '//'
