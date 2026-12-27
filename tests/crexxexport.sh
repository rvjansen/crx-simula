#!/bin/sh
set -eu
work=$(mktemp -d build/export.XXXXXXXX)
trap 'rm -rf "$work"' EXIT
root=$PWD
cd "$work"
unset SIMULA_PATH
"$root/simc" --module "$root/examples/crexx/meter.sim" meter.smi
"$root/simc" --crexx meter.smi
"$root/simc" --module "$root/tests/modules/fact.sim" fact.smi
"$root/simc" --crexx fact.smi maths.rxbin
"$root/simc" --module "$root/tests/crexxexport.sim" counter.smi
"$root/simc" --crexx counter.smi counters.rxbin
rxc -i . -o readmeter "$root/examples/crexx/readmeter"
rxas readmeter
rxvm readmeter.rxbin meter.rxbin >actual
printf '5\n15\n' >expected
diff -u expected actual
"$root/simc" --module "$root/examples/crexx/rot13.sim" rot13.smi
"$root/simc" --crexx rot13.smi
rxc -i . -o rotate "$root/examples/crexx/rotate"
rxas rotate
rxvm rotate.rxbin rot13.rxbin >actual
printf '%s\n' 'Uryyb, Jbeyq!' 'Hello, World!' >expected
diff -u expected actual
rxc -i . -o client "$root/tests/crexxexport"
rxas client
rxvm client.rxbin counters.rxbin maths.rxbin meter.rxbin >actual
printf '%s\n' 4 9 'Hi Ada' 6 1 Z 14 120 11 7 4 9 >expected
diff -u expected actual
rxforge --lean --no-stdlib -o standalone client.rxbin counters.rxbin maths.rxbin meter.rxbin
./standalone >actual
diff -u expected actual
# Tariff.twoOrders must dispatch to Rush.charge on a Rush receiver.
# The inherited setter changes its rate, waive removes its surcharge,
# and the separate Tariff instance must keep its original rate.
"$root/simc" --module "$root/tests/crexxinherit.sim" tariffs.smi
"$root/simc" --crexx tariffs.smi
rxc -i . -o orders "$root/tests/crexxinherit"
rxas orders
printf '%s\n' 24 22 44 60 40 24 >expected
rxvm orders.rxbin tariffs.rxbin >actual
diff -u expected actual
rxforge --lean --no-stdlib -o orders orders.rxbin tariffs.rxbin
./orders >actual
diff -u expected actual
echo 'PASS inherited Simula methods and virtual dispatch from cREXX'

"$root/simc" --module "$root/tests/modules/bump.sim" bump.smi
cp meter.rxbin saved
if "$root/simc" --crexx bump.smi meter.rxbin 2>error; then exit 1; fi
grep -F 'Cannot export NAME parameters' error
cmp meter.rxbin saved
echo 'PASS Simula classes and procedures imported from cREXX'
