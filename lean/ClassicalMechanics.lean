import Init

/-!
# lean-classical-mechanics, pilot floor

This file is Tier 1. It proves real theorems in an abstract
finite-dimensional model. It does not touch the bottleneck.
The bottleneck is the geometric layer on manifolds:
symplectic forms, Noether's theorem, and differential forms
in Mathlib, plus the ODE existence layer for trajectories
on manifolds. That work stays open.

Convention, locked here: the inner product is conjugate-free,
the symplectic form is `ω((q1, p1), (q2, p2)) = q1 * p2 - q2 * p1`,
the cross product follows the right-hand rule,
and the Lagrangian is `L = T - V` with `T = (m / 2) * v ^ 2`.

This file does not prove Kerr stability. It does not prove
the Yang-Mills mass gap. It does not prove Navier-Stokes.
It uses standalone Lean core only, no Mathlib import.
Mathlib integration is queued in GAP.md.

Downstream failing example, from Stage 1: a researcher wants
`#check @SymplecticForm` in Mathlib. Lean has no such
identifier in Mathlib today. This file does not add it to
Mathlib. It builds the abstract layer that a Mathlib layer
would need to state it.
-/

namespace LeanCM

universe u

/-- Abstract scalars: a field with negation, subtraction, inverses, and an order. -/
structure Scalars (R : Type u) where
  zero : R
  one : R
  add : R → R → R
  mul : R → R → R
  neg : R → R
  sub : R → R → R
  inv : R → R
  le : R → R → Prop
  add_comm : ∀ a b, add a b = add b a
  add_assoc : ∀ a b c, add (add a b) c = add a (add b c)
  zero_add : ∀ a, add zero a = a
  add_zero : ∀ a, add a zero = a
  neg_add_cancel : ∀ a, add (neg a) a = zero
  add_neg_cancel : ∀ a, add a (neg a) = zero
  neg_zero : neg zero = zero
  neg_neg : ∀ a, neg (neg a) = a
  neg_add : ∀ a b, neg (add a b) = add (neg a) (neg b)
  sub_eq_add_neg : ∀ a b, sub a b = add a (neg b)
  neg_mul : ∀ a b, neg (mul a b) = mul (neg a) b
  mul_neg : ∀ a b, neg (mul a b) = mul a (neg b)
  sub_mul : ∀ a b c, mul (sub a b) c = sub (mul a c) (mul b c)
  mul_sub : ∀ a b c, mul a (sub b c) = sub (mul a b) (mul a c)
  mul_comm : ∀ a b, mul a b = mul b a
  mul_assoc : ∀ a b c, mul (mul a b) c = mul a (mul b c)
  one_mul : ∀ a, mul one a = a
  mul_one : ∀ a, mul a one = a
  mul_zero : ∀ a, mul a zero = zero
  zero_mul : ∀ a, mul zero a = zero
  mul_add : ∀ a b c, mul (add a b) c = add (mul a c) (mul b c)
  add_mul : ∀ a b c, mul a (add b c) = add (mul a b) (mul a c)
  mul_eq_zero : ∀ a b, mul a b = zero → a = zero ∨ b = zero
  inv_mul_cancel : ∀ a, a ≠ zero → mul (inv a) a = one
  mul_inv_cancel : ∀ a, a ≠ zero → mul a (inv a) = one
  le_refl : ∀ a, le a a
  le_trans : ∀ a b c, le a b → le b c → le a c
  one_nonneg : le zero one
  le_add_nonneg : ∀ a b, le zero a → le zero b → le zero (add a b)
  mul_nonneg : ∀ a b, le zero a → le zero b → le zero (mul a b)
  inv_nonneg : ∀ a, le zero a → le zero (inv a)

/-- Abstract vector operations over the scalars. -/
structure Vops (R V : Type u) (s : Scalars R) where
  zero : V
  add : V → V → V
  neg : V → V
  sub : V → V → V
  scale : R → V → V
  add_comm : ∀ x y, add x y = add y x
  add_assoc : ∀ x y z, add (add x y) z = add x (add y z)
  zero_add : ∀ x, add zero x = x
  add_zero : ∀ x, add x zero = x
  neg_add_cancel : ∀ x, add (neg x) x = zero
  add_neg_cancel : ∀ x, add x (neg x) = zero
  neg_zero : neg zero = zero
  sub_eq_add_neg : ∀ x y, sub x y = add x (neg y)
  scale_add : ∀ a x y, scale a (add x y) = add (scale a x) (scale a y)
  scale_mul : ∀ a b x, scale (s.mul a b) x = scale a (scale b x)
  scale_one : ∀ x, scale s.one x = x
  scale_zero : ∀ a, scale a zero = zero

/-- 3-vectors: functions from the three coordinate indices to scalars. -/
abbrev V3 (R : Type u) : Type u := Fin 3 → R

/-- The dot product: the sum of the three component products. -/
def dot {R : Type u} (s : Scalars R) (a b : V3 R) : R :=
  s.add (s.add (s.mul (a 0) (b 0)) (s.mul (a 1) (b 1))) (s.mul (a 2) (b 2))

/-- The cross product, by the explicit right-hand-rule formula. -/
def cross {R : Type u} (s : Scalars R) (a b : V3 R) : V3 R :=
  fun i =>
    if i = 0 then s.sub (s.mul (a 1) (b 2)) (s.mul (a 2) (b 1))
    else if i = 1 then s.sub (s.mul (a 2) (b 0)) (s.mul (a 0) (b 2))
    else s.sub (s.mul (a 0) (b 1)) (s.mul (a 1) (b 0))

section ScalarLemmas

variable {R : Type u} {s : Scalars R}

/-- A cyclic permutation of a triple product. -/
theorem mul_perm (a b c : R) :
    s.mul (s.mul a b) c = s.mul (s.mul b c) a := by
  calc s.mul (s.mul a b) c = s.mul a (s.mul b c) := s.mul_assoc a b c
    _ = s.mul (s.mul b c) a := s.mul_comm a (s.mul b c)

/-- Swapping the last two factors of a triple product. -/
theorem mul_swap_last (a b c : R) :
    s.mul (s.mul a b) c = s.mul (s.mul a c) b := by
  calc s.mul (s.mul a b) c = s.mul a (s.mul b c) := s.mul_assoc a b c
    _ = s.mul a (s.mul c b) := by rw [s.mul_comm b c]
    _ = s.mul (s.mul a c) b := (s.mul_assoc a c b).symm

/-- Negation swaps the sides of a subtraction. -/
theorem neg_sub (a b : R) : s.neg (s.sub a b) = s.sub b a := by
  calc s.neg (s.sub a b) = s.neg (s.add a (s.neg b)) := by rw [s.sub_eq_add_neg]
    _ = s.add (s.neg a) (s.neg (s.neg b)) := s.neg_add a (s.neg b)
    _ = s.add (s.neg a) b := by rw [s.neg_neg]
    _ = s.add b (s.neg a) := s.add_comm _ _
    _ = s.sub b a := (s.sub_eq_add_neg b a).symm

/-- A telescoping sum of two differences. -/
theorem sub_add_neg (a b c : R) :
    s.add (s.add a (s.neg b)) (s.add b (s.neg c)) = s.add a (s.neg c) := by
  calc s.add (s.add a (s.neg b)) (s.add b (s.neg c))
      = s.add (s.add (s.add a (s.neg b)) b) (s.neg c) := (s.add_assoc _ _ _).symm
    _ = s.add (s.add a (s.add (s.neg b) b)) (s.neg c) := by
        rw [s.add_assoc a (s.neg b) b]
    _ = s.add (s.add a s.zero) (s.neg c) := by rw [s.neg_add_cancel]
    _ = s.add a (s.neg c) := by rw [s.add_zero]

