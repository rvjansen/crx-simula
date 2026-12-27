#!/bin/bash
# Exercise each slice of a locally built release before sending it to Apple.
set -euo pipefail
stage=$1
work=$2
shift 2
printf '5040/7\n' > "$work/expected"
for cpu in "$@"; do
    echo "Checking bytecode and native compilation for $cpu"
    arch "-$cpu" "$stage/simc" --run "$stage/examples/recursive.sim" "$work/example-$cpu.rxbin" | cmp "$work/expected" -
    CC="$work/cc-$cpu/cc" arch "-$cpu" "$stage/simc" --native "$stage/forge/examples/recursive.sim" "$work/example-$cpu"
    arch "-$cpu" "$stage/simc" --run tests/crexxplugins.sim "$work/plugins-$cpu.rxbin" | grep -Fx 'plugins OK'
    CC="$work/cc-$cpu/cc" arch "-$cpu" "$stage/simc" --native tests/crexxplugins.sim "$work/plugins-$cpu"
    "$work/plugins-$cpu" | grep -Fx 'plugins OK'
    lipo "$work/example-$cpu" -verify_arch "$cpu"
    "$work/example-$cpu" | cmp "$work/expected" -
done
