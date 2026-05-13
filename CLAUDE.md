# Claude Guidance for lattice-system

This repository formalizes many-body systems on graphs in Lean 4 + mathlib.
Develop it as a mathlib-facing research library: every substantial prerequisite
should either already be a mathlib theorem, be formulated so it could become
one, or be explicitly marked as model-specific lattice-system infrastructure.

The repository's ground-truth sources are, in order:

1. `README.md` for public scope, references, and build policy.
2. `docs/index.md` for theorem inventory, roadmap, and formalization status.
3. `docs/refactoring-conventions.md` for review criteria and PR discipline.
4. `docs/deprecations.md` for active deprecations and linter suppressions.
5. `tex/proof-guide.tex` for mathematical explanations of the Lean code.
6. Module docstrings and theorem statements in `LatticeSystem/`.

Keep these sources synchronized. Do not let README/project-page claims drift
from what the Lean files actually prove.

## Core Principle

Formalize from the deepest stable ambient API available. Before introducing a
definition, structure, namespace, or helper theorem, identify the mathlib object
it should be an instance of, a specialization of, or a theorem about.

The default loss function is negative:

- What existing mathlib API does this duplicate?
- Is this definition storing a proof obligation rather than mathematical data?
- Is this lemma artificially specialized to a chain, spin value, or Hamiltonian?
- Would this declaration belong upstream on its own?
- Does this proof hide a missing general theorem?
- Is this namespace/file the natural home?
- Does the statement use the normal form expected by surrounding mathlib files?
- Does this change increase or decrease proof debt, import debt, and doc drift?

If the answer exposes semantic, proof, technical, or architectural debt, repair
the substrate first.

## Repository Boundary

Keep the local boundary sharp:

- `lattice-system` owns graph-centric many-body formalization: finite-volume
  quantum spin systems, spin-`S` operators, site operators, Heisenberg/Ising
  Hamiltonians, finite matrix Gibbs states, Marshall sign and
  Marshall-Lieb-Mattis infrastructure, Jordan-Wigner finite chains, Hubbard
  finite-volume facts, and graph/lattice bridges such as `couplingOf`.
- Concrete chains, square/cubic grids, tori, and future infinite lattices should
  be instances of graph APIs, not separate architectural centers.
- `ising-model` remains the classical Ising/correlation-inequality source.
  Port only reusable graph/lattice, finite-combinatorial, or API material that
  truly belongs in this broader many-body home.
- `GibbsMeasure` branch `mc3` is the reference for Georgii/DLR-style classical
  specifications, configuration-space measures, potentials, and infinite-volume
  Gibbs formalism. It is not a replacement for finite matrix Gibbs states.
- `lgt` is an architectural reference for gauge theory, DLR/specification
  patterns, Dobrushin methods, and lattice gauge trajectories. Do not copy its
  specialized gauge infrastructure into quantum spin/Hubbard files.
- `or4nge19/MCMC`, especially its Perron-Frobenius directory, is relevant for
  nonnegative matrices, stochastic matrices, Collatz-Wielandt, primitive and
  irreducible matrices, projective metrics, and transfer-matrix arguments.
  Reuse mathlib-shaped statements and cite provenance; do not create opaque
  forks of sibling APIs.
- Repositories by Michael R. Douglas, including `markov-semigroups`,
  `gaussian-field`, `bochner`, `OSforGFF`, and `lgt`, are substrate references
  for semigroups, Gaussian fields, Bochner integration, Dobrushin/covariance
  decay, and Osterwalder-Schrader-style infrastructure. Import only explicit
  repositories pinned by commit when there is a concrete theorem boundary.
- `physlib` is relevant for abstract physics structures and canonical
  ensembles, but finite matrix proofs here should continue to use the worker
  API already needed by downstream theorems unless a bridge removes real debt.
- `SemicircleLaw` is mostly orthogonal; reuse only genuinely generic
  probability/analysis API that should live in mathlib.

Prefer an acyclic ecosystem over a monorepo:

```text
mathlib
  -> MCMC / GibbsMeasure / physlib / markov-semigroups / gaussian-field
  -> lattice-system / lgt / ising-model
  -> narrow bridge lemmas when APIs are stable and mathematically needed
```

## Proof Debt Policy

Do not add new `axiom`, `sorry`, or proof placeholders unless the user
explicitly requests a debt-managed milestone. If a placeholder is unavoidable,
document its mathematical source, proof plan, downstream dependents, and
deletion criteria in the same PR.

Current known proof-debt boundary:

- `LatticeSystem/Math/PerronFrobenius.lean` contains
  `exists_nonneg_eigenvec_max` with a documented `sorry` for a Rayleigh/eigenbasis
  equality step. This theorem is retained as documentation and is no longer the
  main proof path.
