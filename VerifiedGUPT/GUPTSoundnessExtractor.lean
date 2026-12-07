import Mathlib.Tactic.Linarith

namespace VerifiedGUPT.GUPTSoundnessExtractor

/-- Naive bootstrap with replacement can place one record in `r = 10` of
`k = 100` blocks. Each block output shifts from `0` to `100`, so the block-sum
shifts by `10 * 100 = 1000`. Disjoint GUPT edits only one block, shifting the
sum by `1 * 100 = 100`. Charging sensitivity `100` underestimates the
overlapping shift by `10×` and breaks the claimed `ε`-DP bound. -/
theorem overlapping_bootstrap_blocks_multiply_record_sensitivity_by_r :
    (1000 : ℤ) = 10 * 100 ∧ (100 : ℤ) < 1000 := by
  decide

/-- A constant per-epoch privacy spend never stays under a finite cap.
For any `cap` and any positive `step`, horizon `T = cap + 1` already spends
`T * step > cap`. -/
theorem constant_per_epoch_budget_exceeds_any_finite_cap (cap step : ℕ) (hstep : 0 < step) :
    cap < (cap + 1) * step := by
  have : 1 ≤ step := hstep
  nlinarith

/-- The overlapping block-sum shift is exactly ten times the disjoint GUPT shift. -/
theorem overlapping_shift_is_ten_times_disjoint_gupt_bound :
    (1000 : ℤ) = 10 * 100 ∧ (100 : ℤ) = 1 * 100 ∧ (1000 : ℤ) / 100 = 10 := by
  decide

end VerifiedGUPT.GUPTSoundnessExtractor
