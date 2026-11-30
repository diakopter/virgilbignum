#!/usr/bin/env bash
# Baseline commit: 88372c5
set -euo pipefail

pdir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
root=$(cd -- "$pdir/../../../.." && pwd)
virgil=${RPD_VIRGIL:-"$root/../virgil"}
export PATH="$virgil/bin:$PATH"
export V3C="${V3C:-$virgil/bin/current/x86-64-linux/Aeneas}"

out="$pdir/p11_final_suite.out"
{
    printf '# path: %s\n' "lab/2026-11-30/audit-excellence/probe/p11_final_suite.out"
    printf '# baseline: 88372c5\n'
    timeout 25s bash "$root/test/bigint/test.sh"
} 2>&1 | tee "$out"