/-- Three differences that cancel cyclically, in one direction. -/
theorem neg_telescope (x y z : R) :
    s.add (s.add (s.add x (s.neg z)) (s.add y (s.neg x)))
      (s.add z (s.neg y)) = s.zero := by
  rw [s.add_comm (s.add x (s.neg z)) (s.add y (s.neg x)),
    sub_add_neg y x z, sub_add_neg y z y, s.add_neg_cancel]

/-- Three differences that cancel cyclically, in the other direction. -/
theorem neg_telescope_rev (x y z : R) :
    s.add (s.add (s.add x (s.neg y)) (s.add y (s.neg z)))
      (s.add z (s.neg x)) = s.zero := by
  rw [sub_add_neg x y z, sub_add_neg x z x, s.add_neg_cancel]

/-- A difference of sums splits into a sum of differences. -/
theorem sub_add_sub (a b c d : R) :
    s.sub (s.add a b) (s.add c d)
      = s.add (s.sub a c) (s.sub b d) := by
  calc s.sub (s.add a b) (s.add c d)
      = s.add (s.add a b) (s.neg (s.add c d)) := s.sub_eq_add_neg _ _
    _ = s.add (s.add a b) (s.add (s.neg c) (s.neg d)) := by rw [s.neg_add]
    _ = s.add (s.add a (s.neg c)) (s.add b (s.neg d)) := by
        rw [s.add_assoc a b (s.add (s.neg c) (s.neg d)),
          ← s.add_assoc b (s.neg c) (s.neg d),
          s.add_comm b (s.neg c),
          s.add_assoc (s.neg c) b (s.neg d),
          ← s.add_assoc a (s.neg c) (s.add b (s.neg d))]
    _ = s.add (s.sub a c) (s.sub b d) := by
        rw [s.sub_eq_add_neg a c, s.sub_eq_add_neg b d]

/-- Twice a value is the value times two. -/
theorem add_self_mul (x : R) :
    s.mul (s.add s.one s.one) x = s.add x x := by
  rw [s.mul_add, s.one_mul]

/-- The middle exchange: swap the inner factors of two products. -/
theorem mul_mul_mul (a b c d : R) :
    s.mul (s.mul a b) (s.mul c d) = s.mul (s.mul a c) (s.mul b d) := by
  calc s.mul (s.mul a b) (s.mul c d)
      = s.mul a (s.mul b (s.mul c d)) := s.mul_assoc _ _ _
    _ = s.mul a (s.mul (s.mul b c) d) := by
        rw [← s.mul_assoc b c d]
    _ = s.mul a (s.mul (s.mul c b) d) := by
        rw [s.mul_comm b c]
    _ = s.mul a (s.mul c (s.mul b d)) := by
        rw [s.mul_assoc c b d]
    _ = s.mul (s.mul a c) (s.mul b d) := (s.mul_assoc _ _ _).symm

/-- Negation of a value is zero only for zero. -/
theorem neg_eq_zero (a : R) (h : s.neg a = s.zero) : a = s.zero := by
  calc a = s.neg (s.neg a) := (s.neg_neg a).symm
    _ = s.neg s.zero := by rw [h]
    _ = s.zero := s.neg_zero

end ScalarLemmas

section Vec3Ops

variable {R : Type u} (s : Scalars R)

/-- The pointwise vector operations on 3-vectors. -/
def vec3Vops : Vops R (V3 R) s where
  zero := fun _ => s.zero
  add := fun x y i => s.add (x i) (y i)
  neg := fun x i => s.neg (x i)
  sub := fun x y i => s.sub (x i) (y i)
  scale := fun a x i => s.mul a (x i)
  add_comm := fun _x _y => funext fun _i => s.add_comm _ _
  add_assoc := fun _x _y _z => funext fun _i => s.add_assoc _ _ _
  zero_add := fun _x => funext fun _i => s.zero_add _
  add_zero := fun _x => funext fun _i => s.add_zero _
  neg_add_cancel := fun _x => funext fun _i => s.neg_add_cancel _
  add_neg_cancel := fun _x => funext fun _i => s.add_neg_cancel _
  neg_zero := funext fun _i => s.neg_zero
  sub_eq_add_neg := fun _x _y => funext fun _i => s.sub_eq_add_neg _ _
  scale_add := fun _a _x _y => funext fun _i => s.add_mul _a _ _
  scale_mul := fun _a _b _x => funext fun _i => s.mul_assoc _a _b _
  scale_one := fun _x => funext fun _i => s.one_mul _
  scale_zero := fun a => funext fun _i => s.mul_zero a

end Vec3Ops

section CrossLemmas

variable {R : Type u} {s : Scalars R}

/-- The 0-component of a cross product. -/
theorem cross_zero (a b : V3 R) :
    cross s a b 0 = s.sub (s.mul (a 1) (b 2)) (s.mul (a 2) (b 1)) := by
  show (if (0 : Fin 3) = 0
      then s.sub (s.mul (a 1) (b 2)) (s.mul (a 2) (b 1))
      else if (0 : Fin 3) = 1
        then s.sub (s.mul (a 2) (b 0)) (s.mul (a 0) (b 2))
        else s.sub (s.mul (a 0) (b 1)) (s.mul (a 1) (b 0)))
    = s.sub (s.mul (a 1) (b 2)) (s.mul (a 2) (b 1))
  rw [if_pos (show (0 : Fin 3) = 0 from rfl)]

/-- The 1-component of a cross product. -/
theorem cross_one (a b : V3 R) :
    cross s a b 1 = s.sub (s.mul (a 2) (b 0)) (s.mul (a 0) (b 2)) := by
  show (if (1 : Fin 3) = 0
      then s.sub (s.mul (a 1) (b 2)) (s.mul (a 2) (b 1))
      else if (1 : Fin 3) = 1
        then s.sub (s.mul (a 2) (b 0)) (s.mul (a 0) (b 2))
        else s.sub (s.mul (a 0) (b 1)) (s.mul (a 1) (b 0)))
    = s.sub (s.mul (a 2) (b 0)) (s.mul (a 0) (b 2))
  rw [if_neg (show (1 : Fin 3) ≠ 0 from by decide),
    if_pos (show (1 : Fin 3) = 1 from rfl)]

/-- The 2-component of a cross product. -/
theorem cross_two (a b : V3 R) :
    cross s a b 2 = s.sub (s.mul (a 0) (b 1)) (s.mul (a 1) (b 0)) := by
  show (if (2 : Fin 3) = 0
      then s.sub (s.mul (a 1) (b 2)) (s.mul (a 2) (b 1))
      else if (2 : Fin 3) = 1
        then s.sub (s.mul (a 2) (b 0)) (s.mul (a 0) (b 2))
        else s.sub (s.mul (a 0) (b 1)) (s.mul (a 1) (b 0)))
    = s.sub (s.mul (a 0) (b 1)) (s.mul (a 1) (b 0))
  rw [if_neg (show (2 : Fin 3) ≠ 0 from by decide),
    if_neg (show (2 : Fin 3) ≠ 1 from by decide)]

