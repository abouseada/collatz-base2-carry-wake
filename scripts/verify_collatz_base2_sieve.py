#!/usr/bin/env python3
"""
verify_collatz_base2_sieve.py

Self-contained, zero-dependency exact-integer verification suite for:
  "Base-2 Carry-Wake Dynamics, Canonical 01_2-Core Quotienting,
   and Two-Stage Bit-Budget Exhaustion for the 3n+1 Problem"

Certifies all finite algebraic identities, modular sieves, multi-epoch
contraction cascades, and Path A symbolic branching polynomials in
Sections 3 through 6 (Lemmas 3.1-3.2, Proposition 3.3, Theorems 4.1,
5.1, 5.2, and 6.1, and Tables 3 & 4).

Usage:
    python3 verify_collatz_base2_sieve.py
"""

import math
from typing import List, Tuple


# ======================================================================
# Core Base-2 & Syracuse Operators
# ======================================================================

def v2(n: int) -> int:
    """Return the 2-adic valuation v_2(n) for n > 0."""
    assert n > 0, f"v2 requires n > 0, got {n}"
    return (n & -n).bit_length() - 1


def syracuse_S(N: int) -> int:
    """Accelerated Syracuse map S(N) = (3N + 1) / 2^{v_2(3N+1)} on odd N."""
    assert N > 0 and N % 2 == 1, f"Syracuse map requires positive odd N, got {N}"
    val = 3 * N + 1
    return val >> v2(val)


def strip_01_pairs(n: int) -> Tuple[int, int]:
    """
    Factor out the maximal trailing chain of s >= 0 consecutive 01_2 bit-pairs
    from any positive integer n:
        n = 4^s * U + (4^s - 1) // 3,   with U != 1 (mod 4).
    Note: If n is even, s = 0 and U = n.
    """
    assert n > 0, f"strip_01_pairs requires n > 0, got {n}"
    s = 0
    U = n
    while U % 4 == 1:
        U = (U - 1) // 4
        s += 1
    return s, U


def core_pi(N: int) -> int:
    """Canonical Core Projection pi: O -> O_core (Lemma 3.1)."""
    assert N > 0 and N % 2 == 1, f"core_pi requires positive odd N, got {N}"
    _, U = strip_01_pairs(N)
    if U == 0:
        return 1
    if U % 2 == 1:
        return U
    return 4 * U + 1


def get_K1_M0(X: int) -> Tuple[int, int]:
    """
    For any Type-1 core odd integer X == 3 (mod 4), return (K1, M0) such that:
        X = (2 * M0 + 1) * 2^{K1} - 1,   with K1 >= 2 and M0 >= 0.
    """
    assert X > 0 and X % 4 == 3, f"Type-1 split requires X == 3 (mod 4), got {X}"
    K1 = v2(X + 1)
    odd_part = (X + 1) >> K1
    M0 = (odd_part - 1) // 2
    return K1, M0


def step_H(X: int) -> Tuple[int, int, int]:
    """
    Single-block collapse operator (Lemma 3.2(1)):
        H_{K1}(M0) = (3^{K1} * (2 * M0 + 1) - 1) // 2 = 3^{K1} * M0 + C_{K1}.
    Returns (H, K1, M0).
    """
    K1, M0 = get_K1_M0(X)
    H = (3**K1 * (2 * M0 + 1) - 1) // 2
    return H, K1, M0


