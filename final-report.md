# Final report, Physics in Lean 3, lean-classical-mechanics

- Version: final-report-v01
- Date: 2026-11-28
- Run: handover-physics-in-lean-03-classical-2026-11-28
- Predicate: pred-cm-v01
- Kit: Physics in Lean classical mechanics formalization kit, draft
  (Case B, new kit, built first in this run)

## Result

- DONE, Tier 1, if the verifier and the judge agree. The run built the
  missing floor for classical mechanics in standalone Lean core and proved
  15 named theorems in Lean, with no sorry and no axiom beyond propext and
  Quot.sound.
- The floor covers 1-D Lagrangian and Hamiltonian mechanics, a canonical
  symplectic form on a 1-D phase space, angular momentum under a central
  force, and rigid-body kinetic energy.
- The geometric bottleneck stays open: no symplectic form on a manifold, no
  Noether theorem, no Legendre transform, and no ODE existence for
  trajectories exist in Mathlib or Physlib in the audited set, and this run
  does not add them.

## Evidence

- Lean file: `lean/ClassicalMechanics.lean`, 896 lines, SHA256
  ae84c2e7f90cbf75c2d10df2532337937e0173eb3fcecfc8e6b48ec955c57f18.
- Final clean run: `lean ClassicalMechanics.lean`, exit 0, 102 seconds wall.
- `grep -n "sorry\|admit\|axiom "` over the file: no match.
- `#print axioms` for all 15 named theorems: 8 depend on no axioms, 7 depend
  only on propext and Quot.sound. Full output is in `check-log.md`.
- Audit: `audit-v01.md`, from raw file fetches with SHA256. Physlib commit
  044fec03c76fa14d51aa542517618eeb2151d4e4, Mathlib commit
  02a839bc624a28155c9f37ede1e7945c955633f4. Raw files kept in `audit-raw/`.
- First Principles ladder: `first-principles-ladder.md`, Outcome 3 full
  ladder, 8 claims, filed before any score or claim was reported.
- Fix cycles used: 3 of 5. One full-file compile was killed at 690 seconds
  wall with 5.6 seconds CPU time while Lean was still elaborating; every
  error it had printed was fixed in cycle 1, and piece-wise compiles covered
  all sections after that.

## Units

- U1 ladder and approval: passing.
- U2 Lean pilot: passing. Exit 0, 15 named theorems, no sorry, axioms only
  propext and Quot.sound.
- U3 verification: failing, verifier not yet run.
- U4 judge: failing, judge not yet run.
- U5 gap file and final report: failing until the verifier and judge return.
  Gap file written, this report written before the judge runs.

## Kit

- Kit name: Physics in Lean classical mechanics formalization kit, draft.
- Kit path: `kit/`, with `kit/check.sh` (launch, doctor, drive, evidence,
  cleanup), adapted from the run 1 and run 2 kits.
- The kit worked as built: the Lean pilot, the check log, the gap file, and
  this report all came from it. One lesson is filed in the check log: a
  first full-file Lean run can sit idle for minutes before printing, so the
  pilot compiles in pieces when a run stalls.

## Gaps

- G1 Mathlib integration: no Mathlib file exists for this floor, standalone
  Lean core only. Queued.
- G2 symplectic geometry on manifolds: no symplectic form, no differential
  form layer, no Hamiltonian vector field in Mathlib at the checked paths.
  Queued.
- G3 Noether theorem: none in Physlib or Mathlib in the fetched set. Queued.
- G4 Legendre transform: none in Physlib in the fetched set. Queued.
- G5 ODE existence for trajectories: none in this run. Queued.
- G6 Kepler problem: no Kepler orbit, vis-viva proof, or Runge-Lenz vector
  in this run. Queued.
- G7 rigid body dynamics: no Euler top equations, no free rigid body motion
  in this run. Queued.
- G8 celestial mechanics: no n-body problem, no KAM statement in this run.
  Queued.
- G9 Navier-Stokes proof claim: contested, not proved. OpenAI claimed a
  forced blowup Sep 8, 2026; an Oct 6, 2026 paper found its Lean proof did
  not represent a semantically faithful version of the proof; Alpöge and
  Buckmaster published an unforced blowup Nov 20, 2026, correctness not
  confirmed; Clay announced no prize. Queued for run 5.
- G10 Mathlib version: plan baseline is Lean 4.23.0 and Mathlib v4.23.0,
  lean-geometry-pde uses Mathlib v4.36.0 and toolchain v4.36.0. Queued.
- Full text: `GAP-v01.md`. Fixed: 0. Accepted: 0.

## Cost and envelope

- Cost: $0.00 of the $2.00 hard cap. Reserve $0.30 kept for verification.
- Model: Muse Spark only. Local only. No push, deploy, send, or publish.
- Spawns: 0 of 4 used so far. Verifier and judge take 2, inside the cap.
- Fix cycles: 3 of 5 used. Two remain if the verifier finds a problem.
- No outward action was taken. Nothing was edited outside this workspace.

## Next step

- Verifier re-runs the Lean file and re-fetches the raw audit files, then a
  fresh judge rules DONE or GAP.
- If the judge rules DONE, the parent starts run 4, lean-thermodynamics-
  statmech, and can publish this library as `richardsondx/lean-classical-
  mechanics` with the hub updated, on Richardson's approval.
- The next classical mechanics run should take G1 to G5 first: Mathlib
  integration, the symplectic form on a cotangent bundle, Noether, the
  Legendre transform, and ODE existence, and it should lock one Mathlib
  version before writing any Mathlib code.
