# Jev-Assisted Judgments in SpecBound

Date: 2026-12-29.

Status: Research and proposed usage for developer review. No dependency, contract
interpretation, verification result, or model backend is adopted by this note.

## Question and Essential Obligation

Investigate whether Jev could assist the judgments involved in reviewing public
API documentation, identifying client obligations, and choosing the next item
to examine. This is separate research alongside the
[RubyLemma techniques](rubylemma-techniques-for-contract-validation.md).

SpecBound's essential purpose is verifying that an Elixir client upholds the
specification that it does not require unspecified or undefined behavior from
an external OSS library. Reviewed public documentation, including declared
typespecs, provides the normative contract basis. Conservative modeling alone
does not discharge the client's obligation. These requirements remain in force
when introducing any model-assisted judgment.

The current `check/2` remains a development stub. Its
[TypEr input/output cases](api-and-typer-input-output-cases.md) provide concrete
review material, not existing source analysis or checked compliance proofs.
The question is where Jev could improve the review and verification process,
without changing what a successful verification claim means.

## Relevant Jev Capabilities

TypeSafe's Jev evaluates supplied state using bounded questions. Choice returns
a named alternative, Score evaluates an ordered rubric, and Noul returns a
yes/no probability. Choice and Score also provide distributions and confidence.
Questions in the same request are evaluated independently. Dependencies among
contract clauses or proof obligations must therefore be handled outside these
individual judgments. [J1]

The Hex package `jev` is an Elixir adapter, not a verification engine. Its direct
`Jev.HTTP.post/3` interface permits a small future evaluation without adopting
its optional GenServer workflow. It also supports compatible endpoints, whose
models and behavior can differ. Reply decoding provides structural checks, not
a certificate that a selected interpretation follows from the documentation.
[J3, J4]

These capabilities suggest semantic triage, relevance classification, and
priority ranking. They do not by themselves extract authoritative obligations,
formalize arbitrary clauses in Lean, prove source/model correspondence, or
establish facts about the external runtime environment.

## Proposed Uses Grounded in the TypEr Caller

The existing caller invokes:

```elixir
:typer_core.run(%{
  mode: :show,
  plt: String.to_charlist(Path.expand(plt_path)),
  files: files
})
```

The following table describes hypothetical questions and expected treatment.
It does not record Jev responses or execute TypEr. The current reviewed
declarations and their limits remain the basis for assessing the examples.

| Review or analysis step | Possible bounded Jev task | Useful outcome and necessary limit |
| --- | --- | --- |
| Find relevant documentation | Rank supplied, versioned clauses for this call. | Help a reviewer find candidate evidence. Ranking does not prove that an omitted clause is irrelevant or that all required clauses were retrieved. |
| Organize candidate clauses | Classify a supplied clause as an argument requirement, normal-return statement, environmental condition, ambiguity, or insufficient context. | Reduce manual sorting. Category names and the classification itself need review; a clause may have several roles. |
| Choose the next review question | Rank whether the empty-file case, PLT environment, or normal-return expectation most needs clarification. | Focus developer attention without silently resolving the remaining questions. |
| Guide formalization or proof search | Select among already-supported candidate interpretations or strategies to try first. | An independent checker can examine the resulting obligations or evidence. A strategy score does not make its assumptions normative. |
| Determine final client compliance directly | Ask whether the client avoids unspecified or undefined behavior. | The question summarizes the desired property, but its probabilistic answer is inadequate evidence for that property. Do not promote it into a verification result. |

For clause classification, a finite Choice rubric is convenient but can force
the wrong single category when a paragraph mixes input and environment
conditions. Alternative designs are several atomic questions or developer-led
clause splitting. Multiple independent answers can conflict, and extra questions
increase effort without establishing logical consistency. Keep the original
text, section, version, and uncertainty visible under either arrangement.

## Concrete Cases That Challenge the Boundary

