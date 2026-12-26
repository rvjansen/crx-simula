#!/bin/sh
# Run from the repository root with a built simc and the matching SDK.
set -eu
mkdir -p build
work=$(mktemp -d build/guide-check.XXXXXXXX)
trap 'rm -rf "$work"' EXIT
src=examples/guide
lib=$work/lib
mkdir "$lib" "$work/issue"
check_report() {
    program=$1
    expected=$2
    shift 2
    ./simc "$@" --run "$src/$program.sim" "$work/$program.rxbin" >"$work/actual"
    printf '%s\n' "$expected" >"$work/expected"
    diff -u "$work/expected" "$work/actual"
    echo "PASS $program $*"
}

printf '3 4 2 1\n' >"$work/orders"
check_report batch 'Pages   7' <"$work/orders"
check_report batch 'Pages   7' --sysin-cards <"$work/orders"
check_report selection '  65 digits first'
check_report selection ' 193 letters first' --mode ibm370
check_report selection '  65 digits first' --mode ibm370 --cim
check_report selection ' 193 letters first' --charset ebcdic

./simc --module "$src/tariff.sim" "$lib/prices.smi"
./simc --module --lib "$lib" "$src/rush.sim" "$lib/urgent.smi"
check_report quote '  12  22' --lib "$lib"
cp "$lib/urgent.smi" "$work/issue/"
check_report quote '  12  22' --lib "$work/issue"
check_report tickets 'A fold
B bind'
./simc --module examples/stringtreemap.sim "$lib/treemap.smi"
check_report both 'proof/final' --lib "$lib"
./simc --module "$src/desk.sim" "$lib/desk.smi"
check_report front 'fold
bind' --lib "$lib"
