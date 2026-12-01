# lean-classical-mechanics

[![Lean](https://github.com/richardsondx/lean-classical-mechanics/actions/workflows/lean.yml/badge.svg)](https://github.com/richardsondx/lean-classical-mechanics/actions/workflows/lean.yml)
[![Lean 4](https://img.shields.io/badge/Lean-v4.23.0-blue)](https://github.com/leanprover/lean4/releases/tag/v4.23.0)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)


Finite-dimensional classical mechanics in standalone Lean core, with no Mathlib import. It builds 1-D Lagrangian and Hamiltonian mechanics, a canonical symplectic form on a 1-D phase space, angular momentum under a central force, and rigid-body kinetic energy. Lean checks every theorem.

## Part of Physics in Lean

This project is part of [Physics in Lean](https://github.com/richardsondx/physics-in-lean). Physics in Lean builds the Lean libraries that physics needs. Lean checks every definition in the program.

## Where it sits

| **UPSTREAM** · [Mathlib](https://github.com/leanprover-community/mathlib4) ↑ |
| --- |
| Mathlib gives the base: manifolds, analysis, and algebra. This project builds on that base. |
| **THIS PROJECT** |
| A Tier 1 pilot. It uses standalone Lean core, with no Mathlib import. It builds on no floor repo. |
| **ADJACENT** · [Physlib](https://github.com/leanprover-community/physlib) → · [CSLib](https://github.com/leanprover/cslib) → |
| Physlib is the community physics library in Lean. CSLib is the community computer science library in Lean. This project is separate from both. |

## Status

Pilot done. Tier 1, 28 Nov 2026, judge verdict DONE.

## What Lean has checked

15 theorems. 8 depend on no axioms. 7 depend only on propext and Quot.sound.

- `el_harmonic` in [lean/ClassicalMechanics.lean](lean/ClassicalMechanics.lean): the Euler-Lagrange equation for a 1-D trajectory. Axioms: none.
- `energy_conserved` in [lean/ClassicalMechanics.lean](lean/ClassicalMechanics.lean): energy is conserved along a 1-D trajectory. Axioms: none.
- `momentum_conserved` in [lean/ClassicalMechanics.lean](lean/ClassicalMechanics.lean): momentum is conserved along a 1-D trajectory. Axioms: none.
- `hamilton_eqs` in [lean/ClassicalMechanics.lean](lean/ClassicalMechanics.lean): the Hamilton equations for a 1-D trajectory. Axioms: none.
- `legendre` in [lean/ClassicalMechanics.lean](lean/ClassicalMechanics.lean): the Legendre relation between the Lagrangian and the Hamiltonian. Axioms: none.
- `symplectic_antisym` in [lean/ClassicalMechanics.lean](lean/ClassicalMechanics.lean): the canonical symplectic form is antisymmetric. Axioms: none.
- `symplectic_self` in [lean/ClassicalMechanics.lean](lean/ClassicalMechanics.lean): the canonical symplectic form vanishes on a vector with itself. Axioms: none.
- `symplectic_nondeg` in [lean/ClassicalMechanics.lean](lean/ClassicalMechanics.lean): the canonical symplectic form is nondegenerate. Axioms: none.
- `angular_momentum_conserved` in [lean/ClassicalMechanics.lean](lean/ClassicalMechanics.lean): angular momentum is conserved under a central force. Axioms: propext, Quot.sound.
- `rigid_energy_relation` in [lean/ClassicalMechanics.lean](lean/ClassicalMechanics.lean): the rigid-body energy relation for an inertia form. Axioms: propext.
- `rigid_kinetic_nonneg` in [lean/ClassicalMechanics.lean](lean/ClassicalMechanics.lean): rigid-body kinetic energy is non-negative. Axioms: propext.
- `dot_cross_self_left` in [lean/ClassicalMechanics.lean](lean/ClassicalMechanics.lean): the dot product of a vector with a cross product vanishes on the left. Axioms: propext.
- `dot_cross_self_right` in [lean/ClassicalMechanics.lean](lean/ClassicalMechanics.lean): the dot product of a vector with a cross product vanishes on the right. Axioms: propext.
- `cross_antisymm` in [lean/ClassicalMechanics.lean](lean/ClassicalMechanics.lean): the cross product is antisymmetric. Axioms: propext, Quot.sound.
- `cross_self` in [lean/ClassicalMechanics.lean](lean/ClassicalMechanics.lean): the cross product of a vector with itself is zero. Axioms: propext, Quot.sound.

Lean exits 0, no sorry, no admit. No theorem depends on Classical.choice or sorryAx.

## What this project covers

- 1-D Lagrangian mechanics.
- 1-D Hamiltonian mechanics.
- A canonical symplectic form on a 1-D phase space.
- Angular momentum under a central force.
- Rigid-body kinetic energy.

## What this project does not claim

- It does not add a Mathlib version of this floor. It uses standalone Lean core only.
- It does not prove symplectic geometry on manifolds. It has no symplectic form on a cotangent bundle, no differential form layer, and no Hamiltonian vector field.
- It does not prove a Noether theorem.
- It does not prove a general Legendre transform on a manifold.
- It does not prove ODE existence for trajectories.
- It does not prove the Kepler problem.
- It does not prove rigid body dynamics. It has no Euler top equations and no free rigid body motion.
- It does not prove celestial mechanics. It has no n-body problem and no KAM statement.
- It does not claim a Navier-Stokes proof. That claim is contested, not proved.
- It does not lock one Mathlib version.

Those items stay open. See [GAP-v01.md](GAP-v01.md).

## Next work

- Mathlib integration.
- The symplectic form on a cotangent bundle.
- Noether.
- The Legendre transform.
- ODE existence for trajectories.
- Lock one Mathlib version before writing any Mathlib code.

The next classical mechanics run should take G1 to G5 first. Each item needs its own approval and its own run.

## How to build and check it

Baseline: Lean 4.23.0, standalone Lean core, no Mathlib import.

```bash
cd lean
lean ClassicalMechanics.lean
```

Exit 0, no sorry. The check log is in the run report. The run report is [final-report.md](final-report.md). The audit is in [audit-v01.md](audit-v01.md). The judge verdict is [judge-verdict.md](judge-verdict.md).

Every file must pass with exit 0. Every file must have no sorry. Every file may use only three axioms: propext, Classical.choice, and Quot.sound.

## The rules

- Every item needs Lean exit 0, no sorry, and only three axioms: propext, Classical.choice, Quot.sound.
- A definition with no theorem is a definition. We label a theorem about algebra as algebra.
- We claim no proof unless Lean checks it. Each gap file lists every hypothesis with no Lean proof. For each one, it names the paper and theorem that prove it in mathematics. If no paper proves it, the file says `open`.
- AI tools draft the Lean code. Lean checks every claim. An independent judge pass checks each claim against the files. A human approves each push.

## How it relates to the other projects

This project is a Tier 1 pilot. It builds on no floor repo. It uses standalone Lean core, with no Mathlib import. The hub index is [physics-in-lean](https://github.com/richardsondx/physics-in-lean).

## Prior work

Mathlib has no symplectic form, no Noether theorem, and no differential form layer on manifolds at the checked paths. Physlib has system files for the oscillator, the rigid body, and orbital mechanics, but it has no general geometric mechanics floor. This repo builds the missing abstract floor under those systems. Full detail is in [audit-v01.md](audit-v01.md).

## References

Full detail sits in [GAP-v01.md](GAP-v01.md) and [audit-v01.md](audit-v01.md).

## Citing the project

To cite this library, use:

```bibtex
@misc{lean-classical-mechanics,
  author = {Dackam, Richardson and the Physics in Lean community},
  title = {lean-classical-mechanics: Classical Mechanics in Lean},
  year = {2026},
  publisher = {GitHub},
  journal = {GitHub repository},
  howpublished = {\url{https://github.com/richardsondx/lean-classical-mechanics}},
}
```

Cite the hub for the program as a whole. Cite this repo for this library only.

## Author

Richardson Dackam, independent researcher, Toronto, Canada.
LinkedIn: https://linkedin.com/in/richardsondx
X: https://x.com/RichardsonDx

## License

MIT. See LICENSE.
