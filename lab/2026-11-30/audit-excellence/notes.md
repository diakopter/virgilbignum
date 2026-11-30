---
format: acm-pdf
number-sections: true
title: "TBD"
short-title: "TBD"

author:
  - name: Scientific Discipline
    email: science@formal.solutions
    affiliation:
      name: Formal Solutions
      country: USA

abstract: |
  TBD.
---

## Complexity and Soundness Audit of Baseline `dadf6d8` {#sec-audit}

Baseline commit `dadf6d88d74202714fe6404e88ece82742c0440e` implements 11 modules (1,775 LOC) under `lib/math/`. Static derivation and empirical probes `p01_audit` and `p02_fmt_overflow` isolate the following exact properties.

::: {#thm-perfectpower-quadratic}
`BigRootComb.perfectPower` executes $\Theta((L / \log L) M(L)) = \Omega(L^2)$ bit operations on the infinite family $m_s = 3 \cdot 2^s$ for all $s \ge 130$, where $L = s + 2 = \operatorname{bitLen}(m_s)$. `[proved]`
:::

::: {.proof}
For $m_s = 3 \cdot 2^s$, $\operatorname{popcnt}(m_s) = 2 \ne 1$, so `perfectPower` does not exit at line 68 and iterates over every prime $p \le s + 2$. Since $s \ge 64$, `mLow = cur.toU64() = 0`. For every prime $p \in [67, \lfloor s/2 \rfloor]$, $\lfloor m_s^{1/p} \rfloor \ge 2^{s/p} \ge 4$, so `cand >= 3`. Among the three consecutive integers $\{\text{cand} - 1, \text{cand}, \text{cand} + 1\}$ tested at lines 77--81, at least one integer $c \ge 2$ is even. Since $2 \mid c$ and $p \ge 67 > 64$, $2^{64} \mid c^p$, whence `Big2Adic.powMod2k(c, pu, 64).toU64() == 0 == mLow`. Consequently line 81 evaluates full $L$-bit `c.pow(pu)` in $\Theta(M(L))$ bit operations for all $\pi(\lfloor s/2 \rfloor) - \pi(64) = \Theta(L / \log L)$ primes in $[67, \lfloor s/2 \rfloor]$, yielding $\Theta((L / \log L) M(L)) = \Omega(L^2)$ total bit operations. $\square$
:::

::: {#prp-iroot-newton-linear}
In `BigRootComb.irootApprox(m, r)`, when $h = \lfloor \log_2 r \rfloor + 6$ and $m = 2^{(h-1)r}$ ($r \ge 8$), the base-case loop at lines 38--44 executes $\Theta(r)$ iterations of `approxDivPow`. `[proved]`
:::

::: {.proof}
At entry, $s = m^{1/r} = 2^{h-1} \ge 32 r$ and $x_0 = 2^h = 2s \ge 64 r$. For every iterate $x_t \in (\frac{3}{2}s, 2s]$, $q_t = \lfloor m / x_t^{r-1} \rfloor \le \lfloor s^r / (\frac{3}{2}s)^{r-1} \rfloor = \lfloor s (2/3)^{r-1} \rfloor < s / 4$ for $r \ge 8$, while $x_{t+1} = \lfloor ((r - 1)x_t + q_t)/r \rfloor \ge x_t - \lceil x_t / r \rceil$. Since $\lceil x_t / r \rceil \le \lceil 128 \rceil$ when $2^{\lfloor \log_2 r \rfloor + 6} < 128 r$, each step decreases $x_t$ by at most $128$, requiring at least $(2s - \frac{3}{2}s)/128 = \frac{1}{256} 2^{h-1} \ge \frac{1}{8} r = \Theta(r)$ iterations. Replacing lines 38--44 with binary search on $[2^{h-1}, 2^h)$ performs exactly $h - 1 \le 37$ calls to `fpPow`. $\square$
:::

::: {#prp-jacobi-redundant-gcd}
Deleting `if (!BigGcd.gcd(u, v).isOne()) return 0;` at `BigJacobi.v3:122` preserves the exact input-output relation of `BigJacobi.jacobi(a, n)` for all $(a, n) \in \mathbb{Z} \times \mathbb{N}$ while eliminating one full Half-GCD execution per call. `[proved]`
:::

::: {.proof}
At line 122, $v = n > 1$ is odd and $u = a \bmod n > 0$. Let $g = \gcd(u, v)$; since $v$ is odd, $g \ge 1$ is odd. Every transition in lines 124--157 preserves $\gcd(u, v) = g$ and oddness of $v$: stripping $\operatorname{ctz}(u)$ divides $u$ by a power of $2$ coprime to odd $g$; `guardStepJ` and `hgcd64J` swap $(u, v)$ only when $u$ is odd and subtract $q u$ from $v$ only when $u$ is even (keeping $v - q u$ odd), with $\det(m) \in \{\pm 1\}$ preserving $\gcd(u, v) = g$ and $\min(u, v) \ge 2^s \ge 2$. When $g > 1$, $u \ge g > 1$ whenever $u \ne 0$, so line 130 (`u.isOne()`) never fires; if $\max(\operatorname{bitLen}(u), \operatorname{bitLen}(v)) \le 64$, `jacobi64` terminates at $n_{\text{end}} = g > 1$ and returns $0$ at line 113; otherwise $u$ reaches $0$ with $v = g > 1$, and line 158 returns $0$. $\square$
:::

::: {#prp-fmt-int32-overflow}
`BigFmt.toRadix(x, base)` for $10 \le \text{base} \le 36, \text{base} \ne 16$ overflows 32-bit signed `cap` at `BigFmt.v3:68` if and only if $\operatorname{bitLen}(x) \in [1740263, 3480524]$ ($\bmod\, 2^{32}$ sign bit set on `x.bitLen() * 1234`), trapping first at $\operatorname{bitLen}(x) = \lceil 2^{31} / 1234 \rceil = 1,740,263$. `[proved]`
:::

::: {.proof}
In 32-bit two's-complement `int`, $1740262 \times 1234 = 2,147,483,308 \le 2^{31} - 1$, whereas $1740263 \times 1234 = 2,147,484,542 \equiv -2,147,482,754 \pmod{2^{32}}$, giving `((x.bitLen() * 1234) >> 12) + 2 = -524286 < 0` and raising `!LengthCheckException` in `Array<byte>.new(cap)`. $\square$
:::

::: {#tbl-probes}
| Probe / Witness | Input | Outcome | Status |
| --- | --- | --- | --- |
| `p01` equality | `fromU32(5) == fromU32(5)` | `0` (`false`); `.eq` returns `1` | `checked by execution` |
| `p01` `BigRat` zero | `BigRat(0, 2)` vs `ZERO` | `cmp == 0` (`1`), `eq` (`0`) | `checked by execution` |
| `p01` `perfectPower` | $3 \cdot 2^s$, $s \in \{512, 1024, 2048, 4096\}$ | $882, 2622, 8850, 39020\,\mu\text{s}$ ($4.41\times$ last doubling) | `checked by execution` |
| `p01` `iroot` base | $m = 2^{19r}$, $r \in \{1024, 2048, 4096\}$ | $4930, 7275, 17607\,\mu\text{s}$ | `checked by execution` |
| `p01` mode 1 | `iroot(5, 0x80000000u)` | `!TypeCheckException` at `BigRootComb.v3:58` | `checked by execution` |
| `p01` mode 2 | `ONE.shl(int.min)` | `!StackOverflow` mutual recursion | `checked by execution` |
| `p01` mode 3 vs `p02` | `ONE.shl(1740000)` vs `ONE.shl(1740262)` | $523,793$ chars vs `!LengthCheckException` at `BigFmt.v3:69` | `checked by execution` |

Empirical witnesses recorded in `probe/p01_audit.out` and `probe/p02_fmt_overflow.out`.
:::

___

## Conversation {#sec-conversation}

**PI (2026-11-30 13:38)**

what else does this libary need to make it really excellent?

**Antigravity (2026-11-30 14:01)**

PI, making `virgilbignum` reference-grade requires five concrete layers in priority order: (1) fixing two latent $\Theta(L^2)$ complexity violations, three boundary crashes, one 2× redundant Half-GCD, and value-equality hazards in the existing 1,775-LOC kernel; (2) removing the $2^{21}$-limb multiplication cliff and inner-loop division/allocation overhead in the arithmetic core; (3) separating heuristic pseudoprimality from constructive primality certificates and adding sub-exponential factorization; (4) building the constructive algebraic/analytic rings above $\mathbb{Z}$ and $\mathbb{Q}$ (certified dyadic balls, univariate polynomials and real algebraic numbers, general $p$-adics, and exact linear/lattice algebra); and (5) adding canonical hashing, checked narrowing, IEEE-754/LEB128 codecs, and empirical complexity gates `[interpretive]`. Proofs and reproducible probe traces are committed in [notes.md](file:///home/user1/mega/virgilbignum/lab/2026-11-30/audit-excellence/notes.md), [WORK-excellence.md](file:///home/user1/mega/virgilbignum/lab/WORK-excellence.md), [p01_audit.out](file:///home/user1/mega/virgilbignum/lab/2026-11-30/audit-excellence/probe/p01_audit.out), and [p02_fmt_overflow.out](file:///home/user1/mega/virgilbignum/lab/2026-11-30/audit-excellence/probe/p02_fmt_overflow.out).

**I. Immediate Invariant & Correctness Repairs in Existing `lib/math/`**

These are important because they violate the repository's non-quadratic and soundness invariants on valid inputs today:

- **Quadratic $\Theta(L^2)$ blowup in `BigRootComb.perfectPower` on even non-powers** ([BigRootComb.v3](file:///home/user1/mega/virgilbignum/lib/math/BigRootComb.v3#L66-L87)):
  - Counterexample family: $m_s = 3 \cdot 2^s$ ($s \ge 130$, $L = s + 2$ bits). Because $\operatorname{popcnt}(m_s) = 2 \ne 1$ and $\operatorname{ctz}(m_s) = s \ge 64$, `mLow = cur.toU64() = 0`. For every prime $p \in [67, \lfloor s/2 \rfloor]$, `{cand - 1, cand, cand + 1}` contains at least one even $c \ge 2$, satisfying $c^p \equiv 0 \equiv \text{mLow} \pmod{2^{64}}$. The 2-adic filter at line 80 rejects zero even candidates and runs full $L$-bit `c.pow(pu)` across $\pi(\lfloor s/2 \rfloor) - \pi(64) = \Theta(L / \log L)$ primes, costing $\Theta((L / \log L) M(L)) = \Omega(L^2)$ bit operations `[proved]`.
  - Native x86-64 timings on `perfectPower(3 << s)` ([p01_audit.out](file:///home/user1/mega/virgilbignum/lab/2026-11-30/audit-excellence/probe/p01_audit.out)): 882 μs ($s = 512$), 2,622 μs ($s = 1024$), 8,850 μs ($s = 2048$), and 39,020 μs ($s = 4096$, a 4.41× jump for 2× bits) `[checked by execution]`.
  - Repair: strip $v = \operatorname{ctz}(m)$ first ($m = 2^v u$, $u$ odd). When $v > 0$, any common exponent must divide $v$, restricting prime trials to $p \mid v$ ($\le \lfloor \log_2 L \rfloor$ primes) while testing odd $u$ (where $x^p \equiv u \pmod{2^{64}}$ has a unique odd root); for odd $m$, use Bernstein's (1998, *Math. Comp.* 67:1253–1283) truncated floating-point interval test so full `c.pow(p)` executes at most once overall, in worst-case $O(L (\log L)^{O(1)})$ `[proved]`.
- **Linear-in-$r$ Newton crawl in `BigRootComb.irootApprox`** ([BigRootComb.v3](file:///home/user1/mega/virgilbignum/lib/math/BigRootComb.v3#L37-L45)):
  - In the base case `h <= lr + 6` (where $h \le 38$), line 38 starts undamped 1D Newton at $x_0 = 2^h$. When $h = \lfloor \log_2 r \rfloor + 6$ and $m = 2^{(h-1)r}$, $x_0 = 2s \ge 64 r$ contracts by $(1 - 1/r)$ per step and executes $\Theta(r)$ evaluations of `fpPow` `[proved]`. On $m = 2^{19 r}$, `iroot(m, r)` takes 4,930 μs ($r = 1024$), 7,275 μs ($r = 2048$), and 17,607 μs ($r = 4096$) `[checked by execution]`.
  - Repair: bisect $s \in [2^{h-1}, 2^h)$ in `u64` using exactly $h - 1 \le 37$ calls to `fpPow`, cutting base-case work from $\Theta(r \log r \cdot M(\text{prec}))$ to $O(\log^2 r \cdot M(\text{prec}))$ `[proved]`.
- **Three deterministic runtime traps on valid inputs**:
  1. [BigRootComb.v3](file:///home/user1/mega/virgilbignum/lib/math/BigRootComb.v3#L58): `int.!(r)` throws `!TypeCheckException` for every $r \ge \text{\texttt{0x80000000u}}$ (witness: `iroot(5, 0x80000000u)`) instead of returning `(BigUints.ONE, false)` `[checked by execution]`.
  2. [BigUint.v3](file:///home/user1/mega/virgilbignum/lib/math/BigUint.v3#L219-L229) and [BigInt.v3](file:///home/user1/mega/virgilbignum/lib/math/BigInt.v3#L52-L56): `0 - int.min == int.min < 0` causes infinite mutual recursion between `shl(int.min)` and `shr(int.min)`, trapping with `!StackOverflow` `[checked by execution]`.
  3. [BigFmt.v3](file:///home/user1/mega/virgilbignum/lib/math/BigFmt.v3#L68-L74): `(x.bitLen() * 1234) >> 12` overflows signed 32-bit `int` at exact threshold $\operatorname{bitLen}(x) = \lceil 2^{31}/1234 \rceil = 1,740,263$ (~54,384 limbs, well inside the $2^{21}$-limb NTT range) `[proved]`; separating witnesses `ONE.shl(1740000).toString()` (523,793 digits) vs `ONE.shl(1740262).toString()` (`!LengthCheckException` at line 69) confirm the exact boundary ([p02_fmt_overflow.out](file:///home/user1/mega/virgilbignum/lab/2026-11-30/audit-excellence/probe/p02_fmt_overflow.out)) `[checked by execution]`.
- **Redundant 2× Half-GCD in `BigJacobi.jacobi`** ([BigJacobi.v3](file:///home/user1/mega/virgilbignum/lib/math/BigJacobi.v3#L122)):
  - Line 122 runs a full `BigGcd.gcd(u, v)` prior to `hgcdJ`. Because `guardStepJ` and `hgcd64J` preserve $\gcd(u, v) = g$ and oddness of $v$ on every transition, any odd $g > 1$ already reaches line 158 with $v = g > 1$ and returns `0`; deleting line 122 halves Jacobi and Kronecker work identically `[proved]`. (Also note [BigGcd.v3](file:///home/user1/mega/virgilbignum/lib/math/BigGcd.v3#L4) documents Möller 2008 Half-GCD as `O(M(L))`, whereas $T(L) = 2T(L/2) + O(M(L))$ is $\Theta(M(L) \log L)$ under quasi-linear $M(L)$ `[proved]`.)
- **Raw `#unboxed` constructors & Virgil `==` trap** ([BigUint.v3](file:///home/user1/mega/virgilbignum/lib/math/BigUint.v3#L5), [BigRatCrt.v3](file:///home/user1/mega/virgilbignum/lib/math/BigRatCrt.v3#L5-L21)):
  - Built-in `==` compares `Array<u32>` reference identity (`BigUints.fromU32(5u) == BigUints.fromU32(5u)` is `false`), and unnormalized `BigRat(BigInts.ZERO, BigUints.TWO)` gives `cmp(ZERO) == 0` while `eq(ZERO) == false` `[checked by execution]`.

**II. Completing the Sub-Quadratic Arithmetic Kernel**

- **Removing the $2^{21}$-limb multiplication ceiling**: [BigDivMod.v3](file:///home/user1/mega/virgilbignum/lib/math/BigDivMod.v3#L75) reverts from 3-prime $u32$ NTT to $O(L^{\log_2 3})$ Karatsuba for `wa + wb > 2^21` `[proved]`. Adding **Schönhage–Strassen (1971)** negacyclic Fermat-ring FFT in $\mathbb{Z}/(2^{2^k}+1)\mathbb{Z}$ (pure shifts/adds, zero prime-table 2-adicity limit) guarantees unconditional $O(L \log L \log \log L)$ multiplication for all limb lengths `[proved]`.
- **Division-free NTT, Toom-3, scratch-arena Karatsuba, and unbalanced slicing**:
  - [BigNtt.v3](file:///home/user1/mega/virgilbignum/lib/math/BigNtt.v3#L39-L42) executes two 64-bit hardware `% m` divisions per butterfly and recomputes twiddle powers via `powMod`; 32-bit Montgomery / Harvey (2014, *J. Symb. Comput.* 60:113–119) lazy-$4P$ butterflies with cached root tables eliminate all inner-loop divisions `[sketched]`.
  - Adding Bodrato (2007) optimal Toom-3 for 24–96 limbs, a single preallocated scratch slice for Karatsuba (currently ~8 heap allocations per recursive call), and overlap-add block convolution $\lceil W_a / W_b \rceil M(W_b) = O(W_a \log W_b)$ when $W_a \ge 2 W_b$ (reusing the forward transform of $b$) eliminates mid-size and unbalanced overhead `[sketched]`.
- **Short/middle products, quotient-sized division, and checked exact division**:
  - Mulders (2000) `mulLow`/`mulHigh` and Hanrot–Quercia–Zimmermann (2004) `mulMid` cut constant factors by ~35%–50% across `Big2Adic.mulMod2k`, `inv2Adic`, `divExact`, `BigMont.redc`, and `BigMod.new` `[sketched]`.
  - In [BigDivMod.v3](file:///home/user1/mega/virgilbignum/lib/math/BigDivMod.v3#L142), `a.divRem(d)` with $\Delta = \operatorname{bitLen}(a) - \operatorname{bitLen}(d) = 32$ and $\operatorname{bitLen}(d) = 10^5$ currently computes a full $10^5$-bit reciprocal; truncated $(\Delta + O(1))$-bit Cook–Newton / Burnikel–Ziegler (1998) reduces quotient computation `a.div(d)` to $O(M(\Delta) + \operatorname{wordLen}(d))$ `[proved]`.
  - `Big2Adic.divExact(a, d)` ([Big2Adic.v3](file:///home/user1/mega/virgilbignum/lib/math/Big2Adic.v3#L88)) silently wraps modulo $2^{kq}$ when $d \nmid a$; add `divExactChecked(a, d) -> (bool, BigUint)` verifying $q \cdot d = a$ `[proved]`.
- **Unified CIOS Montgomery & Pippenger multi-exponentiation**:
  - `BigPrime` ([BigPrime.v3](file:///home/user1/mega/virgilbignum/lib/math/BigPrime.v3#L114-L129)) uses Cook–Newton `BigMod` even though every modulus $n > 2$ there is odd; `BigMont` lacks windowed exponentiation; and `multiPowMod` ([BigPrime.v3](file:///home/user1/mega/virgilbignum/lib/math/BigPrime.v3#L51-L56)) drops to 1-bit interleaving for $m \ge 3$ bases instead of Straus–Pippenger $2^w$-ary windowing `[proved]`. Adding zero-allocation `remU32`/`remU64` with packed $\gcd(n \bmod P_{53}, P_{53})$ ($P_{53} = \prod_{3 \le p \le 53} p = \text{\texttt{0xE221F97C30E94E1DuL}} < 2^{64}$) replaces 16 quotient array allocations per `isPrime` call with a single limb scan `[proved]`.

**III. Certified Primality & Sub-Exponential Factorization**

Conflating heuristic pseudoprimality with primality violates constructive soundness:

- **Primality certificates alongside BPSW**: `BigPrime.isPrime` ([BigPrime.v3](file:///home/user1/mega/virgilbignum/lib/math/BigPrime.v3#L108)) implements Baillie–PSW, which is exhaustively proved deterministic below $2^{64}$ (Feitsma–Galway 2010) `[proved]`, while infinitely many composite BPSW pseudoprimes above $2^{64}$ exist `[conjectured]` (Pomerance 1984). Rename heuristic BPSW to `isBpswPrime` and add **Brillhart–Lehmer–Selfridge (1975) $N \mp 1$ / Pratt (1975) / Atkin–Morain (1993) ECPP certificates** (`PrimeCert`) with deterministic polynomial-time checker `verifyPrimeCert(n, cert) -> bool` `[sketched]`.
- **Factorization suite (`BigFactor`) & multiplicative functions**:
  - Implement Brent (1980) Pollard $\rho$ with Montgomery batched GCD, Pollard $p - 1$ / Williams $p + 1$ with NTT Stage-2 multipoint evaluation, projective Montgomery-$xz$ **Lenstra ECM** (Lenstra 1987; Suyama 1985), and **Self-Initializing Quadratic Sieve (SIQS)** `[sketched]`.
  - Build canonical certified `factor(n)`, Euler $\varphi(n)$, Carmichael $\lambda(n)$, Möbius $\mu(n)$, multiplicative order $\operatorname{ord}_n(a)$, primitive roots, Adleman–Manders–Miller $r$-th modular roots, Goetgheluck (1987) prime-sieve `binomial(n, k)` (avoiding the $\Theta(\log k)$ intermediate bit-bloat of `prodRange / factorial` in [BigRootComb.v3](file:///home/user1/mega/virgilbignum/lib/math/BigRootComb.v3#L121)), and Rabin–Shallit (1986) constructive Lagrange four-squares decomposition $n = \sum_{i=1}^4 x_i^2$ `[sketched]`.

**IV. Constructive Higher Rings for Finitist Foundations**

To serve as the computational engine for finitist mathematics and formal verification, four higher modules sit directly on the existing sub-quadratic primitives:

- **Certified dyadic floats & ball arithmetic (`BigDyadic`, `BigBall`)**: promote [BigRootComb.v3](file:///home/user1/mega/virgilbignum/lib/math/BigRootComb.v3#L5)'s private `FpMant` into IEEE-style directed-rounding dyadic floats $m \cdot 2^e$ and Johansson (2017, *IEEE Trans. Comput.* 66:1281–1294) Arb midpoint-radius balls $[m \cdot 2^e \pm r \cdot 2^{e_r}]$, paired with Brent (1976) / Haible–Papanikolaou (1998) binary-splitting + bit-bursting evaluation of $\pi, \ln 2, \exp, \log, \sin, \cos, \arctan$ in $O(M(P) \log^2 P)$ with proved finite error bounds at $P$-bit precision `[sketched]`.
- **Univariate polynomials & real algebraic numbers (`BigPoly`, `BigAlg`)**: Kronecker substitution (Schönhage 1982) reduces $\mathbb{Z}[x]$ and $(\mathbb{Z}/m\mathbb{Z})[x]$ multiplication directly to `BigUint.mul`, enabling Newton reciprocal division, sub-quadratic Half-GCD and Cantor–Zassenhaus factorization over $\mathbb{F}_p[x]$, subresultants, Collins–Akritas real root isolation into disjoint `BigRat` intervals, and exact real algebraic numbers `(minPoly, lo, hi)` deciding real-closed-field arithmetic without floating-point heuristics `[sketched]`.
- **Complete 2-adic & general $p$-adic profinite arithmetic (`BigPAdic`)**: extend [Big2Adic.v3](file:///home/user1/mega/virgilbignum/lib/math/Big2Adic.v3) with even-index `root2Adic`, arbitrary-exponent `powMod2k(base, exp: BigUint, k)`, and binary-splitting 2-adic `log2Adic` / `exp2Adic`, which give an explicit constructive isomorphism $1 + 4\mathbb{Z}_2 \xrightarrow{\sim} 4\mathbb{Z}_2$ solving 2-adic discrete logarithms `dlog2Adic` in $O(M(k) \log k)$ `[proved]`; generalize Hensel root/inverse lifting and Teichmüller lifts to arbitrary $p^k$ `[sketched]`.
- **Exact linear & lattice algebra (`BigMat`, `BigLattice`)**: combine existing `BigCrt.crtCoprime` and `BigGcd.reconstructRat` into multi-modular determinants and Dixon (1982) $p$-adic exact linear system solving $Ax = b$ over $\mathbb{Z}/\mathbb{Q}$, Hermite and Smith Normal Forms (deciding linear Diophantine systems and finitely generated abelian groups), and exact-rational Lenstra–Lenstra–Lovász (1982) lattice basis reduction `[sketched]`.

**V. Virgil Stdlib Ergonomics, Codecs, & Verification Discipline**

- **Hashing, narrowing, IEEE-754 interop, and binary serialization**:
  - Add canonical representation-invariant `hash() -> int` on `BigUint`, `BigInt`, and `BigRat` (`a.eq(b) ==> a.hash() == b.hash()`) so `HashMap` in `lib/util/Map.v3` works safely `[sketched]`.
  - Add checked narrowing (`tryToU32`, `tryToU64`, `tryToI32`, `tryToI64`), exact round-to-nearest-even `toDouble`/`toFloat`, exact `BigRats.fromDouble` (every finite `double` is an exact dyadic rational), signed minimal two's-complement byte serialization (`toTwosCompBytesLE/BE`), ULEB128/SLEB128 codecs, $O(L)$ bit-slicing formatters for radices $2, 4, 8, 32$, and an optional `StringBuilder` `%q` bridge keeping core `lib/math/*.v3` zero-dependency `[sketched]`.
- **Empirical complexity gates & forced-threshold differential fuzzing**:
  - Extend [test.sh](file:///home/user1/mega/virgilbignum/test/bigint/test.sh) with automated $T(2L)/T(L)$ empirical doubling-ratio assertions on adversarial inputs (such as $3 \cdot 2^s$, Fibonacci pairs, high-2-icity primes, and unbalanced operands) plus differential fuzzing across `v3i`, `x86-64`, and `jvm` with lowered Karatsuba/NTT/HGCD crossovers (`N = 2, 4, 8`) to stress carry/borrow seams `[sketched]`.

::: {.callout-note}
## Open
- Prioritize immediate defect-fix patch on `lib/math/` (`perfectPower`, `irootApprox`, `iroot` cast, `int.min` shifts, `BigFmt` `cap`, `BigJacobi` 2× GCD, `BigRat.eq`) versus designing `BigFactor` / `BigDyadic` / `BigPoly` first.
- Decide whether constant-time side-channel-resistant modular arithmetic (`ConstMont`) is in scope alongside canonical variable-time algebraic `BigUint`.
:::

::: {.callout-note}
## Log
- Initialized baseline audit study at commit `dadf6d88d74202714fe6404e88ece82742c0440e`.
:::
