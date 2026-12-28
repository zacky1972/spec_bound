# Undefined and Unspecified Behavior in API Contracts

Date: 2026-12-28.

Status: Source review and modeling proposals for developer validation. The
definitions and proof obligations below are candidates, not an adopted formal
semantics. No Lean implementation or checked client proof is produced here.

## Question and Existing Obligation

The [prior-work review](prior-work-and-research-position.md) distinguishes
formalizing a documented contract, proving the client's obligations, and
establishing the external implementation's conformance. It also cautions against
importing C's undefined-behavior semantics into Erlang or treating every gap in
documentation as a forbidden invocation. This note investigates those distinctions.

The project's obligation remains: the client must uphold the specification that
it does not require unspecified or undefined behavior from an external library.
As [decision 0002](../decision/0002-lead-with-the-client-usage-guarantee-in-one-paragraph.md)
emphasizes, that obligation is the purpose of the module. A conservative model
or a policy about interpreting results alone does not discharge it.

The research question is how to give the obligation an interface-specific
meaning without either weakening it or declaring ordinary, permitted variation
to be an invalid use. The discussion separates source findings from our proposed
terminology and modeling choices.

## Findings from Primary Sources

Sources were consulted on 2026-12-28. Versions describe the documents reviewed,
not a newly selected SpecBound toolchain or a proven TypEr contract.

| Source | Relevant finding | Limit of the comparison |
| --- | --- | --- |
| [C committee draft N1570][R1], 2011, sections 3.4.1, 3.4.3, 3.4.4 | Undefined behavior places no requirements on the behavior in the specified circumstances. Unspecified behavior permits multiple possibilities without requiring a particular choice; implementation-defined behavior requires the implementation to document its choice. | These are definitions in that C draft, used for comparison. They are not automatically the semantics of Erlang or an arbitrary library contract. |
| [Erlang expression evaluation][R2], OTP 29.2.1 | Operand subexpressions may be evaluated in either order before the enclosing operation, unless a more specific rule applies. | Absence of a fixed order does not remove all other evaluation rules. |
| [Erlang errors and error handling][R3], OTP 29.2.1 | Exceptions have documented classes and reasons, including `badarg`, `function_clause`, and `undef`. | A documented exception is not synonymous with C-style undefined behavior. Its acceptability for an application is a separate property. |
| [MapSet documentation][R4], Elixir 1.20.5 | Sets have unique elements without a particular order; `MapSet.to_list/1` converts a set to a list. | A sample ordering is not an ordering guarantee for every client. |
| [Erlang NIF reference][R5], OTP 29.2.1 | Native functions run as extensions of the VM; faulty native code can affect or crash the whole VM. | Distinguishing Erlang exceptions from C undefined behavior is not a blanket safety guarantee for native dependencies or the runtime. |
| [Lean predicate-transformer reference][R6] and [mvcgen tutorial][R7], rolling documentation | Lean supports compositional specifications and different treatment of normal returns and exceptional outcomes. | The proof interpretation and monad model must be identified. These facilities do not automatically supply Elixir semantics or an external API contract. |

N1570 is a dated committee draft, not a claim about the latest C standard.
The Lean references are rolling pages; a concrete implementation must pin and
check its chosen Lean version. The MapSet page's displayed version differs from
the earlier MissingSig probe runtime and is used here as a documented example.

## Distinguish the Layer and the Kind of Uncertainty

At least four layers can be involved: the source language, the public library
contract, the runtime or native boundary, and the verification model. A word
used at one layer must not silently determine the others.

For example, Erlang's documented `undef` reason concerns a function that cannot
be found during a call [R3]. MissingSig's undefined functions are functions whose
implementations are absent from the caller-analysis input. Neither phrase alone
establishes that execution has C's undefined-behavior semantics.

The following is proposed working terminology for SpecBound:

