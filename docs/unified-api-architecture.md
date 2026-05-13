---
layout: page
title: Unified API architecture
permalink: /unified-api-architecture/
---

# Unified API architecture

This note records the consolidation policy for APIs shared by
`lattice-system`, Gibbs/DLR developments, spin-glass finite Gibbs and
Gaussian tools, Perron-Frobenius work, Bochner-Minlos random fields,
spectral/operator theory, CCR/Schwartz-domain work, and future
many-body localization (MBL).

The goal is ambitious centralization at the theorem boundary, not an
opaque copy of every sibling repository.  Reusable material should be
stated at the deepest natural level: mathlib when it is general
mathematics, a thin shared satellite when the API is too large or too
specialized for immediate mathlib inclusion, and `lattice-system` when
the statement is genuinely graph-local many-body infrastructure.

## Dependency direction

The intended dependency graph is acyclic.

```mermaid
flowchart TD
  mathlibCore["mathlib: graphs, measure, matrices, operators, Cstar"] --> sharedSubstrate["shared substrate satellites"]
  sharedSubstrate --> latticeSystem["lattice-system: graph-local many-body systems"]
  sharedSubstrate --> gibbsMeasure["GibbsMeasure: DLR specifications"]
  sharedSubstrate --> spinGlass["SpinGlass Common and disorder APIs"]
  sharedSubstrate --> lgt["LGT and Dobrushin mass-gap APIs"]
  sharedSubstrate --> spectralCCR["spectral, CCR, Schwartz-domain APIs"]
  latticeSystem --> mbl["MBL and random local Hamiltonians"]
  gibbsMeasure --> thermodynamic["thermodynamic and infinite-volume bridges"]
  spinGlass --> mbl
  lgt --> thermodynamic
  lgt --> mbl
  spectralCCR --> mbl
```

Here "shared substrate satellite" means a repository that remains
mathlib-shaped and upstreamable, with no dependency on model-specific
spin, Hubbard, or MBL declarations.  It may temporarily contain
material that is too broad to live comfortably inside `lattice-system`
and too young to upstream directly.

## External API inventory

The locally visible sibling sources fall into the following theorem
clusters.

### Mathlib substrate

Mathlib already provides the stable base for this plan:

- `SimpleGraph`, paths, connectedness, bipartite structure, adjacency
  matrices, and graph Laplacians.
- finite-dimensional Hermitian matrix spectral theory, symmetric
  linear maps, Rayleigh quotient results, positive operators, Loewner
  order, positive semidefinite matrices, and matrix functional
  calculus;
- `MeasureTheory`, Bochner integration, probability kernels,
  independence, PMFs, characteristic functions, Fourier transforms, and
  measure uniqueness results;
- C*-algebra and continuous functional calculus APIs that should be the
  eventual target for quasi-local and KMS formulations.

Gaps that should not be papered over locally are bounded and unbounded
spectral-measure theory, cylindrical/Minlos measure existence,
Schwartz-distribution APIs, bosonic CCR, and MBL resolvent estimates.

### GibbsMeasure / OSforGFF

The `OSforGFF` checkout contains the strongest local DLR-style
development:

- `GibbsMeasure.Specification.*` for specifications, Gibbs probability
  measures, properness, Feller kernels, quasilocality, convexity,
  extremality, and existence;
- `GibbsMeasure.Prereqs.Kernel.*` for kernel properness, Feller and
  conditional-expectation infrastructure;
- `OSforGFF.Minlos.GelfandTriple` and `OSforGFF.WeakDualCylindrical`
  for Gel'fand triples, weak-dual cylindrical measurable spaces,
  finite-dimensional projections, and characteristic-functional
  interfaces.

These APIs are the natural source for thermodynamic-limit and random
field bridges.  They should not be duplicated inside finite matrix
Gibbs code.

### LGT, Dobrushin, and the Douglas repository family

The external `lgt` repository is a lattice gauge theory development
aimed at strong-coupling Yang-Mills mass-gap statements.  Its
architecture is relevant here because it combines:

- lattice geometry and finite-volume gauge-field configuration spaces;
- Wilson action, Yang-Mills probability measures, and Gibbs
  specifications;
- DLR identities and Dobrushin-condition verification;
- Dobrushin covariance/exponential-decay bounds supplied through a
  `markov-semigroups` dependency;
- bridge files connecting Dobrushin-style mass-gap arguments with
  tensor-network or lattice-model certificates.

The Michael Douglas repository family should therefore be treated as a
first-class source of shared substrate, not merely as a remote
reference.  In particular:

- `lgt` contributes gauge/lattice Gibbs-specification architecture and
  a working Dobrushin mass-gap assembly pattern;
