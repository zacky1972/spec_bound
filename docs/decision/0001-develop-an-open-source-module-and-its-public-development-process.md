# Develop an Open Source Module and Its Public Development Process

Date: 2026-12-28.

Status: Accepted project positioning. Verification APIs, Lean contracts, and
checked proofs remain under development.

## Context

The initial README described SpecBound as a research project. The project grew
out of MissingSig's need to specify TypEr's external API contract and verify
the client's usage obligations. Research and specification work are ongoing.

The developer clarifies that the project should encompass an open source
module and that module's software development process. The project's identity
and intended outputs need to be stated separately from its current maturity.

## Decision

Position SpecBound as a project that develops the **open source Elixir module
SpecBound** and makes **its software development process public**. Treat the
module and the traceable record of its development as complementary deliverables.

The module is intended to formalize external OSS API contracts in Lean and
support verification that Elixir clients uphold their library-usage obligations.
The initial application remains MissingSig's use of TypEr. The established
contract evidence policy, client obligation, and external trust boundary remain
in effect, as described in the
[project background](../research/project-background-and-scope.md).

The development record connects intended usage, requirements, specifications,
design alternatives and reasons, validation examples and review findings,
implementation, relevant generative-AI instructions, checks and proofs,
assumptions, results, and revisions. It supports review of both what is built
and how its design and evidence develop.

Research notes are part of this process. Continue to distinguish accepted
decisions from proposals and actual results from expected outcomes. Describing
the project as module development does not imply that proposed APIs, Lean
definitions, or proofs already exist.

This positioning does not add development-process management or automation as
a module feature. The software development process is made visible through the
project's public records; future module features require their own intended
use, comparison, specification, and validation.

## Options and Consequences

| Positioning | Assessment |
| --- | --- |
| Describe SpecBound primarily as a research project | Communicates ongoing investigation, but leaves the module and its development process insufficiently explicit as project outputs. Not selected as the primary description. |
| Describe only the intended module | Communicates the software objective, but leaves the public development process implicit. Incomplete for the intended project identity. |
| Describe the open source module and its public software development process | Selected. Makes both deliverables explicit while keeping current implementation and proof status separately stated. |

Update the README, AGENTS.md purpose, and relevant research context to use this
positioning. Preserve the earlier MissingSig records and the content of the
technical investigations. The clarification changes project description and
recorded scope; it does not implement verification behavior or establish a
completed proof.
