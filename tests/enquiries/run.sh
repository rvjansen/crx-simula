#!/bin/sh
set -eu
work=$(mktemp -d build/enquiries.XXXXXXXX)
trap 'rm -rf "$work"' EXIT
enquiry() {
    ./simc --mode ibm370 "tests/enquiries/$1.sim" "$work/program.rxas"
    rxas "$work/program"
    (cd "$work" && rxvm program.rxbin) >"$work/result"
    printf '%s\n' "$2" | diff -u - "$work/result"
}
enquiry bits ' 32 32 16 64 32  8'
unset SIMULA_STORAGE_BYTES
enquiry freebits '     6091328
     192
     192
     256
    8128
    8128
       0
     128
     256
       0'
enquiry bitsizes '     6091328
      64
     128
     192
     256
     192
    3776
       0'
enquiry bitsnested '  768    0saved'
SIMULA_STORAGE_BYTES=64 enquiry bitsbudget '512 320 0 512'
enquiry bounds '   5.397605E-79   5.397605E-79   7.237005E+75   7.237006E+75'
enquiry filename '[  SAMPLE]'
enquiry linecnt '   60'
enquiry loc ' 20  2'
enquiry settime 'expired'
enquiry setexit 'started'
enquiry setreset 'expired'
enquiry setunwind 'unwound'
enquiry setblock 'expired'
enquiry setcompound 'expired'

# Accept either side of midnight if compilation spans the day boundary.
localday() {
    LC_ALL=C date '+%d %b %Y' | tr '[:lower:]' '[:upper:]'
}
before=$(localday)
./simc tests/enquiries/today.sim "$work/today.rxas"
rxas "$work/today"
actual=$(rxvm "$work/today")
test "$actual" = "$before" || test "$actual" = "$(localday)"
echo 'PASS IBM environmental and file enquiries'

# Release 12 jobs 574-576. Invalid references must compile and fail in GO.
while read -r key section expected; do
    ./simc --mode ibm370 "tests/enquiries/files/$key.sim" "$work/files.rxas"
    rxas "$work/files"
    result=0
    (cd "$work" && rxvm files.rxbin) >"$work/result" || result=$?
    if [ "$result" != "$expected" ]; then
        echo "$key returned $result, expected $expected" >&2
        exit 1
    fi
    case "$key" in
        pages) printf '%4d\n' 60 60 12 60 60 60 ;;
        unopened) printf '%5d\n' 60 ;;
        defaultlen) printf '%3d\n' 42 ;;
        blankname) echo '[ZYQ077 SPECIFICATION' ;;
        *) echo 'ZYQ077 SPECIFICATION' ;;
    esac | diff -u - "$work/result"
done <tests/enquiries/files/manifest.txt
echo 'PASS IBM file enquiry results and ZYQ077 diagnostics'
