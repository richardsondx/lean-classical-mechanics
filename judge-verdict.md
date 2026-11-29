# Judge verdict, Physics in Lean 3, lean-classical-mechanics

- Date: 2026-11-28 EST (2026-11-29 UTC)
- Run: handover-physics-in-lean-03-classical-2026-11-28
- Predicate: pred-cm-v01
- Judge: independent, fresh context. Ruled from the spec, the artifact, the evidence, and the verifier reports only. No generator reasoning used. No file edited except this verdict. No push, deploy, send, or publish.

VERDICT: DONE

## U1, ladder and approval: PASS

- The ladder in first-principles-ladder.md has exactly 8 claims (Claim 1 through Claim 8), at most 8, filed before any claim was reported: it is the first entry in decision-trail.log (2026-11-28T22:17:00Z, "ladder filed before any claim"), its file date is 2026-11-28, and its mtime precedes the audit, the Lean pilot, the gap file, and the final report.
- Stage 1 (stage1-package-v01.md, section 4) names the bottleneck in one sentence: "Mathlib has no symplectic form, no Noether theorem, and no differential form layer on manifolds, and Physlib has system files but no general geometric mechanics floor."
- One downstream failing example: a researcher wants `#check @SymplecticForm` in Mathlib, and Lean has no such identifier in Mathlib today.
- Novelty tier with justification: Tier 1, because it proves real theorems in an abstract model and does not touch the geometric or ODE bottleneck.
- Baseline reason: Lean 4.23.0 stays, the version runs 1 and 2 used, because the file is standalone Lean core.
- What the step unblocks: the map for runs 4 to 8, and the mechanics statements that QM and GR need.
- Approval: Stage 1 and Stage 2 record user approval in advance for all 8 runs, inside the envelope only.

## U2, Lean pilot: PASS

- I re-checked the artifact directly: `sha256sum lean/ClassicalMechanics.lean` returns ae84c2e7f90cbf75c2d10df2532337937e0173eb3fcecfc8e6b48ec955c57f18 and `wc -l` returns 896, exactly the claimed SHA256 and line count.
- `grep -n "sorry\|admit"` over the file returns no match, and no `axiom` declaration exists; the only lines containing the substring `axiom` are the 15 `#print axioms` lines (880-894). No `sorryAx` anywhere.
- All 15 claimed named theorems are present in the file as theorems: el_harmonic, energy_conserved, momentum_conserved, hamilton_eqs, legendre, symplectic_antisym, symplectic_self, symplectic_nondeg, angular_momentum_conserved, rigid_energy_relation, rigid_kinetic_nonneg, dot_cross_self_left, dot_cross_self_right, cross_antisymm, cross_self. (The grep count of 2 for cross_antisymm is the helper lemma cross_antisymm_apply plus the theorem itself.) All 15 also appear in the `#print axioms` lines 880-894.
- The #print axioms output in check-log.md shows 8 theorems depending on no axioms and 7 depending only on propext and Quot.sound, all inside the allowed set (propext, Classical.choice, Quot.sound). No theorem depends on Classical.choice or sorryAx.
- The first verifier independently re-ran the full file twice with exit 0 (113 s cold, 31 s warm) and confirmed its own axioms output byte-identical to check-log.md. The final clean run in check-log.md is exit 0, 102 s wall. Three compiled examples (lines 864, 870, 876) are elaborated by the same exit-0 runs.
- The definitions in the file (Scalars, Vops, V3, dot, cross, TimeCalc, Dv, Potential, Traj1D, vel, mom, kinetic, energy, lagrangian, hamilton, symp, Traj3D, angMom, Inertia, rotKinetic) are used by the proved theorems or the compiled examples; no orphan definition without a theorem or example was found.

## U3, verification: PASS

- The two verifier reports together establish every claim. The first verifier (verifier-report.md) passed 7 of 8 checks: file/SHA256, Lean exit 0 (two independent runs), sorry/admit/axiom grep, #print axioms count and contents, three compiled examples, final-report order and timing, and the gap file. It failed check 6 only, on audit documentation: audit-v01.md named the Mathlib commit but never the repo owner or any fetch URL, so the Mathlib half could not be reproduced from the audit alone (the natural re-fetch owner leanprover/mathlib4 does not exist). The underlying Mathlib facts were already confirmed true at leanprover-community/mathlib4 by that verifier.
- Fix cycle 4 corrected audit-v01.md with a dated correction section recording the owner leanprover-community/mathlib4, the fetch base, the full Deriv URL, the Deriv SHA256 and line count (985), the re-fetched 404s, and the commit author and date, and saved the Deriv raw copy in audit-raw/. The Lean file was not touched: its SHA256 still matches the claimed value.
- The re-verifier (verifier-report-v02.md) re-checked the fixed check 6 from scratch with 6 checks, all PASS: owner/commit/fetch base/full URL present in the audit, live Deriv fetch HTTP 200 with 985 lines and the exact SHA256, audit-raw Deriv copy byte-identical to the live fetch, the three absent paths 404 at the correct owner/commit, the pinned commit exists at leanprover-community/mathlib4 with the stated author and date while leanprover/mathlib4 returns 404, and the Manifold listing has no DifferentialForm or Symplectic entry.
- The single first-run failure was therefore fixed and re-verified PASS. The re-verifier did not re-run the Lean checks, which is sound: the fix changed only audit-v01.md, not the Lean file, and the first verifier's two exit-0 Lean runs already stand.

## U4, judge: PASS (this verdict)

