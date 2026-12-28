# SpecBound: Prior Work and Research Position

Date: 2026-12-28.

Status: Initial targeted review. The project separation is accepted in
[decision 0011](https://github.com/zacky1972/missing_sig/blob/2b2e2ad8c8cc10caf8ed106e39b60e42ec2b65e5536a641207e0549271f0ee23/docs/decision/0011-separate-external-library-contract-verification-into-specbound.md).
Framework specifications, implementation, and checked proofs remain pending.

Adapted from [MissingSig's original review](https://github.com/zacky1972/missing_sig/blob/2b2e2ad8c8cc10caf8ed106e39b60e42ec2b65e5536a641207e0549271f0ee23/docs/research/specbound-prior-work-and-research-position.md).
The source record is preserved there; repository context and links are adjusted
here for SpecBound. See [project background](project-background-and-scope.md).

## Question and Scope

The SpecBound module is intended to provide a framework for formalizing external
OSS API contracts in Lean from public documentation and declared typespecs, and
verifying that Elixir clients uphold their obligations when using those APIs.
The project develops this open source module and makes its software development
process public, as recorded in
[SpecBound decision 0001](../decision/0001-develop-an-open-source-module-and-its-public-development-process.md).
This research note contributes to that development record. MissingSig's
use of TypEr is the initial application, motivated by the
[unsuitable Lynx route](https://github.com/zacky1972/missing_sig/blob/2b2e2ad8c8cc10caf8ed106e39b60e42ec2b65e5536a641207e0549271f0ee23/docs/decision/0007-do-not-use-lynx-to-specify-typer-core.md)
and the [documentation-based contract policy](https://github.com/zacky1972/missing_sig/blob/2b2e2ad8c8cc10caf8ed106e39b60e42ec2b65e5536a641207e0549271f0ee23/docs/research/documentation-based-typer-contract.md).

The initial question is how this proposal relates to existing work, rather than
whether its name denotes an entirely new verification concept. Relevant areas
include API usage verification, modular contract-based verification, models of
external functions in proof assistants, and specifications derived from API
documentation.

This note reviews selected primary sources consulted on 2026-12-28. It is not a
systematic literature review or an exhaustive search. Publication descriptions
and documented capabilities are evidence about prior work; the comparison and
proposed research questions below are our interpretation. None of the surveyed
tools was installed or evaluated in this review.

## Selected Prior Work

### SLAM and Static Driver Verifier

Ball and Rajamani's POPL 2002 paper, *The SLAM Project: Debugging System Software
via Static Analysis*, describes checking C programs against API usage rules.
Rules describe temporal safety properties through a call/return-level automaton;
the analysis uses abstraction and refinement. The Microsoft authors' 2004 report
describes applying this approach to driver interactions with kernel APIs.

This is a direct precedent for verifying the client of an external interface.
SpecBound cannot claim API-usage verification itself as new. The reviewed sources
do not establish the proposed Elixir-to-Lean connection or the same
documentation-based evidence policy.

Sources:

- [POPL 2002 paper](https://www.csa.iisc.ac.in/~deepakd/tpa-2016/ball-rajamani-slam-popl-2002.pdf).
- [Microsoft Research: SLAM and Static Driver Verifier, MSR-TR-2004-08](https://www.microsoft.com/en-us/research/publication/slam-and-static-driver-verifier-technology-transfer-of-formal-methods-inside-microsoft/).

### Aeneas and External Models in Lean

The Aeneas project translates Rust into representations used by proof assistants,
including Lean. Its README's backend and external-model sections describe
generating templates for missing external definitions and supplying hand-written
models, including models of standard-library definitions.

This is a close architectural comparison: external definitions need not all be
translated from their implementations for client reasoning to proceed. The
existence of a model does not establish its agreement with the real library.
The reviewed mechanism targets Rust; it does not supply the proposed Elixir
semantics connection or establish a public-documentation-only modeling policy.

Source: [Aeneas README: Backend Support and Adding Models of Rust Definitions to
the Lean Backend](https://github.com/AeneasVerif/aeneas#backend-support).
This is a living project reference; record a particular revision before using
its implementation as experimental evidence.

### Jdoctor: Documentation to Procedure Specifications

Blasi and colleagues' ISSTA 2018 paper, *Translating Code Comments to Procedure
Specifications*, describes Jdoctor. It translates Javadoc into executable Java
expressions for preconditions, normal postconditions, and exceptional
postconditions, and evaluates their use in test generation.

This is a precedent for deriving useful contracts from public API documentation.
Its generated expressions and reported evaluation do not amount to Lean proofs
or a guarantee that arbitrary natural-language documentation has been translated
correctly. SpecBound must likewise distinguish the reviewed interpretation of
documentation from the later checking of a formal proof.

Sources:

- [Author publication page and bibliographic record](https://homes.cs.washington.edu/~mernst/pubs/comments-specs-issta2018-abstract.html).
- [ISSTA 2018 paper](https://homes.cs.washington.edu/~mernst/pubs/comments-specs-issta2018.pdf).

### Verification Modulo Tested Library Contracts

Uppar and colleagues' PLDI 2026 work, *Verification Modulo Tested Library
Contracts*, synthesizes library contracts sufficient for client verification
and checks those contracts against the library through testing. It also
considers contextual contracts and uses counterexample-guided learning.

The shared problem is client verification around a complex library. The evidence
basis differs from SpecBound's selected direction: tested or synthesized
contracts are not automatically normative public API guarantees. Testing a
candidate contract also does not prove complete library conformance. Whether
parts of this approach can help review SpecBound contracts requires a separate
evaluation, not a change to the current documentation policy.

Source: [PLDI 2026 publication entry and abstract, DOI 10.1145/3808305](https://pldi26.sigplan.org/details/pldi-2026-papers/62/Verification-Modulo-Tested-Library-Contracts).

## Critical Comparison

| Work | Principal overlap | What the reviewed evidence does not establish for SpecBound |
| --- | --- | --- |
| SLAM / Static Driver Verifier | Checking client behavior against external API usage rules. | An Elixir/Lean implementation or the selected documentation-provenance policy. |
| Aeneas external models | Supplying external models when verifying callers with Lean and other backends. | An Elixir translation or that each supplied model faithfully captures a public API contract. |
| Jdoctor | Translating API documentation into explicit procedure conditions. | A checked Lean proof or universally correct interpretation of natural language. |
| Verification Modulo Tested Library Contracts | Client verification supported by library contracts. | That tested or synthesized contracts are guarantees made by the public documentation. |

Using a contract to abstract an external component, or checking API usage, is
therefore established practice. Choosing Lean or applying the idea to an OSS
library does not by itself establish a new method. The reviewed evidence also
supports neither a general claim that existing work solves the intended TypEr
case nor a claim that no other work addresses it.

## Candidate Research Questions

The following are questions to investigate, not completed contributions:

1. **Traceability of the specification.** How can each Lean contract clause be
   connected to a versioned public API statement or declared typespec, with its
   qualifications, ambiguities, and interpretation review preserved?
2. **MissingSig's obligation.** How can the requirement that MissingSig must
   not require unspecified or undefined TypEr behavior be stated precisely and
   proved for its actual integration? Preserve the normative requirement in
   [decision 0010](https://github.com/zacky1972/missing_sig/blob/2b2e2ad8c8cc10caf8ed106e39b60e42ec2b65e5536a641207e0549271f0ee23/docs/decision/0010-missingsig-must-not-require-unspecified-or-undefined-typer-behavior.md).
   A policy about interpreting results alone does not discharge it.
3. **The code-to-model connection.** Which Elixir constructs, effects, and
   boundaries can be covered, and how can a theorem about a Lean model justify
   a claim about the original client? A hand-written model alone leaves that
   connection unproved.
4. **Useful guarantees despite specification gaps.** Which actual TypEr usage
   obligations can the selected documentation support? Which remain open,
   conditional, or unsupported without inventing favorable guarantees?

Unspecified behavior and undefined behavior need precise definitions for the
particular interface and formal model. This review does not import C's meaning
of undefined behavior into Erlang, identify every documentation gap as a
forbidden invocation, or select an enforcement mechanism. Preserve permitted
uncertainty and make the justified scope explicit. Formalizing the documented
contract, proving the client's obligations, and establishing the external
implementation's conformance are separate claims.

The [focused behavior-semantics review](undefined-and-unspecified-behavior-in-api-contracts.md)
investigates these distinctions, candidate definitions, and their consequences
for client verification.

## Consequences for the Initial Application

Start the application assessment with MissingSig's selected TypEr entrypoint,
the available prose and typespec declarations, and the actual calling workflow.
Compare what is inherited from existing methods with what must be supplied for
Elixir, Lean, and this evidence policy. Review concrete usage and expected
outcomes before implementing a framework or claiming a verified integration.

Assess the work by coverage of meaningful obligations, visibility of assumptions,
and effort to maintain contracts and their connection to code as versions change.
Measure proof and maintenance costs rather than assuming project separation
reduces them. MissingSig's inference prototype and expected RED test remain in its own
repository. No new TypEr run, test result, or Lean proof is claimed here.

The initial finding is substantial overlap with existing research and several
concrete questions for the proposed framework. Novelty and demand beyond the
MissingSig application remain matters for further evidence.
