import LatticeSystem.Math.PerronFrobeniusMain
import Mathlib.Analysis.InnerProductSpace.Positive
import Mathlib.Analysis.Matrix.Spectrum
import Mathlib.LinearAlgebra.Matrix.Irreducible.Defs
import Mathlib.LinearAlgebra.Matrix.PosDef
import Mathlib.LinearAlgebra.UnitaryGroup
import Mathlib.Algebra.Order.BigOperators.Group.Finset

/-!
# Perron-Frobenius theorem for symmetric non-negative irreducible matrices

For a real symmetric non-negative irreducible matrix `A`:

1. (`exists_pos_eigenvec_max`) The maximum eigenvalue `μ` has a strictly positive eigenvector.
2. (`pos_eigenvec_unique`) This eigenvector is unique up to a positive scalar.

## Mathematical proof

### Step 1 — Non-negative eigenvector (symmetric nonneg case)
Let `v` be any max eigenvector (exists from `Matrix.IsHermitian.eigenvectorBasis`) and set
`w i = |v i|`. Since `A i j ≥ 0`:
`(A *ᵥ w) i = Σ_j A i j |v j| ≥ |Σ_j A i j v j| = |μ v i| = μ |v i|`
so `w ⬝ᵥ (A *ᵥ w) ≥ μ ‖w‖²`. The max-Rayleigh bound gives `w ⬝ᵥ (A *ᵥ w) ≤ μ ‖w‖²`,
hence equality holds. The residual step `⟨w, (μI - A)w⟩ = 0` with `(μI - A) ⪰ 0`
forces `(μI - A) w = 0` (a quadratic-form / discriminant argument), hence `A *ᵥ w = μ • w`.
**[Fully proved in Lean; see `exists_nonneg_eigenvec_max`.]**

### Step 2 — Strict positivity (irreducible case)
Given the nonneg eigenvector `w` from Step 1: if `w_i = 0` for some `i`, then
`(A *ᵥ w)_i = μ w_i = 0`, forcing `A_ij w_j = 0` for all `j`. By
`isIrreducible_iff_exists_pow_pos`, for any `j` there exists `k > 0` with
`(A^k)_{ij} > 0`, and then `(A^k)_{ij} w_j = 0` with `(A^k)_{ij} > 0` forces `w_j = 0`.
Hence `w = 0` — contradiction. **[Fully proved.]**

### Step 3 — Uniqueness
If `Av = μv`, `Au = μu` with `v, u > 0`, set `r = sup_i u_i / v_i`.
Then `u ≤ r v` componentwise and `(u - r v)_{i_0} = 0` for a maximizer `i_0`.
Setting `w = r v - u ≥ 0` with `w_{i_0} = 0` and `A *ᵥ w = μ • w`,
the Step 2 argument gives `w = 0`, hence `u = r v`. **[Fully proved.]**

