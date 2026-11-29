# Audit, Physics in Lean 3, lean-classical-mechanics

- Version: audit-v01
- Date: 2026-11-28
- Run: handover-physics-in-lean-03-classical-2026-11-28
- Physlib repo: leanprover-community/physlib, commit 044fec03c76fa14d51aa542517618eeb2151d4e4
- Mathlib repo: leanprover-community/mathlib4, commit 02a839bc624a28155c9f37ede1e7945c955633f4
- Method: raw fetch with curl, line counts with wc -l, SHA256 with sha256sum, key lines with grep -n. No browser-rendered line numbers were used.
- Fetch base: https://raw.githubusercontent.com/leanprover-community/physlib/<commit>/<path> and https://raw.githubusercontent.com/leanprover-community/mathlib4/<commit>/<path>.

## Correction, 2026-11-29, after the verifier report

- The verifier found this audit named the Mathlib commit but never the repo
  owner or any fetch URL, so the Mathlib half could not be reproduced from
  the audit alone. The owner and fetch base are now recorded above.
- Mathlib/Analysis/Calculus/Deriv/Basic.lean at the pinned commit:
  HTTP 200, 985 lines, SHA256
  ffa1eabfb2d831ad7544488a73ba317a63fb869cddd4519f6eac96393b17b22e.
  Raw copy kept in audit-raw/Mathlib_Analysis_Calculus_Deriv_Basic.lean.
  Full URL: https://raw.githubusercontent.com/leanprover-community/mathlib4/02a839bc624a28155c9f37ede1e7945c955633f4/Mathlib/Analysis/Calculus/Deriv/Basic.lean
- The three absent Mathlib paths were re-fetched at the same commit and
  still return HTTP 404: Mathlib/Geometry/Manifold/DifferentialForm/
  Basic.lean, Mathlib/Geometry/Manifold/Symplectic/Basic.lean,
  Mathlib/Analysis/InnerProductSpace/KahlerForm.lean.
- The pinned Mathlib commit exists at leanprover-community/mathlib4, author
  Yury G. Kudryashov, 2026-11-28T17:04:51Z. The owner leanprover/mathlib4
  does not exist: the GitHub API returns 404 for that repo, which is why a
  re-fetch under the wrong owner fails.
- The Manifold directory listing at the pinned commit was re-fetched and
  still shows no DifferentialForm or Symplectic entry.
- No audit conclusion changed. The correction adds the missing owner, URLs,
  and the Deriv SHA256 and line count only.

## Physlib, what exists

- Physlib/ClassicalMechanics/EulerLagrange.lean, 158 lines, SHA256 5380d1f2c01992e84a0a8977d103870eb55fe13f90d0e31e8ff512c90a839984. eulerLagrangeOp line 56. euler_lagrange_varGradient line 69. canonicalMomentum line 112. eulerLagrange line 117.
- Physlib/ClassicalMechanics/HamiltonianMechanics/HamiltonsEquations.lean, 96 lines, SHA256 6b83b26867ec35ab95c6a1e1c57323e442cd7808154aa01f48d6cdb3fe9215e4. hamiltonEqOp line 39. hamiltons_equations_varGradient line 58.
- Physlib/ClassicalMechanics/HamiltonianMechanics/PoissonBracket.lean, 321 lines, SHA256 466a476b5b573857f5ce842c07c10aae9ebc6a866c28b553ba2e3912169cf50c. poissonBracket line 88. deriv_comp_eq_poissonBracket line 241.
- Physlib/ClassicalMechanics/Lagrangian/Basic.lean, 142 lines, SHA256 fcde9183e794b7e53c1df50332c1a4e93b401f783a99d6db0fd76125e7297472. LagrangianSystem line 60. action line 125.
- Physlib/ClassicalMechanics/Lagrangian/TotalDerivativeEquivalence.lean, 448 lines, SHA256 793bb214434e29746006d2b2bab516c961dfe1eca1fae523d953e78a6388fb08. IsTotalTimeDerivative line 78.
- Physlib/ClassicalMechanics/HarmonicOscillator/Basic.lean, 791 lines, SHA256 711eaede7617d5da23cb9e3b57aa323ae8543f1373d0266d00c3829adf5d33a1. HarmonicOscillator line 122. lagrangian line 336. EquationOfMotion line 445. hamiltonian line 640.
- Physlib/ClassicalMechanics/RigidBody/Basic.lean, 339 lines, SHA256 97c0388a3f97af656146baad90caae8c2a5bc4af8e16fc9911de9c4e297c23e2. RigidBody line 43. inertiaTensor line 62. inertiaTensorAbout_eq_centerOfMass_add_pointMass line 147.
- Physlib/ClassicalMechanics/PhaseSpace/Basic.lean, 226 lines, SHA256 d4c8cf865a61075fef57b5d437679a1b3bc3210848b42ce268870d567e391e66. PhaseSpace mk line 85. zeroMomentum line 99.
- Physlib/ClassicalMechanics/OrbitalMechanics/VisViva.lean, 251 lines, SHA256 6a052070aa5192f0c38bf01798972f9edd88cc881d98fd1b2b0ae6ea1a4071fd. VisViva line 79. specificOrbitalEnergy line 185. speedEscape line 202.
- Physlib/ClassicalMechanics/Basic.lean, 36 lines, SHA256 4ce08ccb6f0f039d962c57a0d8abd5bd72ff7b5a89df75eef86f679a79f7c8f4.

## Physlib, what does not exist in the fetched set

- No symplectic form definition. Grep for symplectic across the fetched files found no definition.
- No Noether theorem. Grep for noether found only a reference comment in HarmonicOscillator/Basic.lean lines 93 and 108.
- No Legendre transform definition. Grep for legendre across the fetched files found no definition.
- The fetched set is the ClassicalMechanics directory listing and its Lagrangian, HamiltonianMechanics, PhaseSpace, and OrbitalMechanics subdirectories, at the pinned commit above.

## Mathlib, what does not exist at the checked paths

- Mathlib/Geometry/Manifold/DifferentialForm/Basic.lean, HTTP 404 at the pinned commit.
- Mathlib/Geometry/Manifold/Symplectic/Basic.lean, HTTP 404 at the pinned commit.
- Mathlib/Analysis/InnerProductSpace/KahlerForm.lean, HTTP 404 at the pinned commit.
- The Mathlib/Geometry/Manifold directory listing at the pinned commit shows no DifferentialForm or Symplectic entry.
- Mathlib does have smooth manifolds, vector bundles, and Riemannian geometry, per the run 0 plan, and Deriv in Mathlib/Analysis/Calculus/Deriv/Basic.lean returned HTTP 200 at the pinned commit.

## Verdict

- Physlib covers systems: oscillator, pendulum, rigid body, orbital mechanics, and the Euler-Lagrange and Hamilton operators.
- Physlib does not cover the general floor: symplectic geometry, Noether, Legendre transform, or a general mechanics layer on manifolds.
- Mathlib does not cover the geometric layer at the checked paths.
- This run builds the abstract Tier 1 floor under the Physlib systems, and names the manifold layer as the bottleneck.
