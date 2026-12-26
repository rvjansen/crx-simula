#!/bin/sh
set -eu
work=$(mktemp -d build/deck.XXXXXXXX)
trap 'rm -rf "$work"' EXIT
deck="$work/input.jcl"
out="$work/program.rxbin"
# Source numbering is stripped only on request. GO column 73 is data.
{
    printf '\r\n//EXAMPLE JOB\r\n//S EXEC SIMCG\r\n//SIM.SYSIN DD *\r\n'
    printf '%-72s00000001\r\n' 'begin inimage; outtext(sysin.image.sub(73,1)); outimage end'
    printf '/*\r\n//GO.SYSIN DD *\r\n%72sZ\r\n/*\r\n//' ''
} >"$deck"
./simc --mode ibm370 --cards --sysin-cards --run "$deck" "$out" </dev/null >"$work/report"
test "$(cat "$work/report")" = Z
# A compiled program still reads the runner's input when launched later.
printf '%72sY\n' '' | rxlean "$out" >"$work/report"
test "$(cat "$work/report")" = Y
# No GO DD means inherited stdin. Preserve integer division within source.
cat >"$deck" <<'DECK'
//STEP EXEC SIM
//SYSIN DD *
begin outint(inint // 2,1); outimage end
/*
DECK
printf '8\n' | ./simc --mode ibm370 --run "$deck" "$out" >"$work/report"
test "$(cat "$work/report")" = 4
if ./simc --rxbin "$deck" "$out" 2>"$work/error"; then exit 1; fi
cp "$out" "$work/before"
echo '//SIM.SYSIN DD *' >>"$deck"
if ./simc --mode ibm370 --rxbin "$deck" "$out" 2>"$work/error"; then exit 1; fi
grep -q 'Multiple Simula source sections' "$work/error"
cmp "$work/before" "$out"
echo 'PASS IBM in-stream source and GO data'