/-- The cross product is orthogonal to its first factor. -/
theorem dot_cross_self_left (a b : V3 R) :
    dot s (cross s a b) a = s.zero := by
  have e1 : s.mul (s.mul (a 1) (b 2)) (a 0)
      = s.mul (s.mul (a 0) (b 2)) (a 1) := by
    calc s.mul (s.mul (a 1) (b 2)) (a 0)
        = s.mul (s.mul (b 2) (a 0)) (a 1) := mul_perm (a 1) (b 2) (a 0)
      _ = s.mul (s.mul (a 0) (b 2)) (a 1) := by rw [s.mul_comm (b 2) (a 0)]
  have e2 : s.mul (s.mul (a 2) (b 0)) (a 1)
      = s.mul (s.mul (a 1) (b 0)) (a 2) := by
    calc s.mul (s.mul (a 2) (b 0)) (a 1)
        = s.mul (s.mul (b 0) (a 1)) (a 2) := mul_perm (a 2) (b 0) (a 1)
      _ = s.mul (s.mul (a 1) (b 0)) (a 2) := by rw [s.mul_comm (b 0) (a 1)]
  have e3 : s.mul (s.mul (a 0) (b 1)) (a 2)
      = s.mul (s.mul (a 2) (b 1)) (a 0) := by
    calc s.mul (s.mul (a 0) (b 1)) (a 2)
        = s.mul (s.mul (b 1) (a 2)) (a 0) := mul_perm (a 0) (b 1) (a 2)
      _ = s.mul (s.mul (a 2) (b 1)) (a 0) := by rw [s.mul_comm (b 1) (a 2)]
  show s.add (s.add (s.mul (cross s a b 0) (a 0)) (s.mul (cross s a b 1) (a 1)))
      (s.mul (cross s a b 2) (a 2)) = s.zero
  rw [cross_zero, cross_one, cross_two,
    s.sub_mul (s.mul (a 1) (b 2)) (s.mul (a 2) (b 1)) (a 0),
    s.sub_mul (s.mul (a 2) (b 0)) (s.mul (a 0) (b 2)) (a 1),
    s.sub_mul (s.mul (a 0) (b 1)) (s.mul (a 1) (b 0)) (a 2),
    s.sub_eq_add_neg, s.sub_eq_add_neg, s.sub_eq_add_neg,
    ← e3, ← e1, ← e2]
  exact neg_telescope _ _ _

/-- The cross product is orthogonal to its second factor. -/
theorem dot_cross_self_right (a b : V3 R) :
    dot s (cross s a b) b = s.zero := by
  have f1 : s.mul (s.mul (a 1) (b 2)) (b 0)
      = s.mul (s.mul (a 1) (b 0)) (b 2) :=
    mul_swap_last (a 1) (b 2) (b 0)
  have f2 : s.mul (s.mul (a 2) (b 0)) (b 1)
      = s.mul (s.mul (a 2) (b 1)) (b 0) :=
    mul_swap_last (a 2) (b 0) (b 1)
  have f3 : s.mul (s.mul (a 0) (b 1)) (b 2)
      = s.mul (s.mul (a 0) (b 2)) (b 1) :=
    mul_swap_last (a 0) (b 1) (b 2)
  show s.add (s.add (s.mul (cross s a b 0) (b 0)) (s.mul (cross s a b 1) (b 1)))
      (s.mul (cross s a b 2) (b 2)) = s.zero
  rw [cross_zero, cross_one, cross_two,
    s.sub_mul (s.mul (a 1) (b 2)) (s.mul (a 2) (b 1)) (b 0),
    s.sub_mul (s.mul (a 2) (b 0)) (s.mul (a 0) (b 2)) (b 1),
    s.sub_mul (s.mul (a 0) (b 1)) (s.mul (a 1) (b 0)) (b 2),
    s.sub_eq_add_neg, s.sub_eq_add_neg, s.sub_eq_add_neg,
    ← f2, ← f3, ← f1]
  exact neg_telescope_rev _ _ _

/-- Swapping the factors negates the cross product, component by component. -/
theorem cross_antisymm_apply (a b : V3 R) (i : Fin 3) :
    cross s a b i = s.neg (cross s b a i) := by
  by_cases h0 : i = 0
  · subst h0
    rw [cross_zero, cross_zero, neg_sub, s.mul_comm (b 2) (a 1),
      s.mul_comm (b 1) (a 2)]
  · by_cases h1 : i = 1
    · subst h1
      rw [cross_one, cross_one, neg_sub, s.mul_comm (b 0) (a 2),
        s.mul_comm (b 2) (a 0)]
    · have h2 : i = 2 := by
        have hv0 : i.val ≠ 0 := fun hv => h0 (Fin.ext hv)
        have hv1 : i.val ≠ 1 := fun hv => h1 (Fin.ext hv)
        have hlt : i.val < 3 := i.isLt
        have hv2 : i.val = 2 := by omega
        exact Fin.ext hv2
      subst h2
      rw [cross_two, cross_two, neg_sub, s.mul_comm (b 1) (a 0),
        s.mul_comm (b 0) (a 1)]

/-- Swapping the factors negates the cross product. -/
theorem cross_antisymm (a b : V3 R) :
    cross s a b = (vec3Vops s).neg (cross s b a) := by
  funext i
  show cross s a b i = s.neg (cross s b a i)
  exact cross_antisymm_apply a b i

/-- The cross product of a vector with itself is zero. -/
theorem cross_self (a : V3 R) : cross s a a = (vec3Vops s).zero := by
  funext i
  show cross s a a i = s.zero
  by_cases h0 : i = 0
  · subst h0
    rw [cross_zero, s.mul_comm (a 2) (a 1), s.sub_eq_add_neg,
      s.add_neg_cancel]
  · by_cases h1 : i = 1
    · subst h1
      rw [cross_one, s.mul_comm (a 0) (a 2), s.sub_eq_add_neg,
        s.add_neg_cancel]
    · have h2 : i = 2 := by
        have hv0 : i.val ≠ 0 := fun hv => h0 (Fin.ext hv)
        have hv1 : i.val ≠ 1 := fun hv => h1 (Fin.ext hv)
        have hlt : i.val < 3 := i.isLt
        have hv2 : i.val = 2 := by omega
        exact Fin.ext hv2
      subst h2
      rw [cross_two, s.mul_comm (a 1) (a 0), s.sub_eq_add_neg,
        s.add_neg_cancel]

/-- Scaling the first factor scales the cross product. -/
theorem cross_scale_left (a : R) (x y : V3 R) :
    cross s ((vec3Vops s).scale a x) y
      = (vec3Vops s).scale a (cross s x y) := by
  funext i
  by_cases h0 : i = 0
  · subst h0
    show s.sub (s.mul (s.mul a (x 1)) (y 2)) (s.mul (s.mul a (x 2)) (y 1))
      = s.mul a (s.sub (s.mul (x 1) (y 2)) (s.mul (x 2) (y 1)))
    rw [s.mul_assoc a (x 1) (y 2), s.mul_assoc a (x 2) (y 1),
      ← s.mul_sub a]
  · by_cases h1 : i = 1
    · subst h1
      show s.sub (s.mul (s.mul a (x 2)) (y 0)) (s.mul (s.mul a (x 0)) (y 2))
        = s.mul a (s.sub (s.mul (x 2) (y 0)) (s.mul (x 0) (y 2)))
      rw [s.mul_assoc a (x 2) (y 0), s.mul_assoc a (x 0) (y 2),
        ← s.mul_sub a]
    · have h2 : i = 2 := by
        have hv0 : i.val ≠ 0 := fun hv => h0 (Fin.ext hv)
        have hv1 : i.val ≠ 1 := fun hv => h1 (Fin.ext hv)
        have hlt : i.val < 3 := i.isLt
        have hv2 : i.val = 2 := by omega
        exact Fin.ext hv2
      subst h2
      show s.sub (s.mul (s.mul a (x 0)) (y 1)) (s.mul (s.mul a (x 1)) (y 0))
        = s.mul a (s.sub (s.mul (x 0) (y 1)) (s.mul (x 1) (y 0)))
      rw [s.mul_assoc a (x 0) (y 1), s.mul_assoc a (x 1) (y 0),
        ← s.mul_sub a]

