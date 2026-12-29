# RubyLemma Techniques for SpecBound Contract Validation and Verification

Date: 2026-12-29.

Status: Research and proposed applications. No API, contract interpretation,
verification engine, test suite, dependency, or backend is adopted or implemented
by this note.

## Purpose and Three Related Uses

Investigate the application ideas discussed before and after the developer's
request to focus on RubyLemma's technical mechanisms. Include specification
validation, implementation verification, reverse case generation from Lean,
PropWise, and an Alloy-based exploration option.

| Use | Proposed benefit | Limit to preserve |
| --- | --- | --- |
| Develop SpecBound's own API and report semantics | Generate cases that reveal what an AI-written formal specification permits or requires. | Agreement with generated cases does not establish fitness for the developer's intended use. |
| Review an external-library contract | Expose alternative interpretations and the client situations on which they differ. | Public documentation and declared typespecs remain the normative basis; observations do not authorize invented guarantees. |
| Verify a particular client | Check the client's obligations under the reviewed contract and explicit assumptions. | This is separate from proving external implementation conformance or the fidelity of every translation. |

The central obligation remains that the client upholds the specification that
it does not require unspecified or undefined behavior from the external library.
Generating cases, modeling uncertainty conservatively, or finding no discrepancy
in tests does not itself discharge that obligation.

The [current API and TypEr cases](api-and-typer-input-output-cases.md) are the
initial review material. The inspected `check/2` implementation remains a
development stub; its reports must not be treated as analyzed facts or proofs.
The inspected repository baseline is commit
`5f8d54b55e1cebd96f396595cb14b8355d4513238764eac679b73afde12e45df`.

## RubyLemma Mechanisms Inspected

Source review used RubyLemma commit
`415f583d81b16fcb8185e1ba1e2969c956b95342`. Selected paths show Prism AST
extraction, structured candidate validation, finite candidate reasoning,
distinguishing-input search, runtime feedback, generated Lean obligations,
theorem-dependency checks, and evidence/status tracking. Some witness search is
finite enumeration; a separate CEGIS path uses a distinguisher with Z3 metadata.
These paths do not establish a universal synthesis or verification engine.
No upstream workflow or proof was executed in this investigation. [R1--R6]

## Transfer to SpecBound: Techniques and Obligations

| Technique | Proposed application | Critical qualification |
| --- | --- | --- |
| Structured intermediate representations | Represent documented clauses, interpretations, client call conditions, outcomes, and source locations explicitly. | Natural-language interpretation is not certified merely by putting it in a structure. It needs provenance and developer review. |
| Restricted candidate language | Describe a small set of contract interpretations and identify which clause leaves a question open. | Candidate restrictions must not silently strengthen or weaken the published contract to make a client pass. |
| Candidate-set reasoning | Retain interpretations compatible with the available normative evidence. | A unique survivor among chosen candidates is not automatically the library's complete contract. |
| OGIS/CEGIS and distinguishing cases | Find client inputs or environmental situations on which interpretations differ, then ask for justified resolution. | A runtime observation can characterize one implementation/version; it does not establish an undocumented API guarantee. |
| Proof-producing or proof-checked processing | Generate obligations and retain Lean's checked results, theorem identity, assumptions, and dependencies. | A theorem about model cases, checker soundness, and client compliance are different claims. All need the appropriate source/model connection. |
| Evidence identity and explicit failure states | Bind results to contract/client revisions and keep unknown, unsupported, failed analysis, and established findings distinct. | Freshness checks and digests detect some changes; they do not prove semantic fidelity or normative approval. |

RubyLemma's extractor also separates expected values from runtime observations.
SpecBound should retain that distinction when evaluating its own API cases and
when comparing a contract with observed external behavior. A failing observation
must not overwrite the reviewed expected assessment. [R1]

## Concrete TypEr Questions for Bidirectional Validation

Use the existing synthetic variants of the TypEr caller as an initial bounded
scope. The expectations below are review proposals, not new executions or
completed contract analyses.

