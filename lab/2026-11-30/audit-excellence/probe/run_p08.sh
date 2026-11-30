#!/usr/bin/env bash
# Baseline commit: e4a9abf
set -euo pipefail

pdir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
root=$(cd -- "$pdir/../../../.." && pwd)
virgil=${RPD_VIRGIL:-"$root/../virgil"}
export PATH="$virgil/bin:$PATH"
export V3C="${V3C:-$virgil/bin/current/x86-64-linux/Aeneas}"

out="$pdir/p08_crossover.out"
build="$pdir/.build-p08"
rm -rf -- "$build"
mkdir -p -- "$build"
trap 'rm -rf -- "$build"' EXIT

{
    printf '# path: %s\n' "lab/2026-11-30/audit-excellence/probe/p08_crossover.out"
    printf '# baseline: e4a9abf\n'
    timeout 2s v3c-x86-64-linux -heap-size=512m -program-name=p08_crossover -output="$build" "$root"/lib/math/*.v3 "$pdir/p08_crossover.v3"
    timeout 2s "$build/p08_crossover"
} 2>&1 | tee "$out"
