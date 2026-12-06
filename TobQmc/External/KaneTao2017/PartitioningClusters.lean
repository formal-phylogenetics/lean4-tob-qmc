module

public import Kane2017.Section1.Theorem1

/-!
# Kane and Tao 2017: a bound on partitioning clusters

D. Kane, T. Tao, *A bound on partitioning clusters*, Electron. J. Combin. 24 (2017), P2.31, read in its arXiv TeX (1702.00912v2). Its Theorem 1:
for a finite collection `X` of sets, the number of `(A₁, A₂, A) ∈ X³` with `A` the disjoint union of `A₁` and `A₂` is at most `|X|^(3/p)`, with
`p = log₃(27/4) = 1.73814...`, so `3/p = 1.72598...`. This is the `1.726` of the running time of ASTRAL-III that TOB-QMC quotes.

The paper is formalized in its own repository, lean4-kane2017, which this repository requires. The results that TOB-QMC's proofs use are stated
here in the source's terms, on finite sets (`Finset α`), and proved from the theorems of lean4-kane2017 that their docstrings name:
`theorem1` from `Kane2017.theorem1_finset`, and the exponent `three_div_p_le` from `Kane2017.three_div_p_bounds`.
-/

@[expose] public noncomputable section

open Finset

namespace External.KaneTao2017

/-- The exponent `p = log₃(27/4)`, lean4-kane2017's `Kane2017.p`. -/
def p : ℝ := Real.log (27 / 4) / Real.log 3

/-- **`3/p = 1.72598...` is at most the `1.726` that ASTRAL-III prints.** lean4-kane2017 proves the bounds on `3/p` as
`Kane2017.three_div_p_bounds`. -/
theorem three_div_p_le : 3 / p ≤ (1.726 : ℝ) := by
  rw [show p = Kane2017.p from Kane2017.p_eq.symm]
  exact Kane2017.three_div_p_bounds.2.1.le

variable {α : Type*} [DecidableEq α]

/-- The triples `(A₁, A₂, A)` of the three families with `A` the disjoint union of `A₁`, `A₂`; for `X X X`, lean4-kane2017's
`Kane2017.partitionTriples X`. -/
def triples (F G H : Finset (Finset α)) : Finset (Finset α × Finset α × Finset α) :=
  (F ×ˢ G ×ˢ H).filter fun t => Disjoint t.1 t.2.1 ∧ t.1 ∪ t.2.1 = t.2.2

theorem mem_triples {F G H : Finset (Finset α)} {t : Finset α × Finset α × Finset α} :
    t ∈ triples F G H ↔ t.1 ∈ F ∧ t.2.1 ∈ G ∧ t.2.2 ∈ H ∧ Disjoint t.1 t.2.1 ∧ t.1 ∪ t.2.1 = t.2.2 := by
  simp [triples, and_assoc]

/-- **Theorem 1 of the source, for finite sets** (`kane2017:main:indicator`), the bound: `|{(A₁, A₂, A) ∈ X³ : A = A₁ ⊎ A₂}| ≤ |X|^(3/p)` for a
finite collection `X` of finite sets, with `p = log₃(27/4)`. lean4-kane2017 proves it as `Kane2017.theorem1_finset`, by the source's argument:
Theorem 2, the convolution estimate, applied to indicator functions. -/
theorem theorem1 (X : Finset (Finset α)) : ((triples X X X).card : ℝ) ≤ (X.card : ℝ) ^ (3 / p) := by
  rw [show p = Kane2017.p from Kane2017.p_eq.symm]
  exact Kane2017.theorem1_finset X

/-- **The form ASTRAL-III prints**: `|Y| = O(|X|^1.726)`, here with constant one. -/
theorem card_triples_le_rpow (X : Finset (Finset α)) : ((triples X X X).card : ℝ) ≤ (X.card : ℝ) ^ (1.726 : ℝ) := by
  rcases X.eq_empty_or_nonempty with rfl | hne
  · simp [triples]
    positivity
  · refine (theorem1 X).trans (Real.rpow_le_rpow_of_exponent_le ?_ three_div_p_le)
    exact_mod_cast card_pos.2 hne

end External.KaneTao2017
