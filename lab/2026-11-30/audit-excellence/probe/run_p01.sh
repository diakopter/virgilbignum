#!/usr/bin/env bash
# Baseline commit: dadf6d88d74202714fe6404e88ece82742c0440e
set -euo pipefail

pdir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
root=$(cd -- "$pdir/../../../.." && pwd)
virgil=${RPD_VIRGIL:-"$root/../virgil"}
export PATH="$virgil/bin:$PATH"
export V3C="${V3C:-$virgil/bin/current/x86-64-linux/Aeneas}"

out="$pdir/p01_audit.out"
build="$pdir/.build-p01"
rm -rf -- "$build"
mkdir -p -- "$build"
trap 'rm -rf -- "$build"' EXIT

{
    printf '# path: %s\n' "lab/2026-11-30/audit-excellence/probe/p01_audit.out"
    printf '# baseline: dadf6d88d74202714fe6404e88ece82742c0440e\n'

    printf '=== existing test.sh ===\n'
    timeout 15s bash "$root/test/bigint/test.sh"

    printf '=== compile p01_audit ===\n'
    timeout 2s v3c-x86-64-linux -heap-size=256m -program-name=p01_audit -output="$build" "$root"/lib/math/*.v3 "$pdir/p01_audit.v3"

    printf '=== mode 0: equality & scaling ===\n'
    timeout 2s "$build/p01_audit" 0

    printf '=== mode 1: iroot(5, 0x80000000u) ===\n'
    timeout 2s v3i "$root"/lib/math/*.v3 "$pdir/p01_audit.v3" 1 2>&1 || true

    printf '=== mode 2: ONE.shl(int.min) ===\n'
    timeout 2s "$build/p01_audit" 2 2>&1 || printf 'exit=%d\n' $?

    printf '=== mode 3: ONE.shl(1740000).toString() ===\n'
    timeout 2s "$build/p01_audit" 3 2>&1 || printf 'exit=%d\n' $?
} 2>&1 | tee "$out"