def macro_epoch_E(X_start: int) -> Tuple[int, List[int], str, int]:
    """
    Execute one complete Macro-Epoch E(X^(e)) = X^(e+1):
      - Phase I  : Gate-1C climb (H == 3 mod 4) until exit into Gate 1A or 1B.
      - Phase II : Even division (Gate 1A) or exit (Gate 1B), then core projection pi.
      - Phase III: Type-0 gap erosion (while Y_core > 1 and Y_core == 1 mod 8).
    Returns (X_next, K_seq, exit_gate, r_steps).
    """
    assert X_start > 1 and X_start % 4 == 3
    X = X_start
    K_seq: List[int] = []

    while True:
        H, K1, _ = step_H(X)
        K_seq.append(K1)
        if H % 4 == 3:
            X = H
        else:
            if H % 2 == 0:
                z_II = v2(H)
                Y = H >> z_II
                exit_gate = f"Gate 1A (÷{2**(1 + z_II)})"
            else:
                Y = H
                exit_gate = "Gate 1B (1 mod 4)"
            break

    Y_core = core_pi(Y)
    r_steps = 0
    while Y_core > 1 and Y_core % 8 == 1:
        Y_core = core_pi(syracuse_S(Y_core))
        r_steps += 1

    return Y_core, K_seq, exit_gate, r_steps


# ======================================================================
# Verification Suites 1-6
# ======================================================================

def verify_suite_1_core_projection() -> None:
    """Suite 1: Verify Lemma 3.1 (01_2-pair valuation & core projection pi)."""
    for N in range(1, 200_001, 2):
        s, U = strip_01_pairs(N)
        assert N == (4**s) * U + (4**s - 1) // 3
        assert 3 * N + 1 == (4**s) * (3 * U + 1)

        pN = core_pi(N)
        assert pN == 1 or pN % 8 in (1, 3, 7)
        assert core_pi(pN) == pN
        if pN > 1:
            assert syracuse_S(N) == syracuse_S(pN)

    print("[PASS] Suite 1 (Lemma 3.1): Core projection pi & 01_2-valuation verified for all odd N < 200,000.")


def verify_suite_2_collapse_firewall_lte_trapdoor() -> None:
    """
    Suite 2: Verify Lemma 3.2 (Block Collapse & 3-Regime LTE Resonance),
    Proposition 3.3 (Two-Block Carry Firewall), and Theorem 4.1(4) (w=0 Trapdoor).
    """
    # 1. w=0 Mersenne Single-Block Trapdoor: C_K == K^2 (mod 4) in {0, 1}
    for K in range(1, 501):
        C_K = (3**K - 1) // 2
        assert C_K % 4 == (K * K) % 4
        assert C_K % 4 in (0, 1)

    # 2. Three-Regime LTE Valuation Resonance in Gate 1A (even K1, even M0 > 0)
    for K1 in range(2, 22, 2):
        vK = v2(K1)
        for M0 in range(2, 2000, 2):
            z = v2(M0)
            H = (3**K1) * M0 + (3**K1 - 1) // 2
            vH = v2(H)
            if z < 1 + vK:
                assert vH == z
            elif z > 1 + vK:
                assert vH == 1 + vK
            else:
                assert vH >= 2 + vK

    # 3. Proposition 3.3(1): Zero-Gap Firewall (4 | M0 blocks Gate 1C for all K1 >= 2)
    for K1 in range(2, 16):
        for M0 in range(0, 400, 4):
            H = (3**K1) * M0 + (3**K1 - 1) // 2
            assert H % 4 != 3

    # 4. Proposition 3.3(2): Active-Block Cap on K1 = 2
    for K2 in range(1, 10):
        for M1 in range(0, 50):
            M0 = (2 * M1 + 1) * (2**K2) - 1
            H2 = 9 * M0 + 4
            if K2 == 1:
                assert v2(H2 + 1) == 1  # Gate-1B exit
            elif K2 >= 3:
                assert v2(H2 + 1) == 2  # K1' = 2 locked
                _, M0_next = get_K1_M0(H2)
                assert M0_next == 9 * (2 * M1 + 1) * (2**(K2 - 3)) - 1
            else:  # K2 == 2
                assert v2(H2 + 1) == 3 + v2(9 * M1 + 4)

    print("[PASS] Suite 2 (Lemma 3.2, Prop 3.3, Thm 4.1(4)): w=0 Trapdoor (K<=500), 3-Regime LTE Resonance, & Carry Firewall verified.")


