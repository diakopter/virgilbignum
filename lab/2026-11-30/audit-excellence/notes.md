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

## Sub-Quadratic Arithmetic Kernel, Codecs, and Verification Architecture {#sec-kernel}

`lib/math/*.v3` (14 modules, 2,567 LOC) and `test/bigint/*.v3` (8 modules, 895 LOC, every file $< 246$ lines) realize an unconditional sub-quadratic integer, rational, 2-adic, modular, and IEEE-754/LEB128-interoperable kernel verified across `v3i`, `v3i -ra`, `x86-64`, and `jvm` (`probe/p10_handoff.out`, `probe/p11_final_suite.out`).

::: {#thm-fermat-fft}
In `BigFft`, for operands of word lengths $W_a, W_b \ge 1$ with parameters $K = 2^k$, $K_0 = 2^{k-1}$, chunk word-width $c_w = \lceil \max(W_a, W_b) / K_0 \rceil$, and $M = \theta K_0 \ge 64 c_w + k$, cyclic convolution in $\mathbb{Z}/(2^M + 1)\mathbb{Z}$ with root $\omega = 2^\theta$ recovers $a \cdot b$ exactly in $O(L \log L \log \log L)$ bit operations without limb-count bounds, and `reduceFermat` normalizes every $x \in [0, 2^{2M}]$ into $[0, 2^M]$ in one subtraction. `[proved]`
:::

::: {.proof}
Each operand packs into at most $K_0$ chunks in $[0, 2^{32 c_w})$, so $\deg(a) + \deg(b) \le 2 K_0 - 2 = K - 2 < K$, eliminating cyclic wraparound modulo $x^K - 1$. Every convolution coefficient satisfies $0 \le c_j \le K_0 (2^{32 c_w} - 1)^2 < 2^{64 c_w + k - 1} < 2^M$. Since $2^M \equiv -1 \pmod{2^M + 1}$ and $M = \theta K_0$, $\omega^{K/2} = 2^M \equiv -1$, making $\omega = 2^\theta$ a principal $K$-th root of unity whose powers act by cyclic shifts. For $x = \text{hi} \cdot 2^M + \text{lo} \le 2^{2M}$ with $0 \le \text{lo} < 2^M$ and $0 \le \text{hi} \le 2^M$, either $\text{lo} \ge \text{hi}$ giving $\text{lo} - \text{hi} \in [0, 2^M - 1]$, or $1 \le \text{hi} - \text{lo} \le 2^M$ giving $(2^M + 1) - (\text{hi} - \text{lo}) \in [1, 2^M]$. Choosing $K_0 = \Theta(\sqrt{L})$ yields $K \cdot M = O(L)$ and recurrence $T(L) = 2^k T(O(L / 2^k)) + O(L \log L) = O(L \log L \log \log L)$. $\square$
:::

::: {#thm-divscaled-exact}
In `BigDivMod.divScaled(a, d, needRem)`, for $\Delta = \operatorname{bitLen}(a) - \operatorname{bitLen}(d) > 30$ and $\operatorname{bitLen}(d) > \Delta + 68$ with $\text{sh} = \operatorname{bitLen}(d) - (\Delta + 34)$, $d_0 = \lfloor d / 2^{\text{sh}} \rfloor$, $d_1 = d_0 + 1$, and $(\hat{q}, r_{\text{top}}) = \operatorname{divRem}(\lfloor a / 2^{\text{sh}} \rfloor, d_1)$, the true quotient $q = \lfloor a / d \rfloor$ satisfies $0 \le q - \hat{q} \le 1$, and if $r_{\text{top}} + \hat{q} + 1 \le d_0$ then $q = \hat{q}$ in $O(M(\Delta))$ bit operations without forming $\hat{q} \cdot d$. `[proved]`
:::

::: {.proof}
Since $d < d_1 2^{\text{sh}}$ and $a_{\text{top}} 2^{\text{sh}} \le a$, $\hat{q} d \le \hat{q} d_1 2^{\text{sh}} \le a$, so $\hat{q} \le q$. Because $q < 2^{\Delta + 1}$ and $d_1 > 2^{\Delta + 33}$, $\frac{a}{d} - \frac{a_{\text{top}}}{d_1} < \frac{q + 1}{d_1} + \frac{1}{d_0} < 2^{-31} < 1$, whence $q - \hat{q} \in \{0, 1\}$. Moreover, $a - \hat{q} d < (a_{\text{top}} + 1) 2^{\text{sh}} - \hat{q} d_0 2^{\text{sh}} = (r_{\text{top}} + \hat{q} + 1) 2^{\text{sh}}$; thus $r_{\text{top}} + \hat{q} + 1 \le d_0$ implies $a - \hat{q} d < d_0 2^{\text{sh}} \le d$, proving $q = \hat{q}$. $\square$
:::

::: {#thm-iroot-monotone-fp}
In `BigRootComb`, for $1 \le r < \operatorname{bitLen}(m)$ and $\text{prec} \ge 64$, `fpPow(c, r, prec)` satisfies $0 \le c^r - \text{mant} \cdot 2^{\text{exp2}} < 6 r c^r 2^{-\text{prec}}$; consequently `irootApprox` returns $\hat{s} \in \{\lfloor m^{1/r} \rfloor - 1, \dots, \lfloor m^{1/r} \rfloor + 2\}$ in $O(\log r)$ operations when $h \le 2$, $O(\log^2 r \cdot M(\text{prec}))$ operations when $3 \le h \le \lfloor \log_2 r \rfloor + 6$, and $O(M(\operatorname{bitLen}(m) / r))$ overall, while `exactPowEq` has zero false negatives when $c^r = \text{cur}$. `[proved]`
:::

::: {.proof}
Each of the at most $2 \lfloor \log_2 r \rfloor + 1$ `fpNorm` truncations multiplies the exact product by $(1 - \delta_j)$ with $0 \le \delta_j < 2^{1 - \text{prec}}$, yielding cumulative relative underestimate $< 3 r \cdot 2^{1 - \text{prec}} = 6 r \cdot 2^{-\text{prec}}$ and shift residual $\lfloor c^r / 2^{\text{exp2}} \rfloor - \text{mant} < 12 r$ whenever $6 r \le 2^{\text{prec} - 1}$. For $3 \le h \le \lfloor \log_2 r \rfloor + 6$ with $\text{prec} = h + \lfloor \log_2 r \rfloor + 20$, `fpLe` is identically `true` on $[2^{h-1}, s]$ and identically `false` on $[s + 2, 2^h - 1]$ (since $(s + 2)^r > m(1 + 2^{1 - h})$ exceeds the $< 2^{-h - 17}$ truncation error), so `fpLe` is globally monotone non-increasing on $[2^{h-1}, 2^h - 1]$ and binary search terminates in $h - 1 \le 36$ probes with $\hat{s} \in \{s, s + 1\}$. For $h \le 2$, the same error bound holds at $\text{prec} = 64$ on $c = 3$ and exact bit-length comparison `int.!(r) < mb` decides $2^r \le m$ in $O(1)$. $\square$
:::

::: {#prp-jacobi-single-hgcd}
`BigJacobi.jacobi(a, n)` preserves $\gcd(u, v) = g$ and oddness of $v$ across all `hgcdJ`, `hgcd64J`, and Euclidean transitions without a preliminary `BigGcd.gcd` call, terminating at $v = g$ and returning $0$ whenever $g > 1$. `[proved]`
:::

::: {.proof}
Whenever $n > 1$ is odd, $g = \gcd(a \bmod n, n)$ is odd. Removing powers of $2$ from $u$ preserves $\gcd(u, v) = g$; `guardStepJ` and `hgcd64J` swap $(u, v)$ only when $u$ is odd and reduce $v \leftarrow v - q u$ only when $u$ is even, maintaining $v$ odd and $\det(m) \in \{\pm 1\}$. If $g > 1$, $u \ge g > 1$ for all $u \ne 0$, so `u.isOne()` never triggers and termination at $u = 0$ leaves $v = g > 1$, returning $0$. $\square$
:::

::: {#tbl-verification}
| Benchmark / Check | Baseline (`p01`/`p02`) | Upgraded Kernel (`p05`/`p06`) | Status |
| --- | --- | --- | --- |
| `iroot(5, 0x80000000u)` | `!TypeCheckException` | `(1, false)` | `checked by execution` |
| `ONE.shl(int.min)` / `NEG_ONE.shl(int.min)` | `!StackOverflow` | `0` / `-1` | `checked by execution` |
| `ONE.shl(1740262).toString()` | `!LengthCheckException` | $523,872$ digits in $1.54\,\text{s}$ | `checked by execution` |
| `BigRat(0, 2).eq(ZERO)` & `hash` | `false` | `true` | `checked by execution` |
| `perfectPower(3 << 4096)` | $39,020\,\mu\text{s}$ ($\Theta(L^2)$) | $1\,\mu\text{s}$ ($1\,\mu\text{s}$ at $s = 16384$) | `checked by execution` |
| `perfectPower((3 << s) + 1)`, $s = 512..16384$ | $\Theta(L^2)$ (`h <= 2` `3.pow(p)`) | $278, 607, 1212, 2557, 7665, 17274\,\mu\text{s}$ ($2.25\times$ at $16384$) | `checked by execution` |
| `BigNtt.mul` vs `BigFft.mul` ($2048 \times 2048$w) | `% m` inner loop / $2^{21}$w cap | $3,000\,\mu\text{s}$ vs $20,848\,\mu\text{s}$ (bit-exact match) | `checked by execution` |
| Unbalanced `8192w * 128w` (`mulUnbalanced`) | full $8320$w transform | $6,490\,\mu\text{s}$ (matches `BigFft`) | `checked by execution` |
| `divOnly` ($4112$w by $4096$w, $\Delta = 16$w) | full $4096$w Newton reciprocal | $24\,\mu\text{s}$ | `checked by execution` |
| Cross-backend `test.sh` + `DivZeroCheck` | 16/16 suites, 8/8 traps | 17/17 suites (`v3i`, `v3i -ra`, `x86-64`, `jvm`), 10/10 traps | `checked by execution` |

Empirical measurements committed in `probe/p01_audit.out`, `probe/p02_fmt_overflow.out`, `probe/p04_verify_1_2.out`, `probe/p05_verify_1_2.out`, `probe/p06_full_suite.out`, `probe/p07_layer5.out`, `probe/p08_crossover.out`, `probe/p10_handoff.out`, and `probe/p11_final_suite.out`.
:::

::: {#prp-ieee754-exact}
`BigCodec.intToIeeeBits` and `BigCodec.ratToIeeeBits` compute the exact IEEE-754 round-to-nearest-ties-to-even binary32 and binary64 representations for all inputs in $\mathbb{Z}$ and $\mathbb{Q}$, including subnormal halfway ties, carry from $(2^{p-1} - 1) 2^{e_{\min} - (p-1)}$ into $2^{e_{\min}}$, and overflow ties at $2^{e_{\max} + 1} - 2^{e_{\max} + 1 - p}$; conversely, `ratFromDouble` and `ratFromFloat` produce lowest-terms fractions without greatest-common-divisor reduction. `[proved]`
:::

::: {.proof}
For integers with $b = \operatorname{bitLen}(|x|) > p$ and $\text{sh} = b - p$, a nonzero bit exists strictly below bit $\text{sh} - 1$ iff $\operatorname{ctz}(|x|) < \text{sh} - 1$, giving exact guard and sticky bits without allocation; unbounded-exponent rounding followed by comparison $b - 1 > \text{bias}$ rounds ties at $2^{\text{bias} + 1} - 2^{\text{bias} + 1 - p}$ to $\pm\infty$. For nonzero non-integer rationals $|r| = P / Q$, comparing shifted $P$ and $Q$ locates $e = \lfloor \log_2(P/Q) \rfloor \in \{\hat{e} - 1, \hat{e}\}$ exactly; setting $\text{ulpExp} = \max(e - (p - 1), 1 - \text{bias} - (p - 1))$ scales $P / Q$ into integer quotient $\text{quo}$ and exact remainder $\text{rem}$, where comparing $2 \cdot \text{rem}$ with the scaled denominator decides ties to even. In the subnormal range $e < 1 - \text{bias}$, carry to $\text{quo} = 2^{p-1}$ sets bit $p - 1$ (biased exponent $1$, fraction $0$), which equals $2^{1 - \text{bias}}$. Conversely, stripping $\operatorname{ctz}(m)$ from any nonzero IEEE significand $m$ leaves $m_{\text{odd}}$ odd; when $e_2 < 0$, $\gcd(m_{\text{odd}}, 2^{-e_2}) = 1$. $\square$
:::

::: {#prp-leb128-twos-linear}
`BigCodec` encodes and decodes minimal non-empty signed two's-complement byte arrays, ULEB128, and SLEB128 in $\Theta(L)$ bit operations. `[proved]`
:::

::: {.proof}
Direct 7-bit window extraction `bits7At(u, 7 * i)` and scatter into pre-sized limb arrays touch each limb and output byte $O(1)$ times with zero multi-limb shifts, and negative values use the exact identity $-m = \sim(m - 1)$ on $u = m - 1 \ge 0$, yielding minimal byte count $(\operatorname{bitLen}(u) \gg 3) + 1$ for two's complement and $(\operatorname{bitLen}(u) + 7) / 7$ for SLEB128. $\square$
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

**PI (2026-11-30 15:52)**

start with 1 & 2

**Antigravity (2026-11-30 16:10)**

Implemented the division-free Montgomery 3-prime NTT with overlap-add unbalanced convolution ([BigNtt.v3](file:///home/user1/mega/virgilbignum/lib/math/BigNtt.v3)), the unbounded Schönhage–Strassen Fermat-ring FFT ([BigFft.v3](file:///home/user1/mega/virgilbignum/lib/math/BigFft.v3)), and the 6-tier multiplication cascade with zero-recursive-allocation Karatsuba, Bodrato Toom-3, and Mulders short/middle products ([BigMul.v3](file:///home/user1/mega/virgilbignum/lib/math/BigMul.v3)), along with all Phase 1 boundary, equality, hash, and perfect-power fixes. Next, I will wire Mulders short products, checked exact division, CIOS Montgomery reduction, and quotient-sized division into [BigDivMod.v3](file:///home/user1/mega/virgilbignum/lib/math/BigDivMod.v3) and [Big2Adic.v3](file:///home/user1/mega/virgilbignum/lib/math/Big2Adic.v3).

**Antigravity (2026-11-30 16:13)**

Wired Mulders short products, checked exact division (`divExactChecked`), Carmichael-reduced `powMod2kBig`, word-level CIOS Montgomery reduction (`BigMont`), and $O(M(\Delta))$ truncated divisor-scaling division into [BigDivMod.v3](file:///home/user1/mega/virgilbignum/lib/math/BigDivMod.v3) and [Big2Adic.v3](file:///home/user1/mega/virgilbignum/lib/math/Big2Adic.v3). Next, I will upgrade [BigPrime.v3](file:///home/user1/mega/virgilbignum/lib/math/BigPrime.v3) with adaptive sliding-window exponentiation, Straus–Pippenger bucket multi-exponentiation, zero-allocation 4-word prime pre-sieving up to 97, and Montgomery-space Baillie–PSW and Cipolla routines.

**Antigravity (2026-11-30 16:17)**

Upgraded [BigPrime.v3](file:///home/user1/mega/virgilbignum/lib/math/BigPrime.v3) with closure-factored adaptive sliding-window exponentiation, Straus–Pippenger $2^w$-ary bucket multi-exponentiation, zero-allocation 4-word `remU32` prime pre-sieving up to 97, and pure Montgomery-space Baillie–PSW and Cipolla square roots, keeping every module at or below ~250 lines. Next, I will expand the permanent regression tests, commit the kernel changes for probe reproducibility, and run empirical verification probes and the full cross-backend test suite.

**Antigravity (2026-11-30 16:26)**

Verified all 17 test suites and 10 divide-by-zero checks across v3i, v3i -ra, x86-64, and JVM, and confirmed quasi-linear empirical scaling across all probes; recording final derivations and probe logs before reporting.

**Antigravity (2026-11-30 16:28)**

PI, Layers I and II are implemented, verified across `v3i`, `v3i -ra`, native `x86-64`, `jvm`, and `FullVirgilLib` (17/17 test suites, 10/10 divide-by-zero traps), and committed with every `.v3` file in `lib/math/` and `test/bigint/` at or below 250 lines `[checked by execution]`. Derivations and probe traces are recorded in [notes.md](file:///home/user1/mega/virgilbignum/lab/2026-11-30/audit-excellence/notes.md), [WORK-excellence.md](file:///home/user1/mega/virgilbignum/lab/WORK-excellence.md), [p04_verify_1_2.out](file:///home/user1/mega/virgilbignum/lab/2026-11-30/audit-excellence/probe/p04_verify_1_2.out), [p05_verify_1_2.out](file:///home/user1/mega/virgilbignum/lab/2026-11-30/audit-excellence/probe/p05_verify_1_2.out), and [p06_full_suite.out](file:///home/user1/mega/virgilbignum/lab/2026-11-30/audit-excellence/probe/p06_full_suite.out).

**I. Invariant & Correctness Repairs Delivered**

- **Three super-quadratic bottlenecks eliminated in [BigRootComb.v3](file:///home/user1/mega/virgilbignum/lib/math/BigRootComb.v3#L15-L135)**:
  1. *Even-valuation peeling + Bernstein quadrupling-precision filter*: `perfectPower(m)` strips $v = \operatorname{ctz}(m)$ ($m = 2^v u$, $u$ odd), restricts prime trials to prime divisors $p \mid v$ when $v > 0$, peels $p = 2$ via `isqrt`, and gates full `c.pow(p)` behind paired 2-adic `powMod2k` and truncated-mantissa `fpMatch` bounds (`0 <= cur.shr(exp2) - mant <= 12 * r`) `[proved]`. On $3 \cdot 2^{4096}$, runtime dropped from 39,020 μs to 1 μs (`0`–`1` μs through $s = 16,384$) `[checked by execution]`.
  2. *Monotone `u64` bisection for `3 <= h <= lr + 6`*: replacing undamped Newton from $2^h$ with $h - 1 \le 36$ probes of `fpLe(fpPow(mid, r, prec), m)` guarantees $\hat{s} \in \{s, s + 1\}$ in $O(\log^2 r \cdot M(\text{prec}))$ instead of $\Theta(r)$ iterations `[proved]`.
  3. *Third hidden $\Theta(L^2)$ bottleneck uncovered by `p04` in `h <= 2`*: for all primes $p \in (L/2, L]$ ($\Theta(L / \log L)$ primes), baseline `irootApprox` evaluated exact $1.585 L$-bit `3.pow(p)` and `2.pow(p)`, causing `perfectPower((3 << 8192) + 1)` to jump 8.6× to 132,272 μs ([p04_verify_1_2.out](file:///home/user1/mega/virgilbignum/lab/2026-11-30/audit-excellence/probe/p04_verify_1_2.out)); replacing that branch with `fpLe(fpPow(3, r, 64), m)` and `int.!(r) < mb` reduces it to $O(\log r)$ `[proved]`, cutting `perfectPower((3 << s) + 1)` to 278, 607, 1,212, 2,557, 7,665, and 17,274 μs for $s = 512, 1024, 2048, 4096, 8192, 16384$ (2.25× doubling ratio at 16,384 bits, [p05_verify_1_2.out](file:///home/user1/mega/virgilbignum/lab/2026-11-30/audit-excellence/probe/p05_verify_1_2.out)) `[checked by execution]`.
- **All three boundary crashes fixed**:
  - `BigRootComb.iroot` ([BigRootComb.v3](file:///home/user1/mega/virgilbignum/lib/math/BigRootComb.v3#L88)): `u64.!(r) >= u64.!(m.bitLen())` handles all $r \ge \text{\texttt{0x80000000u}}$ cleanly `[checked by execution]`.
  - `BigUint`/`BigInt` `int.min` shifts ([BigUint.v3](file:///home/user1/mega/virgilbignum/lib/math/BigUint.v3#L221-L244), [BigInt.v3](file:///home/user1/mega/virgilbignum/lib/math/BigInt.v3#L51-L65)): unsigned magnitude dispatch via `u32.view(0 - s)` eliminates mutual recursion (`ONE.shl(int.min) == 0`, `NEG_ONE.shl(int.min) == -1`, `ZERO.shr(int.min) == 0`) `[checked by execution]`.
  - `BigFmt` 64-bit capacity & power-of-two radices ([BigFmt.v3](file:///home/user1/mega/virgilbignum/lib/math/BigFmt.v3#L71-L81)): 64-bit `cap` scaling formats `ONE.shl(1740262)` into all 523,872 decimal digits in 1.54 s (`p05`), and unified `renderPow2`/`parsePow2` handles radices $\{2, 4, 8, 16, 32\}$ in $O(L)$ `[checked by execution]`.
- **Single-HGCD Jacobi & representation-invariant equality/hashing**:
  - Deleting the duplicate `BigGcd.gcd` pre-check in [BigJacobi.v3](file:///home/user1/mega/virgilbignum/lib/math/BigJacobi.v3#L117-L157) halves Jacobi/Kronecker Half-GCD work identically `[proved]`.
  - [BigRatCrt.v3](file:///home/user1/mega/virgilbignum/lib/math/BigRatCrt.v3#L16-L36), [BigUint.v3](file:///home/user1/mega/virgilbignum/lib/math/BigUint.v3#L40-L44), and [BigInt.v3](file:///home/user1/mega/virgilbignum/lib/math/BigInt.v3#L30) enforce `a.eq(b) <==> a.cmp(b) == 0` and canonical `hash()` across unnormalized zeros, trailing zero limbs, `-0`, and unreduced fractions, and `crtCoprime` rejects zero moduli cleanly `[checked by execution]`.

**II. Sub-Quadratic Arithmetic Kernel Upgrades Delivered**

- **Unbounded Schönhage–Strassen Fermat-ring FFT ([BigFft.v3](file:///home/user1/mega/virgilbignum/lib/math/BigFft.v3#L1-L95))**: word-aligned cyclic convolution over $\mathbb{Z}/(2^M + 1)\mathbb{Z}$ with one-step `reduceFermat` and pure bit-shift roots of unity removes the $2^{21}$-limb ceiling and establishes unconditional $O(L \log L \log \log L)$ multiplication for all limb lengths `[proved]`.
- **Division-free Montgomery NTT & overlap-add convolution ([BigNtt.v3](file:///home/user1/mega/virgilbignum/lib/math/BigNtt.v3#L1-L156))**: 32-bit Montgomery butterflies and stage-cached twiddle vectors eliminate every `%` division from input loading, butterflies, pointwise products, and inverse scaling (`2048 × 2048`-limb product in 3.0 ms), while `mulUnbalanced` reuses the forward transform of the shorter operand in $O(W_a \log W_b)$ (`8192 × 128`-limb product in 6.5 ms, matching `BigFft` bit-for-bit) `[checked by execution]`.
- **6-tier multiplication cascade, Toom-3, scratch Karatsuba, & Mulders products ([BigMul.v3](file:///home/user1/mega/virgilbignum/lib/math/BigMul.v3#L1-L189))**: cascades schoolbook ($\le 12$), zero-recursive-allocation scratch Karatsuba ($13..35$), Bodrato (2007) 5-point Toom-3 ($36..95$ with exact $O(L)$ Hensel `divExact3` via $\text{\texttt{0xAAAAAAABu}}$), unbalanced slicing, `BigNtt`, and `BigFft`, plus Mulders (2000) exact `mulLow` and `mulMid` (verified in [BigKernelTest.v3](file:///home/user1/mega/virgilbignum/test/bigint/BigKernelTest.v3)) `[checked by execution]`.
- **Quotient-sized division & checked exact division ([BigDivMod.v3](file:///home/user1/mega/virgilbignum/lib/math/BigDivMod.v3#L93-L123), [Big2Adic.v3](file:///home/user1/mega/virgilbignum/lib/math/Big2Adic.v3#L105-L122))**: truncated $(\Delta + 34)$-bit divisor scaling computes `a.div(d)` in $O(M(\Delta))$ whenever $r_{\text{top}} + \hat{q} + 1 \le d_0$ `[proved]`, dividing a 4,112-limb dividend by a 4,096-limb divisor in 24 μs (`p05`) `[checked by execution]`; [Big2Adic.v3](file:///home/user1/mega/virgilbignum/lib/math/Big2Adic.v3) adds `divExactChecked`, Mulders-backed `mulMod2k`, and Carmichael-reduced `powMod2kBig` `[checked by execution]`.
- **CIOS Montgomery, adaptive sliding-window, Pippenger multi-exponentiation, & packed pre-sieve ([Big2Adic.v3](file:///home/user1/mega/virgilbignum/lib/math/Big2Adic.v3#L125-L219), [BigPrime.v3](file:///home/user1/mega/virgilbignum/lib/math/BigPrime.v3#L1-L245))**: Koç–Acar–Kaliski (1996) word-level CIOS (`wd <= 32`) + Mulders REDC (`wd > 32`) backs adaptive $w$-bit `powModWin` ($w \in \{1, 4, 5, 6\}$), Straus–Pippenger (1980) $2^w$-ary bucket `multiPowMod`, zero-allocation 4-word `remU32` pre-sieving across all 25 primes $\le 97$, and pure Montgomery-space Baillie–PSW and Cipolla square roots `[checked by execution]`.

**PI (2026-11-30 16:35)**

skip ahead to do layer V

**Antigravity (2026-11-30 16:42)**

Added [BigCodec.v3](file:///home/user1/mega/virgilbignum/lib/math/BigCodec.v3) and wired checked narrowing (`fits*`, `tryTo*`), exact IEEE-754 round-to-nearest-even `float`/`double` conversions, minimal signed two's-complement byte arrays, linear-time ULEB128/SLEB128 codecs, and zero-copy `emit` formatting into `BigUint`, `BigInt`, `BigRat`, and `BigFmt`. Next, I will expose configurable tier-crossover entrypoints in [BigMul.v3](file:///home/user1/mega/virgilbignum/lib/math/BigMul.v3) so differential fuzzing can force Karatsuba, Toom-3, and Mulders splits at tiny limb thresholds.

**Antigravity (2026-11-30 16:45)**

Exposed configurable crossover entrypoints (`schoolMul`, `karaMulTier`, `toom3Mul`, `toom3Sq`, `mulLowWith`) in [BigMul.v3](file:///home/user1/mega/virgilbignum/lib/math/BigMul.v3). Next, I will add the forced-crossover differential fuzzer and codec suite ([BigFuzzTest.v3](file:///home/user1/mega/virgilbignum/test/bigint/BigFuzzTest.v3)) and the automated empirical $T(2N)/T(N)$ sub-quadratic scaling gate ([ScaleGate.v3](file:///home/user1/mega/virgilbignum/test/bigint/ScaleGate.v3)) to [test.sh](file:///home/user1/mega/virgilbignum/test/bigint/test.sh).

**Antigravity (2026-11-30 16:45)**

Added the forced-crossover differential fuzzer and codec/IEEE-754 suite ([BigFuzzTest.v3](file:///home/user1/mega/virgilbignum/test/bigint/BigFuzzTest.v3)) and the standalone empirical doubling-ratio gate ([ScaleGate.v3](file:///home/user1/mega/virgilbignum/test/bigint/ScaleGate.v3)) wired into [test.sh](file:///home/user1/mega/virgilbignum/test/bigint/test.sh), with all 22 `.v3` files strictly below 246 lines. Next, I will commit the Layer V implementation, execute verification probe `p07` across all backends, and record the results in the study notebook.

**Antigravity (2026-11-30 16:46)**

Running `p07_layer5` (`div-zero` and `scale-gate` stages of [test.sh](file:///home/user1/mega/virgilbignum/test/bigint/test.sh) are finishing now) and waiting for completion before committing the final probe trace and notebook.

**Antigravity (2026-11-30 16:55)**

Completed all 20 cross-backend test suites, 10 divide-by-zero checks, and 8 sub-quadratic scaling gates after resolving a premature Toom-3-to-NTT crossover cliff surfaced by ScaleGate; committing final probe traces and study notes.

**Antigravity (2026-11-30 16:57)**

PI, Layer V is implemented, verified across `v3i`, `v3i -ra`, native `x86-64`, `jvm`, and `FullVirgilLib` (20/20 test suites, 10/10 divide-by-zero traps, 8/8 empirical sub-quadratic scaling gates), and committed with all 22 `.v3` files strictly below 246 lines `[checked by execution]`. Moreover, `ScaleGate` immediately caught a premature 96-limb Toom-3 $\to$ NTT crossover penalty on its first run (`p07` $\to$ `p10`), cutting Fibonacci Half-GCD and Kronecker runtime at $F_{48000}$ by more than 2.2× (from 65,476 μs to 29,637 μs) `[checked by execution]`. Proofs and probe traces are recorded in [notes.md](file:///home/user1/mega/virgilbignum/lab/2026-11-30/audit-excellence/notes.md), [WORK-excellence.md](file:///home/user1/mega/virgilbignum/lab/WORK-excellence.md), [p07_layer5.out](file:///home/user1/mega/virgilbignum/lab/2026-11-30/audit-excellence/probe/p07_layer5.out), [p08_crossover.out](file:///home/user1/mega/virgilbignum/lab/2026-11-30/audit-excellence/probe/p08_crossover.out), [p10_handoff.out](file:///home/user1/mega/virgilbignum/lab/2026-11-30/audit-excellence/probe/p10_handoff.out), and [p11_final_suite.out](file:///home/user1/mega/virgilbignum/lab/2026-11-30/audit-excellence/probe/p11_final_suite.out).

**Layer V Deliverables**

- **Checked narrowing & range predicates ([BigUint.v3](file:///home/user1/mega/virgilbignum/lib/math/BigUint.v3#L21-L31), [BigInt.v3](file:///home/user1/mega/virgilbignum/lib/math/BigInt.v3#L14-L35))**:
  - Added allocation-free `fitsU32`, `fitsU64`, `tryToU32`, `tryToU64` on `BigUint` and asymmetric two's-complement `fitsI32`, `fitsI64`, `fitsU32`, `fitsU64`, `tryToI32`, `tryToI64`, `tryToU32`, `tryToU64` on `BigInt`, accepting `-2^31` and `-2^63` while rejecting `+2^31` and `+2^63` and normalizing `-0` `[proved]`.
- **Exact IEEE-754 binary32/binary64 interop ([BigCodec.v3](file:///home/user1/mega/virgilbignum/lib/math/BigCodec.v3#L118-L215))**:
  - `toDouble` and `toFloat` on `BigUint`, `BigInt`, and `BigRat` implement pure-integer IEEE-754 round-to-nearest-ties-to-even (`ctz() < sh - 1` zero-allocation sticky bit for integers; exact `2 * rem` vs shifted-divisor comparison for rationals), handling subnormals, subnormal halfway ties (`1 / 2^{1075} -> +0.0`, `3 / 2^{1075} -> 2^{-1073}`), max-subnormal-to-min-normal carry (`(2^{53}-1)/2^{1075} -> 2^{-1022}`), and exact overflow ties (`2^{1024} - 2^{970} -> +inf`, minus 1 `-> D_max`) `[proved]`.
  - `BigRats.fromDouble` and `BigRats.fromFloat` construct lowest-terms dyadic rationals $m_{\text{odd}} \cdot 2^e$ in $O(1)$ without invoking `gcd` (since odd $m_{\text{odd}}$ and $2^{|e|}$ are coprime), and `BigInts.fromDoubleExact` / `fromDoubleTrunc` reject `NaN` and `±Infinity` `[proved]`.
- **Minimal signed two's-complement bytes, linear-time LEB128, & zero-copy `emit` ([BigCodec.v3](file:///home/user1/mega/virgilbignum/lib/math/BigCodec.v3#L34-L116), [BigFmt.v3](file:///home/user1/mega/virgilbignum/lib/math/BigFmt.v3#L69-L86))**:
  - Added canonical minimal non-empty ASN.1 DER / JVM signed two's-complement codecs (`toTwosBytesLE/BE`, `fromTwosBytesLE/BE`) via $-m = \sim(m - 1)$, plus $O(L)$ direct bit-sliced WebAssembly/DWARF `toUleb128`/`decodeUleb128` and `toSleb128`/`decodeSleb128` (avoiding $\Theta(L^2)$ repeated `shr(7)` loops) `[proved]`.
  - Added polymorphic `emit<R>(put: Range<byte> -> R) -> R` on `BigUint`, `BigInt`, and `BigRat` plus `BigFmt.maxChars`, enabling zero-copy `x.emit(sb.putr)` with `StringBuilder` while keeping `lib/math/*.v3` free of `lib/util` dependencies `[checked by execution]`.
- **Forced-crossover differential fuzzer ([BigFuzzTest.v3](file:///home/user1/mega/virgilbignum/test/bigint/BigFuzzTest.v3#L1-L148))**:
  - Exposes configurable tier entrypoints (`schoolMul`, `karaMulTier`, `toom3Mul`, `toom3Sq`, `mulLowWith`, `mulUnbalanced`) and asserts 5-way exact agreement (`schoolbook == Karatsuba(leaf=2) == Toom-3 == Montgomery NTT == Fermat FFT`) across pathological `0xFFFFFFFF` / `0x00000000` / `0x80000000` comb limbs on all four backends (`v3i`, `v3i -ra`, `x86-64`, `jvm`) `[checked by execution]`.
- **Empirical sub-quadratic scaling gate & crossover calibration ([ScaleGate.v3](file:///home/user1/mega/virgilbignum/test/bigint/ScaleGate.v3#L1-L78), [BigMul.v3](file:///home/user1/mega/virgilbignum/lib/math/BigMul.v3#L135-L171))**:
  - Wired standalone `ScaleGate` into [test.sh](file:///home/user1/mega/virgilbignum/test/bigint/test.sh#L72-L75), enforcing 4×-input scaling bounds $T(4N)/T(N) \le 6.0\times\text{--}11.5\times \ll 16\times$ (exponent $\alpha \le 1.76 < 2$) across balanced/unbalanced multiplication, Cook–Newton division, Fibonacci Half-GCD, Fibonacci Kronecker, decimal formatting/parsing, 2-adic inversion, and odd/even `perfectPower` `[checked by execution]`.
  - On first execution ([p07_layer5.out](file:///home/user1/mega/virgilbignum/lab/2026-11-30/audit-excellence/probe/p07_layer5.out)), `ScaleGate` flagged a 4.47× step-up on `gcd(F_24001, F_24000)` vs `F_12000`; probe [p08_crossover.out](file:///home/user1/mega/virgilbignum/lab/2026-11-30/audit-excellence/probe/p08_crossover.out) isolated a premature 96-limb `BigNtt` threshold where 3-prime NTT was 2.2×–5.7× slower than recursive Bodrato Toom-3 up to ~896 limbs, and moving the handoff to the measured equal-speed point at 1,024 limbs ([p10_handoff.out](file:///home/user1/mega/virgilbignum/lab/2026-11-30/audit-excellence/probe/p10_handoff.out)) eliminated the discontinuity and cut $F_{48000}$ GCD from 65,476 μs to 29,637 μs `[checked by execution]`.

::: {.callout-note}
## Open
- Proceed to Layer III (certified primality `PrimeCert` / `verifyPrimeCert` + `BigFactor` $\rho$/$p\mp 1$/ECM/SIQS + multiplicative functions) or Layer IV (`BigDyadic`/`BigBall`, `BigPoly`/`BigAlg`, `BigPAdic`, `BigMat`/`BigLattice`).
:::

::: {.callout-note}
## Log
- Superseded baseline `dadf6d8` defect audit in `@sec-audit` with the verified sub-quadratic kernel architecture after fixing `perfectPower`, `irootApprox` (`h <= 2` and `h <= lr + 6`), `iroot` cast, `int.min` shifts, `BigFmt` capacity, `BigJacobi` duplicate GCD, and `BigRat` equality.
- Raised `BigMul` Toom-3 $\to$ `BigNtt` handoff from 96 limbs to the empirically measured equal-speed threshold at 1,024 limbs after `ScaleGate` (`p07`) and `p08`/`p10` exposed a 2.2×–5.7× premature NTT penalty on mid-size subproblems.
:::