/-- Scaling the second factor scales the cross product. -/
theorem cross_scale_right (a : R) (x y : V3 R) :
    cross s x ((vec3Vops s).scale a y)
      = (vec3Vops s).scale a (cross s x y) := by
  funext i
  by_cases h0 : i = 0
  · subst h0
    show s.sub (s.mul (x 1) (s.mul a (y 2))) (s.mul (x 2) (s.mul a (y 1)))
      = s.mul a (s.sub (s.mul (x 1) (y 2)) (s.mul (x 2) (y 1)))
    rw [s.mul_comm (x 1) (s.mul a (y 2)), s.mul_comm (x 2) (s.mul a (y 1)),
      s.mul_assoc a (y 2) (x 1), s.mul_assoc a (y 1) (x 2),
      s.mul_comm (y 2) (x 1), s.mul_comm (y 1) (x 2),
      ← s.mul_sub a]
  · by_cases h1 : i = 1
    · subst h1
      show s.sub (s.mul (x 2) (s.mul a (y 0))) (s.mul (x 0) (s.mul a (y 2)))
        = s.mul a (s.sub (s.mul (x 2) (y 0)) (s.mul (x 0) (y 2)))
      rw [s.mul_comm (x 2) (s.mul a (y 0)), s.mul_comm (x 0) (s.mul a (y 2)),
        s.mul_assoc a (y 0) (x 2), s.mul_assoc a (y 2) (x 0),
        s.mul_comm (y 0) (x 2), s.mul_comm (y 2) (x 0),
        ← s.mul_sub a]
    · have h2 : i = 2 := by
        have hv0 : i.val ≠ 0 := fun hv => h0 (Fin.ext hv)
        have hv1 : i.val ≠ 1 := fun hv => h1 (Fin.ext hv)
        have hlt : i.val < 3 := i.isLt
        have hv2 : i.val = 2 := by omega
        exact Fin.ext hv2
      subst h2
      show s.sub (s.mul (x 0) (s.mul a (y 1))) (s.mul (x 1) (s.mul a (y 0)))
        = s.mul a (s.sub (s.mul (x 0) (y 1)) (s.mul (x 1) (y 0)))
      rw [s.mul_comm (x 0) (s.mul a (y 1)), s.mul_comm (x 1) (s.mul a (y 0)),
        s.mul_assoc a (y 1) (x 0), s.mul_assoc a (y 0) (x 1),
        s.mul_comm (y 1) (x 0), s.mul_comm (y 0) (x 1),
        ← s.mul_sub a]

end CrossLemmas

section TimeCalc

variable {R : Type u} {s : Scalars R}

