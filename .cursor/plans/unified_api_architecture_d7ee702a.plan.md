---
name: Unified API Architecture
overview: Define a mathlib-facing architecture for consolidating lattice-system, Gibbs/DLR, spectral/operator, Bochner-Minlos, spin-glass, and MBL-relevant APIs without creating an opaque fork of mathlib or sibling repos.
todos:
  - id: inventory-external-apis
    content: Inventory GibbsMeasure, SpinGlass Common, Douglas Bochner/Minlos/Gaussian-field, MCMC PF, and spectral/CCR repositories by theorem cluster.
    status: completed
  - id: draw-dependency-dag
    content: Draft a dependency DAG classifying theorem clusters as mathlib, shared satellite, lattice-system substrate, or application-only.
    status: completed
  - id: choose-validation-slice
    content: Select a first validation slice, defaulting to random graph-local finite-volume Hamiltonians for MBL.
    status: completed
  - id: define-bridge-surfaces
    content: Specify bridge interfaces for graph locality, finite Gibbs states, DLR kernels, random fields, and self-adjoint spectral APIs.
    status: completed
  - id: sync-docs
    content: Reflect the architecture and proof-status boundaries in README, docs/index.md, and tex/proof-guide.tex after validation.
    status: completed
isProject: false
---

# Unified API Architecture

## Architectural Stance

Build the consolidation, but not as a sealed monorepo that copies sibling APIs. The right target is a **mathlib-shaped integration stack**: deepest reusable theorems are stated at mathlib/general satellite level, while `lattice-system` remains the many-body proving ground and façade for graph-local quantum/statistical mechanics.

Use this dependency direction:

```mermaid
flowchart TD
  mathlibCore["mathlib: Graphs, Measure, Matrix, LinearMap, CStar"] --> sharedSubstrate["shared substrate satellites"]
  sharedSubstrate --> latticeSystem["lattice-system: graph-local many-body systems"]
  sharedSubstrate --> gibbsMeasure["GibbsMeasure: DLR specifications"]
  sharedSubstrate --> spinGlass["SpinGlass Common and disorder APIs"]
  sharedSubstrate --> mbl["MBL formalization"]
  latticeSystem --> mbl
  gibbsMeasure --> thermodynamic["thermodynamic and infinite-volume bridges"]
  spinGlass --> mbl
```

## Thickest Generic Layers To Identify First

- **Self-adjoint spectral layer**: bounded and unbounded self-adjoint operators, spectral theorem, functional calculus, resolvents, spectral projections, domains/cores, and perturbation lemmas. Your parallel spectral theorem + CCR/Schwartz-core work belongs here if its statements are not model-specific.
- **Positive/operator-order layer**: `Matrix.PosSemidef`, `LinearMap.IsPositive`, Loewner order, Rayleigh quotient, PF/Collatz-Wielandt, irreducible nonnegative matrices, positivity propagation.
- **Locality layer**: graph-indexed local observables, supports, embeddings, commutation-at-disjoint-support, finite-volume restrictions, exhaustions, boundaries, volume growth.
- **Probability/kernel layer**: mathlib `ProbabilityTheory.Kernel`, Markov kernels, product measures, independence, random fields, conditional kernels, DLR properness/quasilocality using GibbsMeasure API rather than reimplementing it.
- **Bochner-Minlos / random field layer**: characteristic functions, Gaussian fields, covariance kernels, cylindrical/projective consistency, existence of disorder fields. Douglas Bochner-Minlos and Gaussian-field repos should inform or supply this layer.
- **CCR/Schwartz/domain layer**: weak derivatives, Schwartz core, uncertainty relations, CCR representations, essential self-adjointness/core transfer lemmas. This should be generic enough to serve both QFT and many-body limits.
- **MBL/random-operator layer**: finite-volume random Hamiltonians, resolvent identities, spectral projections, Wegner/FMM-style probability bounds, quasi-local unitary conjugation, multiscale induction.

## Role Of `lattice-system`

Treat [`LatticeSystem/Lattice/Graph.lean`](/Users/mariagrazia/lattice-system/LatticeSystem/Lattice/Graph.lean) as the current graph-local foundation and [`LatticeSystem/Quantum/GibbsState.lean`](/Users/mariagrazia/lattice-system/LatticeSystem/Quantum/GibbsState.lean) as a finite-matrix worker API. Do not force DLR/GibbsMeasure abstractions into finite matrix Gibbs states prematurely; instead add bridges only when both sides share a clean concept such as state, expectation, covariance, kernel, or finite-volume conditional specification.

[`LatticeSystem.lean`](/Users/mariagrazia/lattice-system/LatticeSystem.lean) can remain a broad façade, but deeper APIs should split into stable thematic façades:

- `LatticeSystem.Math.*`: generic PF, positivity, spectral bridges that may later move upstream.
- `LatticeSystem.GraphLocal.*`: supports, local maps, finite-volume restrictions, exhaustions.
- `LatticeSystem.Probability.*`: disorder and random fields, importing GibbsMeasure/Bochner satellites when pinned.
- `LatticeSystem.Operator.*`: finite matrix to bounded/unbounded operator bridges, CCR/Schwartz interfaces.
- `LatticeSystem.MBL.*`: only after the above three surfaces are stable.

## Consolidation Rule

For each candidate theorem from GibbsMeasure, SpinGlass Common, Douglas repos, MCMC, or your spectral/CCR formalization, classify it as:

- **mathlib PR candidate** if it is pure graph/order/measure/operator theory with no physics names.
- **shared satellite candidate** if it is mathematically generic but too specialized or too large for immediate mathlib inclusion, e.g. Bochner-Minlos, DLR specifications, CCR domains.
- **`lattice-system` local candidate** if it mentions graph-local Hamiltonians, spin systems, Hubbard/CAR/JW, Marshall signs, or finite many-body matrices.
- **application-only** if it belongs specifically to MBL, spin glass, or a single model theorem.

## Immediate Research Pass

1. Inventory the reusable theorems in GibbsMeasure, SpinGlass Common, Douglas Bochner/Minlos and Gaussian-field work, MCMC PF, and your spectral/CCR formalization.
2. Produce a dependency DAG showing which declarations should live in mathlib, a shared satellite, or `lattice-system`.
3. Pick one vertical slice to validate the architecture: preferably **random graph-local finite-volume Hamiltonians** for MBL, because it exercises graphs, disorder, finite matrices, spectral theory, and locality without requiring full DLR/quasilocal machinery.
4. Add only bridge theorems needed by that slice; do not copy entire external APIs.
5. Once stable, upstream the thickest generic lemmas or factor them into a pinned shared satellite.

## Why This Beats A Single Opaque Monorepo

A monorepo can consolidate names, but it can also freeze accidental abstractions. The mathlib-shaped stack gives the same centralization benefits while preserving upstreamability: reusable theorems become independent of `lattice-system`, and `lattice-system` remains free to be ambitious on many-body applications without making every Gibbs, CCR, or Bochner theorem depend on spin Hamiltonians.