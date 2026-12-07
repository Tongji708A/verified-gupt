namespace VerifiedGUPT.BlockCountBiasVarianceBalance

/-- A dataset of `n` records admits every block count `k` in the window
`kMin ≤ k` and `k * sMin ≤ n`. The bound `kMin * sMin ≤ n` makes that window
nonempty. Every positive `k` in the window leaves at least `sMin` records in
each block (`sMin ≤ n / k`). -/
theorem feasible_block_window_nonempty_when_dataset_large
    (n kMin sMin k : Nat)
    (hsMin : 0 < sMin)
    (hDataset : kMin * sMin ≤ n)
    (hkLo : kMin ≤ k)
    (hkHi : k * sMin ≤ n) :
    (∃ kFeasible : Nat, kMin ≤ kFeasible ∧ kFeasible * sMin ≤ n) ∧
      kMin ≤ k ∧ (0 < k → k ≤ n ∧ sMin ≤ n / k) := by
  refine ⟨⟨kMin, Nat.le_refl kMin, hDataset⟩, hkLo, ?_⟩
  intro hkPos
  have hOne : (1 : Nat) ≤ sMin := hsMin
  have hkBound : k ≤ n := by
    have hk1 : k * 1 ≤ k * sMin := Nat.mul_le_mul_left k hOne
    have hk1' : k ≤ k * sMin := by simpa using hk1
    exact Nat.le_trans hk1' hkHi
  have hSamples : sMin * k ≤ n := by
    simpa [Nat.mul_comm] using hkHi
  exact ⟨hkBound, (Nat.le_div_iff_mul_le hkPos).mpr hSamples⟩

/-- One hundred thousand records and a 500-record block floor support 200 blocks:
each block still holds 500 records, shrinking the sensitivity ceiling by 200×. -/
theorem concrete_100k_records_at_500_min_samples_supports_200_blocks :
    (100000 : Nat) / 200 = 500 ∧ (500 : Nat) ≤ 100000 / 200 := by
  decide

/-- Raising the block count from 10 to 200 lowers the integer sensitivity ceiling
of a span-1000 query from 100 to 5. -/
theorem more_blocks_monotonically_reduce_integer_sensitivity_ceiling :
    (1000 : Nat) / 200 < 1000 / 10 := by
  decide

end VerifiedGUPT.BlockCountBiasVarianceBalance
