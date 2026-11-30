#!/usr/bin/env bash
# Baseline commit: 5730110 (post-Phase 1+2 kernel)
set -euo pipefail

pdir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
root=$(cd -- "$pdir/../../../.." && pwd)
virgil=${RPD_VIRGIL:-"$root/../virgil"}
export PATH="$virgil/bin:$PATH"
export V3C="${V3C:-$virgil/bin/current/x86-64-linux/Aeneas}"

out="$pdir/p07_layer5.out"
build="$pdir/.build-p07"
rm -rf -- "$build"
mkdir -p -- "$build"
trap 'rm -rf -- "$build"' EXIT

{
    printf '# path: %s\n' "lab/2026-11-30/audit-excellence/probe/p07_layer5.out"
    printf '# baseline: 5730110\n'

    printf '=== compile & run p07_layer5 ===\n'
    timeout 2s v3c-x86-64-linux -heap-size=512m -program-name=p07_layer5 -output="$build" "$root"/lib/math/*.v3 "$pdir/p07_layer5.v3"
    timeout 2s "$build/p07_layer5"

    printf '=== full test.sh ===\n'
    timeout 25s bash "$root/test/bigint/test.sh"
} 2>&1 | tee "$out"