- `markov-semigroups` contributes the canonical place for abstract
  Dirichlet forms, Poincare and log-Sobolev inequalities,
  Bakry-Emery / Ornstein-Uhlenbeck semigroups, coupling theory,
  Dobrushin uniqueness, covariance decay, Neumann-series correlation
  bounds, Zegarlinski-style LSI, concentration, and finite-matrix
  heat-kernel / diamagnetic estimates;
- `gaussian-field`, `bochner`, and `OSforGFF` contribute Gaussian
  random-field, characteristic-functional, nuclear-space, and
  Bochner-Minlos infrastructure.

The integration rule is the same as elsewhere: Dobrushin and
semigroup/coupling theorems should live in a shared satellite or
mathlib-facing layer; gauge-specific Wilson-action and plaquette
geometry stays in `lgt`; spin/Hubbard graph-local Hamiltonians stay in
`lattice-system`.

### Bochner and Minlos

The external `bochner` repository proves the two measure-existence
theorems that should anchor the random-field side of this architecture:

- Bochner's theorem for finite-dimensional real inner product spaces:
  continuous positive-definite normalized functions are exactly
  characteristic functions of unique probability measures;
- Minlos' theorem for nuclear, separable locally convex spaces:
  continuous positive-definite normalized functionals are exactly
  characteristic functionals of unique probability measures on the
  weak dual;
- Hilbertian and Pietsch nuclearity interfaces, together with the
  bridge from Pietsch-style nuclearity to the Hilbertian nuclearity
  used by Minlos;
- finite-dimensional marginals, projective families, Kolmogorov
  extension, measurable modification to `WeakDual`, and uniqueness via
  characteristic functionals.

This is the natural home for generic existence of probability measures
from characteristic functionals.  `lattice-system` should import or
bridge to this layer when disorder or Euclidean-field limits become
distribution-valued, but should not reprove Bochner-Minlos inside
graph-local Hamiltonian files.

### Gaussian-field

The external `gaussian-field` repository should be treated as the
concrete Gaussian random-field and Schwartz/nuclear implementation
layer:

- centered Gaussian measures on `WeakDual ℝ E` from a nuclear Frechet
  test space `E` and a continuous linear map `T : E →L[ℝ] H`;
- covariance, characteristic-functional identities, moment formulas,
  Gaussian integration by parts, Wick recursion, support theorems,
  hypercontractivity, and Gaussian measure uniqueness;
- `DyninMityaginSpace` / `NuclearSpace` APIs, Schwartz nuclearity via
  Hermite expansion, smooth-circle nuclearity via Fourier bases, and
  completed nuclear tensor products;
- lattice Gaussian fields, finite/infinite lattice site types, discrete
  Laplacians, heat kernels, spectral covariance, FKG, and
  lattice-continuum convergence.

For `lattice-system`, this means Gaussian disorder and GFF-style
continuum limits should enter through characteristic-functional and
covariance-operator bridges, while finite graph-local matrix
Hamiltonians remain independent of the full Gaussian-field stack until
the random-field theorem actually needs it.

### SpinGlass Common

The `SpinGlass` checkout contributes reusable finite-probability and
Gaussian tools:

- `Common.Mathlib.Probability.Distributions.Gaussian.*` for
  Cameron-Martin theorem APIs, Fernique-style integrability, Gaussian
  integration by parts, Gaussian tilt kernels, and Hilbert-space
  Gaussian IBP;
- `Common.Mathlib.MeasureTheory.ParametricDominatedConvergence` for
  dominated-convergence infrastructure;
- `SpinGlass.FiniteGibbs.*` for finite Gibbs measures as PMFs and
  atomic measures, finite Gibbs kernels, marginal/replica calculus,
  and Poincare/order-parameter tools;
- lattice `ℤ^d` correlation/scaling files and random-current
  developments that are useful classical references but not direct
  quantum-spin substrate.

The `Common` namespace is especially valuable as a staging area for
mathlib-shaped probability and Gaussian lemmas.

### Perron-Frobenius and MCMC

`lattice-system` currently owns the local PF worker files, while citing
the MCMC repository as provenance for nonnegative matrix techniques.
The reusable theorem cluster is:

- irreducible and primitive nonnegative matrices;
- Collatz-Wielandt maximizers and inequalities;
- positivity propagation for nonnegative eigenvectors;
- symmetric nonnegative matrix Rayleigh/positive-operator bridges;
- graph-connectedness-to-matrix-irreducibility applications.

Pure matrix-order statements should migrate toward mathlib or a shared
PF satellite; graph-local applications stay in `lattice-system`.

### Spectral, CCR, and Schwartz-domain work

The locally visible `physlib` APIs include:

- Schwartz submodules of Hilbert spaces and density of Schwartz cores;
- unbounded operators modeled by a dense subobject and an operator into
  Hilbert space;
- position, momentum, angular-momentum, and commutation relations on
  Schwartz space;
- finite canonical ensembles and physics-facing units/derivative
  infrastructure.