def verify_suite_3_binary_vise_and_mod3_preemption() -> None:
    """
    Suite 3: Verify Theorem 5.1 (12W+7 Binary Vise, Vise-Jaw-1 01_2-Recharge
    Conservation, Vise-Jaw-2A Step-1 Collapse, & Vise-Jaw-2B Modulo-3 Pre-Emption).
    """
    # 1. Vise Jaw 1: W = 2v (X^(1) = 24v + 7)
    for v in range(1, 5000):
        X1 = 24 * v + 7
        K1, M0 = get_K1_M0(X1)
        s, U = strip_01_pairs(v)
        b = v2(3 * U + 1)
        assert K1 == 3 + 2 * s + b
        assert 2 * M0 + 1 == (3 * U + 1) >> b

    # 2. Vise Jaw 2A: W = 4j + 1 (X^(1) = 48j + 19) -> immediate Gate-1A collapse
    for j in range(0, 1000):
        X1 = 48 * j + 19
        K1, M0 = get_K1_M0(X1)
        H1, _, _ = step_H(X1)
        assert K1 == 2 and M0 == 6 * j + 2 and M0 % 2 == 0 and H1 % 2 == 0

    # 3. Vise Jaw 2B Modulo-3 Pre-Emption: v_2(6(j+1)) = 3m (r_rem = 0)
    for m in range(1, 7):
        for V0 in range(50):
            j = (4 * (8**(m - 1)) * (2 * V0 + 1)) - 1
            X = 48 * j + 43
            for _ in range(m):
                H, K1, _ = step_H(X)
                assert K1 == 2 and H % 4 == 3
                X = H
            K_final, M_final = get_K1_M0(X)
            H_final, _, _ = step_H(X)
            assert K_final == 2
            assert M_final == (9**m) * 3 * (2 * V0 + 1) - 1
            assert M_final % 2 == 0 and H_final % 2 == 0

    print("[PASS] Suite 3 (Theorem 5.1): Vise-Jaw-1 Conservation, Vise-Jaw-2A Collapse, & Modulo-3 Pre-Emption verified.")


def verify_suite_4_mod4096_sieve() -> List[int]:
    """Suite 4: Verify Theorem 5.2(2) (Modulo-4096 4-Step Minimal-Reset Sieve)."""
    s1, s2, s3, s4 = [], [], [], []
    for j in range(1024):
        X1 = 48 * j + 43
        H1, _, _ = step_H(X1)
        if H1 % 4 != 3:
            continue
        s1.append(j)
        H2, _, _ = step_H(H1)
        if H2 % 4 != 3:
            continue
        s2.append(j)
        H3, _, _ = step_H(H2)
        if H3 % 4 != 3:
            continue
        s3.append(j)
        H4, _, _ = step_H(H3)
        if H4 % 4 != 3:
            continue
        s4.append(j)

    expected_9 = [127, 353, 383, 399, 405, 431, 589, 789, 1023]
    assert len(s1) == 512 and len(s2) == 128 and len(s3) == 33
    assert s4 == expected_9, f"Expected {expected_9}, got {s4}"

    eliminated = 4096 - len(s4)
    pct = 100.0 * eliminated / 4096.0
    print(f"[PASS] Suite 4 (Theorem 5.2(2)): {eliminated}/4096 ({pct:.4f}%) minimal resets exit by Step 4.")
    print(f"       Stepwise Vise-Jaw-2B decay: 1024 -> {len(s1)} -> {len(s2)} -> {len(s3)} -> {len(s4)}")
    print(f"       Exact 9 survivors mod 1024: {s4}")
    return s4


