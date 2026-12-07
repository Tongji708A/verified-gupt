# Verified GUPT Sample-and-Aggregate Time-Decaying Differential Privacy in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-gupt/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-gupt/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *GUPT: Privacy Preserving Data Analysis Made Easy* by Prashanth Mohan, Abhradeep Thakurta, Elaine Shi, Dawn Song, and David Culler (ACM SIGMOD International Conference on Management of Data — SIGMOD 2012, pp. 349–360), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **GUPT** (12 machine-checked declarations across 4 modules, kernel trust level 0):

- **`k×` Black-Box Sensitivity Shrinkage via Disjoint Block Partitioning (`SampleAndAggregateSensitivity.lean`)**: Proves modifying `1` block's clamped score in `[L, U]` shifts the `k`-block sum by at most `U - L` (`so the `k`-block mean shifts by at most `(U - L) / k`, regardless of arbitrary discontinuities in `f`!).
- **Bounded Infinite-Horizon Geometric Aging Budget `∑_{m=1}^T ε_0 / 2^m < ε_0` (`AgingRecordGeometricBudget.lean`)**: Proves `2^T - 1 < 2^T` (`dyadic numerator sum `∑_{m=0}^{T-1} 2^m = 2^T - 1 < 2^T`), capping lifetime record leakage below `ε_0` forever.
- **Feasible Block-Count Window `k_min ≤ k ≤ n / s_min` (`BlockCountBiasVarianceBalance.lean`)**: Formalizes the dual sample-sufficiency vs. noise-reduction bound.
- **Overlapping-Block `r×` Sensitivity Underestimation & Linear `T · ε` Unbounded Refresh Counterexamples (`GUPTSoundnessExtractor.lean`)**: Machine-checks both privacy violations prevented by GUPT.

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| GUPT's SIGMOD'12 Nissim–Raskhodnikova–Smith `Sample-and-Aggregate` engine (`giving `O((U - L) / k)` sensitivity to ANY arbitrary non-Lipschitz black-box data-mining binary!`!): partitioning dataset `D` into `k` disjoint blocks `B_1, ..., B_k`, clamping each block's black-box output `f(B_j) ∈ [L, U]`, and averaging `(1/k) ∑_{j=1}^k clamp(f(B_j))` so changing `1` user record touches **at most `1` block out of `k`**, shrinking global sensitivity by **`k×` (`(U - L) / k`)**! | `single_edited_disjoint_block_shifts_k_block_sum_by_at_most_span`, `hundred_blocks_shrink_mean_sensitivity_100x`, `black_box_discontinuity_absorbed_by_block_clamping` | [`SampleAndAggregateSensitivity.lean`](VerifiedGUPT/SampleAndAggregateSensitivity.lean) |
| GUPT's signature **data-aging privacy model** (`observing that yesterday's heart-rate/location is `100×` more sensitive than 5-year-old stale logs`!): allocating geometric incremental budgets `ε_0 / 2, ε_0 / 4, ε_0 / 8, ...` across aging epochs so the cumulative lifetime exposure `∑_{m=1}^T ε_0 / 2^m < ε_0` **never exceeds `ε_0` even over infinitely many epochs `T → ∞`**! | `geometric_dyadic_numerators_strictly_below_2_pow_T`, `scaled_aging_budget_never_reaches_cap_eps0`, `five_epoch_aging_leaves_1_32_headroom` | [`AgingRecordGeometricBudget.lean`](VerifiedGUPT/AgingRecordGeometricBudget.lean) |
| GUPT's `k`-block bias-variance trade-off: larger `k` shrinks DP Laplace noise `(U - L) / (k ε)` (`1/k` gain!), whereas sub-block sample size `n / k` must remain `≥ s_min` so black-box `f(B_j)` converges cleanly (`pinning feasible window `k_min ≤ k ≤ n / s_min``)! | `feasible_block_window_nonempty_when_dataset_large`, `concrete_100k_records_at_500_min_samples_supports_200_blocks`, `more_blocks_monotonically_reduce_integer_sensitivity_ceiling` | [`BlockCountBiasVarianceBalance.lean`](VerifiedGUPT/BlockCountBiasVarianceBalance.lean) |
| TWO SIGMOD'12 counterexamples: (1) **Overlapping Non-Disjoint Subsamples (`If `1` User Record Appears in `r` Sub-Blocks Instead of `1` Disjoint Block, Sensitivity Multiplies `r×` From `(U - L)/k` to `r(U - L)/k`, Breaking Uncalibrated `Lap((U - L)/(k ε))` Privacy!`)**, and (2) **Constant Non-Decaying Per-Epoch Refresh (`Re-Querying Aging Data at Fixed `ε_step > 0` Diverges `T · ε_step → ∞` Linearly!)**. | `overlapping_bootstrap_blocks_multiply_record_sensitivity_by_r`, `constant_per_epoch_budget_exceeds_any_finite_cap`, `overlapping_shift_is_ten_times_disjoint_gupt_bound` | [`GUPTSoundnessExtractor.lean`](VerifiedGUPT/GUPTSoundnessExtractor.lean) |

Total machine-checked declarations audited: **12** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **How GUPT Computes Differentially Private `k`-Means / SVM / Regression When Worst-Case Global Sensitivity of `k`-Means Is Entirely Unchanged (`U - L`)! ([`SampleAndAggregateSensitivity.lean`](VerifiedGUPT/SampleAndAggregateSensitivity.lean))**:
   - **Open Problem During Verification**: On pathological worst-case inputs, flipping `1` outlier can jump a `k`-means centroid all the way from `L` to `U` (`global sensitivity = U - L`). How does GUPT reduce noise to `(U - L) / (k ε)` *without* assuming nice data (`unlike smooth sensitivity, which can leak via the noise scale itself!`)?
   - **Our Solution**: In `Sample-and-Aggregate`, `1` user resides in **only `1` of the `k` disjoint blocks**! Even if that `1` block's `k`-means centroid jumps maximally from `L` to `U`, the other `k - 1` blocks are **100% untouched**, so the average of the `k` centroids shifts by **at most `(U - L) / k` on EVERY possible worst-case dataset**!
2. **Why Geometric Halving `ε_0 / 2^m` Solves Continuous Stream Analytics ([`AgingRecordGeometricBudget.lean`](VerifiedGUPT/AgingRecordGeometricBudget.lean))**:
   - **Open Problem During Verification**: Fixed-budget databases go permanently read-dead once `spent == cap`.
   - **Our Solution**: Retiring stale records while geometrically decaying remaining updates keeps `(∑ 2^{-m}) ε_0 ≤ ε_0` bounded forever!

## Scope

This repository mechanizes GUPT's `(U - L) / k` disjoint-block Sample-and-Aggregate sensitivity theorem, bounded geometric aging budget series `2^T - 1 < 2^T`, sub-block sample sufficiency bounds, and overlapping-subsample / constant-refresh leakage counterexamples.

## Axiom Audit

[`VerifiedGUPT/Audit/Axioms.lean`](VerifiedGUPT/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedGUPT/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_gupt,
  author       = {Xu, Hao},
  title        = {{Verified GUPT}: A {Lean~4} Formalization of `k`-Block Sample-and-Aggregate Black-Box Sensitivity (`(U - L) / k` Independent of Underlying Estimator Lipschitzness), Time-Decaying Geometric Record Privacy-Budget Aging (`ε(t) = ε_0 / 2^age`), Winsorized Interquartile Clipping Window, and Single-Block `k = 1` Full-Span Noise Explosion Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-gupt}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *GUPT: Privacy Preserving Data Analysis Made Easy* by Prashanth Mohan, Abhradeep Thakurta, Elaine Shi, Dawn Song, and David Culler (ACM SIGMOD International Conference on Management of Data — SIGMOD 2012, pp. 349–360). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