| Case from the existing review | Appropriate assessment basis | What a Jev hint must not do |
| --- | --- | --- |
| `mode: :unknown_mode` | Compare the literal atom with the reviewed declared alternatives. | Replace an exact mismatch check with a model vote, or invent a particular runtime exception. |
| `files: []` | The declared list shape allows emptiness; useful behavior and meaningful target coverage need separate justification. | Declare emptiness invalid merely because it seems unhelpful, or mark the entire client verified because list typing succeeds. |
| A PLT filename with no environmental evidence | Track which required filesystem or PLT facts remain unestablished. | Treat a plausible path or a high-probability answer as evidence that a valid PLT exists. |
| A client matches `{:ok, _types}` against the call | Compare that normal-return expectation with the reviewed normal `:ok` declaration. | Infer a structured analysis result from the tool's name or from general LLM familiarity with TypEr. |
| An API-specific behavior is undocumented | Preserve the precise unresolved question and the client's obligation. | Fill the gap with favorable behavior, label every gap forbidden, or authorize a TypEr invocation on an unjustified basis. |

Suppose a model rates the original call as highly likely to be compliant because
its options look conventional. The unestablished environmental facts, incomplete
behavioral contract, and source/model connection still remain. Conversely, a
low score is not a proved violation. Assessment follows the reviewed evidence
and discharged obligations, not the model's comfort with the example.

## Critical Comparison of Design Options

| Option | Application value and usability | Assumptions, failure behavior, runtime and maintenance costs |
| --- | --- | --- |
| Manual interpretation plus deterministic checks | Makes normative sources, exact declaration checks, and approval explicit. Fits the existing TypEr cases without a service dependency. | Reading and organizing unfamiliar documentation costs reviewer time. This is the required baseline for an assisted workflow. |
| General-purpose LLM drafts interpretations and explanations | Can propose open-ended alternatives and explain ambiguities. | Generated clauses and explanations need source-grounded review. Agreement between a draft and its generated tests can repeat one unsupported assumption. |
| Jev classifies clauses and prioritizes review items | Offers bounded structured decisions that can be compared against reviewed labels or priorities. | Requires rubrics and context selection; important clauses can be missed confidently. Adds service costs and maintenance without proving better reviewer outcomes. |
| Jev guides search whose results are independently checked | Can order proof strategies or supported interpretations while leaving acceptance to checked evidence under a reviewed contract. | Correctness still depends on the contract, model correspondence, checker, and explicit assumptions. Search ranking affects completion; abandoned branches remain unexplored rather than discharged. |
| Jev makes the final compliance decision above a threshold | Gives a simple immediate classification. | Changes the intended guarantee into a statistical judgment. High confidence cannot discharge an obligation or justify undocumented external behavior. Unsuitable for the current verification claim. |

The plausible combination is Jev-assisted triage followed by review and checked
reasoning. This is a feasibility assessment, not adoption. Exact type-membership
and required-field checks should remain deterministic when the reviewed contract
already supplies their definitions. A small offline comparison can precede any
public API extension, GenServer design, or proof-engine integration.

## Keeping Judgments Separate from Authority

TypeSafe's confidence is derived from the reported distribution. Choice
confidence transforms the highest probability and option count; checking both
values adds no independent evidence. Score summaries can hide disagreement
between levels. Noul returns a probability without separate confidence. These
numbers do not establish calibration for contract interpretation or client
compliance. Vendor examples do not supply an appropriate threshold for this
project. [J2]

Even a well-calibrated classifier would make statistical errors. In a possible
certified pipeline, Jev can remain an untrusted heuristic: acceptance would
require independently checked evidence for the intended statement, reviewed
premises, and the relevant source/model connection. Checking a proof generated
from an invented contract does not validate that contract's documentary basis.
Classifying every clause correctly would not prove complete client-path coverage.

Keep model hints distinguishable from documentary evidence, developer-approved
interpretations, and checked proof results. Do not let a confidence threshold
approve a new contract premise, eliminate required alternatives, close an
obligation, or authorize a previously unjustified external call. A model can
suggest what to inspect without becoming the normative source.

Missing or contradictory answers, timeout, malformed replies, and service
unavailability require explicit handling. They mean the assistance failed or
was inconclusive, not that the client complied or violated the contract. Other
independent evidence can still determine the assessment. The inspected client
documents both error tuples and raised configuration errors; a successful HTTP
exchange alone is not even evidence that a useful hint was obtained. [J4]