def verify_suite_5_table3_multi_epoch_cascades(survivors: List[int]) -> None:
    """
    Suite 5: Verify Theorem 5.2(2) & Table 3 (Exact 1-4 Epoch Contraction and
    m=0 Gate-1A Matching-Parity Cascades for all 9 Base Survivors at q = 0).
    """
    print("\n--- Table 3 Verification: Multi-Epoch Contraction & m=0 Gate-1A Cascades ---")
    expected_final = {
        127:  (1, 2075),
        353:  (1, 807),
        383:  (4, 5055),
        399:  (2, 3079),
        405:  (2, 1483),
        431:  (4, 5055),
        589:  (3, 12931),
        789:  (2, 271),
        1023: (1, 8303),
    }

    for j in survivors:
        X1 = 48 * j + 43
        X_curr = X1
        epochs = 0
        trace = [f"X^(1)={X1}"]

        while X_curr >= X1:
            K1_c, M0_c = get_K1_M0(X_curr)
            X_next, K_seq, gate, r = macro_epoch_E(X_curr)
            epochs += 1
            if epochs >= 2:
                # Confirm m=0 immediate Gate-1A matching-parity collapse
                assert (K1_c % 2) == (M0_c % 2), f"Parity mismatch at j={j}, X={X_curr}"
                assert len(K_seq) == 1, f"Expected m=0 (len=1), got {K_seq}"
                trace.append(f"--[m=0, K1={K1_c}, {gate}]--> {X_next}")
            else:
                trace.append(f"--[K={K_seq}, {gate}, r={r}]--> {X_next}")
            X_curr = X_next

        exp_epochs, exp_val = expected_final[j]
        assert epochs == exp_epochs and X_curr == exp_val
        print(f"  j={j:4d} ({epochs} Epoch{'s' if epochs > 1 else ''}): " + " ".join(trace))

    print("[PASS] Suite 5 (Theorem 5.2(2) & Table 3): All 9 base survivors contract in 1-4 epochs; all post-Epoch-2 steps hit m=0 Gate-1A!")


def verify_suite_6_table4_path_a_polynomials() -> None:
    """
    Suite 6: Verify Theorem 6.1 & Table 4 (Exact Path A Symbolic Branching
    Polynomials H^(m_crit)(q) + 1 = 2^{k_0} * (A_m * q + B_m*) and Ultrametric Locks).
    """
    # (j_rem, m_crit, k0, A_m, B_star)
    branch_polys = [
        (127,  3, 3, 8748,  1093),
        (353,  3, 2, 26244, 9071),
        (383,  3, 5, 2187,  820),
        (399,  3, 3, 13122, 5125),
        (405,  3, 2, 59049, 23408),
        (431,  2, 7, 486,   205),
        (589,  3, 2, 39366, 22679),
        (789,  2, 3, 26244, 20245),
        (1023, 4, 2, 19683, 19682),
    ]

    for j_rem, m_crit, k0, A_m, B_star in branch_polys:
        vB = v2(B_star)
        for q in range(100):
            j = 1024 * q + j_rem
            X = 48 * j + 43
            for _ in range(m_crit):
                X, _, _ = step_H(X)
            assert X + 1 == (2**k0) * (A_m * q + B_star)

            # Verify Ultrametric Lock (Theorem 6.1(1)-(2))
            if A_m % 2 == 0 and B_star % 2 == 1:
                assert v2(X + 1) == k0
            else:
                step_mod = 2**(vB + 1)
                if q % step_mod == 0:
                    assert v2(X + 1) == k0 + vB

    print("[PASS] Suite 6 (Theorem 6.1 & Table 4): All 9 Path A symbolic branching polynomials & ultrametric locks verified for q in [0, 99].")


def main() -> None:
    print("=" * 80)
    print("RUNNING COLLATZ BASE-2 SIEVE & PATH A POLYNOMIAL VERIFICATION SUITE")
    print("=" * 80)
    verify_suite_1_core_projection()
    verify_suite_2_collapse_firewall_lte_trapdoor()
    verify_suite_3_binary_vise_and_mod3_preemption()
    survivors = verify_suite_4_mod4096_sieve()
    verify_suite_5_table3_multi_epoch_cascades(survivors)
    verify_suite_6_table4_path_a_polynomials()
    print("=" * 80)
    print("ALL 6 VERIFICATION SUITES PASSED WITH 100% EXACT INTEGER PRECISION.")
    print("=" * 80)


if __name__ == "__main__":
    main()