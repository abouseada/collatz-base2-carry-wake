import Mathlib.Tactic

/-!
# CollatzBase2Sieve: Base-2 Carry-Wake & Modulo-4096 Sieve Formalization

Formal verification of the base-2 Collatz proof architecture:
* Tier 1: Universal `01₂`-pair valuation (Lemma 3.1) & single-block collapse (Lemma 3.2)
* Tier 2: `w = 0` Mersenne Single-Block Trapdoor (Theorem 4.1(4)) & Carry Firewall (Prop. 3.3)
* Tier 3: `12W + 7` Minimal-Reset Vise & Vise-Jaw-2 Modulo-3 Pre-Emption (Theorem 5.1)
* Tier 4: Kernel-checked Modulo-4096 4-step sieve (`4,087/4,096` exit, Theorem 5.2(2))
* Tier 5: Exact `1`–`4` epoch contraction certificates & Path A branching polynomials
* Tier 6: Conditional global convergence via Well-Ordering under Condition D (Theorem 7.2)
-/

namespace CollatzBase2Sieve

-- ============================================================================
-- TIER 1: UNIVERSAL 01₂-PAIR VALUATION & SINGLE-BLOCK COLLAPSE
-- ============================================================================

/-- Helper: `4 ^ s % 3 = 1` for all `s : Nat`. -/
lemma four_pow_mod_three (s : Nat) : 4 ^ s % 3 = 1 := by
  induction s with
  | zero => decide
  | succ k ih =>
    rw [Nat.pow_succ]
    omega

/-- Lemma 3.1: Appending `s` trailing `01₂` pairs scales `3U + 1` by `4^s`. -/
theorem three_mul_tail01_add_one (s U : Nat) :
    3 * (4 ^ s * U + (4 ^ s - 1) / 3) + 1 = 4 ^ s * (3 * U + 1) := by
  have hmod : 4 ^ s % 3 = 1 := four_pow_mod_three s
  have hpos : 1 ≤ 4 ^ s := Nat.one_le_pow s 4 (by decide)
  have hdiv : 3 * ((4 ^ s - 1) / 3) = 4 ^ s - 1 := by omega
  calc
    3 * (4 ^ s * U + (4 ^ s - 1) / 3) + 1
        = 3 * (4 ^ s * U) + 3 * ((4 ^ s - 1) / 3) + 1 := by ring
    _ = 3 * (4 ^ s * U) + (4 ^ s - 1) + 1 := by rw [hdiv]
    _ = 3 * (4 ^ s * U) + 4 ^ s := by omega
    _ = 4 ^ s * (3 * U + 1) := by ring

/-- Post-collapse carry constant `C_K = (3^K - 1) / 2`. -/
def C_const (K : Nat) : Nat := (3 ^ K - 1) / 2

/-- Post-collapse integer `H_K(M0) = 3^K * M0 + C_K`. -/
def H_collapse (K M0 : Nat) : Nat := 3 ^ K * M0 + C_const K

lemma three_pow_mod_two (K : Nat) : 3 ^ K % 2 = 1 := by
  induction K with
  | zero => decide
  | succ k ih =>
    rw [Nat.pow_succ]
    omega

/-- Lemma 3.2(1): Exact affine collapse identity `2 H_K(M0) + 1 = 3^K (2 M0 + 1)`. -/
theorem two_mul_H_collapse_add_one (K M0 : Nat) :
    2 * H_collapse K M0 + 1 = 3 ^ K * (2 * M0 + 1) := by
  unfold H_collapse C_const
  have hmod : 3 ^ K % 2 = 1 := three_pow_mod_two K
  have hpos : 1 ≤ 3 ^ K := Nat.one_le_pow K 3 (by decide)
  have hdiv : 2 * ((3 ^ K - 1) / 2) = 3 ^ K - 1 := by omega
  calc
    2 * (3 ^ K * M0 + (3 ^ K - 1) / 2) + 1
        = 2 * (3 ^ K * M0) + 2 * ((3 ^ K - 1) / 2) + 1 := by ring
    _ = 2 * (3 ^ K * M0) + (3 ^ K - 1) + 1 := by rw [hdiv]
    _ = 2 * (3 ^ K * M0) + 3 ^ K := by omega
    _ = 3 ^ K * (2 * M0 + 1) := by ring

-- ============================================================================
-- TIER 2: w = 0 MERSENNE SINGLE-BLOCK TRAPDOOR & CARRY FIREWALL
-- ============================================================================

lemma three_pow_mod_eight (K : Nat) :
    3 ^ K % 8 = if K % 2 = 0 then 1 else 3 := by
  induction K with
  | zero => decide
  | succ k ih =>
    rw [Nat.pow_succ]
    split_ifs at ih ⊢ <;> omega

