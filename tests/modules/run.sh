#!/bin/sh
set -eu
unset SIMULA_PATH
lib=$(mktemp -d build/modules.XXXXXXXX)
trap 'rm -rf "$lib"' EXIT
./simc --module tests/modules/meter.sim "$lib/library.smi"
./simc --module tests/modules/fact.sim "$lib/fact.smi"
./simc --lib "$lib" tests/modules/client.sim "$lib/client.rxas"
rxas "$lib/client"
test "$(rxvm "$lib/client")" = 120

# Split the class and procedure between directories, including a space.
mkdir "$lib/classes" "$lib/first choice" "$lib/work"
cp "$lib/library.smi" "$lib/classes/"
cp "$lib/fact.smi" "$lib/first choice/"
# Replace a procedure using only the compiled main and the new object.
echo 'integer procedure fact(n); integer n; fact := n+100;' >"$lib/new.sim"
./simc --module "$lib/new.sim" "$lib/fact.smi"
./simc --relink --lib "$lib" "$lib/client.rxas" "$lib/relinked.rxas"
rxas "$lib/relinked"
test "$(rxvm "$lib/relinked")" = 105

(
    root=$PWD
    cd "$lib/work"
    case $(uname -s) in
        MINGW*|MSYS*|CYGWIN*) sep=';' ;;
        *) sep=: ;;
    esac
    SIMULA_PATH="../classes${sep}../first choice${sep}.."
    export SIMULA_PATH
    driver="$root/simc"
    client="$root/tests/modules/client.sim"
    test "$("$driver" --run "$client" env.rxbin)" = 120
    test "$("$driver" --run --lib .. "$client" override.rxbin)" = 105
    test "$("$driver" --run --lib "../first choice" --lib .. "$client" ordered.rxbin)" = 120
    "$driver" --relink --lib ../classes --lib .. ../client.rxas updated.rxas
    rxas updated
    test "$(rxvm updated)" = 105
    cp "../first choice/fact.smi" .
    test "$("$driver" --run --lib .. "$client" local.rxbin)" = 120
    echo invalid >fact.smi
    if "$driver" --lib .. "$client" bad.rxas 2>error; then exit 1; fi
    grep -F 'Invalid external image ./fact.smi' error
)
echo 'PASS ordered module search and relinking'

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

# Both caller and callee can supply a procedure or a NAME evaluator.
for member in fact bump change apply usebump choose leaveit twice via pause gcwork gcvia; do
    ./simc --module --lib "$lib" "tests/modules/$member.sim" "$lib/$member.smi"
done
# VIA needs TWICE and BUMP, and TWICE in turn needs FACT.
mkdir "$lib/deps"
cp "$lib/twice.smi" "$lib/bump.smi" "$lib/deps/"
SIMULA_PATH="$lib/first choice" ./simc --module --lib "$lib/deps" tests/modules/via.sim "$lib/classes/via.smi"
result=$(SIMULA_PATH="$lib/first choice" ./simc --run --lib "$lib/classes" --lib "$lib/deps" tests/modules/chain.sim "$lib/split.rxbin")
test "$result" = 486
echo 'PASS split procedure dependencies'

for client in parameters chain suspend gcclient; do
    ./simc --lib "$lib" "tests/modules/$client.sim" "$lib/$client.rxas"
    rxas "$lib/$client"
done
test "$(rxvm "$lib/parameters")" = 3746248Y
test "$(rxvm "$lib/chain")" = 486
test "$(rxvm "$lib/suspend")" = 47
test "$(grep -c '^ext_FACT_p1() ' "$lib/chain.rxas")" = 1

# Force collection in an imported function, through a dependency and a callback.
SIMULA_GC_STATS=1 rxvm "$lib/gcclient" >"$lib/gcstats"
test "$(head -1 "$lib/gcstats")" = '!OKOK:'
test "$(sed -n 's/^GC text_slots=//p' "$lib/gcstats")" -lt 600
test "$(sed -n 's/^GC text_live=//p' "$lib/gcstats")" = 0
test "$(sed -n 's/^GC collections=//p' "$lib/gcstats")" -gt 2
echo 'PASS collection in imported procedures and callbacks'

# P1 callees have no collector entry sequence. The fixture checks that
# the caller never leaves a collection request pending on entry.
cat >"$lib/legacy.smi" <<'EOF'
SIMULA67-P1 native PI:LEGACY PII:ext_LEGACY_p1()
ext_LEGACY_p1() .locals=2
 brf legacyok,g99
 exit 1
legacyok:
 ret a1
EOF
echo 'external integer procedure legacy; begin outint(legacy(42),2); outimage end' >"$lib/old.sim"
./simc --lib "$lib" "$lib/old.sim" "$lib/old.rxas"
./simc --relink --lib "$lib" "$lib/old.rxas" "$lib/oldlinked.rxas"
rxas "$lib/oldlinked"
test "$(rxvm "$lib/oldlinked")" = 42
echo 'integer procedure legacy(n); integer n; legacy:=n;' >"$lib/new.sim"
./simc --module "$lib/new.sim" "$lib/legacy.smi"
rejectmodule 'Incompatible procedure object' --relink --lib "$lib" "$lib/old.rxas"
echo 'PASS legacy procedure import and calling convention checks'

# FACT is imported directly and through VIA -> TWICE. Replace just its body.
echo 'integer procedure fact(n); integer n; fact:=n+1;' >"$lib/new.sim"
./simc --module "$lib/new.sim" "$lib/fact.smi"
./simc --relink --lib "$lib" "$lib/chain.rxas" "$lib/replacement.rxas"
rxas "$lib/replacement"
test "$(rxvm "$lib/replacement")" = 104
echo 'procedure bump(x); integer x; x:=x+1;' >"$lib/new.sim"
./simc --module "$lib/new.sim" "$lib/bump.smi"
rejectmodule 'Incompatible procedure object' --relink --lib "$lib" "$lib/chain.rxas"
rejectmodule 'Incompatible procedure dependency' --lib "$lib" tests/modules/chain.sim
echo 'PASS external parameter modes, callbacks, suspension and transitive relinking'

# Qualified references are resolved when the client binds the class image.
./simc --module --lib "$lib" tests/modules/meters.sim "$lib/meters.smi"
./simc --lib "$lib" tests/modules/refs.sim "$lib/refs.rxas"
rxas "$lib/refs"
test "$(rxvm "$lib/refs")" = 6
sed 's/ref(meter) procedure/ref(other) procedure/' tests/modules/refs.sim >"$lib/bad.sim"
rejectmodule 'External declaration mismatch' --lib "$lib" "$lib/bad.sim"
echo 'PASS qualified external reference result and parameter'
