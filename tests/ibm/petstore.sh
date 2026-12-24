#!/bin/sh
# Write a single SIMCG job to stdout. Only sub submits it.
set -eu
case ${1-} in ''|*[!A-Z0-9@#$]*|[0-9]*) echo "Supply an MVS job name" >&2; exit 1;; esac
test "${#1}" -le 8
case ${2-petstore} in
    petstore) step=PETS; source=examples/petstore.sim ;;
    petrush) step=RUSH; source=examples/petrush.sim ;;
    *) echo "Choose petstore or petrush" >&2; exit 1 ;;
esac
printf "//%-8s JOB (SIMULA),'CRX%s',CLASS=A,MSGCLASS=A,\n" "$1" "$step"
echo '//             REGION=1M,MSGLEVEL=(1,1),TIME=3'
printf '//%-8s EXEC SIMCG\n' "$step"
echo '//SIM.SYSIN DD *'
LC_ALL=C awk 'length>72 || /^\/[*\/]/ {exit 1} {print}' "$source"
printf '/*\n//GO.SYSIN DD DUMMY\n//\n'