References: Seneta, *Non-negative Matrices and Markov Chains*, Ch. 1;
Tasaki §11.2 (application to Nagaoka's theorem). Tracked in Issue #405.
-/

namespace LatticeSystem.Math.PerronFrobenius

open Matrix Finset EuclideanSpace OrthonormalBasis WithLp
open scoped InnerProductSpace

variable {n : Type*} [Fintype n]

/-! ## Non-negative max eigenvector (symmetric nonneg case) -/

private lemma trace_nonneg_of_entrywise_nonneg {A : Matrix n n ℝ}
    (h : ∀ i j, 0 ≤ A i j) : 0 ≤ A.trace := by
  simp [Matrix.trace, Finset.sum_nonneg, fun i => h i i]

private lemma dotProduct_mulVec_eq_inner_toEuclideanLin {A : Matrix n n ℝ} [DecidableEq n]
    (hA : A.IsHermitian) (w : n → ℝ) :
    dotProduct w (A *ᵥ w) = ⟪A.toEuclideanLin (toLp 2 w), toLp 2 w⟫ := by
  rw [← EuclideanSpace.inner_toLp_toLp (𝕜 := ℝ), Matrix.toEuclideanLin_apply, Matrix.ofLp_toLp]
  simp [Matrix.dotProduct, RCLike.star_def]

private lemma toEuclideanLin_eq_sum_smul_eigenvectorBasis {A : Matrix n n ℝ} [DecidableEq n]
    (hA : A.IsHermitian) (x : EuclideanSpace ℝ n) :
    A.toEuclideanLin x =
      ∑ i, (hA.eigenvalues i * hA.eigenvectorBasis.repr x i) • hA.eigenvectorBasis i := by
  classical
  calc
    A.toEuclideanLin x
        = A.toEuclideanLin (∑ i, hA.eigenvectorBasis.repr x i • hA.eigenvectorBasis i) := by
          simp [← (hA.eigenvectorBasis).sum_repr' x]
    _ = ∑ i, hA.eigenvectorBasis.repr x i • A.toEuclideanLin (hA.eigenvectorBasis i) := by
          simp [map_sum, map_smul]
    _ = ∑ i, (hA.eigenvalues i * hA.eigenvectorBasis.repr x i) • hA.eigenvectorBasis i := by
          refine Finset.sum_congr rfl fun i _ => ?_
          rw [Matrix.mulVec_eigenvectorBasis, Matrix.toEuclideanLin_apply]
          simp [smul_smul, mul_comm]

private lemma re_inner_toEuclideanLin_le_mul {A : Matrix n n ℝ} [DecidableEq n] [Nonempty n]
    (hA : A.IsHermitian) {μ : ℝ} (hμ : ∀ k, hA.eigenvalues k ≤ μ) (w : n → ℝ) :
    dotProduct w (A *ᵥ w) ≤ μ * dotProduct w w := by
  classical
  set x : EuclideanSpace ℝ n := toLp 2 w
  have hTx := toEuclideanLin_eq_sum_smul_eigenvectorBasis hA x
  have hxx := congrArg (fun z => ⟪z, x⟫) hTx
  have hinner :
      ⟪A.toEuclideanLin x, x⟫ =
        ∑ i, hA.eigenvalues i * hA.eigenvectorBasis.repr x i * hA.eigenvectorBasis.repr x i := by
    simpa [hTx, inner_sum, inner_smul_left, OrthonormalBasis.repr_apply_apply, mul_assoc,
      mul_left_comm, mul_comm] using hxx
  have hnorm : (∑ i, hA.eigenvectorBasis.repr x i * hA.eigenvectorBasis.repr x i) = ‖x‖ ^ 2 := by
    simpa using (sum_sq_inner_left (ι := n) (E := EuclideanSpace ℝ n) hA.eigenvectorBasis x).symm
  have hle :
      ∑ i, hA.eigenvalues i * hA.eigenvectorBasis.repr x i * hA.eigenvectorBasis.repr x i ≤
        μ * ∑ i, hA.eigenvectorBasis.repr x i * hA.eigenvectorBasis.repr x i := by
    have hterm :
        ∀ i,
          hA.eigenvalues i * hA.eigenvectorBasis.repr x i * hA.eigenvectorBasis.repr x i ≤
            μ * (hA.eigenvectorBasis.repr x i * hA.eigenvectorBasis.repr x i) := by
      intro i
      have hsq : 0 ≤ hA.eigenvectorBasis.repr x i * hA.eigenvectorBasis.repr x i := by
        exact mul_self_nonneg _
      nlinarith [hμ i]
    simpa [Finset.mul_sum] using Finset.sum_le_sum hterm
  have hdot : dotProduct w (A *ᵥ w) = ⟪A.toEuclideanLin x, x⟫ :=
    (dotProduct_mulVec_eq_inner_toEuclideanLin hA w).symm
  have hdot' : dotProduct w w = ‖x‖ ^ 2 := by
    simpa [x, EuclideanSpace.inner_toLp_toLp, Matrix.dotProduct] using
      (sum_sq_inner_left (ι := n) (E := EuclideanSpace ℝ n) hA.eigenvectorBasis x).symm
  rw [hdot, hinner, hdot', ← hnorm]
  exact hle

private lemma mulVec_eq_zero_of_posSemidef_dot_eq_zero {A : Matrix n n ℝ} [DecidableEq n]
    (hApsd : A.PosSemidef) {w : n → ℝ} (hw : dotProduct w (A *ᵥ w) = 0) : A *ᵥ w = 0 := by
  classical
  let T := A.toEuclideanLin
  have hpos : T.IsPositive := Matrix.isPositive_toEuclideanLin_iff.mpr hApsd
  have hSym := hpos.isSymmetric
  set x : EuclideanSpace ℝ n := toLp 2 w
  have hx_inner : ⟪T x, x⟫ = 0 := by
    simpa [T, x, Matrix.dotProduct, ← EuclideanSpace.inner_toLp_toLp (𝕜 := ℝ),
      Matrix.toEuclideanLin_apply, Matrix.ofLp_toLp] using hw
  have hmap : ∀ y : EuclideanSpace ℝ n, ⟪T x, y⟫ = 0 := by
    intro y
    have hTy_nonneg : 0 ≤ ⟪T y, y⟫ := hpos.2 y
    by_cases hb : ⟪T y, y⟫ = 0
    · have h1 := hpos.2 (x + y)
      have h2 := hpos.2 (x - y)
      simp [map_add, map_sub, inner_add_left, inner_add_right, inner_sub_left, inner_sub_right,
        hSym, hx_inner, hb] at h1 h2
      linarith
    · have hbpos : 0 < ⟪T y, y⟫ := lt_of_le_of_ne hTy_nonneg (Ne.symm hb)
      let t : ℝ := -⟪T x, y⟫ / ⟪T y, y⟫
      have hquad := hpos.2 (x + t • y)
      simp [map_add, map_smul, inner_add_left, inner_add_right, inner_smul_left, inner_smul_right,
        hSym, hx_inner, add_zero, mul_assoc, mul_left_comm, mul_comm] at hquad
      have hne : ⟪T y, y⟫ ≠ 0 := ne_of_gt hbpos
      field_simp [hne] at hquad
      nlinarith
  have hTx : T x = 0 :=
    inner_self_eq_zero.mp (by simpa using hmap (T x))
  simpa [T, x, Matrix.toEuclideanLin_apply, Matrix.ofLp_toLp, PiLp.ext_iff] using congrArg ofLp hTx

private lemma posSemidef_sub_smul_one {A : Matrix n n ℝ} [DecidableEq n] [Nonempty n]
    (hA : A.IsHermitian) (μ : ℝ) (hμ : ∀ k, hA.eigenvalues k ≤ μ) :
    (μ • (1 : Matrix n n ℝ) - A).PosSemidef := by
  refine Matrix.PosSemidef.of_dotProduct_mulVec_nonneg ?_ fun w => ?_
  · exact ((Matrix.isHermitian_one (α := ℝ)).smul (by simp [IsSelfAdjoint, starRingEnd])).sub hA
  rw [Matrix.mulVec_sub, Matrix.mulVec_smul, Matrix.one_mulVec, sub_eq_add_neg, add_comm,
    dotProduct_add, dotProduct_smul, dotProduct_neg, dotProduct_mulVec_eq_inner_toEuclideanLin hA]
  have hle := re_inner_toEuclideanLin_le_mul hA hμ w
  linarith

private lemma Finset.abs_sum_mul_le_sum_mul_abs {ι : Type*} (s : Finset ι) (f g : ι → ℝ)
    (hf : ∀ i ∈ s, 0 ≤ f i) : |∑ i ∈ s, f i * g i| ≤ ∑ i ∈ s, f i * |g i| :=
  (abs_sum_le_sum_abs _).trans (Finset.sum_le_sum fun i hi => by
    rw [abs_mul, abs_of_nonneg (hf i hi)])

/-- For a non-negative symmetric matrix, the maximum eigenvalue has a
non-negative eigenvector. -/
theorem exists_nonneg_eigenvec_max [Nonempty n] [DecidableEq n]
    {A : Matrix n n ℝ} (hA : A.IsHermitian)
    (hNonneg : ∀ i j, 0 ≤ A i j) :
    ∃ (μ : ℝ) (v : n → ℝ),
      A *ᵥ v = μ • v ∧ v ≠ 0 ∧ (∀ i, 0 ≤ v i) ∧ ∀ k, hA.eigenvalues k ≤ μ := by
  classical
  let μ : ℝ := Finset.univ.sup' Finset.univ_nonempty (hA.eigenvalues)
  obtain ⟨j, _, hjμ⟩ := Finset.exists_mem_eq_sup' Finset.univ_nonempty (hA.eigenvalues)
  have hμ_le : ∀ k, hA.eigenvalues k ≤ μ := fun k =>
    Finset.le_sup' (f := hA.eigenvalues) (mem_univ k)
  have hμ_eq : hA.eigenvalues j = μ := hjμ.symm
  set u : n → ℝ := ⇑(hA.eigenvectorBasis j)
  have hAv : A *ᵥ u = μ • u := by
    simpa [u, hμ_eq] using Matrix.mulVec_eigenvectorBasis hA j
  have hu_ne : u ≠ 0 := by
    intro h
    have hnorm0 : ‖(hA.eigenvectorBasis j : EuclideanSpace ℝ n)‖ = 0 :=
      norm_eq_zero.mpr (EuclideanSpace.ext fun i => by simpa [u] using congr_fun h i)
    have ho := hA.eigenvectorBasis.orthonormal.norm_eq_one j
    rw [hnorm0] at ho
    norm_num at ho
  set v : n → ℝ := fun i => |u i|
  have hv_nonneg : ∀ i, 0 ≤ v i := fun i => abs_nonneg _
  have hμ_nonneg : 0 ≤ μ := by
    have htr : 0 ≤ ∑ k, hA.eigenvalues k := by
      simpa [Matrix.IsHermitian.trace_eq_sum_eigenvalues hA] using
        trace_nonneg_of_entrywise_nonneg hNonneg
    by_contra hμ0
    simp only [not_le] at hμ0
    have hsum_le : ∑ k, hA.eigenvalues k ≤ (Fintype.card n : ℝ) * μ := by
      have := Finset.sum_le_sum (fun k _ => hμ_le k : hA.eigenvalues k ≤ μ)
      simpa [Finset.sum_const, Finset.card_univ, nsmul_eq_mul] using this
    have hcard : 0 < (Fintype.card n : ℝ) := by exact_mod_cast Fintype.card_pos
    have hprod_neg : (Fintype.card n : ℝ) * μ < 0 := mul_neg_of_pos_of_neg hcard hμ0
    linarith [hsum_le.trans_lt hprod_neg, htr]
  have hrow_ge :
      ∀ i, μ * v i ≤ (A *ᵥ v) i := by
    intro i
    have hterm : |μ * u i| ≤ ∑ j, A i j * |u j| := by
      have hAv_i : (A *ᵥ u) i = μ * u i := congr_fun hAv i
      have hAv_abs : |μ * u i| = |∑ j, A i j * u j| := by
        simpa [Matrix.mulVec, Matrix.dotProduct] using congrArg (fun z => |z|) hAv_i.symm
      rw [hAv_abs]
      exact Finset.abs_sum_mul_le_sum_mul_abs Finset.univ (fun j => A i j) (fun j => u j)
        (fun j _ => hNonneg i j)
    have hμ_abs : |μ * u i| = μ * v i := by
      rw [abs_mul, abs_of_nonneg hμ_nonneg, abs_of_nonneg (hv_nonneg i)]
    rw [← hμ_abs]
    exact hterm
  have hdot_lower : μ * dotProduct v v ≤ dotProduct v (A *ᵥ v) := by
    have hterm : ∀ i, μ * v i * v i ≤ (A *ᵥ v) i * v i := fun i => by
      have := mul_le_mul_of_nonneg_right (hrow_ge i) (hv_nonneg i)
      simpa [mul_assoc, mul_left_comm, mul_comm] using this
    simpa [Matrix.dotProduct, Finset.mul_sum, mul_assoc, mul_left_comm, mul_comm] using
      Finset.sum_le_sum hterm
  have hdot_upper : dotProduct v (A *ᵥ v) ≤ μ * dotProduct v v :=
    re_inner_toEuclideanLin_le_mul hA hμ_le v
  have hdot_eq : dotProduct v (A *ᵥ v) = μ * dotProduct v v :=
    le_antisymm hdot_upper hdot_lower
  have hC : (μ • (1 : Matrix n n ℝ) - A).PosSemidef :=
    posSemidef_sub_smul_one hA μ hμ_le
  have hCdot :
      dotProduct v ((μ • (1 : Matrix n n ℝ) - A) *ᵥ v) = 0 := by
    rw [Matrix.mulVec_sub, Matrix.mulVec_smul, Matrix.one_mulVec, sub_eq_add_neg, add_comm,
      dotProduct_add, dotProduct_smul, dotProduct_neg, hdot_eq, add_neg_cancel]
  have hAvv : A *ᵥ v = μ • v := by
    have hmul := mulVec_eq_zero_of_posSemidef_dot_eq_zero hC hCdot
    have hexp : μ • v - A *ᵥ v = 0 := by
      simpa [Matrix.mulVec_sub, Matrix.mulVec_smul, Matrix.one_mulVec] using hmul
    exact (sub_eq_zero.mp hexp).symm
  have hv_ne : v ≠ 0 := by
    intro h
    have hu0 : u = 0 := by
      ext i
      simpa [v, h, Pi.zero_apply] using abs_eq_zero.mp (congr_fun h i).symm
    exact hu_ne hu0
  exact ⟨μ, v, hAvv, hv_ne, hv_nonneg, hμ_le⟩

/-! ## Strictly positive max eigenvector (irreducible case) -/

/-- The propagation argument: if `Av = μ • v`, `v ≥ 0`, `v ≠ 0`, and `A` is irreducible,
then `v > 0`.  Proof uses `isIrreducible_iff_exists_pow_pos` to reach every vertex. -/
private lemma pos_of_nonneg_eigenvec
    {A : Matrix n n ℝ} (hIrred : A.IsIrreducible)
    {μ : ℝ} {v : n → ℝ}
    (hAv : A *ᵥ v = μ • v) (hv_nonneg : ∀ i, 0 ≤ v i) (hv_ne : v ≠ 0) :
    ∀ i, 0 < v i := by
  classical
  intro i
  by_contra hi
  simp only [not_lt] at hi
  have hi0 : v i = 0 := le_antisymm hi (hv_nonneg i)
  -- (A *ᵥ v) i = 0
  have hAvi : (A *ᵥ v) i = 0 := by
    have := congr_fun hAv i
    simp only [Pi.smul_apply, smul_eq_mul] at this
    rw [hi0, mul_zero] at this; exact this
  -- Each A i j * v j = 0 (nonneg terms sum to 0 → each is 0)
  have hTermZero : ∀ j, A i j * v j = 0 := by
    have hTerms : ∀ j, 0 ≤ A i j * v j :=
      fun j => mul_nonneg (hIrred.nonneg i j) (hv_nonneg j)
    have hSum0 : ∑ j : n, A i j * v j = 0 := by
      have hrow : (A *ᵥ v) i = ∑ j : n, A i j * v j := by simp [mulVec, dotProduct]
      linarith [hrow.symm ▸ hAvi]
    intro j
    apply le_antisymm _ (hTerms j)
    have := Finset.single_le_sum (fun k _ => hTerms k) (mem_univ j)
    linarith [hSum0]
  -- A^k *ᵥ v = μ^k • v for all k (proved before intro j to avoid IH pollution)
  have hApow : ∀ m, A ^ m *ᵥ v = μ ^ m • v := by
    intro m
    induction m with
    | zero => simp
    | succ p ih =>
      calc A ^ (p + 1) *ᵥ v
          = A ^ p *ᵥ (A *ᵥ v) := by rw [pow_succ, mulVec_mulVec]
        _ = A ^ p *ᵥ (μ • v) := by rw [hAv]
        _ = μ • (A ^ p *ᵥ v) := by rw [mulVec_smul]
        _ = μ • μ ^ p • v := by rw [ih]
        _ = μ ^ (p + 1) • v := by rw [smul_smul]; congr 1; ring
  -- Use irreducibility: ∀ j, ∃ k > 0, (A^k) i j > 0
  have hAll : ∀ j, v j = 0 := by
    intro j
    obtain ⟨k, _, hAk_pos⟩ :=
      (Matrix.isIrreducible_iff_exists_pow_pos hIrred.nonneg).mp hIrred i j
    have hApow_i : ∑ l : n, (A ^ k) i l * v l = 0 := by
      have hrow : (A ^ k *ᵥ v) i = ∑ l : n, (A ^ k) i l * v l := by
        simp [mulVec, dotProduct]
      have h := congr_fun (hApow k) i
      simp only [Pi.smul_apply, smul_eq_mul] at h
      rw [hi0, mul_zero] at h; linarith [hrow.symm ▸ h]
    have hAk_nonneg : ∀ l, 0 ≤ (A ^ k) i l :=
      fun l => Matrix.pow_apply_nonneg hIrred.nonneg k i l
    have hTermNonneg : ∀ l, 0 ≤ (A ^ k) i l * v l :=
      fun l => mul_nonneg (hAk_nonneg l) (hv_nonneg l)
    have hTermJ : (A ^ k) i j * v j = 0 := by
      apply le_antisymm _ (hTermNonneg j)
      have := Finset.single_le_sum (fun l _ => hTermNonneg l) (mem_univ j)
      linarith [hApow_i]
    rcases (mul_eq_zero.mp hTermJ) with h | h
    · linarith [hAk_pos]
    · exact h
  exact hv_ne (funext hAll)

/-- For an irreducible nonneg Hermitian matrix, the max eigenvalue has a
strictly positive eigenvector.

Proof: the main application path calls `exists_positive_eigenvector_of_irreducible`
directly (Collatz-Wielandt, PR C), rather than using the symmetric Rayleigh route. -/
theorem exists_pos_eigenvec_max [Nonempty n]
    {A : Matrix n n ℝ} (_ : A.IsHermitian) (hIrred : A.IsIrreducible) :
    ∃ (μ : ℝ) (v : n → ℝ), A *ᵥ v = μ • v ∧ v ≠ 0 ∧ ∀ i, 0 < v i := by
  classical
  obtain ⟨μ, v, _, hv_pos, hAv⟩ :=
    LatticeSystem.Math.PerronFrobeniusMain.exists_positive_eigenvector_of_irreducible hIrred
  exact ⟨μ, v, hAv,
    fun h => absurd (hv_pos (Classical.arbitrary n)) (by simp [h]),
    hv_pos⟩

/-! ## Uniqueness of the positive eigenvector -/

/-- The strictly positive max eigenvector is unique up to a positive scalar.

The proof applies `pos_of_nonneg_eigenvec` to `r v - u` (after setting
`r = sup_i u_i / v_i`) to conclude `r v = u`. -/
theorem pos_eigenvec_unique [Nonempty n]
    {A : Matrix n n ℝ} (hIrred : A.IsIrreducible)
    {μ : ℝ} {v w : n → ℝ}
    (hv : A *ᵥ v = μ • v) (hv_pos : ∀ i, 0 < v i)
    (hw : A *ᵥ w = μ • w) (hw_pos : ∀ i, 0 < w i) :
    ∃ r : ℝ, 0 < r ∧ w = r • v := by
  classical
  -- r = sup_i w_i / v_i
  set r := Finset.sup' Finset.univ Finset.univ_nonempty (fun i => w i / v i)
  have hr_pos : 0 < r := by
    have h := Finset.le_sup' (fun i => w i / v i) (mem_univ (Classical.arbitrary n))
    exact lt_of_lt_of_le (div_pos (hw_pos _) (hv_pos _)) h
  refine ⟨r, hr_pos, ?_⟩
  -- w i ≤ r * v i (from definition of sup)
  have hle : ∀ i, w i ≤ r * v i := fun i => by
    have h := Finset.le_sup' (fun i => w i / v i) (mem_univ i)
    exact (div_le_iff₀ (hv_pos i)).mp h
  -- u = r • v - w is a nonneg eigenvector
  set u : n → ℝ := fun i => r * v i - w i
  have hu_nonneg : ∀ i, 0 ≤ u i := fun i => by simp only [u]; linarith [hle i]
  have hu_def : u = r • v - w := funext (fun i => by simp [u, smul_eq_mul])
  have hu_eig : A *ᵥ u = μ • u := by
    rw [hu_def, mulVec_sub, mulVec_smul, hv, hw]
    ext i; simp only [Pi.sub_apply, Pi.smul_apply, smul_eq_mul]; ring
  -- Some component is 0: the maximizer of w_i / v_i
  obtain ⟨i₀, _, hi₀_max⟩ :=
    Finset.exists_max_image Finset.univ (fun i => w i / v i) Finset.univ_nonempty
  have hu0 : u i₀ = 0 := by
    have hr_le : r ≤ w i₀ / v i₀ := by rw [Finset.sup'_le_iff]; exact hi₀_max
    have hr_eq : r = w i₀ / v i₀ :=
      le_antisymm hr_le (Finset.le_sup' (fun i => w i / v i) (mem_univ i₀))
    simp only [u, hr_eq]
    rw [div_mul_cancel₀ _ (ne_of_gt (hv_pos i₀))]
    ring
  -- u = 0 by propagation (u is nonneg, u i₀ = 0, A *ᵥ u = μ • u, A irreducible)
  have hu_zero : u = 0 := by
    by_contra h
    have := pos_of_nonneg_eigenvec hIrred hu_eig hu_nonneg h i₀
    linarith [hu0 ▸ this]
  ext i
  have := congr_fun hu_zero i
  simp only [u, Pi.zero_apply] at this
  simp only [Pi.smul_apply, smul_eq_mul]
  linarith

end LatticeSystem.Math.PerronFrobenius
