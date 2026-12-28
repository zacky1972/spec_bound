# Project Background and Scope

Date: 2026-12-28.

Status: Established project direction carried over from MissingSig. Detailed
framework specifications, integration, and checked proofs remain pending.

## Origin

MissingSig aims to infer candidate input and output types of undefined functions
from caller code. Its development selected reuse of TypEr while concentrating
new certified processing on the missing capabilities. Making the external
analysis boundary explicit raised a separate question: how should the client's
use of TypEr be specified and verified?

The MissingSig trial of Lynx on `:typer_core.run/1` stopped at an I/O dependency.
The subsequent scope review found that the intended route was unsuitable for
obtaining that external component's specification. This motivated formalizing
published API information in Lean instead. The finding concerns the tested
entrypoint and task; it does not establish that every TypEr function is outside
Lynx's scope or that Lynx is unsuitable for other supported verification tasks.

The developer separated the reusable framework into **SpecBound**, with
MissingSig's interaction with TypEr as its initial application. SpecBound now
has its own repository. Framework interfaces and mechanisms remain proposals.

## Project Positioning

[SpecBound decision 0001](../decision/0001-develop-an-open-source-module-and-its-public-development-process.md)
positions this project as developing an open source Elixir module and making
its software development process public. The module and the traceable record
of its development are complementary deliverables. Research is an activity
within that process, and current implementation and proof status are stated
separately. The technical purpose and MissingSig application remain unchanged.

## Source Records

The origin account is based on MissingSig's `dev` snapshot at commit
`2b2e2ad8c8cc10caf8ed106e39b60e42ec2b65e5536a641207e0549271f0ee23`.
The links below preserve that snapshot rather than referring to a moving branch.
The records remain in MissingSig; these notes adapt the project context for
SpecBound without rewriting that history.

| Record | Relevance |
| --- | --- |
| [Decision 0007: Do not use Lynx to specify typer_core](https://github.com/zacky1972/missing_sig/blob/2b2e2ad8c8cc10caf8ed106e39b60e42ec2b65e5536a641207e0549271f0ee23/docs/decision/0007-do-not-use-lynx-to-specify-typer-core.md) | Records the attempted translation and the reviewed external-I/O scope. |
| [Decision 0008: Formalize public documentation conservatively](https://github.com/zacky1972/missing_sig/blob/2b2e2ad8c8cc10caf8ed106e39b60e42ec2b65e5536a641207e0549271f0ee23/docs/decision/0008-formalize-public-documentation-conservatively.md) | Establishes the documentation-based contract policy, as clarified by decision 0009. |
| [Decision 0009: Treat declared typespecs as documentation](https://github.com/zacky1972/missing_sig/blob/2b2e2ad8c8cc10caf8ed106e39b60e42ec2b65e5536a641207e0549271f0ee23/docs/decision/0009-treat-declared-typespecs-as-documentation.md) | Includes declarations and referenced type definitions in the normative basis. |
| [Decision 0010: MissingSig's usage obligation](https://github.com/zacky1972/missing_sig/blob/2b2e2ad8c8cc10caf8ed106e39b60e42ec2b65e5536a641207e0549271f0ee23/docs/decision/0010-missingsig-must-not-require-unspecified-or-undefined-typer-behavior.md) | Requires MissingSig itself not to require unspecified or undefined TypEr behavior. |
| [Decision 0011: Separate SpecBound](https://github.com/zacky1972/missing_sig/blob/2b2e2ad8c8cc10caf8ed106e39b60e42ec2b65e5536a641207e0549271f0ee23/docs/decision/0011-separate-external-library-contract-verification-into-specbound.md) | Defines the project separation and continuing responsibilities. |

## Purpose and Responsibility

SpecBound investigates how to formalize external OSS library contracts in Lean
from public API documentation and declared typespecs, and verify that Elixir
clients uphold their usage obligations. This includes libraries that cannot be
handled directly by Lynx.

The intended obligation is on the client: it must uphold the specification that
it does not require unspecified or undefined behavior from the external library.
For the initial application, that client is MissingSig and the external component
is TypEr. This is stronger than merely avoiding claims about a particular result.
The precise formal statement and its enforcement mechanism require further work.

| Project | Responsibility |
| --- | --- |
| SpecBound | Reusable external-contract descriptions, client verification, evidence boundaries, and developer-facing workflow. |
| MissingSig | Inference semantics, TypEr integration, application-specific code-to-contract correspondence, and evidence for its own usage obligations. |

Separating the framework does not discharge MissingSig's obligation or certify
TypEr. A proof about a Lean client model needs an explicit connection to the
actual Elixir code. A client proof under an external contract does not establish
that the external implementation conforms to that contract.

## Contract Evidence Policy

Use prose API documentation and declared typespecs, including their referenced
type definitions, with source, version, context, and interpretation recorded.
A declaration obtained from matching source or BEAM metadata remains a declared
interface; this does not make function-body analysis normative documentation.

Preserve gaps and qualifications rather than inserting favorable assumptions
about successful execution, effects, output formats, errors, or completeness.
For example, a declared normal-return type does not establish termination.
CLI documentation must not silently become a complete contract for an internal
API without establishing the correspondence.

Define unspecified and undefined behavior for the particular interface and
model. Do not equate every gap with a forbidden call, erase permitted outcomes,
or import C's undefined-behavior semantics into Erlang without justification.
The exact client obligation must remain visible alongside conservative modeling.

## Current Scope and Open Choices

The initial research asks how developers supply contract evidence, identify the
actual client, formulate useful obligations, and interpret results. The
[client-perspective proposal](client-perspective-specification-proposal.md)
compares candidate workflows. Its `SpecBound.check(request, options)` example is unimplemented
and has not been selected as the framework API.

Existing work already addresses API usage and modular verification. The
[prior-work review](prior-work-and-research-position.md) records the overlap and
questions for further research. No novelty, broad demand, cost reduction, or
complete certification follows merely from creating this project.

The current scope does not include certifying TypEr itself, automatically
translating arbitrary documentation correctly, or replacing MissingSig's type
inference. Supported Elixir constructs, external effects, Lean representations,
proof obligations, bundle layouts, result conventions, and version policies
remain to be evaluated through concrete usage and developer validation.

This initial documentation introduces no verification API, dependency, test
suite, Lean model, or proof. The existing Mix scaffold is not evidence that the
proposed verification behavior has been implemented.
