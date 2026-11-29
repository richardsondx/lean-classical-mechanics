# Gap file, Physics in Lean 3, lean-classical-mechanics

- Version: GAP-v01
- Date: 2026-11-28
- Run: handover-physics-in-lean-03-classical-2026-11-28
- Predicate: pred-cm-v01

## Fixed

- None yet. Fix cycles run in U2 and U3.

## Queued

- G1, Mathlib integration: no Mathlib file exists for this floor and no local Mathlib #check ran, standalone Lean core only. Owner: next classical mechanics run. Next step: build a Mathlib version on a symplectic manifold, with its own approval.
- G2, symplectic geometry on manifolds: no symplectic form, no differential form layer, and no Hamiltonian vector field exist in Mathlib at the checked paths. Owner: next classical mechanics run. Next step: formalize the canonical symplectic form on a cotangent bundle in Mathlib.
- G3, Noether theorem: no Noether theorem exists in Physlib or Mathlib in the fetched set. Owner: next classical mechanics run. Next step: state Noether for a Lie group action on a configuration manifold, then prove the conserved quantity.
- G4, Legendre transform: no general Legendre transform exists in Physlib in the fetched set. Owner: next classical mechanics run. Next step: formalize the Legendre transform for a strictly convex Lagrangian on a manifold.
- G5, ODE existence for trajectories: no existence and uniqueness theorem for Euler-Lagrange trajectories on manifolds exists in this run. Owner: next classical mechanics run. Next step: use Mathlib Picard-Lindelof on a manifold chart, then globalize.
- G6, Kepler problem: no Kepler orbit, no vis-viva proof, and no Runge-Lenz vector exist in this run, beyond the Physlib VisViva file. Owner: next classical mechanics run. Next step: state the Kepler problem in Mathlib, then prove the orbit is a conic.
- G7, rigid body dynamics: no Euler top equations and no free rigid body motion exist in this run, beyond the inertia form in this file. Owner: next classical mechanics run. Next step: formalize the Euler equations for a free rigid body.
- G8, celestial mechanics: no n-body problem and no KAM statement exist in this run. Owner: next classical mechanics run. Next step: state the n-body problem, then name the KAM gap.
- G9, Navier-Stokes proof claim: the claim is contested, not proved. OpenAI claimed a forced blowup on Sep 8, 2026. An Oct 6, 2026 paper found its Lean proof did not represent a semantically faithful version of the proof. Alpöge and Buckmaster published an unforced blowup Nov 20, 2026, correctness not confirmed. Clay announced no prize. Owner: run 5, lean-fluid-dynamics. Next step: run 5 must state the forced and unforced cases separately, and must not claim a proof.
- G10, Mathlib version: plan baseline is Lean 4.23.0 and Mathlib v4.23.0, lean-geometry-pde lakefile uses Mathlib v4.36.0 and toolchain v4.36.0. Owner: coordinator. Next step: lock one version in the next classical mechanics run before any Mathlib code.

## Accepted

- None.