| Situation | What is known | Proposed treatment |
| --- | --- | --- |
| Documented result or exception | The source constrains the outcome under stated conditions. | Model the stated behavior and preserve its conditions; assess the client's response against its intended purpose. |
| Documented permitted choice | The contract allows variation, such as an unfixed order. | Preserve the allowed alternatives. Verify the required client property across them rather than selecting a convenient alternative. |
| Documented domain or protocol violation | A justified condition for the intended use is not met. | Generate the corresponding client obligation. Do not invent a particular failure outcome or label it language-level undefined behavior unless the source warrants that interpretation. |
| Explicit no-guarantee region | The source withholds a guarantee for a particular case. | Record that boundary and determine which client obligation it affects. An exact avoidance policy still needs review. |
| Documentation gap | The reviewed sources do not settle the relevant requirement or behavior. | Report missing justification. Silence alone does not prove that a call is forbidden, safe, or unrestricted in the language. |
| Modeling or tool-support gap | The source may be adequate, but the selected formal model or frontend cannot express or cover it. | Report an unsupported boundary without attributing it to the library specification. |

These categories can overlap. A client can violate a stated requirement while
the resulting exception or effect is still documented. Conversely, a type-correct
argument can leave an effect or environmental requirement unjustified. The
complement of a typespec is not automatically a declaration of undefined behavior.

A precise record should identify the source clause, interface/version, relevant
state, requirement, affected client property, and evidence status. Do not merge
these into one undifferentiated `undefined` label.

## Permitted Choice Does Not Automatically Forbid an Invocation

Consider this illustrative Elixir example:

```elixir
ids = MapSet.to_list(MapSet.new(["elixir", "erlang"]))
Enum.member?(ids, "elixir")
```

Membership is the relevant property. A model preserving the contents and allowing
both orders supports it. This illustration is not an observed run or checked proof.

Now suppose the client additionally requires:

```elixir
true = hd(ids) == "elixir"
```

The reviewed contract does not justify this match. Permitting the reversed list
defeats the property; it does not make enumeration forbidden or language-level
undefined behavior. This model represents contractual uncertainty, not a claim
that the current runtime produces both orders.

If any member is acceptable, a different postcondition may suffice. If ordering
matters, evaluate an explicit ordering policy. Neither change is adopted here.

Robustness across permitted results does not replace checking call and protocol
admissibility.

## A Candidate Mathematical Decomposition

The notation below is our modeling proposal, not a theorem supplied by the
references or a completed Lean encoding. Let a contract $C$ describe operation
$o$, relevant state $s$, and arguments $a$ through:

- $A_C(o,s,a)$: a justified admissibility condition for the intended invocation.
- $B_C(o,s,a)$: permitted modeled behaviors, including relevant observations
  and effects, not just successful return values.
- A separate evidence record describing provenance, interpretation, gaps,
  and which obligations can be justified by the selected documentation.

An admissibility condition must be grounded in the reviewed interface contract.
If a requirement is unknown, record that fact rather than treating the condition
as proved true or proved false. A documented error response can belong to the
contract's supported behavior; a separate application policy may require avoiding
it, but must not be attributed to the library without evidence.

### Call Admissibility Across Reachable Prefixes

Let $P$ be the client, $I$ its stated initial conditions, and
$\operatorname{Reach}_C(P,I)$ its modeled reachable execution prefixes. One
candidate obligation is:

$$
\forall \rho \in \operatorname{Reach}_C(P,I),\quad
\operatorname{Attempts}(\rho,o,s,a) \Rightarrow A_C(o,s,a).
$$

The reachability definition must retain attempted calls **before** checking
their admissibility. Defining execution so that an inadmissible attempted call
silently disappears would make this obligation circular. Earlier permitted
results, branches, callbacks, and relevant effects must remain represented.

This obligation concerns the actual client's calling behavior, not only a
manually copied argument map or an observed successful run.

### Continuations Across Permitted Behaviors

For a client continuation $K$, a complementary obligation has the shape:

$$
A_C(o,s,a) \Rightarrow
\forall b \in B_C(o,s,a),\quad \operatorname{Safe}(K,b).
$$

The developer must specify what `Safe` means for the use case and which relevant
effects and paths it covers. Different permitted outcomes need not produce
identical application results; each must satisfy the stated property. Existence
of one favorable behavior is insufficient for a universal client guarantee.