- This verdict is written by a judge in a fresh context from the spec, artifact, evidence, and verifier reports only, with every gap recorded as Fixed, Queued, or Accepted only (see the table below).

## U5, gap file and final report: PASS

- GAP-v01.md lists G1 through G10, the same ten gaps named in final-report.md, covering every hypothesis with no Lean proof in this run: Mathlib integration, symplectic geometry on manifolds, Noether, Legendre transform, ODE existence for trajectories, Kepler, rigid body dynamics, celestial mechanics, the contested Navier-Stokes proof claim, and the Mathlib version lock. No hypothesis raised in the ladder or audit (including the open questions about a Kahler form under a different path and a Legendre transform under a different name) falls outside G2 and G4 in substance.
- Final report fixed order confirmed by heading lines: Result (line 10), Evidence (line 24), Units (line 42), Kit (line 52), Gaps (line 62), Cost and envelope (line 87), Next step (line 95). That is exactly the fixed order Result, Evidence, Units, Kit, Gaps, Cost and envelope, Next step.
- The final report was written before the judge runs: its mtime is 2026-11-29 04:01:11 UTC, before verifier-report.md (04:04:20 UTC) and verifier-report-v02.md (04:05:35 UTC), and no judge or verdict file existed in the workspace before this verdict (confirmed by find before writing it). Its Units section itself records U3 and U4 as failing with verifier and judge not yet run, which is the expected pre-verification state.

## Gap classification table

| Gap | Title | Classification | Ruling |
|---|---|---|---|
| G1 | Mathlib integration | Queued | Correct. No Mathlib file exists for this floor; the run is standalone Lean core only. |
| G2 | Symplectic geometry on manifolds | Queued | Correct. No symplectic form, differential form layer, or Hamiltonian vector field in Mathlib at the checked paths. |
| G3 | Noether theorem | Queued | Correct. No Noether theorem in Physlib or Mathlib in the fetched set. |
| G4 | Legendre transform | Queued | Correct. The abstract legendre theorem is proved, but no general Legendre transform on a manifold exists in Physlib in the fetched set. |
| G5 | ODE existence for trajectories | Queued | Correct. No existence and uniqueness theorem for Euler-Lagrange trajectories on manifolds in this run. |
| G6 | Kepler problem | Queued | Correct. No Kepler orbit, vis-viva proof, or Runge-Lenz vector in this run. |
| G7 | Rigid body dynamics | Queued | Correct. Only the inertia form and kinetic energy are in this file; no Euler top equations or free rigid body motion. |
| G8 | Celestial mechanics | Queued | Correct. No n-body problem and no KAM statement in this run. |
| G9 | Navier-Stokes proof claim | Queued | Correct. The claim is contested, not proved, and is owned by run 5, which must state forced and unforced cases separately. It is not Accepted: a contested claim is not resolved. |
| G10 | Mathlib version | Queued | Correct. The version mismatch (plan baseline Lean/Mathlib v4.23.0 vs lean-geometry-pde Mathlib v4.36.0, toolchain v4.36.0) is not locked. |

- Fixed: 0. Queued: 10 (G1-G10). Accepted: 0. Every gap carries exactly one of the three allowed statuses.

## Envelope: PASS

- Cost: $0.00 of the $2.00 hard cap, per budget-ledger.md and final-report.md, with the $0.30 verification reserve kept.
- Model: Muse Spark only. Scope: local only. No push, deploy, send, or publish anywhere in the record.
- Spawns: budget-ledger.md records 2 of 4 used before the judge (first verifier and re-verifier); this judge is the third, so 3 of 4, inside the cap.
- Fix cycles: 4 of 5 used (3 in the Lean pilot, 1 for the audit correction), inside the cap.
- No outward action was taken.

## Deviations found, and whether they matter

1. Killed first full-file compile: the first full-file compile was killed at 690 seconds wall with 5.6 seconds CPU time while Lean was still elaborating. Does not matter to the verdict: every error it had printed was fixed in cycle 1, piece-wise compiles covered all sections, the final full compile took 102 seconds with exit 0, and the independent first verifier ran the full file twice with exit 0.
2. Audit correction (2026-11-29): the original audit omitted the Mathlib owner and fetch URLs, which caused the first verifier's check 6 FAIL. This was the run's single failure; it was fixed in cycle 4 and re-verified PASS on all 6 re-checks. It matters only as the failure that was fixed, not as an open defect.
3. Decision-trail timestamp order: the re-verifier entry is stamped 2026-11-29T04:05:39Z while the coordinator fix entry is stamped 04:10:00Z, although audit-v01.md mtime (04:04:54 UTC) and verifier-report-v02.md mtime (04:05:35 UTC) show the fix preceded the re-verification. Bookkeeping inconsistency only; it does not affect the evidence, since the re-verifier verified the corrected audit text.
4. Stale "failing" labels: final-report.md and per-unit-list.json still label U3, U4, and U5 as failing. Expected: both were written before verification and judgement. Not a predicate failure; this verdict resolves U4, and U3 and U5 pass on the evidence above.
5. Verifier harness errors: the first verifier's `/usr/bin/time -v` does not exist in this environment (exit 127, Lean never started) and the re-verifier's first JSON-parse attempt failed by piping curl's status line into the parser. Both were acknowledged as harness errors and the reruns are the quoted evidence. No impact on the verdict.
6. Final report spawn count: final-report.md says "0 of 4 used so far" because it was written before verification; budget-ledger.md records 2 of 4 at that later point, and with this judge the total is 3 of 4, inside the cap.