/-- Theorem 4.1(4): Every single-block Mersenne state (`M0 = 0`) exits Gate 1C. -/
theorem mersenne_trapdoor_mod_four (K : Nat) :
    H_collapse K 0 % 4 ≠ 3 := by
  unfold H_collapse C_const
  have h8 := three_pow_mod_eight K
  have hpos : 1 ≤ 3 ^ K := Nat.one_le_pow K 3 (by decide)
  split_ifs at h8 <;> omega

/-- Proposition 3.3(1): Any Carry Wake divisible by `4` (`Z_1 ≥ 3`) exits Gate 1C. -/
theorem carry_firewall_div_four (K M0 : Nat) (h : 4 ∣ M0) :
    H_collapse K M0 % 4 ≠ 3 := by
  rcases h with ⟨t, rfl⟩
  unfold H_collapse C_const
  have h8 := three_pow_mod_eight K
  have hpos : 1 ≤ 3 ^ K := Nat.one_le_pow K 3 (by decide)
  have hmul : (3 ^ K * (4 * t)) % 4 = 0 := by
    have : 3 ^ K * (4 * t) = 4 * (3 ^ K * t) := by ring
    rw [this]
    omega
  split_ifs at h8 <;> omega

-- ============================================================================
-- TIER 3: 12W + 7 MINIMAL-RESET VISE & MODULO-3 PRE-EMPTION
-- ============================================================================

/-- Theorem 5.1(1): Minimal Type-0 reset (`z = 3`) maps `16W + 9` to `12W + 7`. -/
theorem minimal_reset_identity (W : Nat) :
    3 * (16 * W + 9) + 1 = 4 * (12 * W + 7) := by ring

/-- Theorem 5.1(3a): Vise Jaw 2A (`W = 4j + 1`, `M0 = 6j + 2`) collapses via Gate 1A. -/
theorem vise_jaw_2A_immediate_collapse (j : Nat) :
    H_collapse 2 (6 * j + 2) % 2 = 0 := by
  unfold H_collapse C_const
  omega