Together these obligations are a candidate starting point for reviewing the
normative requirement. They do not settle its complete formal definition, prove
all client behavior, or reduce it to result non-reliance alone. Code-to-model
correspondence, justified initial conditions, coverage, and evidence gaps remain
essential parts of any claim.

### Empty Behavior Sets and Vacuous Proofs

If a model uses $B_C(o,s,a)=\varnothing$ for an unknown behavior, then
$\forall b \in B_C(o,s,a),\ Q(b)$ is true for every $Q$. This logical fact does
not establish client correctness. An impossible admissibility condition can
create the same problem through a false premise.

Unknown behavior therefore needs explicit treatment. An analysis may use a
broad overapproximation within a declared observation universe, while retaining
an evidence gap. That is a modeling convention, not a claim that the library
documentation declares arbitrary behavior. Omitting exceptions, termination,
or environmental effects can make even that universe unsoundly narrow.

Check meaningful scope and consistency separately. A nonempty behavior relation
can include divergence or termination without a normal return; it does not by
itself assert successful termination. Local nonemptiness is also not a complete
realizability argument for a stateful or concurrent contract.

## Exceptions, Divergence, and the Meaning of a Proof

A documented exception is a behavior to model, not automatically a contract
violation. The client may handle it correctly, or an application requirement
may rule it out. The proof must say which property is intended.

Lean's predicate-transformer documentation distinguishes normal-return and
exceptional postconditions [R6]. A condition stated only for normal completion
can leave exceptional cases unconstrained. Do not infer absence of exceptions
or termination merely from such a proof. Likewise, a property that holds only
if execution returns does not establish that it returns; divergence needs its
own semantics when relevant to the claim.

Calling an encoding `partial` or choosing `Option` is not enough to settle this.
The meanings of failure, missing information, nontermination, and allowed choice
must be explicit. Lean tactic success checks a theorem under the chosen model;
it does not choose the right interpretation of the external API for the developer.

## Applying the Distinctions to MissingSig and TypEr

