#!/usr/bin/env bash
# Baseline commit: dadf6d88d74202714fe6404e88ece82742c0440e
set -euo pipefail

pdir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
root=$(cd -- "$pdir/../../../.." && pwd)
virgil=${RPD_VIRGIL:-"$root/../virgil"}
export PATH="$virgil/bin:$PATH"

out="$pdir/p02_fmt_overflow.out"
{
    printf '# path: %s\n' "lab/2026-11-30/audit-excellence/probe/p02_fmt_overflow.out"
    printf '# baseline: dadf6d88d74202714fe6404e88ece82742c0440e\n'
    timeout 2s v3i "$root"/lib/math/*.v3 "$pdir/p02_fmt_overflow.v3" 2>&1 || true
} 2>&1 | tee "$out"