/-- Exact `(2 → 2)` Horn-2 step recurrence. -/
theorem horn2_step_identity (M0 M0' : Nat)
    (h : 8 * (M0' + 1) = 9 * (M0 + 1)) :
    H_collapse 2 M0 = 4 * (2 * M0' + 1) - 1 := by
  unfold H_collapse C_const
  omega

lemma nine_pow_mod_two (m : Nat) : 9 ^ m % 2 = 1 := by
  induction m with
  | zero => decide
  | succ k ih =>
    rw [Nat.pow_succ]
    omega

/-- Theorem 5.1(3b): Modulo-3 Pre-Emption forces an even wake after `(2 → 2)^m`. -/
theorem modulo_three_preemption (m V0 : Nat) :
    (9 ^ m * (3 * (2 * V0 + 1)) - 1) % 2 = 0 := by
  have h9 : 9 ^ m % 2 = 1 := nine_pow_mod_two m
  have hpos : 1 ≤ 9 ^ m := Nat.one_le_pow m 9 (by decide)
  have hodd : (9 ^ m * (3 * (2 * V0 + 1))) % 2 = 1 := by
    rw [Nat.mul_mod, h9]
    omega
  have hge1 : 1 ≤ 9 ^ m * (3 * (2 * V0 + 1)) := by nlinarith
  omega

-- ============================================================================
-- TIER 4 & 5: COMPUTABLE MODULO-4096 SIEVE & MULTI-EPOCH CERTIFICATES
-- ============================================================================

def v2_fuel : Nat → Nat → Nat
  | 0, _ => 0
  | fuel + 1, n =>
    if n == 0 || n % 2 != 0 then 0 else 1 + v2_fuel fuel (n / 2)

/-- Fixed structural fuel `32` ensures pure kernel reduction under `decide`. -/
def v2_comp (n : Nat) : Nat := v2_fuel 32 n

def get_K1_comp (X : Nat) : Nat := v2_comp (X + 1)

def get_M0_comp (X : Nat) : Nat :=
  let K1 := get_K1_comp X
  (((X + 1) / (2 ^ K1)) - 1) / 2

def step_H_comp (X : Nat) : Nat :=
  let K1 := get_K1_comp X
  let M0 := get_M0_comp X
  (3 ^ K1 * (2 * M0 + 1) - 1) / 2

def survives4Steps (j : Nat) : Bool :=
  let X1 := 48 * j + 43
  let H1 := step_H_comp X1
  if H1 % 4 != 3 then false else
  let H2 := step_H_comp H1
  if H2 % 4 != 3 then false else
  let H3 := step_H_comp H2
  if H3 % 4 != 3 then false else
  let H4 := step_H_comp H3
  H4 % 4 == 3

set_option maxRecDepth 16384 in
set_option maxHeartbeats 1000000 in
/-- Theorem 5.2(2): Exactly 9 of 1,024 Vise-Jaw-2B classes survive Step 4 (`4,087/4,096` exit). -/
theorem mod4096_sieve_survivors_eq :
    (List.range 1024).filter survives4Steps =
      [127, 353, 383, 399, 405, 431, 589, 789, 1023] := by
  decide

def strip01_fuel : Nat → Nat → Nat
  | 0, u => u
  | fuel + 1, u => if u % 4 == 1 then strip01_fuel fuel ((u - 1) / 4) else u

def core_pi_comp (N : Nat) : Nat :=
  let U := strip01_fuel 32 N
  if U == 0 then 1
  else if U % 2 == 1 then U
  else 4 * U + 1

def syracuse_comp (N : Nat) : Nat :=
  let val := 3 * N + 1
  val / (2 ^ v2_comp val)

def phaseI_fuel : Nat → Nat → Nat
  | 0, X => X
  | fuel + 1, X =>
    let H := step_H_comp X
    if H % 4 == 3 then phaseI_fuel fuel H
    else if H % 2 == 0 then H / (2 ^ v2_comp H)
    else H

def phaseIII_fuel : Nat → Nat → Nat
  | 0, Y => Y
  | fuel + 1, Y =>
    if Y > 1 && Y % 8 == 1 then phaseIII_fuel fuel (core_pi_comp (syracuse_comp Y))
    else Y

def macro_epoch_E_comp (X : Nat) : Nat :=
  let Y := phaseI_fuel 20 X
  phaseIII_fuel 20 (core_pi_comp Y)

set_option maxRecDepth 8192 in
/-- Table 3: Exact `1`–`4` epoch contraction & `m = 0` Gate-1A traces for all 9 survivors. -/
theorem table3_all_nine_survivors_certified :
    macro_epoch_E_comp 6139 = 2075 ∧
    macro_epoch_E_comp 16987 = 807 ∧
    macro_epoch_E_comp 49147 = 8303 ∧
    (macro_epoch_E_comp 19195 = 19459 ∧ macro_epoch_E_comp 19459 = 3079) ∧
    (macro_epoch_E_comp 19483 = 21091 ∧ macro_epoch_E_comp 21091 = 1483) ∧
    (macro_epoch_E_comp 37915 = 48643 ∧ macro_epoch_E_comp 48643 = 271) ∧
    (macro_epoch_E_comp 28315 = 108983 ∧ macro_epoch_E_comp 108983 = 91955 ∧
      macro_epoch_E_comp 91955 = 12931) ∧
    (macro_epoch_E_comp 18427 = 239383 ∧ macro_epoch_E_comp 20731 = 239383 ∧
      macro_epoch_E_comp 239383 = 50495 ∧ macro_epoch_E_comp 50495 = 143795 ∧
      macro_epoch_E_comp 143795 = 5055) := by
  decide

-- ============================================================================
-- TIER 6: CONDITIONAL GLOBAL CONVERGENCE VIA WELL-ORDERING (THEOREM 7.2)
-- ============================================================================

lemma iter_add (f : Nat → Nat) (k m x : Nat) :
    Nat.iterate f (k + m) x = Nat.iterate f m (Nat.iterate f k x) := by
  induction k generalizing x with
  | zero =>
    rw [Nat.zero_add]
    rfl
  | succ n ih =>
    rw [Nat.succ_add]
    exact ih (f x)

/-- Condition D: Every non-root core odd integer eventually drops below itself. -/
def ConditionD (step : Nat → Nat) : Prop :=
  ∀ X : Nat, X > 1 → X % 2 = 1 → X % 8 ≠ 5 →
    ∃ k : Nat, Nat.iterate step k X < X

/-- Theorem 7.2: Condition D implies universal convergence to `1` on `O_core`. -/
theorem global_convergence_of_conditionD
    (step : Nat → Nat)
    (h_iter_closed : ∀ X k, X > 1 → X % 2 = 1 → X % 8 ≠ 5 →
      Nat.iterate step k X ≥ 1 ∧
      Nat.iterate step k X % 2 = 1 ∧
      Nat.iterate step k X % 8 ≠ 5)
    (hD : ConditionD step) :
    ∀ X : Nat, X ≥ 1 → X % 2 = 1 → X % 8 ≠ 5 →
      ∃ n : Nat, Nat.iterate step n X = 1 := by
  intro X
  induction X using Nat.strong_induction_on with
  | h X ih =>
    intro hge hodd hcore
    by_cases h1 : X = 1
    · exact ⟨0, h1⟩
    · have hgt : X > 1 := by omega
      obtain ⟨k, hk⟩ := hD X hgt hodd hcore
      obtain ⟨hge', hodd', hcore'⟩ := h_iter_closed X k hgt hodd hcore
      obtain ⟨m, hm⟩ := ih (Nat.iterate step k X) hk hge' hodd' hcore'
      refine ⟨k + m, ?_⟩
      rw [iter_add]
      exact hm

end CollatzBase2Sieve