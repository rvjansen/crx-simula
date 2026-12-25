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
