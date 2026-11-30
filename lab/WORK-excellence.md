# WORK-excellence: Reference-Grade Constructive Bignum & Number Theory for Virgil

Baseline commit: `dadf6d88d74202714fe6404e88ece82742c0440e`
Active study: `lab/2026-11-30/audit-excellence/`

## Current Status

`lib/math/*.v3` (11 files, 1,775 LOC) passes 16/16 unit suites across `v3i`, `v3i -ra`, `x86-64`, and `jvm` (`checked by execution`), but contains five confirmed invariant/boundary defects (`proved`, `checked by execution`) and four missing mathematical/ergonomic layers required for reference-grade constructive foundations.

## Open Defect Queue (`lib/math/`)

1. **`BigRootComb.perfectPower` quadratic blowup**: $\Theta((L / \log L) M(L)) = \Omega(L^2)$ on $m = 3 \cdot 2^s$ ($s \ge 64$), where $64 \mid \operatorname{ctz}(m)$ disables the $\bmod\, 2^{64}$ filter for all even root candidates. Fix: strip $v = \operatorname{ctz}(m)$ first, restrict primes to $p \mid v$ when $v > 0$, and apply Bernstein (1998) interval filtering on odd $u = m \gg v$.
2. **`BigRootComb.irootApprox` linear-in-$r$ base case**: `h <= lr + 6` runs undamped Newton from $2^h$ in $\Theta(r)$ steps when $2^h > r$. Fix: $h$-bit bisection over $[2^{h-1}, 2^h)$ in $h - 1 \le 37$ probes.
3. **`BigRootComb.iroot` `u32` cast trap**: `int.!(r)` at `BigRootComb.v3:58` throws `!TypeCheckException` for $r \ge \text{\texttt{0x80000000u}}$.
4. **`BigUint`/`BigInt` `int.min` shift recursion**: `0 - int.min == int.min` in `BigUint.v3:219,229` and `BigInt.v3:52,56` causes `!StackOverflow`.
5. **`BigFmt.toRadix` 32-bit overflow**: `(x.bitLen() * 1234) >> 12` at `BigFmt.v3:68,74` overflows `int` for $\operatorname{bitLen}(x) \ge 1,740,263$, throwing `!LengthCheckException`.
6. **Redundant 2x Half-GCD in `BigJacobi.jacobi`**: `BigJacobi.v3:122` runs `BigGcd.gcd(u, v)` before `hgcdJ`, doubling Jacobi/Kronecker runtime.
7. **Unboxed value equality & canonicalization**: `BigUint == BigUint` compares `Array<u32>` references; raw `BigRat(0, 2)` violates `eq` vs `cmp == 0` agreement.

## Expansion Roadmap

- **Kernel**: Schönhage–Strassen Fermat-ring FFT (removing the $2^{21}$-limb NTT cliff), Montgomery/Harvey lazy-$4P$ division-free NTT butterflies, Toom-3 (24–96 limbs), scratch-arena Karatsuba, unbalanced overlap-add convolution, Mulders short/middle products, quotient-sized Burnikel–Ziegler / Cook–Newton division, checked `divExactChecked`, word-level CIOS `BigMont` + Pippenger `multiPowMod`, allocation-free `remU32`/`remU64`.
- **Certified Number Theory**: Separate `isBpswPrime` from Brillhart–Lehmer–Selfridge ($N \mp 1$) / Pratt / ECPP `PrimeCert` + polynomial-time `verifyPrimeCert`; add `BigFactor` (Pollard $\rho$-Brent, $p \mp 1$, projective Montgomery-$xz$ ECM, SIQS), $\varphi$, $\lambda$, $\mu$, $\operatorname{ord}_n$, Goetgheluck prime-sieve `binomial`, Rabin–Shallit four-squares.
- **Constructive Higher Rings**: Directed-rounding `BigDyadic` and Arb-style `BigBall` midpoint-radius intervals with binary-splitting elementary functions; `BigPoly` (Kronecker substitution, $\mathbb{F}_p[x]$ HGCD/Cantor–Zassenhaus, subresultants, Collins–Akritas real root isolation) and exact real algebraic numbers `BigAlg`; complete 2-adic `log2Adic`/`exp2Adic`/`dlog2Adic` and general `BigPAdic`; Dixon $p$-adic linear solver, HNF/SNF, and exact LLL (`BigMat`/`BigLattice`).
- **Virgil Integration & Verification**: Representation-invariant `hash()`, checked narrowing `tryTo*`, exact IEEE-754 `float`/`double` interop, minimal two's-complement bytes & ULEB128/SLEB128, optional `StringBuilder` `%q` adapter, forced-threshold differential fuzzing, and empirical $T(2L)/T(L)$ complexity regression gates in `test.sh`.
