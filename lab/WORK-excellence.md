# WORK-excellence: Reference-Grade Constructive Bignum & Number Theory for Virgil

Active study: `lab/2026-11-30/audit-excellence/`

## Current Status

`lib/math/*.v3` comprises 14 zero-dependency modules (`2,567` LOC) and `test/bigint/*.v3` comprises 8 test/gate modules (`895` LOC), with all 22 `.v3` files strictly below 246 lines. `test/bigint/test.sh` passes 20/20 unit & differential-fuzzing suites across `v3i`, `v3i -ra`, native `x86-64`, `jvm`, and `FullVirgilLib`, 10/10 `DivideByZeroException` trap checks, and 8/8 automated empirical sub-quadratic scaling gates (`ScaleGate`) (`checked by execution`).

Completed layers:
- **Layer I (Invariants & Repairs)**: Sub-quadratic `perfectPower` on all even/odd inputs, $O(\log r)$ `h <= 2` and `u64`-bisected `h <= lr + 6` `irootApprox` base cases, safe `r >= 0x80000000u` `iroot`, safe `int.min` shifts, 64-bit `BigFmt` capacity scaling + $O(L)$ power-of-two radices $\{2, 4, 8, 16, 32\}$, single-HGCD `BigJacobi.jacobi`, canonical `eq`/`cmp` agreement on `BigRat`, and representation-invariant `hash()`.
- **Layer II (Sub-Quadratic Kernel)**: Monotonic 6-tier multiplication (`BigMul`, `BigNtt`, `BigFft`: schoolbook $\le 12$, zero-recursive-alloc Karatsuba $13..35$, Bodrato Toom-3 $36..1023$, division-free 3-prime Montgomery NTT + $O(W_a \log W_b)$ overlap-add $1024..2^{21}$, unbounded Schönhage–Strassen Fermat-ring FFT $> 2^{21}$, plus Mulders `mulLow` and `mulMid`), $O(M(\Delta))$ truncated divisor-scaling `divOnly`/`divRem`, checked `divExactChecked`, Carmichael-reduced `powMod2kBig`, CIOS/Mulders `BigMont`, adaptive $w$-bit `powModWin`, Straus–Pippenger $2^w$-ary `multiPowMod`, and 4-word `remU32` prime pre-sieve up to $97$.
- **Layer V (Virgil Integration, Codecs, & Verification Gates)**: Checked narrowing (`fits*`, `tryTo*` on `BigUint` and `BigInt`), exact IEEE-754 round-to-nearest-ties-to-even `float`/`double` interop (including subnormal ties, carry to `minNormal`, overflow ties, and $O(1)$ gcd-free `BigRats.fromDouble`/`fromFloat`), minimal DER/JVM signed two's-complement byte arrays, $O(L)$ WebAssembly/DWARF ULEB128/SLEB128 codecs (`BigCodec`), polymorphic zero-copy `emit<R>` for `StringBuilder`, 5-way forced-crossover comb differential fuzzing (`BigFuzzTest`), and automated $T(4N)/T(N)$ empirical sub-quadratic scaling gates (`ScaleGate`).

## Remaining Aims (Layers III & IV)

1. **Layer III (Certified Primality & Factorization)**: Separate heuristic `isBpswPrime` from Brillhart–Lehmer–Selfridge ($N \mp 1$) / Pratt / ECPP `PrimeCert` + deterministic `verifyPrimeCert`; implement `BigFactor` (Brent–Pollard $\rho$, $p \mp 1$, projective Montgomery-$xz$ ECM, SIQS), $\varphi$, $\lambda$, $\mu$, $\operatorname{ord}_n$, Goetgheluck prime-sieve `binomial`, and Rabin–Shallit four-squares.
2. **Layer IV (Constructive Higher Rings)**: Directed-rounding `BigDyadic` and Arb-style `BigBall` midpoint-radius intervals with binary-splitting elementary functions; `BigPoly` (Kronecker substitution, $\mathbb{F}_p[x]$ HGCD/Cantor–Zassenhaus, subresultants, Collins–Akritas real root isolation) and real algebraic numbers `BigAlg`; 2-adic `log2Adic`/`exp2Adic`/`dlog2Adic` and general `BigPAdic`; Dixon $p$-adic linear solver, HNF/SNF, and exact LLL (`BigMat`/`BigLattice`).
