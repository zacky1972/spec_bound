# SpecBound Development Guidelines

## Purpose

Develop the open source Elixir module SpecBound and make its software development
process public. The module is intended to formalize external OSS API contracts
in Lean and verify that Elixir clients uphold their library-usage obligations.
Treat the module and its development record as complementary deliverables,
traceable from intended usage through specifications, examples, implementation,
and checked evidence. MissingSig's use of TypEr is the initial application, not
a limit on the reusable framework's eventual scope.

[Decision 0001](docs/decision/0001-develop-an-open-source-module-and-its-public-development-process.md)
records this project positioning. State implementation and proof maturity
separately from the project's identity and intended outputs.

## Development Process

1. **Clarify the intended use and refine the specification.** Start with who
   uses the result, what they need to establish, and which decision it supports.
   Describe operations, inputs, outputs, constraints, effects, error behavior,
   and required properties progressively. Preserve the subject and strength of
   each requirement; distinguish an obligation from a proposed enforcement
   mechanism. Make unresolved questions explicit.

2. **Critically evaluate design options and scope.** Compare alternatives with
   concrete examples and consistent criteria: application value, usability,
   assumptions, caller and proof-author effort, failure behavior, runtime cost,
   and maintenance cost. Ask what does not need to be built and defer features
   without a concrete use case. Record adoption or rejection reasons and keep
   choices open when evidence is insufficient. Revisit them when requirements
   change; do not claim novelty or efficiency without supporting evidence.

3. **Validate through usage examples before implementation.** Generate
   explanations, proposed code examples, and expected outcomes from the
   specification. Include useful success cases, failures, incomplete evidence,
   and unsupported cases. Support developer review of their fit to the intended
   purpose, record findings, and revise the specification before implementing
   the corresponding workflow. Label proposed, expected, and observed results
   distinctly. Place actual prototype files when requested; prose is not a
   substitute for a requested artifact.

4. **Implement the reviewed specification.** Generate and revise code through
   dialogue with generative AI within the authorized scope. Keep implementation
   consistent with the reviewed examples. Add dependencies and infrastructure
   only when the chosen task needs them. Use stubs or mocks only under explicit
   developer direction and identify what they establish. Preserve intentionally
   failing acceptance cases until their requirements are implemented.

5. **Verify with appropriate complementary methods.** Use ExUnit, compiler
   diagnostics, Dialyzer, and Lean as relevant to the property being checked.
   Evaluate Lynx for supported code without treating it as a universal route
   through external effects. State each method's scope and assumptions. A clean
   compilation, a typespec, a passing stub test, or a successful library call is
   not a proof of the intended client-usage property. Record the commands,
   versions, results, and proof dependencies for checks actually performed.

6. **Investigate problems before corrective action.** When an issue, diagnostic,
   failed check, or failed proof reveals a problem, investigate relevant code,
   contracts, configuration, and decision records first. Report evidence,
   confirmed causes, impact, assumptions, and open questions. Follow existing
   applicable developer direction; otherwise ask how to proceed and wait before
   selecting or applying a correction. Preserve the evidence. Do not weaken a
   requirement, suppress a diagnostic, add a mock, or omit a path merely to make
   a check pass. Record the directed response and rerun relevant checks.

## Contract and Proof Evidence

Use public API documentation, including declared typespecs and referenced type
definitions, as the normative contract basis. Record source, version, context,
clause identity, interpretation, and ambiguities. Keep implementation observations
and experiments distinguishable from documented guarantees. Formalizing a
natural-language interpretation in Lean does not establish that interpretation
is faithful to the documentation; it needs developer review.

The client must uphold the specification that it does not require unspecified
or undefined behavior from the external library. Conservative modeling alone
does not discharge that obligation. Define these terms for the particular
interface, preserve permitted uncertainty, and avoid favorable assumptions.
Do not treat every documentation gap as a forbidden call or import another
language's undefined-behavior semantics without justification.

Relate the verified model and obligations to the actual client code and its
relevant execution paths. State the claim, covered scope, versions, source
identity, assumptions, and trusted components. Distinguish contract
formalization, client compliance, and external implementation conformance.
Expose axioms, admitted obligations, incomplete coverage, and unproved source
connections. A proof containing `sorry` or an unestablished required obligation
must not be reported as complete verification of that claim.

Report tool failure, unresolved obligations, unsupported cases, and established
violations distinctly. A failed proof is not automatically a counterexample,
and an empty obligation list is not automatically success. Check that scope
conditions are meaningful rather than making a claim vacuously true.

## Validation and Public Record

Validation asks whether the specification and examples fit the intended use.
Verification asks whether the implementation or modeled client satisfies its
stated specification. Keep both activities visible, including their limits.

Write project documentation in English. Keep decisions in `docs/decision`,
research in `docs/research`, and problems and mistaken interpretations in
`docs/issues`. Preserve earlier records and link later clarifications. Group
documentation by purpose and present notes in creation order when configuring
navigation. Make important results readable in the documentation, with links
to supporting artifacts rather than leaving them only in raw logs.

Keep instructions, design reasons, usage reviews, source, contracts, proofs,
verification conditions, results, and revision history traceable to one another.
Mark illustrative APIs and unavailable workflows explicitly. Configure ExDoc
when documentation tooling is introduced; verify its generated links and
navigation after relevant changes. Do not claim a documentation build or a
proof run that was not performed.
