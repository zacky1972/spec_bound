# Limit the Next Stage to API Design and TypEr Input/Output Cases

Date: 2026-12-28.

Status: Accepted scope for the next stage. API proposals and test-case extraction
remain to be carried out and reviewed.

## Context

The [client-perspective proposal](../research/client-perspective-specification-proposal.md)
explores how a developer could use SpecBound. The
[behavior-semantics review](../research/undefined-and-unspecified-behavior-in-api-contracts.md)
examines distinctions and possible formal models, but selects no implementation.

Following AGENTS.md, the next work should make intended usage and expected
results concrete for developer validation. The developer agrees with that
direction while limiting the current scope to the API and input/output test
cases for the existing TypEr calling example, without excessive attention to
implementation details.

## Decision

Limit the next stage to:

1. **Propose SpecBound's API from the client's perspective.** Describe its
   responsibilities, the information a caller supplies, and the results the
   caller expects. Compare meaningful alternatives through the intended usage;
   keep names, detailed representations, and unresolved semantics provisional.
2. **Extract input/output test cases from the current TypEr calling example.**
   Use the actual MissingSig prototype described in the client-perspective note
   and the relevant public API documentation and declared typespecs. Identify
   the input or situation, the expected output or assessment, its justification,
   and any unresolved expectation needed for review.

Distinguish TypEr's arguments and observable outcomes from SpecBound's proposed
inputs and expected assessment of that usage. A TypEr success or failure is
not automatically the corresponding verification result. Mark expected results
as proposed unless actually observed, and retain gaps instead of inventing a
guarantee or a completed proof.

The deliverable is an API proposal and concrete input/expected-output cases
for developer validation. It does not require implementing the API, an automated
test suite, a mock, or a verification engine at this stage. Keep the cases
specific enough to review their usefulness without fixing internal mechanisms.

Defer internal architecture, Lean representations, translation and inference
algorithms, proof strategies, bundle layouts, and checking infrastructure.
Investigate a detail only as far as needed to understand a user-visible API
choice or case, and leave remaining implementation questions open. Subsequent
implementation work requires its scope and reviewed specification to be agreed.

## Options and Consequences

| Scope | Assessment |
| --- | --- |
| Extend formal-model and implementation design now | Can investigate feasibility, but risks allowing internal choices to dominate before the intended API and examples are reviewed. Deferred. |
| Continue general conceptual discussion only | Keeps implementation choices open, but does not provide concrete API usage and expected results for validation. Insufficient as the next deliverable. |
| Focus on the API and cases from the current TypEr call | Selected. Gives the developer concrete review material while leaving implementation mechanisms open. The resulting cases do not establish completed verification. |

The client obligation, documentation evidence policy, trust boundary, and public
development process remain in effect. Earlier research is preserved as reference
material. This decision changes the immediate work scope; it does not adopt a
particular API or formal model, change runtime behavior, or claim a test or proof
has passed.
