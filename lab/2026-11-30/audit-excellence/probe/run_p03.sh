#!/usr/bin/env bash
# Baseline commit: dadf6d88d74202714fe6404e88ece82742c0440e
set -euo pipefail

pdir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
root=$(cd -- "$pdir/../../../.." && pwd)
virgil=${RPD_VIRGIL:-"$root/../virgil"}
export PATH="$virgil/bin:$PATH"
export V3C="${V3C:-$virgil/bin/current/x86-64-linux/Aeneas}"

out="$pdir/p03_verify_1_2.out"
build="$pdir/.build-p03"
rm -rf -- "$build"
mkdir -p -- "$build"
trap 'rm -rf -- "$build"' EXIT

{
    printf '# path: %s\n' "lab/2026-11-30/audit-excellence/probe/p03_verify_1_2.out"
    printf '# baseline: dadf6d88d74202714fe6404e88ece82742c0440e\n'

    printf '=== full test.sh ===\n'
    timeout 20s bash "$root/test/bigint/test.sh"

    printf '=== compile p03_verify_1_2 ===\n'
    timeout 2s v3c-x86-64-linux -heap-size=512m -program-name=p03_verify_1_2 -output="$build" "$root"/lib/math/*.v3 "$pdir/p03_verify_1_2.v3"

    printf '=== run p03_verify_1_2 ===\n'
    timeout 2s "$build/p03_verify_1_2"
} 2>&1 | tee "$out"
