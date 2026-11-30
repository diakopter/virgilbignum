#!/usr/bin/env bash
# Baseline commit: dadf6d88d74202714fe6404e88ece82742c0440e
set -euo pipefail

pdir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
root=$(cd -- "$pdir/../../../.." && pwd)
virgil=${RPD_VIRGIL:-"$root/../virgil"}
export PATH="$virgil/bin:$PATH"
export V3C="${V3C:-$virgil/bin/current/x86-64-linux/Aeneas}"

out="$pdir/p05_verify_1_2.out"
build="$pdir/.build-p05"
rm -rf -- "$build"
mkdir -p -- "$build"
trap 'rm -rf -- "$build"' EXIT

{
    printf '# path: %s\n' "lab/2026-11-30/audit-excellence/probe/p05_verify_1_2.out"
    printf '# baseline: dadf6d88d74202714fe6404e88ece82742c0440e\n'

    printf '=== compile p05_verify_1_2 ===\n'
    timeout 2s v3c-x86-64-linux -heap-size=512m -program-name=p05_verify_1_2 -output="$build" "$root"/lib/math/*.v3 "$pdir/p05_verify_1_2.v3"

    printf '=== run p05_verify_1_2 ===\n'
    timeout 2s "$build/p05_verify_1_2"

    printf '=== full test.sh ===\n'
    timeout 20s bash "$root/test/bigint/test.sh"
} 2>&1 | tee "$out"
