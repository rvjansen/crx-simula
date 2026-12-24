#!/bin/sh
# Write a single SIMCG job to stdout. Only sub submits it.
set -eu
case ${1-} in ''|*[!A-Z0-9@#$]*|[0-9]*) echo "Supply an MVS job name" >&2; exit 1;; esac
test "${#1}" -le 8
printf "//%-8s JOB (SIMULA),'CRXPETS',CLASS=A,MSGCLASS=A,\n" "$1"
echo '//             REGION=1M,MSGLEVEL=(1,1),TIME=3'
echo '//PETS     EXEC SIMCG'
echo '//SIM.SYSIN DD *'
LC_ALL=C awk 'length>72 || /^\/[*\/]/ {exit 1} {print}' examples/petstore.sim
printf '/*\n//GO.SYSIN DD DUMMY\n//\n'
