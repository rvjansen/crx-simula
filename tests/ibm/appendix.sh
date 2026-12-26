#!/bin/sh
# Use the original Programmer's Guide Appendix I deck.
set -eu
deck=$1
work=$(mktemp -d build/appendix.XXXXXXXX)
trap 'rm -rf "$work"' EXIT
for step in SIM GO; do
    awk -v step="//$step.SYSIN" '
        $1 == step && $2 == "DD" && $3 == "*" { copying=1; next }
        /^\/\*/ { copying=0 }
        copying
    ' "$deck" >"$work/$step"
    test -s "$work/$step"
done
./simc --ibm-scope --mode ibm370 --cards "$work/SIM" "$work/index.rxas"
rxas "$work/index"
if command -v timeout >/dev/null 2>&1; then timer=timeout; else timer=gtimeout; fi
"$timer" 30 rxvm "$work/index" <"$work/GO" >"$work/output"
diff -u tests/ibm/appendix-i.txt "$work/output"

# Run the same unmodified deck through the native driver's in-stream reader.
"$timer" 30 ./simc --mode ibm370 --ibm-scope --cards --sysin-cards --run \
    "$deck" "$work/deck.rxbin" </dev/null >"$work/deck.out"
diff -u tests/ibm/appendix-i.txt "$work/deck.out"
