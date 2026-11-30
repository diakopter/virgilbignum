#!/usr/bin/env bash
# Baseline commit: a4e7096
set -euo pipefail

pdir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
root=$(cd -- "$pdir/../../../.." && pwd)
virgil=${RPD_VIRGIL:-"$root/../virgil"}
export PATH="$virgil/bin:$PATH"
export V3C="${V3C:-$virgil/bin/current/x86-64-linux/Aeneas}"

out="$pdir/p10_handoff.out"
build="$pdir/.build-p10"
rm -rf -- "$build"
mkdir -p -- "$build"
trap 'rm -rf -- "$build"' EXIT

{
    printf '# path: %s\n' "lab/2026-11-30/audit-excellence/probe/p10_handoff.out"
    printf '# baseline: a4e7096\n'
    timeout 2s v3c-x86-64-linux -heap-size=512m -program-name=p10_handoff -output="$build" "$root"/lib/math/*.v3 "$pdir/p10_handoff.v3"
    timeout 2s "$build/p10_handoff"
    printf '=== full test.sh ===\n'
    timeout 25s bash "$root/test/bigint/test.sh"
} 2>&1 | tee "$out"