- Active Perron-Frobenius applications should go through the Collatz-Wielandt
  route in `LatticeSystem/Math/PerronFrobeniusMain.lean` and the application
  theorems that call it.

Documentation must distinguish:

- no `sorry` in a theorem cluster;
- no local project axioms;
- theorem proved only after explicitly listed local hypotheses;
- theorem depending on a documented placeholder or bypassed legacy file.

If touching README, `docs/index.md`, or `tex/proof-guide.tex`, keep the proof
status and dependency cone current.

## Mathlib Design Rules

- Prefer existing mathlib abstractions over local wrappers. Use `SimpleGraph`,
  `Matrix`, `LinearMap`, `Submodule`, `Module`, `Algebra`, `Star`, `IsHermitian`,
  `Fintype`, `Finset`, filters, `Measure`, `PMF`, `Kernel`, typeclasses, and
  bundled morphisms when they are the native object.
- Introduce a new definition only when it carries genuine mathematical data,
  provides a canonical abstraction boundary, or is a local abbreviation for an
  unavoidable long expression.
- Do not introduce bespoke structures to package assumptions. Prefer
  hypotheses, typeclasses, subtypes, or established bundled objects.
- If a local definition shadows an open mathlib PR or a sibling repository API,
  isolate it and plan deletion or replacement once the upstream API lands.
- Keep declarations at the optimal generality supported by the proof, but do
  not add unrelated assumptions just to look general.
- Prefer graph-centric and spin-`S`-generic layers over chain-specific,
  spin-half-specific, or Hamiltonian-specific definitions. Specialize only at
  the final interface.
- Put reusable lemmas in the namespace and file where mathlib users would
  search for them.
- Avoid `private` for reusable mathematics. If a lemma is not reusable,
  consider whether it should be a local `have` instead.
- Avoid exposing implementation details depending on choice unless useful
  definitional equalities are part of the API.
- Keep imports tight. Do not import a deep file just for one lemma if the result
  belongs earlier.

## Proof Discipline

- Prefer short declarations. If a proof grows, extract the mathematical step as
  a named reusable lemma at the right generality.
- Use local `have`s for proof structure, not for missing API. If the same
  pattern appears twice, look for or create a named lemma.
- Prefer `simp`, `rw`, `calc`, `ext`, `fin_cases`, `gcongr`, `positivity`,
  `linarith`, `nlinarith`, `ring`, `noncomm_ring`, `omega`, and established
  local tactics in the style used by neighboring files.
- Use matrix extensionality and small exhaustive `Fin` proofs where they pin
  meaning better than symbolic over-engineering.
- Treat `erw`, repeated `rfl`, aggressive unfolding, or transparency
  workarounds as signs of missing simp/API lemmas.
- Add `[simp]`, `[ext]`, `fun_prop`, or similar attributes only when they match
  mathlib normal forms and improve downstream proofs.
- For limiting, probabilistic, spectral, or operator-algebraic arguments, state
  the reusable theorem first; do not bury it inside a model-specific proof.

## Naming, Style, And Docs

- Theorems and proofs use `snake_case`; types, structures, classes, and
  propositions use `UpperCamelCase`; other terms use `lowerCamelCase`.
- Use mathlib theorem-name grammar: conclusion first, hypotheses after `of`,
  relation/order names in mathlib order, and namespaces for dot notation when
  useful.
- Use `Type*`, not `Type _`.
- Prefer hypotheses left of the colon when the proof immediately introduces
  them.
- Keep lines under 100 columns.
- Theorem/definition names should aim for 60 characters or less where
  readability is not sacrificed; 80 is a hard review limit from the local docs.
- Every new public `def`, `noncomputable def`, `theorem`, or `lemma` needs a
  docstring unless the surrounding file has an established narrower convention.
- Tasaki-related results must cite section, equation number, and page number
  when available. Other textbook-backed results should have similarly precise
  references.
- Do not reformat unrelated old code or docstrings unless needed for correctness
  or review.
- Module docstrings should identify the mathematical object, main results,
  notation, references, and formalization boundary.

## Refactoring And Tests

Follow `docs/refactoring-conventions.md` as the review checklist.

- Test new or changed behavior with the strongest applicable local idiom:
  decide-based universal tests, bridge identities, or small exhaustive
  `Fin`/`fin_cases` tests. Use signature-preservation shims only for public API
  freeze, not as the main semantic test.
- Preserve facade modules when splitting files unless the documented
  content-plus-extensions pattern is a better fit.
- For `Core.lean` splits, avoid import cycles by making the old path a facade
  and moving the content into the `Core` submodule.
- When generalizing a public definition, add bridge lemmas before deprecating
  specialized names. Use the documented six-month deprecation window and
  `#guard_msgs` tests for warning text.
- Avoid file-level `set_option linter.* false` in source files. Any per-theorem
  suppression needs a comment and should be tracked when the project policy
  requires it.