/-- Abstract time derivative, with the rules the proofs below use. -/
structure TimeCalc (s : Scalars R) where
  D : (R → R) → (R → R)
  D_add : ∀ f g t, D (fun t => s.add (f t) (g t)) t = s.add (D f t) (D g t)
  D_neg : ∀ f t, D (fun t => s.neg (f t)) t = s.neg (D f t)
  D_scale : ∀ a f t, D (fun t => s.mul a (f t)) t = s.mul a (D f t)
  D_const : ∀ a t, D (fun _ => a) t = s.zero
  D_id : ∀ t, D (fun t => t) t = s.one
  D_mul : ∀ f g t, D (fun t => s.mul (f t) (g t)) t
    = s.add (s.mul (D f t) (g t)) (s.mul (f t) (D g t))
  D_chain : ∀ (f f' : R → R) (q : R → R) (t : R),
    D (fun t => f (q t)) t = s.mul (f' (q t)) (D q t)

/-- The derivative of a difference. -/
theorem D_sub (c : TimeCalc s) (f g : R → R) (t : R) :
    c.D (fun t => s.sub (f t) (g t)) t = s.sub (c.D f t) (c.D g t) := by
  have h1 : (fun t => s.sub (f t) (g t))
      = (fun t => s.add (f t) (s.neg (g t))) :=
    funext fun t => s.sub_eq_add_neg _ _
  rw [h1, c.D_add, c.D_neg]
  exact (s.sub_eq_add_neg _ _).symm

/-- Half of twice a value is the value. -/
theorem half_two_mul (m y : R) (h2 : s.add s.one s.one ≠ s.zero) :
    s.mul (s.mul m (s.inv (s.add s.one s.one)))
        (s.mul (s.add s.one s.one) y) = s.mul m y := by
  calc s.mul (s.mul m (s.inv (s.add s.one s.one)))
          (s.mul (s.add s.one s.one) y)
      = s.mul m (s.mul (s.inv (s.add s.one s.one))
          (s.mul (s.add s.one s.one) y)) := s.mul_assoc _ _ _
    _ = s.mul m (s.mul (s.mul (s.inv (s.add s.one s.one))
          (s.add s.one s.one)) y) :=
        congrArg (s.mul m) (s.mul_assoc _ _ _).symm
    _ = s.mul m (s.mul s.one y) := by rw [s.inv_mul_cancel _ h2]
    _ = s.mul m y := by rw [s.one_mul]

/-- The componentwise time derivative of a 3-vector trajectory. -/
def Dv (c : TimeCalc s) (q : R → V3 R) (t : R) : V3 R :=
  fun i => c.D (fun t => q t i) t

/-- The derivative of a sum of trajectories. -/
theorem Dv_add (c : TimeCalc s) (q p : R → V3 R) (t : R) :
    Dv c (fun t => (vec3Vops s).add (q t) (p t)) t
      = (vec3Vops s).add (Dv c q t) (Dv c p t) := by
  funext i
  show c.D (fun t => s.add (q t i) (p t i)) t
    = s.add (c.D (fun t => q t i) t) (c.D (fun t => p t i) t)
  exact c.D_add _ _ _

/-- The derivative of a scaled trajectory. -/
theorem Dv_scale (c : TimeCalc s) (a : R) (q : R → V3 R) (t : R) :
    Dv c (fun t => (vec3Vops s).scale a (q t)) t
      = (vec3Vops s).scale a (Dv c q t) := by
  funext i
  show c.D (fun t => s.mul a (q t i)) t
    = s.mul a (c.D (fun t => q t i) t)
  exact c.D_scale _ _ _

/-- The product rule for the cross product. -/
theorem Dv_cross (c : TimeCalc s) (q p : R → V3 R) (t : R) :
    Dv c (fun t => cross s (q t) (p t)) t
      = (vec3Vops s).add (cross s (Dv c q t) (p t))
          (cross s (q t) (Dv c p t)) := by
  funext i
  by_cases h0 : i = 0
  · subst h0
    have hfun : (fun t => cross s (q t) (p t) 0)
        = fun t => s.sub (s.mul (q t 1) (p t 2)) (s.mul (q t 2) (p t 1)) :=
      funext fun t => cross_zero (q t) (p t)
    show c.D (fun t => cross s (q t) (p t) 0) t
      = s.add (cross s (Dv c q t) (p t) 0) (cross s (q t) (Dv c p t) 0)
    rw [hfun, D_sub, c.D_mul, c.D_mul, cross_zero, cross_zero,
      sub_add_sub]
    rfl
  · by_cases h1 : i = 1
    · subst h1
      have hfun : (fun t => cross s (q t) (p t) 1)
          = fun t => s.sub (s.mul (q t 2) (p t 0)) (s.mul (q t 0) (p t 2)) :=
        funext fun t => cross_one (q t) (p t)
      show c.D (fun t => cross s (q t) (p t) 1) t
        = s.add (cross s (Dv c q t) (p t) 1) (cross s (q t) (Dv c p t) 1)
      rw [hfun, D_sub, c.D_mul, c.D_mul, cross_one, cross_one,
        sub_add_sub]
      rfl
    · have h2 : i = 2 := by
        have hv0 : i.val ≠ 0 := fun hv => h0 (Fin.ext hv)
        have hv1 : i.val ≠ 1 := fun hv => h1 (Fin.ext hv)
        have hlt : i.val < 3 := i.isLt
        have hv2 : i.val = 2 := by omega
        exact Fin.ext hv2
      subst h2
      have hfun : (fun t => cross s (q t) (p t) 2)
          = fun t => s.sub (s.mul (q t 0) (p t 1)) (s.mul (q t 1) (p t 0)) :=
        funext fun t => cross_two (q t) (p t)
      show c.D (fun t => cross s (q t) (p t) 2) t
        = s.add (cross s (Dv c q t) (p t) 2) (cross s (q t) (Dv c p t) 2)
      rw [hfun, D_sub, c.D_mul, c.D_mul, cross_two, cross_two,
        sub_add_sub]
      rfl

end TimeCalc

section Mech1D

variable {R : Type u} {s : Scalars R} {c : TimeCalc s}

/-- A potential and its named derivative. -/
structure Potential (s : Scalars R) where
  V : R → R
  V' : R → R

/-- A 1-D trajectory with the Euler-Lagrange equation as its law. -/
structure Traj1D (c : TimeCalc s) (pot : Potential s) (m : R) where
  q : R → R
  EL : ∀ t, s.mul m (c.D (c.D q) t) = s.neg (pot.V' (q t))

/-- Velocity of a 1-D trajectory. -/
def vel {pot : Potential s} {m : R} (tr : Traj1D c pot m) (t : R) : R :=
  c.D tr.q t

/-- Canonical momentum of a 1-D trajectory. -/
def mom {pot : Potential s} {m : R} (tr : Traj1D c pot m) (t : R) : R :=
  s.mul m (c.D tr.q t)

/-- Kinetic energy of a 1-D trajectory. -/
def kinetic {pot : Potential s} {m : R} (tr : Traj1D c pot m) (t : R) : R :=
  s.mul (s.mul m (s.inv (s.add s.one s.one)))
    (s.mul (c.D tr.q t) (c.D tr.q t))

/-- Total energy of a 1-D trajectory. -/
def energy {pot : Potential s} {m : R} (tr : Traj1D c pot m) (t : R) : R :=
  s.add (kinetic tr t) (pot.V (tr.q t))

/-- Lagrangian of a 1-D trajectory. -/
def lagrangian {pot : Potential s} {m : R} (tr : Traj1D c pot m) (t : R) : R :=
  s.sub (kinetic tr t) (pot.V (tr.q t))

/-- Hamiltonian, as a function of momentum and position. -/
def hamilton (pot : Potential s) (m p q : R) : R :=
  s.add (s.mul (s.mul (s.inv m) (s.inv (s.add s.one s.one))) (s.mul p p))
    (pot.V q)

/-- The harmonic oscillator equation of motion. -/
theorem el_harmonic {pot : Potential s} {m : R} (tr : Traj1D c pot m)
    (k : R) (hV : ∀ x, pot.V' x = s.mul k x) (t : R) :
    s.add (s.mul m (c.D (c.D tr.q) t)) (s.mul k (tr.q t)) = s.zero := by
  rw [tr.EL t, hV]
  exact s.neg_add_cancel _

/-- Energy is conserved along a trajectory. -/
theorem energy_conserved {pot : Potential s} {m : R} (tr : Traj1D c pot m)
    (h2 : s.add s.one s.one ≠ s.zero) (t : R) :
    c.D (energy tr) t = s.zero := by
  have hkin : c.D (fun t => kinetic tr t) t
      = s.mul m (s.mul (c.D tr.q t) (c.D (c.D tr.q) t)) := by
    show c.D (fun t => s.mul (s.mul m (s.inv (s.add s.one s.one)))
        (s.mul (c.D tr.q t) (c.D tr.q t))) t = _
    rw [c.D_scale, c.D_mul]
    have hsum : s.add (s.mul (c.D (c.D tr.q) t) (c.D tr.q t))
          (s.mul (c.D tr.q t) (c.D (c.D tr.q) t))
        = s.mul (s.add s.one s.one)
            (s.mul (c.D tr.q t) (c.D (c.D tr.q) t)) := by
      rw [s.mul_comm (c.D (c.D tr.q) t) (c.D tr.q t), ← add_self_mul]
    rw [hsum]
    exact half_two_mul m _ h2
  have hpot : c.D (fun t => pot.V (tr.q t)) t
      = s.mul (pot.V' (tr.q t)) (c.D tr.q t) :=
    c.D_chain pot.V pot.V' tr.q t
  have hE : c.D (energy tr) t
      = s.add (c.D (fun t => kinetic tr t) t)
          (c.D (fun t => pot.V (tr.q t)) t) := by
    show c.D (fun t => s.add (kinetic tr t) (pot.V (tr.q t))) t = _
    exact c.D_add _ _ t
  rw [hE, hkin, hpot]
  have h1 : s.mul m (s.mul (c.D tr.q t) (c.D (c.D tr.q) t))
      = s.mul (c.D tr.q t) (s.mul m (c.D (c.D tr.q) t)) := by
    calc s.mul m (s.mul (c.D tr.q t) (c.D (c.D tr.q) t))
        = s.mul (s.mul m (c.D tr.q t)) (c.D (c.D tr.q) t) :=
          (s.mul_assoc m _ _).symm
      _ = s.mul (s.mul (c.D tr.q t) m) (c.D (c.D tr.q) t) := by
          rw [s.mul_comm m]
      _ = s.mul (c.D tr.q t) (s.mul m (c.D (c.D tr.q) t)) :=
          s.mul_assoc _ _ _
  rw [h1, s.mul_comm (pot.V' (tr.q t)) (c.D tr.q t), ← s.add_mul,
    tr.EL t, s.neg_add_cancel, s.mul_zero]

/-- Momentum is conserved when the potential is flat. -/
theorem momentum_conserved {pot : Potential s} {m : R} (tr : Traj1D c pot m)
    (hV : ∀ x, pot.V' x = s.zero) (t : R) :
    c.D (fun t => mom tr t) t = s.zero := by
  show c.D (fun t => s.mul m (c.D tr.q t)) t = s.zero
  rw [c.D_scale, tr.EL t, hV, s.neg_zero]

/-- Hamilton's equations hold along a trajectory. -/
theorem hamilton_eqs {pot : Potential s} {m : R} (tr : Traj1D c pot m)
    (hm : m ≠ s.zero) (t : R) :
    c.D tr.q t = s.mul (s.inv m) (mom tr t)
      ∧ c.D (fun t => mom tr t) t = s.neg (pot.V' (tr.q t)) := by
  constructor
  · show c.D tr.q t = s.mul (s.inv m) (s.mul m (c.D tr.q t))
    calc c.D tr.q t = s.mul s.one (c.D tr.q t) := (s.one_mul _).symm
      _ = s.mul (s.mul (s.inv m) m) (c.D tr.q t) := by
          rw [s.inv_mul_cancel _ hm]
      _ = s.mul (s.inv m) (s.mul m (c.D tr.q t)) :=
          s.mul_assoc _ _ _
  · show c.D (fun t => s.mul m (c.D tr.q t)) t
      = s.neg (pot.V' (tr.q t))
    rw [c.D_scale]
    exact tr.EL t

/-- The Legendre relation: Hamiltonian plus Lagrangian is p times v. -/
theorem legendre {pot : Potential s} {m : R} (tr : Traj1D c pot m)
    (hm : m ≠ s.zero) (h2 : s.add s.one s.one ≠ s.zero) (t : R) :
    s.add (hamilton pot m (mom tr t) (tr.q t)) (lagrangian tr t)
      = s.mul (mom tr t) (c.D tr.q t) := by
  have hinvm : s.mul (s.inv m) (s.mul m m) = m := by
    calc s.mul (s.inv m) (s.mul m m)
        = s.mul (s.mul (s.inv m) m) m := (s.mul_assoc _ _ _).symm
      _ = s.mul s.one m := by rw [s.inv_mul_cancel _ hm]
      _ = m := s.one_mul _
  have hkin : s.mul (s.mul (s.inv m) (s.inv (s.add s.one s.one)))
        (s.mul (mom tr t) (mom tr t)) = kinetic tr t := by
    show s.mul (s.mul (s.inv m) (s.inv (s.add s.one s.one)))
        (s.mul (s.mul m (c.D tr.q t)) (s.mul m (c.D tr.q t)))
      = s.mul (s.mul m (s.inv (s.add s.one s.one)))
          (s.mul (c.D tr.q t) (c.D tr.q t))
    calc s.mul (s.mul (s.inv m) (s.inv (s.add s.one s.one)))
            (s.mul (s.mul m (c.D tr.q t)) (s.mul m (c.D tr.q t)))
        = s.mul (s.mul (s.inv m) (s.inv (s.add s.one s.one)))
            (s.mul (s.mul m m) (s.mul (c.D tr.q t) (c.D tr.q t))) := by
          rw [mul_mul_mul m (c.D tr.q t) m (c.D tr.q t)]
      _ = s.mul (s.mul (s.inv m) (s.mul m m))
            (s.mul (s.inv (s.add s.one s.one))
              (s.mul (c.D tr.q t) (c.D tr.q t))) :=
          mul_mul_mul (s.inv m) (s.inv (s.add s.one s.one))
            (s.mul m m) (s.mul (c.D tr.q t) (c.D tr.q t))
      _ = s.mul m (s.mul (s.inv (s.add s.one s.one))
            (s.mul (c.D tr.q t) (c.D tr.q t))) := by
          rw [hinvm]
      _ = s.mul (s.mul m (s.inv (s.add s.one s.one)))
            (s.mul (c.D tr.q t) (c.D tr.q t)) :=
          (s.mul_assoc _ _ _).symm
  show s.add (s.add (s.mul (s.mul (s.inv m) (s.inv (s.add s.one s.one)))
        (s.mul (mom tr t) (mom tr t))) (pot.V (tr.q t)))
      (s.sub (kinetic tr t) (pot.V (tr.q t)))
    = s.mul (mom tr t) (c.D tr.q t)
  rw [hkin]
  have hV : s.add (s.add (kinetic tr t) (pot.V (tr.q t)))
        (s.sub (kinetic tr t) (pot.V (tr.q t)))
      = s.add (kinetic tr t) (kinetic tr t) := by
    rw [s.sub_eq_add_neg]
    calc s.add (s.add (kinetic tr t) (pot.V (tr.q t)))
            (s.add (kinetic tr t) (s.neg (pot.V (tr.q t))))
        = s.add (s.add (s.add (kinetic tr t) (pot.V (tr.q t)))
              (kinetic tr t)) (s.neg (pot.V (tr.q t))) :=
          (s.add_assoc _ _ _).symm
      _ = s.add (s.add (kinetic tr t)
              (s.add (pot.V (tr.q t)) (kinetic tr t)))
            (s.neg (pot.V (tr.q t))) := by
          rw [s.add_assoc (kinetic tr t) (pot.V (tr.q t)) (kinetic tr t)]
      _ = s.add (s.add (kinetic tr t)
              (s.add (kinetic tr t) (pot.V (tr.q t))))
            (s.neg (pot.V (tr.q t))) := by
          rw [s.add_comm (pot.V (tr.q t)) (kinetic tr t)]
      _ = s.add (s.add (s.add (kinetic tr t) (kinetic tr t))
              (pot.V (tr.q t))) (s.neg (pot.V (tr.q t))) := by
          rw [← s.add_assoc (kinetic tr t) (kinetic tr t)
            (pot.V (tr.q t))]
      _ = s.add (s.add (kinetic tr t) (kinetic tr t))
            (s.add (pot.V (tr.q t)) (s.neg (pot.V (tr.q t)))) := by
          rw [s.add_assoc (s.add (kinetic tr t) (kinetic tr t))
            (pot.V (tr.q t)) (s.neg (pot.V (tr.q t)))]
      _ = s.add (s.add (kinetic tr t) (kinetic tr t)) s.zero := by
          rw [s.add_neg_cancel]
      _ = s.add (kinetic tr t) (kinetic tr t) := s.add_zero _
  rw [hV]
  show s.add (kinetic tr t) (kinetic tr t)
    = s.mul (s.mul m (c.D tr.q t)) (c.D tr.q t)
  show s.add (s.mul (s.mul m (s.inv (s.add s.one s.one)))
        (s.mul (c.D tr.q t) (c.D tr.q t)))
      (s.mul (s.mul m (s.inv (s.add s.one s.one)))
        (s.mul (c.D tr.q t) (c.D tr.q t)))
    = s.mul (s.mul m (c.D tr.q t)) (c.D tr.q t)
  rw [← s.mul_add]
  have h2v : s.add (s.mul m (s.inv (s.add s.one s.one)))
        (s.mul m (s.inv (s.add s.one s.one)))
      = s.mul m (s.add (s.inv (s.add s.one s.one))
          (s.inv (s.add s.one s.one))) :=
    (s.add_mul m _ _).symm
  rw [h2v]
  have hinv : s.add (s.inv (s.add s.one s.one)) (s.inv (s.add s.one s.one))
      = s.one := by
    calc s.add (s.inv (s.add s.one s.one)) (s.inv (s.add s.one s.one))
        = s.mul (s.add s.one s.one) (s.inv (s.add s.one s.one)) :=
          (add_self_mul _).symm
      _ = s.one := s.mul_inv_cancel _ h2
  rw [hinv, s.mul_one]
  calc s.mul m (s.mul (c.D tr.q t) (c.D tr.q t))
      = s.mul (s.mul m (c.D tr.q t)) (c.D tr.q t) :=
        (s.mul_assoc _ _ _).symm

end Mech1D

section Symplectic

variable {R : Type u} {s : Scalars R}

/-- The canonical symplectic form on a 1-D phase space. -/
def symp (s : Scalars R) (x y : R × R) : R :=
  s.sub (s.mul x.1 y.2) (s.mul y.1 x.2)

/-- The symplectic form changes sign when its arguments swap. -/
theorem symplectic_antisym (x y : R × R) :
    symp s x y = s.neg (symp s y x) := by
  show s.sub (s.mul x.1 y.2) (s.mul y.1 x.2)
    = s.neg (s.sub (s.mul y.1 x.2) (s.mul x.1 y.2))
  exact (neg_sub _ _).symm

/-- The symplectic form vanishes on a pair with itself. -/
theorem symplectic_self (x : R × R) : symp s x x = s.zero := by
  show s.sub (s.mul x.1 x.2) (s.mul x.1 x.2) = s.zero
  rw [s.sub_eq_add_neg, s.add_neg_cancel]

/-- The symplectic form is nondegenerate: only zero pairs pair to zero with all. -/
theorem symplectic_nondeg (x : R × R)
    (h : ∀ y : R × R, symp s x y = s.zero) : x = (s.zero, s.zero) := by
  have h1 := h (s.one, s.zero)
  have h2 := h (s.zero, s.one)
  show x = (s.zero, s.zero)
  have hx2 : x.2 = s.zero := by
    have e : s.sub (s.mul x.1 s.zero) (s.mul s.one x.2) = s.zero := h1
    rw [s.mul_zero, s.one_mul, s.sub_eq_add_neg, s.zero_add] at e
    exact neg_eq_zero _ e
  have hx1 : x.1 = s.zero := by
    have e : s.sub (s.mul x.1 s.one) (s.mul s.zero x.2) = s.zero := h2
    rw [s.mul_one, s.zero_mul, s.sub_eq_add_neg, s.neg_zero,
      s.add_zero] at e
    exact e
  exact Prod.ext hx1 hx2

end Symplectic

section AngularMomentum

variable {R : Type u} {s : Scalars R} {c : TimeCalc s}

/-- A 3-D trajectory under a central force. -/
structure Traj3D (c : TimeCalc s) (m : R) where
  q : R → V3 R
  f : R → R
  central : ∀ t, Dv c (Dv c q) t
    = (vec3Vops s).scale (s.neg (f t)) (q t)

/-- Angular momentum of a 3-D trajectory. -/
def angMom {m : R} (tr : Traj3D c m) (t : R) : V3 R :=
  cross s (tr.q t) ((vec3Vops s).scale m (Dv c tr.q t))

/-- Angular momentum is conserved under a central force. -/
theorem angular_momentum_conserved {m : R} (tr : Traj3D c m) (t : R) :
    Dv c (angMom tr) t = (vec3Vops s).zero := by
  have hDv : Dv c (fun t => (vec3Vops s).scale m (Dv c tr.q t)) t
      = (vec3Vops s).scale m (Dv c (Dv c tr.q) t) :=
    Dv_scale c m (Dv c tr.q) t
  have hcross : Dv c (angMom tr) t
      = (vec3Vops s).add
          (cross s (Dv c tr.q t)
            ((vec3Vops s).scale m (Dv c tr.q t)))
          (cross s (tr.q t)
            (Dv c (fun t => (vec3Vops s).scale m (Dv c tr.q t)) t)) :=
    Dv_cross c tr.q (fun t => (vec3Vops s).scale m (Dv c tr.q t)) t
  rw [hcross, hDv, tr.central t]
  have h1 : cross s (Dv c tr.q t)
        ((vec3Vops s).scale m (Dv c tr.q t)) = (vec3Vops s).zero := by
    rw [cross_scale_right, cross_self, (vec3Vops s).scale_zero]
  have h2 : cross s (tr.q t)
        ((vec3Vops s).scale m
          ((vec3Vops s).scale (s.neg (tr.f t)) (tr.q t)))
      = (vec3Vops s).zero := by
    rw [← (vec3Vops s).scale_mul, cross_scale_right, cross_self,
      (vec3Vops s).scale_zero]
  rw [h1, h2, (vec3Vops s).zero_add]

/-!
## Steward T-CM addition, 17 Dec 2026: torque identity and angular
momentum consequences for central forces

Named results: the torque law for a particle, `dL/dt = r x F`, and
angular momentum conservation under a central force, Goldstein,
Poole and Safko, Classical Mechanics, Chapter 3, and Taylor,
Classical Mechanics, Chapter 3. The pilot already proves
`angular_momentum_conserved` above. This addition proves the steps
around it in the pilot's own abstract terms:

- The general torque identity, stated for an arbitrary trajectory
  `q : R -> V3 R` with no force law in its signature at all: the time
  derivative of `q x (m * q')` is `q x (m * q'')`. The Traj3D form
  `torque_identity` is its corollary. This is the step the
  conservation proof uses silently.
- The central torque vanishes: `r x (m * a) = 0` under the
  central-force law, because the acceleration is parallel to `r`.
- The angular momentum is perpendicular to the position and to the
  velocity at every time, stated first for an arbitrary trajectory
  and then for Traj3D. (Perpendicularity at each time alone does
  not prove confinement to one fixed plane; that would also need
  the angular momentum direction itself to be constant, which is
  the value form named as unproved below.)
- The angular momentum vanishes at a time when the position does,
  again for an arbitrary trajectory first.

What this addition does not prove:
- No value form of conservation (`L t = L t'` for two times): the
  pilot's abstract `TimeCalc` has no mean-value or integration rule
  that turns a zero derivative into a constant value. That is the
  remaining gap for this item, named in GAP-v01.md.
- No Kepler problem, no orbit shape, and no Runge-Lenz vector.
-/

/-- Scaling the first factor of a dot product scales the dot product. -/
theorem dot_scale_left (a : R) (x y : V3 R) :
    dot s ((vec3Vops s).scale a x) y = s.mul a (dot s x y) := by
  show s.add (s.add (s.mul (s.mul a (x 0)) (y 0))
      (s.mul (s.mul a (x 1)) (y 1))) (s.mul (s.mul a (x 2)) (y 2))
    = s.mul a (s.add (s.add (s.mul (x 0) (y 0)) (s.mul (x 1) (y 1)))
      (s.mul (x 2) (y 2)))
  rw [s.mul_assoc a (x 0) (y 0), s.mul_assoc a (x 1) (y 1),
    s.mul_assoc a (x 2) (y 2), s.add_mul, s.add_mul]

/-- The cross product with zero on the left is zero. -/
theorem cross_zero_left (b : V3 R) :
    cross s (vec3Vops s).zero b = (vec3Vops s).zero := by
  funext i
  by_cases h0 : i = 0
  · subst h0
    show s.sub (s.mul s.zero (b 2)) (s.mul s.zero (b 1)) = s.zero
    rw [s.zero_mul, s.zero_mul, s.sub_eq_add_neg, s.neg_zero, s.zero_add]
  · by_cases h1 : i = 1
    · subst h1
      show s.sub (s.mul s.zero (b 0)) (s.mul s.zero (b 2)) = s.zero
      rw [s.zero_mul, s.zero_mul, s.sub_eq_add_neg, s.neg_zero, s.zero_add]
    · have h2 : i = 2 := by
        have hv0 : i.val ≠ 0 := fun hv => h0 (Fin.ext hv)
        have hv1 : i.val ≠ 1 := fun hv => h1 (Fin.ext hv)
        have hlt : i.val < 3 := i.isLt
        have hv2 : i.val = 2 := by omega
        exact Fin.ext hv2
      subst h2
      show s.sub (s.mul s.zero (b 1)) (s.mul s.zero (b 0)) = s.zero
      rw [s.zero_mul, s.zero_mul, s.sub_eq_add_neg, s.neg_zero, s.zero_add]

/-- The torque identity for an arbitrary trajectory: the time
derivative of `q x (m * q')` is `q x (m * q'')`. No force law of any
kind appears in the signature. The proof is the product rule for
the cross product plus `v x (m * v) = 0`. -/
theorem torque_identity_general (q : R → V3 R) (m : R) (t : R) :
    Dv c (fun t => cross s (q t) ((vec3Vops s).scale m (Dv c q t))) t
      = cross s (q t) ((vec3Vops s).scale m (Dv c (Dv c q) t)) := by
  have hDv : Dv c (fun t => (vec3Vops s).scale m (Dv c q t)) t
      = (vec3Vops s).scale m (Dv c (Dv c q) t) :=
    Dv_scale c m (Dv c q) t
  have hcross : Dv c (fun t => cross s (q t)
        ((vec3Vops s).scale m (Dv c q t))) t
      = (vec3Vops s).add
          (cross s (Dv c q t)
            ((vec3Vops s).scale m (Dv c q t)))
          (cross s (q t)
            (Dv c (fun t => (vec3Vops s).scale m (Dv c q t)) t)) :=
    Dv_cross c q (fun t => (vec3Vops s).scale m (Dv c q t)) t
  have h1 : cross s (Dv c q t)
        ((vec3Vops s).scale m (Dv c q t)) = (vec3Vops s).zero := by
    rw [cross_scale_right, cross_self, (vec3Vops s).scale_zero]
  rw [hcross, hDv, h1, (vec3Vops s).zero_add]

/-- The torque identity for a central-force trajectory, as a
corollary of the general form. Its proof uses no central-force law;
the law enters only through `torque_central_zero`. -/
theorem torque_identity {m : R} (tr : Traj3D c m) (t : R) :
    Dv c (angMom tr) t
      = cross s (tr.q t) ((vec3Vops s).scale m (Dv c (Dv c tr.q) t)) :=
  torque_identity_general tr.q m t

/-- For an arbitrary trajectory, `q x (m * q')` is perpendicular to
the position. -/
theorem cross_mom_perp_position_general (q : R → V3 R) (m : R) (t : R) :
    dot s (cross s (q t) ((vec3Vops s).scale m (Dv c q t))) (q t)
      = s.zero :=
  dot_cross_self_left (q t) ((vec3Vops s).scale m (Dv c q t))

/-- For an arbitrary trajectory, `q x (m * q')` is perpendicular to
the velocity. -/
theorem cross_mom_perp_velocity_general (q : R → V3 R) (m : R) (t : R) :
    dot s (cross s (q t) ((vec3Vops s).scale m (Dv c q t))) (Dv c q t)
      = s.zero := by
  rw [cross_scale_right, dot_scale_left, dot_cross_self_right,
    s.mul_zero]

/-- For an arbitrary trajectory, `q x (m * q')` vanishes at a time
when the position does. -/
theorem cross_mom_eq_zero_of_position_zero_general (q : R → V3 R)
    (m : R) (t : R) (h : q t = (vec3Vops s).zero) :
    cross s (q t) ((vec3Vops s).scale m (Dv c q t)) = (vec3Vops s).zero := by
  rw [h, cross_zero_left]

/-- Under the central-force law the torque vanishes: the
acceleration is a scalar multiple of the position, and
`r x (a * r) = 0`. -/
theorem torque_central_zero {m : R} (tr : Traj3D c m) (t : R) :
    cross s (tr.q t) ((vec3Vops s).scale m (Dv c (Dv c tr.q) t))
      = (vec3Vops s).zero := by
  rw [tr.central t, ← (vec3Vops s).scale_mul, cross_scale_right,
    cross_self, (vec3Vops s).scale_zero]

/-- The angular momentum is perpendicular to the position. -/
theorem angMom_perp_position {m : R} (tr : Traj3D c m) (t : R) :
    dot s (angMom tr t) (tr.q t) = s.zero :=
  cross_mom_perp_position_general tr.q m t

/-- The angular momentum is perpendicular to the velocity. -/
theorem angMom_perp_velocity {m : R} (tr : Traj3D c m) (t : R) :
    dot s (angMom tr t) (Dv c tr.q t) = s.zero :=
  cross_mom_perp_velocity_general tr.q m t

/-- The angular momentum vanishes at a time when the position does. -/
theorem angMom_eq_zero_of_position_zero {m : R} (tr : Traj3D c m) (t : R)
    (h : tr.q t = (vec3Vops s).zero) :
    angMom tr t = (vec3Vops s).zero :=
  cross_mom_eq_zero_of_position_zero_general tr.q m t h

end AngularMomentum

section RigidBody

variable {R : Type u} {s : Scalars R}

/-- An inertia tensor: a symmetric bilinear form with a linear action. -/
structure Inertia (s : Scalars R) (v : Vops R (V3 R) s) where
  form : V3 R → V3 R → R
  apply : V3 R → V3 R
  form_apply : ∀ x y, form x y = dot s (apply x) y
  symm : ∀ x y, form x y = form y x
  nonneg : ∀ x, s.le s.zero (form x x)

/-- Rotational kinetic energy. -/
def rotKinetic {v : Vops R (V3 R) s} (I : Inertia s v) (w : V3 R) : R :=
  s.mul (s.inv (s.add s.one s.one)) (I.form w w)

/-- Angular momentum dotted with angular velocity is twice the kinetic energy. -/
theorem rigid_energy_relation {v : Vops R (V3 R) s} (I : Inertia s v)
    (w : V3 R) (h2 : s.add s.one s.one ≠ s.zero) :
    dot s (I.apply w) w
      = s.add (rotKinetic I w) (rotKinetic I w) := by
  show dot s (I.apply w) w
    = s.add (s.mul (s.inv (s.add s.one s.one)) (I.form w w))
        (s.mul (s.inv (s.add s.one s.one)) (I.form w w))
  rw [← I.form_apply w w, ← s.mul_add]
  have hinv : s.add (s.inv (s.add s.one s.one))
        (s.inv (s.add s.one s.one)) = s.one := by
    calc s.add (s.inv (s.add s.one s.one)) (s.inv (s.add s.one s.one))
        = s.mul (s.add s.one s.one) (s.inv (s.add s.one s.one)) :=
          (add_self_mul _).symm
      _ = s.one := s.mul_inv_cancel _ h2
  rw [hinv, s.one_mul]

/-- Rotational kinetic energy is never negative. -/
theorem rigid_kinetic_nonneg {v : Vops R (V3 R) s} (I : Inertia s v)
    (w : V3 R) :
    s.le s.zero (rotKinetic I w) := by
  show s.le s.zero (s.mul (s.inv (s.add s.one s.one)) (I.form w w))
  exact s.mul_nonneg _ _
    (s.inv_nonneg _ (s.le_add_nonneg _ _ s.one_nonneg s.one_nonneg))
    (I.nonneg w)

end RigidBody

/-- Compiled example: energy is conserved for a harmonic oscillator trajectory. -/
example {R : Type u} {s : Scalars R} {c : TimeCalc s} {pot : Potential s}
    {m : R} (tr : Traj1D c pot m) (h2 : s.add s.one s.one ≠ s.zero)
    (t : R) : c.D (energy tr) t = s.zero :=
  energy_conserved tr h2 t

/-- Compiled example: angular momentum is conserved under a central force. -/
example {R : Type u} {s : Scalars R} {c : TimeCalc s} {m : R}
    (tr : Traj3D c m) (t : R) :
    Dv c (angMom tr) t = (vec3Vops s).zero :=
  angular_momentum_conserved tr t

/-- Compiled example: the symplectic form is antisymmetric. -/
example {R : Type u} {s : Scalars R} (x y : R × R) :
    symp s x y = s.neg (symp s y x) :=
  symplectic_antisym x y

#print axioms el_harmonic
#print axioms energy_conserved
#print axioms momentum_conserved
#print axioms hamilton_eqs
#print axioms legendre
#print axioms symplectic_antisym
#print axioms symplectic_self
#print axioms symplectic_nondeg
#print axioms angular_momentum_conserved
#print axioms dot_scale_left
#print axioms cross_zero_left
#print axioms torque_identity_general
#print axioms cross_mom_perp_position_general
#print axioms cross_mom_perp_velocity_general
#print axioms cross_mom_eq_zero_of_position_zero_general
#print axioms torque_identity
#print axioms torque_central_zero
#print axioms angMom_perp_position
#print axioms angMom_perp_velocity
#print axioms angMom_eq_zero_of_position_zero
#print axioms rigid_energy_relation
#print axioms rigid_kinetic_nonneg
#print axioms dot_cross_self_left
#print axioms dot_cross_self_right
#print axioms cross_antisymm
#print axioms cross_self

end LeanCM
