# API Proposal and TypEr Input/Output Cases

Date: 2026-12-28.

Status: API and expected-result proposals for developer validation. ExUnit cases
and an explicitly authorized development stub are provided. This note extends
[decision 0003](../decision/0003-limit-the-next-stage-to-api-and-typer-input-output-cases.md)
with concrete review material. No formal verification result is established.

## Scope and Authorization

The current work concerns SpecBound's user-facing API and cases derived from
MissingSig's existing TypEr call. The developer additionally requests ExUnit
cases and minimum code in `lib/spec_bound.ex`. That authorizes an executable
API prototype without selecting a verification engine, Lean representation,
translation algorithm, or proof strategy. Decision 0003 and earlier research
remain preserved.

The developer clarified that the minimum code means a stub implemented only
to pass the tests. The code below therefore exercises the proposed reports
without implementing the analysis or verification they would eventually require.

The module's purpose remains verifying that the client upholds the specification
that it does not require unspecified or undefined external-library behavior.
Checking a selected call's declarations alone would not establish that full
property. Keep the selected-call scope, expected assessments, and verification
evidence distinct.

## Input Grounded in the Existing Caller

The source fixture is `test/fixtures/missing_sig/typer_probe.ex.txt`, copied from
the [MissingSig prototype](https://github.com/zacky1972/missing_sig/blob/2b2e2ad8c8cc10caf8ed106e39b60e42ec2b65e5536a641207e0549271f0ee23/docs/research/prototypes/typer_probe.ex).
Its original copyright and license notices are retained. The `.ex.txt` file
supplies source text; it is not a compilation target or an invoked client.

The selected call is:

```elixir
:typer_core.run(%{
  mode: :show,
  plt: String.to_charlist(Path.expand(plt_path)),
  files: files
})
```

The wrapper entrypoint is
`{MissingSig.Prototypes.TypErProbe, :run, 3}`. The external target is
`{:typer_core, :run, 1}`. The full source retains the operations that construct
the arguments, rather than replacing the caller with an unrelated literal map.

Contract input is recorded in `test/fixtures/missing_sig/typer_contract.md`.
It preserves the [retrieved declarations](https://github.com/zacky1972/missing_sig/blob/2b2e2ad8c8cc10caf8ed106e39b60e42ec2b65e5536a641207e0549271f0ee23/docs/research/typer-api-typespec-retrieval.md)
and their limits. A normal `:ok` return is not a structured inference result or
a proof of safe library usage. Cases below do not execute TypEr or the wrapper.

## Critical Comparison of API Options

| API option | Benefit to the caller | Assumptions, failure behavior, and cost |
| --- | --- | --- |
| Supply source text, an entrypoint, a target, and contract text | Retains the actual client as the subject and avoids requiring a prepared proof-bundle layout. Fits the current example and the source-oriented MissingSig workflow. | Source/contract interpretation and correspondence remain substantial future work. Arbitrary-source verification must not be promised by this prototype. Unsupported or unjustified cases need explicit results. |
| Supply only a concrete invocation and observed return value | Makes individual input/output examples easy to state and can support runtime observations. | Does not establish how the real client constructs arguments, covers other paths, or handles every permitted result. TypEr returning `:ok` would not establish client compliance. Insufficient as the main client-program interface. |
| Require client, contract, and proof-bundle directories | Makes supplied evidence and dependencies explicit, as explored in the earlier proposal. | Forces artifact organization and proof preparation before the current API questions are settled. Increases caller effort and coordination; defer that layout choice. |

Use the first option as the provisional interface exercised by the examples.
This is a prototype choice for review, not a declaration that the source-analysis
or proof capabilities exist. Contract text is an input format for the examples;
its automatic interpretation is not selected or implemented by choosing it.

## Proposed Interaction

```elixir
source = File.read!("test/fixtures/missing_sig/typer_probe.ex.txt")
contract = File.read!("test/fixtures/missing_sig/typer_contract.md")

{:ok, report} =
  SpecBound.check(source,
    entrypoint: {MissingSig.Prototypes.TypErProbe, :run, 3},
    target: {:typer_core, :run, 1},
    contract: contract
  )
```

`source` contains Elixir code as a string, not a path. The caller chooses the
entrypoint and external target explicitly. The contract string contains reviewed
declarations and limitations. No library function or client code should be
invoked merely to obtain a proposed assessment for these cases.

The candidate return convention is `{:ok, report}` for producing a report and
`{:error, reason}` for an invalid analysis request. Success of report production
must not be interpreted as a successful verification. Compare the convenience
of the usual Elixir tuple with that ambiguity during review. Names and detailed
representations remain provisional.

An illustrative report for the original source is:

```elixir
%{
  target: {:typer_core, :run, 1},
  scope: :selected_external_call,
  status: :incomplete,
  issues: [
    :environment_not_established,
    :behavioral_contract_incomplete,
    :source_model_connection_unestablished
  ],
  evidence: :development_stub,
  verification: :not_performed
}
```

The expected assessment withholds full compliance because typespec structure
does not settle the environment, full API behavior, or source/model correspondence.
The current stub returns this fixed report for the original example, not as the
result of analyzing it. The evidence field distinguishes the replayed expectation
from analysis or proof. This is not captured TypEr or Lean output.

## Input/Expected-Output Cases

Each variant is derived from the selected call in the source fixture. Changes
to the case input are hypothetical examples, not edits to MissingSig. The terms
in this table describe expected assessments for review, not established bugs or
library outcomes.

| Case | Source input or situation | Expected SpecBound assessment | Basis and limit |
| --- | --- | --- | --- |
| T01 | The unchanged caller with `mode: :show`, a PLT filename expression, and generated filenames. | Incomplete; retain the environmental, behavioral-contract, and source/model gaps. | The declaration offers structural information, not full client compliance. |
| T02 | Replace `:show` with `:unknown_mode`. | Declaration mismatch at `mode`. | The atom is outside the five declared mode alternatives; do not predict the runtime's error behavior. |
| T03 | Remove the `mode` field. | Declaration mismatch for a missing required field. | The declared options map requires `mode`. This is not a claim about a particular exception or fallback mode. |
| T04 | Replace the `files` value with `42`. | Declaration mismatch at `files`. | The declared value is a list of filenames, not an integer. |
| T05 | Require `{:ok, _types}` to match the return of the selected call. | Declaration mismatch in the normal-return expectation. | The declared normal return is `:ok`; a structured analysis payload is not established. |
| T06 | Replace the `files` value with `[]`. | Incomplete; make the empty target scope visible, without declaring the list type invalid. | The list declaration alone does not establish a nonempty-target requirement or a useful verification result for an empty scope. |
| T07 | Supply a literal PLT filename whose existence or validity has not been established. | Incomplete environmental justification. | A filename value is not evidence of a readable, valid PLT. Do not manufacture a file-not-found observation. |
| T08 | Supply an invalid SpecBound request, such as a non-string source or missing required request options. | Request error, distinct from an external contract assessment. | This is API validation, not a report about TypEr's behavior. |

T02--T05 are discrepancies against the reviewed declarations, not claims of
C-style undefined behavior. T06 and T07 must not silently become verified or
forbidden solely because the documentation leaves a relevant question open.
All cases retain their evidence boundary: a proposed assessment is not a checked
proof of the actual client's behavior.

## What the Tests Should Establish

Implement the cases as calls to the public SpecBound API using source text and
reviewed contract text. Assertions should check the expected assessment and
relevant finding, not merely that a function returns a map. Keep fixtures out of
compilation and avoid calling TypEr, preparing a PLT, writing generated source,
or supplying implementations of external functions for these tests.

The tests capture the proposed interface for developer review. Their result
must be reported together with the minimum implementation's actual capabilities.
Passing tests against fixed example responses would establish agreement with
those responses, not source analysis or proof. A partial implementation may
leave specification cases failing; preserve and identify them rather than
weakening the expected contract or skipping them to obtain a green suite.

## Minimum Implementation and Evidence Boundary

The developer-authorized stub checks only the presence of the required request
options and uses hard-coded source fragments to select the proposed reports.
The contract's contents and the entrypoint are not interpreted or resolved.
An input containing a matching fragment in a comment, or differently formatted
code, can be misclassified. Even an unrelated program can receive a default
example response. These are limitations of replaying cases, not accepted behavior
for the intended verifier.

Every report identifies `:development_stub` evidence and states that verification
was not performed. This includes reports whose proposed assessment is a
declaration mismatch. Passing ExUnit asserts the supplied interface and expected
responses; it does not establish correctness of those responses for arbitrary
source, contract extraction, path coverage, or either client's or library's
conformance. No TypEr invocation, source compilation, PLT preparation, or Lean
execution is used by these case tests.

The actual cases are in `test/spec_bound/check_typer_call_test.exs`. The source
and contract fixtures are read as data. The existing scaffold tests remain
separate from T01--T08. To repeat the relevant checks from the repository root:

```sh
mix test
mix format --check-formatted
mix docs --warnings-as-errors
```

### Observed Checks

The checks used Elixir 1.21.0-rc.0 and Erlang/OTP 29.2.1 on 2026-12-28.

| Command | Observed result | Evidence boundary |
| --- | --- | --- |
| `mix test --seed 0` | Exit 0; 10 passed: 1 doctest and 9 tests. T01--T08 account for 8 tests; the other test and doctest belong to the unchanged scaffold. | Expected reports and API request behavior agree with the stub. No source-analysis or proof correctness is established. |
| `mix format --check-formatted` | Exit 0. | Formatting only. |
| `mix docs --warnings-as-errors` | Exit 0. | Documentation generation only; no Lean proof was checked. |

The illustrated public call was also invoked through `mix run --no-start` with
the source and contract fixtures. It returned `{:ok, report}` with the original
example's fixed incomplete report shown above, including the stub evidence flag.
The fixture's caller module was not loaded before or after that invocation.
These observations establish invocation and report transfer without running the
client; they do not turn the replayed findings into analyzed facts.

## Open Questions for Validation

Review whether source-plus-contract input is the right user interaction, whether
the selected-call scope is useful, and whether the distinction between a
declaration mismatch and incomplete evidence is understandable. Review the
actual expected outputs before treating the provisional status and issue names
as stable API.

The next implementation report must identify which cases were exercised and
what processing produced their reports. Verification internals and proof
infrastructure remain deferred; no automatic interpretation or formal guarantee
is established by recording this proposal.