- PRs adding or changing user-visible declarations should update
  `docs/index.md`, roadmap entries when applicable, and `tex/proof-guide.tex`
  when the mathematical guide is affected.

## Strategic Ordering

Do not proceed by accumulating specialized wrappers. Proceed by making the
reusable substrate explicit and then specializing.

1. **Graph substrate.** Keep `SimpleGraph` and `couplingOf` as the central
   finite/infinite combinatorial interface. Concrete lattices are instances.
2. **Finite quantum spin substrate.** Maintain spin-half and spin-`S` operators,
   site operators, total spin, rotations, time reversal, and many-body matrices
   as executable finite-dimensional API connected to mathlib `Matrix`.
3. **Finite Gibbs substrate.** Keep `GibbsState` as the finite matrix worker
   API: matrix exponential, partition function, trace normalization,
   expectation, covariance, conservation, and realness lemmas.
4. **Marshall-Lieb-Mattis and Perron-Frobenius.** Build MLM through generic
   bipartite graph, sign-dressing, irreducibility, nonnegative matrix, and
   Collatz-Wielandt/PF layers. Push reusable PF and matrix-order results toward
   mathlib or a shared satellite.
5. **Hubbard and Jordan-Wigner.** Continue the finite-chain CAR/JW/Hubbard
   track with clear graph bridges. Generalize away from `Fin (N+1)` only when
   the order, parity, and sign infrastructure is mature enough.
6. **BCS, CAR, and KMS.** Move from finite matrices to CAR/quasi-local
   C*-algebraic formulations only when the finite worker API and bridge
   theorems are stable.
7. **Thermodynamic limits.** Prefer general filter, `iSup`, local algebra,
   inductive-limit, and quasi-local C*-algebra theorems over one-off exhaustion
   arguments.
8. **Many-body localization.** For Imbrie-style MBL work, keep this repository
   or a thin dependent package as the natural home. The needed substrate is
   finite spin chains, random local Hamiltonians, spectral projections,
   quasi-local unitary conjugation, perturbation/resolvent estimates, and
   multiscale induction, not classical DLR machinery.
9. **Lattice gauge/QCD.** Treat `lgt` as a reference and future bridge point.
   Do not import gauge-specific architecture before the shared operator,
   measure, and lattice APIs are stable.

## Mathlib/Substrate Watchlist

Before adding local API, search mathlib and active sibling repositories for:

- finite-dimensional Hilbert space, `Matrix`, trace, cyclic trace, adjoint,
  unitary, spectral theorem, Rayleigh quotient, spectral projection, and matrix
  exponential API;
- nonnegative matrices, irreducible/primitive matrices, Perron-Frobenius,
  Collatz-Wielandt, stochastic matrices, projective metrics, and Markov chains;
- `SimpleGraph` connectedness, paths, bipartite/coloring predicates, graph
  products, lattice graph instances, and finite boundary counting;
- tensor products, local operators, embeddings of single-site operators, and
  finite support/local algebra constructions;
- CAR/C*-algebra/quasi-local algebra/KMS infrastructure;
- finite product probability, random disorder, independence, concentration,
  resolvent bounds, and perturbation estimates for MBL-style work;
- `Measure`, `PMF`, `Kernel`, conditional expectation, disintegration, proper
  kernels, and specification/DLR APIs when moving to infinite-volume Gibbs
  statements;
- Markov semigroups, Dobrushin coefficients, total variation, coupling,
  covariance decay, and Neumann-series correlation bounds;
- Gaussian fields, covariance kernels, Bochner integration, and
  Osterwalder-Schrader-style infrastructure;
- filters, `iSup`, `ciSup`, limsup/liminf, monotone convergence, and asymptotic
  estimates for thermodynamic limits.

If a needed result is generic, formulate it generically first, even if it is
kept locally temporarily.

## Daily Workflow

1. Read the relevant ground-truth docs and neighboring files before editing.
2. Search mathlib, active PRs, and sibling repositories before adding API.
3. State the deepest reusable theorem first, then specialize to the model.
4. Prefer deleting local definitions over wrapping them.
5. Extract long proof steps into reusable lemmas.
6. Add semantic tests using the local A/C/G test idioms when behavior changes.
7. Update `docs/index.md`, `docs/deprecations.md`, and `tex/proof-guide.tex`
   when the public mathematical surface changes.
8. Build the smallest relevant target after each edit; for repository-level
   changes, run `lake build` when practical because the default targets include
   both `LatticeSystem` and `LatticeSystem.Tests`.
9. Re-run a hostile mathlib-style review: location, naming, imports,
   attributes, generality, normal forms, proof debt, documentation status, and
   downstream usability.

No wrappers when direct mathlib API is available. No local theorem debt in place
of missing prerequisites. No semantic gap between the informal many-body
statement and the Lean object.
