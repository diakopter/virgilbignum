#!/usr/bin/env bash
# Baseline commit: dadf6d88d74202714fe6404e88ece82742c0440e
set -euo pipefail

pdir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
root=$(cd -- "$pdir/../../../.." && pwd)
virgil=${RPD_VIRGIL:-"$root/../virgil"}
export PATH="$virgil/bin:$PATH"
export V3C="${V3C:-$virgil/bin/current/x86-64-linux/Aeneas}"

out="$pdir/p06_full_suite.out"
{
    printf '# path: %s\n' "lab/2026-11-30/audit-excellence/probe/p06_full_suite.out"
    printf '# baseline: dadf6d88d74202714fe6404e88ece82742c0440e\n'
    timeout 20s bash "$root/test/bigint/test.sh"
} 2>&1 | tee "$out"
