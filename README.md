# Base-2 Carry-Wake Dynamics, Canonical $01_2$-Core Quotienting, and Modulo-4096 Multi-Epoch Sieve Reductions for the $3n+1$ Problem

**Author:** Ayman Abou-Seada
**ORCID:** [0009-0001-8021-7116](https://orcid.org/0009-0001-8021-7116)
**Correspondence & arXiv Email:** abouseada@gmail.com
**GitHub Email:** ayman.abou-seada@intel.com
**MSC 2020:** Primary 11B83, 37P99; Secondary 11A63, 11N36

---

### Quick Access to the Manuscript & Artifacts
* **Preprint PDF (Read Directly on GitHub):** [paper/collatz_base2_paper.pdf](paper/collatz_base2_paper.pdf)
* **LaTeX Source (`amsart`):** [paper/collatz_base2_paper.tex](paper/collatz_base2_paper.tex)
* **Lean 4 Formalization (`v4.14.0` / Mathlib4):** [CollatzBase2Sieve.lean](CollatzBase2Sieve.lean)
* **Kernel Axiom Audit Script:** [AuditAxioms.lean](AuditAxioms.lean)
* **Python Verification Suite (Suites 1–6):** [scripts/verify_collatz_base2_sieve.py](scripts/verify_collatz_base2_sieve.py)
* **Archived Verification Log:** [logs/lean_verification_log.txt](logs/lean_verification_log.txt)
* **Exploring the Collatz Discovery?** Visit our student-friendly [**Educational Discovery Hub (`learn/`)**](learn/):
* **Video Walkthrough:** [`learn/media/collatz_proof_walkthrough.mp4`](https://raw.githubusercontent.com/abouseada/collatz-base2-carry-wake/main/learn/media/collatz_proof_walkthrough.mp4)
* **Infographic Posters:** [High-Level (PNG)](learn/media/infographic_high_level.png) &bull; [Detailed (PNG)](learn/media/infographic_detailed.png)
* **Slide Presentations:** [High-Level (PDF)](learn/media/collatz_slides_high_level.pdf) &bull; [Detailed (PDF)](learn/media/collatz_slides_detailed.pdf)
* **Interactive Browser Lab:** [Test Any Number Live](https://abouseada.github.io/collatz-base2-carry-wake/learn/)
---

## 1. Overview & Scope Honesty

This repository contains the complete `amsart` manuscript, compiled PDF preprint, reproducible Python 3 verification suite, and Lean 4 / Mathlib4 formalization for a base-2 dynamical architecture of the accelerated Syracuse operator $S(N) = (3N+1)/2^{v_2(3N+1)}$ on the positive odd integers $\mathbb{O}$.

In accordance with strict mathematical standards, every result in the manuscript and repository is tagged explicitly by its verification status:

* **Unconditionally Proven (`[PROVEN]`):**
  * **Lemma 3.1:** Universal `01₂`-Pair Valuation and Canonical Core Projection $\pi : \mathbb{O} \to \mathbb{O}_{\mathrm{core}}$ (eliminating $25\%$ of $\mathbb{O}$ at Step 0 and reducing Collatz convergence to archimedean descent on $\mathbb{O}_{\mathrm{core}}$).
  * **Lemma 3.2 & Proposition 3.3:** Closed-form block collapse $H_{K_1}(M_0) = 3^{K_1}M_0 + C_{K_1}$, the three-way modulo-$4$ parity gate, three-regime Lifting-the-Exponent (LTE) valuation resonance in Gate 1A, and the Two-Block $(Z_1, K_2)$ Carry Firewall.
  * **Theorem 4.1:** Master $(K \to K')$ Suffix-Burn Law, $\le 27/32$ lookahead prefix contraction for $K \in \{2,3\}$, closed-form multi-step carry attenuation, and the $w=0$ Mersenne Single-Block Trapdoor ($C_K \equiv K^2 \not\equiv 3 \pmod 4$).
  * **Theorem 5.1:** Type-$0$ gap erosion ($z \mapsto z-2$), the $12W+7$ Minimal-Reset Binary Vise, Vise-Jaw-1 `01₂`-recharge conservation, and Vise-Jaw-2 Modulo-3 Pre-Emption on $(2 \to 2)^m$ runs.
  * **Theorem 5.2 & Theorem 6.1:** Exact Phase-I/II/III epoch telescopy, the Modulo-$4096$ $4$-step sieve eliminating $4{,}087/4{,}096$ ($99.7803\%$) of minimal-reset classes, exact $1$–$4$ epoch contraction of all $9$ base survivors ($q=0$) via $m=0$ Gate-1A matching-parity cascades, and exact Path A symbolic branching polynomials for all $9$ parametric survivor families $j = 1024q + j_{\mathrm{rem}}$.
  * **Theorem 7.1:** Unconditional Stage-1 Prefix Exhaustion ($z_{r_\star} = 0$ in at most $\lceil \log_2(X^{(0)})/4 \rceil$ Macro-Epochs for every $X^{(0)} \in \mathbb{O}_{\mathrm{core}} \setminus \{1\}$).
* **Isolated Open Condition (`[SOLE OPEN CONDITION]`):**
  * **Condition D (Amortized Multi-Epoch Carry-Constant Dissipation):** Bounds the multi-epoch dissipation of the deterministic post-exhaustion carry constant $C_{\mathrm{carry}}^{(r_\star)}$ on the rare ($\le 0.22\%$) super-critical burst trajectories after $z_{r_\star} = 0$.
* **Conditional Global Closure (`[CONDITIONAL ON CONDITION D]`):**
  * **Theorem 7.2:** Proves that Condition D implies universal convergence of all $N \in \mathbb{Z}^+$ to $1$ via discrete ordinal Well-Ordering on $\Phi(X) \in \mathbb{Z}_{\ge 0}$.

---

## 2. Repository Layout

```text
collatz-base2-carry-wake/
├── paper/
│   ├── collatz_base2_paper.pdf          # Compiled preprint PDF (readable on GitHub)
│   └── collatz_base2_paper.tex          # Complete amsart LaTeX source
├── scripts/
│   └── verify_collatz_base2_sieve.py    # Zero-dependency Python 3 verification suite
├── logs/
│   └── lean_verification_log.txt        # Archived Lean 4 build & axiom audit log
├── .github/
│   └── workflows/
│       └── verify.yml                   # Automated Lean 4, Axiom Audit & Python CI
├── CollatzBase2Sieve.lean               # Lean 4 / Mathlib4 formalization (zero sorry)
├── AuditAxioms.lean                     # Standalone 11-theorem foundational axiom audit
├── lakefile.toml                        # Lake configuration (autoImplicit = false)
├── lake-manifest.json                   # Pinned Mathlib4 dependency lockfile
├── lean-toolchain                       # Pinned Lean version (leanprover/lean4:v4.14.0)
├── LICENSE-CODE                         # MIT License (code, scripts, CI)
├── LICENSE-PAPER                        # All Rights Reserved / arXiv non-exclusive 1.0 (paper/)
├── .gitignore
└── README.md
```

---

## 3. Theorem-to-Code Verification Map
All finite algebraic identities, modular sieves, and survivor cascades are independently verified by both Python 3 and the Lean 4 kernel (`leanprover/lean4:v4.14.0`, `autoImplicit = false`, zero `sorryAx`, zero `Lean.ofReduceBool`).  Very algebraic identity, modular sieve reduction, and multi-epoch contraction table in `paper/collatz_base2_paper.tex` is verified by the Python exact-arithmetic suite and/or the Lean 4 kernel, as indicated in the columns below. Rows marked "—" in the Lean columns rely on the paper's analytic proofs; the Python suites for those rows are finite-range sanity checks that support, but do not replace, the proofs.

| Paper Reference | Mathematical Result | Status | Python Suite (`verify_collatz_base2_sieve.py`) | Lean 4 Theorem (`CollatzBase2Sieve.lean`) | Verified Lean Axioms |
|---|---|---|---|---|---|
| **Lemma 3.1** | Universal $01_2$-Pair Valuation & Core Projection $\pi$ | `[PROVEN]` | Suite 1 ($N < 200{,}000$) | `three_mul_tail01_add_one` | `[propext, Quot.sound]` |
| **Lemma 3.2(1)** | Closed-Form Single-Block Collapse $H_{K_1}(M_0)$ | `[PROVEN]` | Suite 2 | `two_mul_H_collapse_add_one` | `[propext, Quot.sound]` |
| **Lemma 3.2(3)** | Three-Regime LTE Valuation Resonance (Gate 1A) | `[PROVEN]` (analytic proof in paper) | Suite 2 (finite-range check: $K_1 \le 20$, $M_0 < 2000$) | No Lean theorem; proven analytically in paper | — |
| **Prop. 3.3(1)** | Two-Block Zero-Gap Carry Firewall ($4 \mid M_0$) | `[PROVEN]` | Suite 2 | `carry_firewall_div_four` | `[propext, Quot.sound]` |
| **Theorem 4.1(4)** | $w = 0$ Mersenne Trapdoor ($C_K \equiv K^2 \not\equiv 3 \pmod 4$) | `[PROVEN]` | Suite 2 ($K \le 500$) | `mersenne_trapdoor_mod_four` | `[propext, Quot.sound]` |
| **Theorem 5.1(1)** | Minimal Type-0 Reset Bottleneck ($16W + 9 \to 12W + 7$) | `[PROVEN]` | Suite 3 | `minimal_reset_identity` | `[propext]` |
| **Theorem 5.1(2)** | Vise-Jaw-2A Immediate Gate-1A Collapse ($W = 4j + 1$) | `[PROVEN]` | Suite 3 | `vise_jaw_2A_immediate_collapse` | `[propext, Quot.sound]` |
| **Theorem 5.1(3)** | Vise-Jaw-2B Horn-2 Recurrence & Modulo-3 Pre-Emption | `[PROVEN]` | Suite 3 ($m \in [1, 6]$) | `horn2_step_identity`, `modulo_three_preemption` | `[propext, Classical.choice, Quot.sound]` |
| **Theorem 5.2(2)** | Modulo-4096 4-Step Sieve ($4{,}087 / 4{,}096 = 99.7803\%$ exit) | `[PROVEN]` | Suite 4 ($j \in [0, 1023]$) | `mod4096_sieve_survivors_eq` (by `decide`) | `[propext]` |
| **Table 3** | Multi-Epoch $m = 0$ Gate-1A Cascades for All $9$ Base Survivors | `[PROVEN]` | Suite 5 ($1$–$4$ epochs) | `table3_all_nine_survivors_certified` (by `decide`) | `[propext]` |
| **Theorem 6.1 / Table 4** | Path A Symbolic Branching Polynomials ($j = 1024q + j_{\mathrm{rem}}$) | `[PROVEN]` (analytic proof in paper) | Suite 6 (finite-range check: $q \in [0, 99]$) | No Lean theorem; symbolic derivation in paper | — |
| **Theorem 7.2** | Well-Ordering Convergence Under Condition D | `[CONDITIONAL]` | Not applicable (implication; Condition D is not machine-checked) | `global_convergence_of_conditionD` | `[propext, Quot.sound]` |

---

## 4. Local Verification Commands

### 4.1 Python 3 Verification Suite (Zero Dependencies)

**Windows (PowerShell):**

```powershell
python -X utf8 scripts\verify_collatz_base2_sieve.py
```

**macOS / Linux:**

```bash
python3 scripts/verify_collatz_base2_sieve.py
```

Expected final line:

```text
ALL 6 VERIFICATION SUITES PASSED WITH 100% EXACT ARITHMETIC PRECISION.
```

### 4.2 Lean 4 / Mathlib4 Build & Kernel Axiom Audit

Requires [elan](https://github.com/leanprover/elan), which automatically installs the pinned `leanprover/lean4:v4.14.0` toolchain from `lean-toolchain`.

```bash
lake update
lake exe cache get
lake build CollatzBase2Sieve
lake env lean AuditAxioms.lean
```

> **Note:** Always run `lake exe cache get` before `lake build` to download precompiled Mathlib4 `.olean` binaries (avoids compiling Mathlib from source), and avoid running `lake clean` afterward.

The expected axiom audit output confirms that all 11 audited theorems depend **only** on Lean 4's standard foundational axioms (`propext`, `Quot.sound`, `Classical.choice`), with zero `sorryAx`, zero `Lean.ofReduceBool`, and zero custom axioms.

### 4.3 LaTeX Manuscript Compilation (amsart)

```bash
cd paper
pdflatex collatz_base2_paper.tex
pdflatex collatz_base2_paper.tex
```

---

## 5. Automated CI Verification

Every push and pull request to `main` triggers `.github/workflows/verify.yml`, which:

- Installs `elan` and fetches the precompiled Mathlib4 cache.
- Compiles `CollatzBase2Sieve.lean` with strict proof hygiene (`autoImplicit = false`, `relaxedAutoImplicit = false`).
- Runs `AuditAxioms.lean` and enforces a strict foundational axiom allowlist (`propext`, `Classical.choice`, `Quot.sound`), failing the build if `sorryAx`, `Lean.ofReduceBool`, `Lean.trustCompiler`, or any custom axiom appears.
- Uploads `lean_verification_log.txt` as a downloadable 90-day CI artifact.
- Executes `scripts/verify_collatz_base2_sieve.py` on Python 3.12.

---

## 6. Dual Licensing

This repository uses a dual-license structure to keep the formal verification code open for reuse while preserving full author copyright on the manuscript:

- **Code, Formalization, Scripts, & CI:** Released under the MIT License — see [LICENSE-CODE](LICENSE-CODE).
- **Manuscript (`LICENSE-PAPER`):** The LaTeX source and compiled PDF in `paper/` remain **Copyright © 2026 Ayman Abou-Seada — All Rights Reserved**, intended for preprint distribution under the **arXiv.org perpetual, non-exclusive license 1.0** upon endorsement and submission.

---

## 7. Citation (BibTeX)

If you reference this framework, the Modulo-4096 sieve tables, or the Lean 4 formalization, please cite:

```bibtex
@misc{abouseada2026collatz,
  author       = {Abou-Seada, Ayman},
  title        = {Base-2 Carry-Wake Dynamics, Canonical $01_2$-Core Quotienting,
                  and Modulo-4096 Multi-Epoch Sieve Reductions for the $3n+1$ Problem},
  year         = {2026},
  note         = {Preprint and Lean 4 / Python verification suite; awaiting arXiv
                  endorsement in math.NT (Number Theory). ORCID: 0009-0001-8021-7116}
}
```

*(An arXiv identifier and Zenodo DOI will be added to this BibTeX entry once assigned.)*

---

## 8. Contact & arXiv math.NT Endorsement

The manuscript (`paper/collatz_base2_paper.tex`) is ready for submission to **arXiv `math.NT` (Number Theory)** and is currently awaiting an endorser in `math.NT`. Researchers interested in reviewing the preprint, inspecting the Lean 4 / Python verification suite, or providing an arXiv `math.NT` endorsement are warmly invited to reach out:

- **Author:** Ayman Abou-Seada
- **ORCID:** [0009-0001-8021-7116](https://orcid.org/0009-0001-8021-7116)
- **Primary / arXiv Email:** abouseada@gmail.com
- **GitHub Email:** ayman.abou-seada@intel.com
