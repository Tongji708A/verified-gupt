namespace VerifiedGUPT.AgingRecordGeometricBudget

/-- Numerator of the partial geometric aging series in dyadic form.
`dyadicNumSum T` equals `∑_{m=1}^T 2^{T-m}`, so
`(dyadicNumSum T) / 2^T = ∑_{m=1}^T 1 / 2^m`. -/
def dyadicNumSum : Nat → Nat
  | 0 => 0
  | T + 1 => 2 * dyadicNumSum T + 1

/-- Infinite-horizon geometric data-aging: the dyadic numerator stays strictly
below `2^T` at every finite horizon, including horizons past one million queries. -/
theorem geometric_dyadic_numerators_strictly_below_2_pow_T (T : Nat) :
    dyadicNumSum T + 1 = 2 ^ T ∧ dyadicNumSum T < 2 ^ T := by
  have hEq : dyadicNumSum T + 1 = 2 ^ T := by
    induction T with
    | zero => rfl
    | succ n ih =>
      simp only [dyadicNumSum, Nat.pow_succ]
      omega
  exact ⟨hEq, Nat.lt_of_succ_le (Nat.le_of_eq hEq)⟩

/-- Scaling the same numerator by a positive privacy cap `eps0` never reaches
`eps0 * 2^T`, so the cumulative aged budget stays strictly below `eps0`. -/
theorem scaled_aging_budget_never_reaches_cap_eps0 (eps0 T : Nat) (hpos : 0 < eps0) :
    eps0 * dyadicNumSum T < eps0 * (2 ^ T) := by
  have hlt : dyadicNumSum T < 2 ^ T :=
    (geometric_dyadic_numerators_strictly_below_2_pow_T T).2
  exact Nat.mul_lt_mul_of_pos_left hlt hpos

/-- Five aging epochs use numerator `31` against denominator `32`. -/
theorem five_epoch_aging_leaves_1_32_headroom :
    dyadicNumSum 5 = 31 ∧ 2 ^ 5 = 32 ∧ 31 < 32 := by
  decide

end VerifiedGUPT.AgingRecordGeometricBudget