Your parallel bounded/unbounded self-adjoint spectral theorem and
robust CCR/uncertainty formalization should be classified here.  The
mathlib-facing kernel is not "a quantum mechanics file"; it is an API
for operators with domains, cores, closures, spectral projections,
functional calculus, commutators on common invariant cores, and
Schwartz-space examples.

## Placement rule

Every candidate declaration from a sibling project should be classified
before import or porting.

- Put it in mathlib, or prepare it as a mathlib PR, if it is pure
  graph theory, order theory, matrix/operator theory, measure theory,
  probability, Fourier analysis, or topology with no physics-specific
  names.
- Put it in a shared satellite if it is general but too large for
  immediate mathlib inclusion: DLR specifications, Bochner-Minlos,
  cylindrical random fields, CCR domains, spectral-measure theory, or
  reusable MBL estimates.
- Keep it in `lattice-system` if it mentions graph-local Hamiltonians,
  spin operators, finite many-body matrices, Hubbard/CAR/Jordan-Wigner,
  Marshall signs, or graph-local Gibbs state companions.
- Keep it application-only if it belongs to one model theorem, one
  proof of MBL, one spin-glass paper, or one finite example.

## First validation slice

The first slice should be **random graph-local finite-volume
Hamiltonians for MBL**.  It exercises all major interfaces without
requiring the full infinite-volume DLR stack.

Inputs:

- a finite vertex type `Λ` with a `SimpleGraph Λ`;
- a finite local Hilbert space, initially the existing spin-half or
  spin-`S` matrix backend;
- deterministic local terms with declared support;
- random fields or couplings as measurable maps from a probability
  space, initially finite-dimensional and later backed by Gaussian or
  Minlos APIs;
- finite-volume Hamiltonians as `Matrix` or `ManyBodyOp Λ`;
- spectral data from Hermitian matrix APIs: eigenvalues, spectral
  projections, resolvents where available, and norm bounds;
- locality predicates stating support, disjoint-support commutation,
  finite-volume restriction, and boundary dependence.

Expected outputs:

- a graph-local random Hamiltonian constructor;
- bridge lemmas from random fields or finite Gibbs PMFs to random local
  terms;
- Hermiticity and measurability statements;
- resolvent or spectral-projection interfaces stated independently of
  the spin model;
- a small toy MBL example that imports the bridge surfaces rather than
  re-proving probability, locality, or spectral facts.

This slice deliberately avoids using DLR quasilocality as the first
dependency.  DLR enters later when the same local terms are promoted to
infinite-volume specifications.

## Bridge surfaces

### Graph locality

Define supports of observables and Hamiltonian terms over a graph:
finite support, restriction to a finite volume, boundary of a finite
volume, and disjoint-support commutation.  The public API should use
`Set Λ` or `Finset Λ` according to whether the theorem is infinite- or
finite-volume; Bool encodings are internal simp tools only.

### Finite Gibbs states

Keep `Quantum.GibbsState` as the finite matrix worker:
matrix exponential, partition function, trace normalization,
expectation, covariance, conservation, and reality lemmas.  Add
bridges to probability measures only when the target is a finite
classical configuration law or a conditional kernel.

### DLR and quasilocal kernels

Use GibbsMeasure specifications for infinite-volume classical and
classicalized models.  Bridge finite-volume Gibbs kernels to
`ProbabilityTheory.Kernel` and then to `Specification` properness and
quasilocality.  Do not restate Georgii-style specification theory in
`lattice-system`.

### Random fields and Bochner-Minlos

Represent finite disorder as measurable maps into finite-dimensional
coupling or field spaces.  Represent distribution-valued limits through
weak-dual cylindrical measurable spaces and Minlos characteristic
functionals.  Gaussian and Cameron-Martin lemmas should come from
SpinGlass `Common`, OSforGFF, PhysLean, or upstream mathlib-shaped
satellites.

### Self-adjoint spectral APIs

Finite matrices should use `Matrix.IsHermitian` and `LinearMap`
Euclidean-space bridges.  Bounded self-adjoint operators should use
`ContinuousLinearMap`/C*-functional calculus.  Unbounded operators
should expose domains, graph inclusion, common invariant cores,
closures, essential self-adjointness when available, and core-transfer
lemmas.  CCR and uncertainty relations should be stated on common
cores before being instantiated on Schwartz space.

## Documentation and proof-status policy

The public docs must distinguish:

- proved theorem clusters;
- theorem clusters proved only under explicit hypotheses;
- external APIs used as references but not pinned as dependencies;
- local bridge lemmas that are temporary staging for mathlib or a
  satellite;
- proof debt, if any.
- undischarged hypotheses/assumptions that should (morally) be proved

When a theorem crosses one of these boundaries, update `README.md`,
`docs/index.md`, this page, and `tex/proof-guide.tex` in the same
change.
