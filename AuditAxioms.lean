import CollatzBase2Sieve

-- ============================================================================
-- AuditAxioms.lean
-- Kernel Axiom Audit for CollatzBase2Sieve.lean (Tiers 1 - 6)
--
-- Usage (after `lake build CollatzBase2Sieve`):
--   lake env lean AuditAxioms.lean
--
-- Expected Result:
--   Every theorem depends only on standard Lean 4 axioms
--   (a subset of {propext, Classical.choice, Quot.sound}) or no axioms at all,
--   with ZERO `sorryAx`, ZERO custom axioms, and ZERO `Lean.ofReduceBool`.
-- ============================================================================

-- Tier 1: Universal 01-Pair Valuation & Single-Block Collapse
#print axioms CollatzBase2Sieve.three_mul_tail01_add_one
#print axioms CollatzBase2Sieve.two_mul_H_collapse_add_one

-- Tier 2: w = 0 Mersenne Single-Block Trapdoor & Carry Firewall
#print axioms CollatzBase2Sieve.mersenne_trapdoor_mod_four
#print axioms CollatzBase2Sieve.carry_firewall_div_four

-- Tier 3: 12W + 7 Minimal-Reset Vise & Modulo-3 Pre-Emption
#print axioms CollatzBase2Sieve.minimal_reset_identity
#print axioms CollatzBase2Sieve.vise_jaw_2A_immediate_collapse
#print axioms CollatzBase2Sieve.horn2_step_identity
#print axioms CollatzBase2Sieve.modulo_three_preemption

-- Tier 4 & 5: Kernel-Checked Modulo-4096 Sieve & Multi-Epoch Certificates
#print axioms CollatzBase2Sieve.mod4096_sieve_survivors_eq
#print axioms CollatzBase2Sieve.table3_all_nine_survivors_certified

-- Tier 6: Conditional Global Convergence via Well-Ordering
#print axioms CollatzBase2Sieve.global_convergence_of_conditionD