The [client-perspective proposal](client-perspective-specification-proposal.md)
uses the actual TypEr integration as its motivating case. The earlier
[typespec retrieval](https://github.com/zacky1972/missing_sig/blob/2b2e2ad8c8cc10caf8ed106e39b60e42ec2b65e5536a641207e0549271f0ee23/docs/research/typer-api-typespec-retrieval.md)
and [contract review](https://github.com/zacky1972/missing_sig/blob/2b2e2ad8c8cc10caf8ed106e39b60e42ec2b65e5536a641207e0549271f0ee23/docs/research/documentation-based-typer-contract.md)
remain the evidence for that specific investigation.

| Question | Classification and implication |
| --- | --- |
| Does the constructed options map have the selected declared structure? | A structural obligation that can contribute to an interface model. The statement must be connected to the actual call site. |
| Does a filename type establish that the file or PLT is readable and usable? | No such environmental guarantee follows from that type alone. State and justify the needed premise or retain an unresolved obligation. |
| Does a normal-return declaration ending in `:ok` establish termination or complete analysis results? | It does not supply those behavioral guarantees. They require their own evidence. |
| Does an unspecified failure format mean the invocation is forbidden? | Not from that fact alone. Separate call conditions, permitted behavior, missing documentation, and client error handling. |
| May a proof assume an exact CLI/API correspondence or output grammar observed in one probe? | An observation is not automatically a normative guarantee under the selected documentation policy. Record the correspondence gap or reviewed external assumption. |

The full MissingSig obligation remains open. This review does not label every
unsupported TypEr case as undefined behavior, select an input restriction, add
a mock, or treat a structural subclaim as full compliance.

## Lean Representation Options and Critical Assessment

| Option | Benefit for the developer | Risk or cost |
| --- | --- | --- |
| One deterministic executable function | Easy to run and use in examples. | Can invent a chosen order or favorable failure policy where the contract permits alternatives or is silent. Requires justification for the determinism it assumes. |
| A partial function or explicit error result | Can express a particular modeled failure or partial computation. | A single absence/error marker does not automatically distinguish divergence, uncertainty, invalid use, and multiple permitted outcomes. Its interpretation requires additional specification. |
| Relations or trace sets with separate admissibility and evidence records | Makes allowed variation, attempted calls, and knowledge gaps distinguishable; a useful candidate for the examples above. | Needs an explicit observation universe, coverage, consistency arguments, and a connection to Elixir execution. Proof effort can grow with effects and concurrency. |
| Predicate-transformer or Hoare-style specifications | Supports compositional obligations and reuse of appropriate Lean proof infrastructure [R6], [R7]. | Needs the chosen monad's semantics and adequacy argument; normal-return-only conditions can overlook relevant cases. It does not automatically model external I/O. |

The last two options can be combined rather than being mutually exclusive.
An abstract external-call relation could inform a predicate transformer, if
the connection is justified. No representation, tactic, API, or enforcement
mechanism is selected by this research note.

## Three Claims and Their Evidence Boundaries

| Claim | Evidence required | What it does not establish by itself |
| --- | --- | --- |
| The formal contract faithfully expresses selected documentation | Versioned clauses, interpretation review, and appropriate consistency checks. | That the actual library meets the contract. |
| The actual client upholds its stated obligation under that contract | Checked obligations, justified assumptions, path coverage, and a source/model connection. | Conformance of the external implementation or unmodeled runtime behavior. |
| The actual library conforms to the contract | Independent evidence about that implementation, or an explicit trusted premise when such evidence is absent. | Other client properties outside the verified scope. |

For a behavior-set abstraction, a possible external premise is:

$$
\operatorname{Actual}(o,s,a) \subseteq B_C(o,s,a)
\quad\text{when } A_C(o,s,a).
$$

Both sides must use the stated abstraction of observations and relevant state.
Writing this premise in Lean does not prove it. An abstract counterexample may
also be spurious; distinguish a possible model trace from an established
violation in the real client. Report documentation gaps, model gaps, failed
proofs, checked conditional claims, and confirmed violations distinctly.

## Next Review Questions

Before implementation, review a small scenario with a justified call condition,
two permitted outcomes, and a client property that succeeds for both. Compare
it with a client that needs an unstated ordering, a documented exception, and
a case whose required contract clause is missing. These examples should expose
which distinction changes a developer's decision.

For TypEr, identify a useful obligation from its actual invocation and determine
what documentation supports it. Validate that scope before selecting a Lean
encoding. No change to the accepted client obligation, evidence policy, earlier
decisions, or runtime implementation is made here, and no new issue is created.

## References

- [R1: WG14 N1570][R1], April 2011, sections 3.4.1, 3.4.3, and 3.4.4.
- [R2: Erlang expression evaluation][R2], displayed OTP 29.2.1.
- [R3: Erlang errors and error handling][R3], displayed OTP 29.2.1.
- [R4: MapSet][R4], displayed Elixir 1.20.5.
- [R5: Erlang NIF reference][R5], displayed OTP 29.2.1.
- [R6: Lean predicate transformers][R6], rolling reference.
- [R7: Lean mvcgen tutorial][R7], rolling reference.

[R1]: https://open-std.org/jtc1/sc22/wg14/www/docs/n1570.pdf "WG14 N1570, April 2011, sections 3.4.1, 3.4.3, 3.4.4"
[R2]: https://www.erlang.org/doc/system/expressions.html#expression-evaluation "Erlang expression evaluation, displayed OTP 29.2.1"
[R3]: https://www.erlang.org/doc/system/errors.html "Erlang errors and error handling, displayed OTP 29.2.1"
[R4]: https://elixir.hexdocs.pm/MapSet.html "MapSet, displayed Elixir 1.20.5"
[R5]: https://www.erlang.org/doc/apps/erts/erl_nif.html#description "Erlang NIF reference, displayed OTP 29.2.1"
[R6]: https://lean-lang.org/doc/reference/latest/The--mvcgen--tactic/Predicate-Transformers/ "Lean predicate transformers, rolling reference"
[R7]: https://lean-lang.org/doc/tutorials/latest/mvcgen/ "Lean mvcgen tutorial, rolling reference"