| Situation | Proposed case derived from reviewed declarations | What it should make visible |
| --- | --- | --- |
| A mode outside the declared alternatives | A call with `mode: :unknown_mode`. | A declaration mismatch, without inventing a runtime exception or a C-style undefined-behavior claim. |
| A required field is omitted | A call without `mode`. | Which clause requires the field, and which assessment follows within that declared scope. |
| The filename-list field has another shape | A call with `files: 42`. | Structural nonconformance to the reviewed declaration. |
| The file list is empty | A call with `files: []`. | List typing alone does not require nonemptiness or establish useful behavior for this case. Preserve the behavioral question. |
| A PLT filename is supplied | A filename with unestablished environmental facts. | A value-level filename is not evidence of existence, readability, validity, or successful analysis. |
| The client expects a structured normal return | A tuple match against a declared normal `:ok` result. | A normal-return expectation mismatch, separately from possible exceptions or termination guarantees. |

For example, a proposed formal contract might accidentally require nonempty
`files`, or might silently treat every well-typed filename as a valid PLT.
Generating cases from that Lean description could expose these assumptions
before implementing the checker. The developer then compares them with the
documented evidence; passing the original examples is not sufficient approval.

Do not resolve uncertainty by automatically choosing the strictest input domain.
That can exclude documented valid usage and create a vacuous compliance result.
Nor should uncertainty become permission to invoke TypEr on an unjustified
basis. Report what remains to be established before claiming the client's
specified obligation has been fulfilled.

## Two Directions and the Appropriate Oracle

### Cases to Contract Candidates

Independent, reviewed cases can reveal contradictory interpretations or a
missing contractual condition. They do not establish all undocumented library
behavior. Keep each case's origin distinct: a typespec clause, a public-document
statement, a developer requirement on the client, or an implementation observation.

Apply candidate filtering against those origins. If two interpretations remain,
search for a distinguishing situation and show the differing assessment. A
developer can clarify the client's intended requirement, but cannot make an
unsupported claim about an external library true merely by selecting a candidate.
Further documentary evidence or an explicit unresolved result may be required.

### Lean Contract or Checker Specification to Cases

The reverse direction can help the developer understand an AI-generated formal
artifact before accepting it. Derive permitted input/outcome cases, prohibited
outcomes, boundary conditions, and incomplete-evidence situations from a supported
fragment. Connect each case to its clause and assumptions.

If several results are permitted, the expected test is a relation or allowed
result set. Do not manufacture a deterministic return. If a precondition is
false, the model does not thereby specify an exception outside its domain.
Cases about SpecBound's proposed report should be distinguished from calls that
would actually be issued to TypEr.

Evidence that a generated case follows from Lean is stronger than an AI's prose
explanation of that case, but still does not establish that the Lean contract
faithfully represents the public documentation. Retain independently justified
cases to challenge a mistaken formalization rather than generating both the
rule and all its expectations from the same assumption.

### Runtime Feedback Is a Restricted Adaptation

RubyLemma's inspected CEGIS loop can execute a real implementation as an oracle
and feed the observed result back into candidate elimination. [R4] In SpecBound,
such an experiment must be justified as an allowed request first. It cannot be
used to discover a contract by requesting behavior that the client is required
not to demand. Normal returns, faults, and timeouts from experiments remain
observations rather than normative documentation.

## Roles for Lean, Alloy, and PropWise

Lean is a candidate means of expressing the reviewed contract and checking
theorems about client obligations and supported processing. Search procedures
can remain outside the logical trusted core when their proposed evidence is
checked against the intended statement. A proof of the wrong statement or an
unjustified source translation is still inadequate.

Alloy can explore a finite relational model of call options, available evidence,
allowed external outcomes, and client actions. It can help expose an accidentally
empty admissible domain, unjustified success, or a client that only handles one
of several permitted outcomes. Record the actual scope and assumptions. The
initial question could be whether an incomplete environmental justification can
ever be reported as completed compliance in the proposed report model. [A1]

An independently authored Alloy model does not determine the meaning of a Lean
description. Compare a manual correspondence, a supported checked translation,
or keeping Alloy exploration explicitly separate. Alloy 6's complete temporal
checking still concerns a finite scoped state space; it does not prove the
external library or remove translation obligations.

PropWise becomes relevant after pure processing functions exist, for example
normalization of a contract representation or evidence aggregation. Its
heuristic suggestions could motivate laws to review. Idempotence, order
independence, and inverse properties need the correct domains and semantics;
they cannot be inferred as certified facts from internal calls or names alone.
It is not a replacement for interpreting documentation or proving client
compliance. [P1]

## Critical Comparison of Integration Choices

