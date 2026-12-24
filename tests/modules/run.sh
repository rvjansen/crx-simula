#!/bin/sh
set -eu
lib=$(mktemp -d build/modules.XXXXXXXX)
trap 'rm -rf "$lib"' EXIT
./simc --module tests/modules/meter.sim "$lib/library.smi"
./simc --module tests/modules/fact.sim "$lib/fact.smi"
./simc --lib "$lib" tests/modules/client.sim "$lib/client.rxas"
rxas "$lib/client"
test "$(rxvm "$lib/client")" = 120

# Replace a procedure using only the compiled main and the new object.
echo 'integer procedure fact(n); integer n; fact := n+100;' >"$lib/new.sim"
./simc --module "$lib/new.sim" "$lib/fact.smi"
./simc --relink --lib "$lib" "$lib/client.rxas" "$lib/relinked.rxas"
rxas "$lib/relinked"
test "$(rxvm "$lib/relinked")" = 105

rejectmodule() {
    diagnostic=$1
    shift
    echo sentinel >"$lib/preserved"
    if ./simc "$@" "$lib/preserved" 2>"$lib/error"; then exit 1; fi
    grep -F "$diagnostic" "$lib/error"
    test "$(cat "$lib/preserved")" = sentinel
}
echo 'integer procedure fact; fact := 1;' >"$lib/new.sim"
./simc --module "$lib/new.sim" "$lib/fact.smi"
rejectmodule 'Incompatible procedure object' --relink --lib "$lib" "$lib/client.rxas"
rejectmodule 'Arithmetic mode mismatch' --mode decimal --lib "$lib" tests/modules/client.sim
echo 'begin external class missing; end' >"$lib/bad.sim"
rejectmodule 'Missing external member' --lib "$lib" "$lib/bad.sim"
echo 'begin external class other=library; end' >"$lib/bad.sim"
rejectmodule 'External declaration mismatch' --lib "$lib" "$lib/bad.sim"
echo 'class broken; begin outint(unknown,1) end;' >"$lib/bad.sim"
rejectmodule 'Unknown identifier' --module "$lib/bad.sim"
echo 'PASS separate class compilation and procedure replacement'

# The original client generates digits forever. Stop after the first row.
./simc --module tests/compat/sources/pi-1.simula "$lib/bignum.smi"
sed 's/I := 0;/GOTO FINISHED;/;s/^    END CALCPI;/    FINISHED: END CALCPI;/' tests/compat/sources/pi-2.simula >"$lib/pi40.sim"
./simc --lib "$lib" "$lib/pi40.sim" "$lib/pi40.rxas"
rxas "$lib/pi40"
test "$(rxvm "$lib/pi40")" = 3141592653589793238462643383279502884197
echo 'PASS first 40 digits from the external BIGNUM class'

# Exercise the nested TEXTARRAY class and reference-controlled FOR loops.
sed 's/FOR INP :- .* DO BEGIN/FOR INP :- "12", "1957" DO BEGIN/' tests/compat/sources/prime-decomposition.simula >"$lib/factors.sim"
./simc --lib "$lib" "$lib/factors.sim" "$lib/factors.rxas"
rxas "$lib/factors"
test "$(rxvm "$lib/factors")" = 'PRIME FACTORS OF 12 => [2, 2, 3]
PRIME FACTORS OF 1957 => [19, 103]'
echo 'PASS bounded prime decomposition'
