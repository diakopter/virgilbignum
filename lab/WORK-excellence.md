# WORK-excellence: Reference-Grade Constructive Bignum & Number Theory for Virgil

Active study: `lab/2026-11-30/audit-excellence/`

## Current Status

`lib/math/*.v3` comprises 13 zero-dependency modules (2,335 LOC, every file $\le 250$ lines) passing 17/17 test suites across `v3i`, `v3i -ra`, native `x86-64`, `jvm`, and `FullVirgilLib`, plus 10/10 `DivideByZeroException` trap checks (`checked by execution`).

Layers I (Immediate Invariant & Correctness Repairs) and II (Sub-Quadratic Arithmetic Kernel Completion) are complete:
- **Unbounded 6-tier multiplication (`BigMul`, `BigNtt`, `BigFft`)**: schoolbook ($\le 12$), zero-recursive-allocation scratch Karatsuba ($13..35$), Bodrato (2007) 5-point Toom-3 ($36..95$ with exact Hensel `divExact3`), unbalanced slicing, division-free 3-prime Montgomery NTT with stage-cached twiddles and $O(W_a \log W_b)$ overlap-add convolution, and unbounded Schönhage–Strassen (1971) Fermat-ring FFT in $\mathbb{Z}/(2^M + 1)\mathbb{Z}$, plus Mulders (2000) `mulLow` and `mulMid`.
- **Quotient-sized & checked exact division (`BigDivMod`, `Big2Adic`)**: $(\Delta + 34)$-bit divisor-scaled `divRem` and $O(M(\Delta))$ `divOnly`, checked `divExactChecked`, Mulders-backed `mulMod2k`, Carmichael-reduced `powMod2kBig`, and zero-allocation `remU32`.
- **Montgomery & exponentiation unification (`BigMont`, `BigPrime`)**: Koç–Acar–Kaliski (1996) word-level CIOS (`wd <= 32`) + Mulders REDC (`wd > 32`), adaptive $w$-bit odd sliding-window `powModWin`, Straus–Pippenger (1980) $2^w$-ary bucket `multiPowMod`, 4-word zero-allocation prime pre-sieve up to $97$, and pure Montgomery-space Baillie–PSW and Cipolla `sqrtModPrime`.
- **Invariants, roots, formatting, & equality (`BigRootComb`, `BigJacobi`, `BigFmt`, `BigRatCrt`, `BigUint`, `BigInt`)**: sub-quadratic `perfectPower` on all even and odd inputs, $O(\log r)$ `h <= 2` and `u64`-bisected `h <= lr + 6` `irootApprox` base cases, safe `r >= 0x80000000u` `iroot`, safe `int.min` shifts, 64-bit `BigFmt` capacity scaling + $O(L)$ power-of-two radices $\{2, 4, 8, 16, 32\}$, single-HGCD `BigJacobi.jacobi`, canonical `eq`/`cmp` agreement on `BigRat`, and representation-invariant `hash()`.

## Next Aims (Layers III–V)

1. **Layer III (Certified Primality & Factorization)**: Separate heuristic `isBpswPrime` from Brillhart–Lehmer–Selfridge ($N \mp 1$) / Pratt / ECPP `PrimeCert` + deterministic `verifyPrimeCert`; implement `BigFactor` (Brent–Pollard $\rho$, $p \mp 1$, projective Montgomery-$xz$ ECM, SIQS), $\varphi$, $\lambda$, $\mu$, $\operatorname{ord}_n$, Goetgheluck prime-sieve `binomial`, and Rabin–Shallit four-squares.
2. **Layer IV (Constructive Higher Rings)**: Directed-rounding `BigDyadic` and Arb-style `BigBall` midpoint-radius intervals with binary-splitting elementary functions; `BigPoly` (Kronecker substitution, $\mathbb{F}_p[x]$ HGCD/Cantor–Zassenhaus, subresultants, Collins–Akritas real root isolation) and real algebraic numbers `BigAlg`; 2-adic `log2Adic`/`exp2Adic`/`dlog2Adic` and general `BigPAdic`; Dixon $p$-adic linear solver, HNF/SNF, and exact LLL (`BigMat`/`BigLattice`).
3. **Layer V (Virgil Stdlib & Verification Gates)**: Checked narrowing `tryTo*`, exact IEEE-754 `float`/`double` conversions, signed minimal two's-complement bytes & ULEB128/SLEB128 codecs, optional `StringBuilder` `%q` bridge, forced-crossover differential fuzzing, and automated $T(2L)/T(L)$ empirical doubling-ratio gates in `test.sh`.