| Option | Value for the intended use | Cost and risk |
| --- | --- | --- |
| Manual clause/case review with current fixtures | Low setup cost and direct documentary grounding. | Can miss alternatives and boundary cases; retain it as an independent baseline. |
| Reuse restricted candidate and witness techniques | Makes differing contract interpretations and report rules concrete. | Requires justified semantics, candidate coverage limits, and a suitable oracle; candidate agreement is not contract authority. |
| Alloy-assisted exploration before a checker exists | Can expose underconstraint, overconstraint, and incomplete handling through small instances. | Adds a second model, scoped analysis, and correspondence work. |
| Lean-derived cases plus checked obligations | Connects examples to the intended formal artifact and can later support proof checking. | Needs executable or otherwise supported fragments, meaningful domains, and trustworthy case/statement translation. Arbitrary Lean is not automatically testable. |
| Shared hypothetical ExLemma facility | Could share case extraction, exploration, and evidence conventions with MissingSig. | Prematurely sharing domain semantics can conflate caller-derived type constraints with normative external contracts; reuse mechanisms only after concrete needs agree. |

A bounded first comparison could take the `files: []` and PLT-evidence questions,
write the relevant clauses and independently expected report cases, and explore
what a formal checker specification actually permits. Evaluate useful questions
found, review effort, unsupported cases, and correspondence burden. No adoption
or efficiency improvement is established here.

Defer unrestricted synthesis, arbitrary Lean/Alloy translation, autonomous
documentation interpretation, general external-I/O modeling, and new CI gates.
The three claims remain separate: faithful contract formalization, client
compliance under that contract, and external implementation conformance.

## Evidence and Documentation Checks

This is source/document research. No RubyLemma, PropWise, Alloy, TypEr, Lean,
or SpecBound verification was executed. Expected cases have not become proved
findings. Application source, existing cases, dependencies, and decisions are
unchanged.

The note is appended to `research_order` and the README's Research list. Local
links and registration were checked statically. Elixir/Mix is unavailable in
the current execution environment, so `mix docs --warnings-as-errors` was not
run for this delivery.

## Sources

Consulted on 2026-12-29. RubyLemma links pin the inspected source revision.

- **R1:** [Expectation extractor and observation separation](https://github.com/stockedge/RubyLemma/blob/415f583d81b16fcb8185e1ba1e2969c956b95342/lib/rails_formal/rspec_expectation_extractor.rb).
- **R2:** [Candidate validation and generated Lean obligations](https://github.com/stockedge/RubyLemma/blob/415f583d81b16fcb8185e1ba1e2969c956b95342/lib/rails_formal/spec_candidate_generator.rb).
- **R3:** [OGIS proposal, filtering, and distinguishing inputs](https://github.com/stockedge/RubyLemma/blob/415f583d81b16fcb8185e1ba1e2969c956b95342/lib/rails_formal/ogis_llm_subsumption.rb).
- **R4:** [Version-space CEGIS loop](https://github.com/stockedge/RubyLemma/blob/415f583d81b16fcb8185e1ba1e2969c956b95342/lib/rails_formal/version_space_cegis.rb).
- **R5:** [Related Lean formalization](https://github.com/stockedge/RubyLemma/blob/415f583d81b16fcb8185e1ba1e2969c956b95342/Rails/OgisLlmSubsumption.lean).
- **R6:** [README: scope and evidence](https://github.com/stockedge/RubyLemma/blob/415f583d81b16fcb8185e1ba1e2969c956b95342/README.md).
- **P1:** [PropWise 0.5.0 source archive](https://repo.hex.pm/tarballs/propwise-0.5.0.tar), inspected in the preceding EndOfLifeDate research without execution.
- **A1:** [Alloy exploration](https://alloytools.org/about), [scoped checking](https://alloytools.org/tutorials/online/sidenote-format-check.html), and [Alloy 6](https://alloytools.org/alloy6.html).
- **Context:** EndOfLifeDate's [bidirectional-validation survey](https://github.com/zacky1972/end_of_life_date/blob/main/docs/research/exlemma-rubylemma-propwise-and-hex-survey.md) and [Alloy workflow](https://github.com/zacky1972/end_of_life_date/blob/main/docs/research/alloy-first-specification-validation-workflow.md), confirmed present on that branch at the check date.
