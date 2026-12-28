# Lead with the Client Usage Guarantee in One Paragraph

Date: 2026-12-28.

Status: Accepted description and presentation policy.

## Context

The README first described formalizing library contracts in Lean and verifying
client obligations, then explained the intended guarantee in a separate
paragraph. The developer considers the latter the essential purpose of the
module. Separating it can make that purpose appear secondary to the mechanism.

## Decision

Lead the module's core description with its intended guarantee: an Elixir client
must uphold the specification that it does not require unspecified or undefined
behavior from an external OSS library.

Present that purpose, the Lean formalization of contracts from public API
documentation and declared typespecs, the scope including libraries outside
Lynx's direct support, and the external trust boundary in **one continuous
paragraph**. Make sources, versions, interpretations, and gaps explicit within
that description. Contract formalization is a means of supporting verification
of the client obligation, not a replacement for that obligation.

Keep the project's identity as module development and its public development
process, established in
[decision 0001](0001-develop-an-open-source-module-and-its-public-development-process.md),
and its current implementation status separately understandable. The core
description must not imply that the proposed verification is already implemented
or that proving client compliance establishes external library conformance.

## Alternatives and Consequences

Keeping the purpose and mechanism in separate paragraphs makes each shorter,
but risks presenting the essential client guarantee as supplementary material.
The selected continuous paragraph leads with that guarantee and keeps its
means, scope, and limits together, at the cost of a longer paragraph.

This decision changes emphasis and presentation. It preserves the existing
technical obligation, documentation evidence policy, project positioning, and
trust boundary. No verification API, implementation, or proof is added.
