#!/bin/sh
set -eu
work=$(mktemp -d build/appclasses.XXXXXXXX)
trap 'rm -rf "$work"' EXIT
root=$PWD
cd "$work"
unset SIMULA_PATH
mkdir first 'second lib' moved
rxc -o first/math "$root/tests/crexxnumeric"
rxas first/math
sed 's/namespace math /namespace other /' "$root/tests/crexxnumeric.crexx" >other.crexx
rxc -o other.rxas other.crexx
rxas other
mv other.rxbin 'second lib/'
client="$root/tests/crexxapp.sim"
driver="$root/simc"
SIMULA_PATH='second lib' "$driver" --lib first --run "$client" app.rxbin -- 'app OK' >actual
grep -Fx 'app OK' actual
"$driver" --lib first --lib 'second lib' --native "$client" native
test "$(./native 'native OK')" = 'native OK'
cp first/math.rxbin 'second lib/other.rxbin' app.rxbin moved/
(cd moved && test "$(rxvm app.rxbin -a relocated)" = relocated)
# A valid earlier file with the wrong namespace must not fall through.
cp first/math.rxbin other.rxbin
if "$driver" --lib first --lib 'second lib' "$client" bad.rxas 2>error; then exit 1; fi
grep -F 'Unknown cREXX class other.numericprobe' error
echo 'PASS application cREXX libraries'
