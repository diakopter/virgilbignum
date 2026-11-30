#!/usr/bin/env bash
set -euo pipefail

dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
root=$(cd -- "$dir/../.." && pwd)
virgil=${RPD_VIRGIL:-"$root/../virgil"}
export PATH="$virgil/bin:$PATH"
export V3C="${V3C:-$virgil/bin/current/x86-64-linux/Aeneas}"

build=$(mktemp -d "$dir/.build-bigint.XXXXXX")
trap 'rm -rf -- "$build"' EXIT

base_srcs=(
    "$virgil"/test/lib/main.v3
    "$virgil"/lib/util/*.v3
    "$virgil"/lib/math/*.v3
    "$root"/lib/math/*.v3
)
core_tests=("$dir"/BigUintTest.v3 "$dir"/BigIntTest.v3)
ext_tests=("$dir"/BigExtTest.v3 "$dir"/BigTheoryTest.v3 "$dir"/BigKernelTest.v3 "$dir"/BigFuzzTest.v3)
all_srcs=("${base_srcs[@]}" "${core_tests[@]}" "${ext_tests[@]}")

timeout 2s v3i "${base_srcs[@]}" "${core_tests[@]}" -fatal >/dev/null
for tf in "${ext_tests[@]}"; do
    timeout 2s v3i "${base_srcs[@]}" "$tf" -fatal >/dev/null
done
printf 'v3i        20/20 Big* tests ok\n'

timeout 2s v3i -ra "${base_srcs[@]}" "${core_tests[@]}" -fatal >/dev/null
for tf in "${ext_tests[@]}"; do
    timeout 2s v3i -ra "${base_srcs[@]}" "$tf" -fatal >/dev/null
done
printf 'v3i -ra    20/20 Big* tests ok\n'

timeout 2s v3c-x86-64-linux -heap-size=256m -program-name=BigIntLibTests -output="$build" "${all_srcs[@]}"
timeout 2s "$build/BigIntLibTests" -fatal
printf 'x86-64     20/20 Big* tests ok\n'

if command -v java >/dev/null 2>&1; then
    timeout 5s v3c-jar -program-name=BigIntJvmTests -output="$build" "${all_srcs[@]}"
    timeout 2s java -jar "$build/BigIntJvmTests.jar" -fatal >/dev/null
    printf 'jvm        20/20 Big* tests ok\n'
fi

# Verify full upstream drop-in co-compilation with ALL virgil/lib and virgil/test/lib modules:
full_srcs=(
    "$virgil"/lib/util/*.v3
    "$virgil"/lib/math/*.v3
    "$virgil"/lib/file/csv/*.v3
    "$virgil"/lib/file/json/*.v3
    "$virgil"/lib/hash/*.v3
    "$virgil"/test/lib/*.v3
    "$root"/lib/math/*.v3
    "${core_tests[@]}"
    "${ext_tests[@]}"
)
timeout 2s v3c-x86-64-linux -heap-size=256m -program-name=FullVirgilLibTests -output="$build" "${full_srcs[@]}"
timeout 2s "$build/FullVirgilLibTests" -fatal >/dev/null
printf 'x86-64     FullVirgilLib    ok\n'

# Verify DivideByZeroException traps across all 10 invalid-divisor/modulus/root entrypoints:
timeout 2s v3c-x86-64-linux -heap-size=64m -program-name=DivZeroCheck -output="$build" "$root"/lib/math/*.v3 "$dir"/DivZeroCheck.v3
for m in 0 1 2 3 4 5 6 7 8 9; do
    out_i=$(timeout 2s v3i "$root"/lib/math/*.v3 "$dir"/DivZeroCheck.v3 "$m" 2>&1 || true)
    [[ "$out_i" == *"!DivideByZeroException"* ]] || { echo "FAIL: v3i DivZeroCheck mode $m" >&2; exit 1; }
    if timeout 2s "$build/DivZeroCheck" "$m" >/dev/null 2>&1; then
        echo "FAIL: x86-64 DivZeroCheck mode $m did not trap" >&2; exit 1
    fi
done
printf 'div-zero   10/10 v3i+x86-64 ok\n'

# Verify empirical sub-quadratic doubling-ratio gates across core kernels:
timeout 2s v3c-x86-64-linux -heap-size=512m -program-name=ScaleGate -output="$build" "$root"/lib/math/*.v3 "$dir"/ScaleGate.v3
timeout 2s "$build/ScaleGate"
printf 'scale-gate 8/8  sub-quad    ok\n'