## Cost, Deployment, and Traceability

Hosted Jev would receive the supplied state. Sending only the relevant source
fragment and versioned clauses can reduce disclosure and input size, but trimming
away qualifications can change the meaning. The client's hash-only telemetry
does not mean that the remote endpoint receives only a hash. A local compatible
model is another deployment option, with operation and evaluation costs; matching
the wire protocol does not transfer Jev's behavior or calibration. [J4]

Bind any recorded hint to the client source, contract source and version, clause
identities, supplied context, rubric and alternatives, endpoint, concrete model
identity, response, reviewer action, and subsequent checking evidence. Changes
to a source qualification or rubric can invalidate an earlier classification.
Cache reuse and response replay need those identities. Replay can make routing
repeatable, but does not establish semantic correctness or freshness of a new
model response.

Measure end-to-end reviewer effort and obligations resolved, rather than quoting
vendor speed as an established benefit. Network latency, retries, quotas, input
cost, rubric maintenance, and review of incorrect hints can outweigh sorting
time saved on a small contract. No such saving is measured here.

## Proposed Usage Validation and Evaluation

Begin with the current TypEr cases, keeping the original declared evidence and
the proposed expected assessments. Give reviewers a small set of clauses and
ask whether prioritizing the next unresolved question is useful. Include
irrelevant but similar clauses, mixed-role paragraphs, omitted qualifications,
empty target lists, missing environment evidence, and normal-return mismatches.
Do not invoke TypEr on questionable inputs to manufacture an oracle.

Compare unassisted review, a simple deterministic retrieval/ranking baseline,
and Jev-assisted review on held-out clause and caller variants. Evaluate missed
necessary clauses, incorrect promotions into requirements, reviewer corrections,
review time, latency, calls and cost, and high-confidence mistakes. Where review
priorities have several defensible answers, use an accepted set or explicit
reviewer disagreement instead of pretending there is one objectively true label.
Calibration measurements require independently justified reference labels.

A separate future integration check should ensure that synthetic or replayed
replies cannot promote a hint into a completed proof, turn unresolved evidence
into permission, or confuse service failure with a client finding. Such checks
would test evidence handling, not the model's contract-understanding accuracy.
No evaluation harness, mock, or new test is implemented by this document.

## Assessment and Deferred Choices

Jev appears worth considering for identifying review material and ordering
bounded formalization or proof work. Its strongest prospective role is selecting
the next useful investigation while acceptance remains grounded in reviewed
contracts and independently checked obligations. Direct probabilistic compliance
decisions do not satisfy SpecBound's present purpose.

Before a trial, the developer should review one bounded task, its expected
benefit, admissible mistakes, reference judgments, and evaluation budget. Defer
automatic normative interpretation, universal documentation classification,
runtime infrastructure, model selection, and new verification gates. The
framework must still distinguish faithful contract formalization, client
compliance under that contract, and external implementation conformance.

## Sources and Investigation Record

Consulted on 2026-12-29:

- **J1.** [TypeSafe introduction](https://docs.typesafe.ai/introduction): bounded question primitives and independent evaluation against supplied state.
- **J2.** [TypeSafe confidence](https://docs.typesafe.ai/confidence): concentration summaries, distributions, and domain-specific threshold considerations.
- **J3.** [Hex `jev` 0.2.3](https://hex.pm/packages/jev/0.2.3): package identity. The Hex API reported 0.2.3 as the latest stable release at inspection.
- **J4.** [Published 0.2.3 source archive](https://repo.hex.pm/tarballs/jev-0.2.3.tar): inspected `lib/jev/http.ex`, `lib/jev/wire.ex`, `lib/jev/score.ex`, `guides/usage/questions.md`, and `mix.exs`. Archive SHA-256: `64b666e557c0e9d9eadc3adb3b3c3280ca33bd861e47c053ab15552bf5ea7db7`.

The archive was read without installing or executing Jev. No hosted or local
model, TypEr call, Lean proof, performance measurement, or calibration experiment
was run for this note. Elixir and Mix are unavailable in this writing environment;
`mix docs` was not run. Documentation and source inspection support feasibility
claims only, not a demonstrated improvement or completed verification.
