# SpecBound: A Specification Proposal from the Client Developer's Perspective

Date: 2026-12-28.

Status: Research proposal for developer validation. API names, artifact layouts,
report fields, and expected outcomes below are illustrative and unimplemented.
No framework design is accepted by this note and no Lean proof is claimed.

Adapted from [MissingSig's original client-perspective proposal](https://github.com/zacky1972/missing_sig/blob/2b2e2ad8c8cc10caf8ed106e39b60e42ec2b65e5536a641207e0549271f0ee23/docs/research/specbound-client-perspective-specification-proposal.md).
The source record remains there; this version adjusts links and checkout context
for the SpecBound repository. See [project background](project-background-and-scope.md).

## Intended User and Purpose

A developer uses an external OSS library from Elixir and wants evidence that
the client respects that library's documented contract. The developer may be
unable to translate the library itself through Lynx. They need to know what
to supply, what work remains theirs, and what a successful check establishes.

MissingSig's use of TypEr is the first case under
[decision 0011](https://github.com/zacky1972/missing_sig/blob/2b2e2ad8c8cc10caf8ed106e39b60e42ec2b65e5536a641207e0549271f0ee23/docs/decision/0011-separate-external-library-contract-verification-into-specbound.md).
Its required outcome remains the obligation in
[decision 0010](https://github.com/zacky1972/missing_sig/blob/2b2e2ad8c8cc10caf8ed106e39b60e42ec2b65e5536a641207e0549271f0ee23/docs/decision/0010-missingsig-must-not-require-unspecified-or-undefined-typer-behavior.md):
MissingSig must not require unspecified or undefined behavior from TypEr and
must strictly uphold that specification. A successful format check, a type
declaration, or a policy about interpreting results alone cannot discharge it.

From the client's perspective, SpecBound should answer:

1. Which library operation, version, client code, and usage claim were checked?
2. Which public statements justify the contract and which matters remain open?
3. What must the developer supply or prove rather than expect the tool to infer?
4. Does the evidence cover the actual client, including relevant failure paths?
5. What can the developer conclude, and what prevents a stronger conclusion?

The [prior-work review](prior-work-and-research-position.md) explains
why contract-based client verification is established practice. This note
explores a usable specification for the particular project direction, rather
than claiming a new verification method.

## Initial Usage Scenario

The existing [MissingSig prototype](https://github.com/zacky1972/missing_sig/blob/2b2e2ad8c8cc10caf8ed106e39b60e42ec2b65e5536a641207e0549271f0ee23/docs/research/prototypes/typer_probe.ex)
at `docs/research/prototypes/typer_probe.ex` in that repository prepares Erlang
source files and eventually calls:

```elixir
:typer_core.run(%{
  mode: :show,
  plt: String.to_charlist(Path.expand(plt_path)),
  files: files
})
```

The developer wants to establish that the client's actual use of this API
meets the documented contract. The
[retrieved declarations](https://github.com/zacky1972/missing_sig/blob/2b2e2ad8c8cc10caf8ed106e39b60e42ec2b65e5536a641207e0549271f0ee23/docs/research/typer-api-typespec-retrieval.md) provide option and
normal-return types. The
[documentation review](https://github.com/zacky1972/missing_sig/blob/2b2e2ad8c8cc10caf8ed106e39b60e42ec2b65e5536a641207e0549271f0ee23/docs/research/documentation-based-typer-contract.md) records gaps in
API behavior and in the correspondence with CLI documentation. Those gaps
remain part of the case, not facts that a proposed API may silently assume.

The developer also needs to know how the earlier compilation, file preparation,
and path conversions affect the claim. Checking a manually copied option map
would not establish that the real prototype constructs that map on every
relevant path. Checking only a successful return would not establish the
required usage obligation across other relevant executions.

## Information the Developer Would Supply

| Input | Intended contents | Why the client needs it |
| --- | --- | --- |
| Client selection | Project context, source files, entrypoint, source identity, and relevant dependency versions. | Prevent a result for an example or an old revision from being attributed to the current client. |
| External contract bundle | Target API/version, selected documentation and declared typespecs, Lean definitions, clause identifiers, provenance, and known gaps. | Make the meaning and evidence basis of the external contract reviewable. |
| Usage claim | The obligation, covered operations and paths, admissible initial conditions, and intended observable behavior. | Distinguish a small structural property from the full library-usage requirement. |
| Client/model connection | The model or supported translation, source mapping, and justification connecting it to the selected client. | A theorem about a detached model is insufficient evidence about Elixir code. |
| Proof material | The relevant Lean theorem statements, proofs, dependencies, and the checking environment. | Identify what is actually checked and what remains an assumption. |
| Environment assumptions | Necessary external-state, file, PLT, callback, or other premises, with their justification and responsibility. | Avoid treating the developer's assumptions as guarantees made by TypEr. |

The documentation policy includes declared typespecs and their referenced type
definitions. It does not make implementation observations into normative
guarantees. No proposal here promises automatic, correct translation of arbitrary
prose, arbitrary Elixir, or external effects.

The application developer reviews the intended usage and the interpretation of
documentation. A contract maintainer may provide a reusable bundle, and a
verification specialist may supply proofs or frontend support. These can be
the same person. Reuse reduces repeated work only if the target versions,
meaning, and supported scope actually agree; that benefit remains to be measured.

## Proposed Developer Workflow

1. Select the real client entrypoint and state the usage obligation. Start with
   a useful bounded case, while recording which larger requirement it covers.
2. Select or prepare a version-matched contract bundle. Review its provenance,
   interpretations, missing clauses, and documented limits against the scenario.
3. Obtain the obligations and the connection to client code. If the frontend
   cannot handle a construct or effect, retain that as an unsupported boundary.
4. Supply or develop proof material for the selected obligations. Review expected
   successful and unsuccessful cases before implementing this workflow.
5. Check the evidence, inspect the report, and decide whether its scope and
   assumptions support the intended use. Revise the proposal when they do not.
6. Repeat the check when source, contract, library version, or proof dependencies
   change. Previous evidence must identify the revision it applies to.

This is a proposed workflow. Automatic obligation generation, proof search,
source translation, and reusable contract distribution remain design questions.
Until the required client connection exists, the report must make its absence
visible rather than presenting a model-only proof as client verification.

## Illustrative Elixir Interaction

An explicit evidence request is one candidate interface. For this illustration,
assume SpecBound and MissingSig checkouts are sibling directories and the code
below is evaluated from the SpecBound root. Request paths are relative to the
MissingSig project root supplied in the call; the client and hypothetical bundles
are not files supplied by this repository.

```elixir
request = %{
  client: %{
    source: "docs/research/prototypes/typer_probe.ex",
    entrypoint: {MissingSig.Prototypes.TypErProbe, :run, 3}
  },
  contract_bundle: "spec_bound/contracts/typer_core",
  proof_bundle: "spec_bound/proofs/typer_probe",
  claim: "typer-probe-library-usage"
}

{:ok, report} = SpecBound.check(request, project_root: Path.expand("../missing_sig"))
```

`SpecBound.check(request, options)` and the `spec_bound/` bundle directories above are proposals,
not existing code or files to execute. Bundle metadata would identify versions,
source identities, clause mappings, theorem statements, and assumptions; the
paths alone are insufficient. Maps are used to make the example readable, not
to decide between maps, structs, a DSL, or file-based configuration.

The call checks supplied verification evidence; it does not invoke TypEr to
discover whether a real request succeeds. Any preparation that executes Elixir
module bodies or macros must be identified in the proposed workflow. The current
prototype's use of compilation does not establish a safe generic analysis frontend.

### Expected Result for the Current State

If a future implementation accepted this request against the currently recorded
materials, a complete proof of library usage would not yet be justified. An
illustrative report fragment is:

```elixir
%{
  status: :incomplete,
  claim: "typer-probe-library-usage",
  gaps: [
    %{kind: :missing_contract_formalization},
    %{kind: :unestablished_client_model_connection},
    %{kind: :missing_checked_proof}
  ]
}
```

This is an expected interpretation of the present evidence, not captured tool
output. The proposed interface may instead reject an absent bundle as an input
error; that error policy requires review. Either outcome must clearly withhold
a claim of completed verification.

### A Small Positive Obligation

A later example could check that the client supplies the documented `:show`
mode and satisfies the selected structural option constraints at the call site.
If a justified source connection and checked proof establish that property,
report it as proved **only for that explicit claim**.

This would not establish file readability, PLT usability, successful termination,
the meaning of every printed signature, or the full obligation in decision 0010.
The current research does not contain that proof. A useful first obligation
must contribute to a real design question rather than merely proving that a
constant in a detached example equals itself.

## Expected Results and Failure Cases for Validation

| Situation | Expected client-visible treatment | Claim boundary |
| --- | --- | --- |
| All selected obligations and the required source connection have checked evidence | Report the exact claim as proved, with covered code, contract version, dependencies, and explicit assumptions. | The external library's conformance remains a separate premise unless independently established. |
| A structural subclaim is proved but behavioral obligations remain open | Report the subclaim and an incomplete overall result. | Do not promote the subclaim to compliance with the complete API contract. |
| The client requests an option the selected contract excludes | Report the violated obligation if established; otherwise report a failed or unresolved proof obligation. | A proof failure alone is not a checked counterexample. |
| The developer requests a particular output grammar or ordering absent from the selected documentation | Identify the unsupported guarantee and its provenance gap. | Do not invent that guarantee or certify it from a sample run. |
| The selected client uses an unsupported construct, callback, or effect | Identify the uncovered path or construct and the affected claim. | Do not silently skip it and report complete coverage. |
| A changed client or library version no longer matches the evidence | Withhold reuse of the previous success until correspondence is re-established. | Unchanged theorem text is insufficient to establish applicability. |
| The proof tool fails to start, times out, or rejects a proof | Report checking failure or unresolved work with diagnostics. | Neither successful verification nor a demonstrated client violation follows automatically. |
| No calls or obligations are discovered | Distinguish justified absence of relevant calls from extraction failure or incomplete coverage. | An empty list alone is not success. |

Unspecified and undefined behavior need precise interface-specific definitions.
Retain the normative obligation on the client and preserve permitted uncertainty.
A gap in prose is not automatically a forbidden call, and an underspecified
result does not automatically require rejection. The developer must review which
usage obligations can actually be justified without adding favorable promises.

## Report and Acceptance Semantics

The report should identify the claim and its scope, client and contract identities,
checked obligations, unresolved obligations, coverage, assumptions, external trust,
proof dependencies, and diagnostics linked to relevant code and contract clauses.
The report must distinguish checked facts from developer assertions and planned
work. Human-readable explanations and a machine-readable result are both useful.

One candidate convention is that `{:ok, report}` means report production completed,
while `report.status` describes the verification outcome. Input or execution
failures would use `{:error, diagnostic}`. The convenience of this convention
must be compared with the risk that a caller treats `{:ok, _}` as verification
success; the tuple shape is not adopted here.

An overall successful result requires the obligations for the declared claim to
be covered and checked. The tool must not classify a false or unattainable scope
precondition, a missing call inventory, an unexamined axiom, or an unproved
source/model connection as evidence of complete client verification. A result
conditional on assumptions must state them and identify which remain trusted.
How to check coverage, assumptions, and useful scope is an open design task.

## Critical Comparison of Design Options

| Option | Usability and caller effort | Failure behavior and assumptions | Implementation and maintenance cost |
| --- | --- | --- | --- |
| Give a source path and ask for a fully automatic answer | Lowest apparent setup burden and an attractive simple example. | Hides contract interpretation and effect-model gaps unless exposed. Arbitrary-source verification is not an established capability of this proposal. | Requires a broad frontend, specification acquisition, and proof automation; unsuitable as the initial promise. |
| Supply explicit contract, client, and proof bundles through a small Elixir interface | Makes the verification claim and reusable evidence reviewable, but requires substantial formalization work from the developer or bundle maintainer. | Can expose provenance, coverage, missing support, and assumptions directly. Bundle existence alone must not count as proof. | Adds bundle schemas, source correspondence, version checks, and diagnostics. A candidate starting direction for validation. |
| Work directly in a Lean project with manually maintained client models | Gives proof authors direct control and avoids an initial Elixir API layer. | Makes proof checking visible, but maintaining correspondence with actual Elixir remains essential. | Smaller initial integration surface, with more manual coordination and a less accessible workflow for Elixir users. |
| Add only a runtime wrapper that rejects selected calls | Familiar to application developers and can help enforce particular dynamic conditions. | Checks executed cases; it does not by itself formally verify all relevant client paths or resolve undocumented guarantees. | Adds runtime behavior and tests. It may complement a later design but does not supply the requested verification by itself. |

The explicit-bundle option is a candidate because it exposes the work required
for a meaningful claim. A direct Lean workflow should remain a comparison point
for the smallest initial obligation. A thin interface is useful only if it makes
evidence easier to supply and review; its existence is not a proof contribution.
No option or enforcement mechanism is selected by this research note.

## Review Questions and Deferred Scope

Before implementing a workflow, the developer should review whether the example
addresses the intended TypEr integration, which first obligation is useful, who
maintains contracts and proofs, and whether the expected result makes remaining
work understandable. In particular, review the distinction between a proved
subclaim and the full requirement in decision 0010.

Also compare the result convention, handling of absent bundles, minimum version
identity, and treatment of unsupported paths. Define these contracts before
turning the example into an automated acceptance test. Documentation review is
validation of the proposal; a later checked proof is verification within its
stated model and assumptions.

The initial proposal does not cover certifying TypEr itself, validating every
natural-language interpretation automatically, or replacing MissingSig's inference
work. Framework dependencies, new runtime checks, proof implementation, and
changes to earlier MissingSig decisions are outside this documentation work.
This note records the client perspective and review material only.
