import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Linarith

namespace VerifiedGUPT.SampleAndAggregateSensitivity

/-- GUPT k-block sample-and-aggregate: one edited block, with both clamped
black-box outputs in `[L, U]`, shifts the block-sum by at most `U - L`.
The bound does not depend on the sum of the untouched blocks. -/
theorem single_edited_disjoint_block_shifts_k_block_sum_by_at_most_span
    (unchangedSum bOld bNew L U : ℤ)
    (hOldL : L ≤ bOld) (hOldU : bOld ≤ U)
    (hNewL : L ≤ bNew) (hNewU : bNew ≤ U) :
    (unchangedSum + bNew) - (unchangedSum + bOld) ≤ U - L ∧
      (unchangedSum + bOld) - (unchangedSum + bNew) ≤ U - L := by
  constructor
  · linarith [hOldL, hOldU, hNewL, hNewU]
  · linarith [hOldL, hOldU, hNewL, hNewU]

/-- One hundred blocks shrink mean sensitivity from span `1000` to `10`,
which is `100×` smaller Laplace noise than the monolithic one-block bound. -/
theorem hundred_blocks_shrink_mean_sensitivity_100x :
    ((1000 : ℤ) - 0) / 100 = 10 ∧
      ((1000 : ℤ) - 0) / 1 = 1000 ∧
      (1000 : ℤ) / 10 = 100 := by
  decide

/-- Clamping into `[0, 100]` absorbs a raw black-box jump from `-10^9` to `+10^9`. -/
theorem black_box_discontinuity_absorbed_by_block_clamping :
    max 0 (min 100 (1000000000 : ℤ)) - max 0 (min 100 (-1000000000 : ℤ)) = 100 := by
  decide

end VerifiedGUPT.SampleAndAggregateSensitivity
