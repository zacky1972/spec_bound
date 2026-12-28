# SpecBound

SpecBound is a project for developing an open source Elixir module and making
its software development process public.

The module is intended to verify that Elixir clients uphold the specification
that they do not require unspecified or undefined behavior from external OSS
libraries. To support verification of that obligation, library contracts are
formalized in Lean from public API documentation, including declared typespecs,
with their sources, versions, interpretations, and gaps made explicit. Its scope
includes libraries that cannot be handled directly by Lynx. A proof of client
compliance under such a contract does not itself prove that the library's
implementation conforms to that contract.

The initial application is [MissingSig](https://github.com/zacky1972/missing_sig)
and its use of TypEr. SpecBound addresses the reusable contract and verification
framework; MissingSig retains its inference semantics, integration work, and
responsibility for satisfying its usage obligations.

The project is refining its specification. The repository currently contains
the initial Mix scaffold and research documents. Verification APIs, Lean
contracts, and proofs are not implemented. API examples in the research are
proposals for validation, not available functionality or observed results.

The module and its development record are complementary deliverables. The
record connects requirements, specifications, design decisions, usage validation,
implementation, verification evidence, and revisions. This positioning is
recorded in [decision 0001](docs/decision/0001-develop-an-open-source-module-and-its-public-development-process.md).

## Research

The notes are listed in the order carried into this project:

1. [Project background and scope](docs/research/project-background-and-scope.md).
2. [Prior work and research position](docs/research/prior-work-and-research-position.md).
3. [Specification proposal from the client developer's perspective](docs/research/client-perspective-specification-proposal.md).
4. [Undefined and unspecified behavior in API contracts](docs/research/undefined-and-unspecified-behavior-in-api-contracts.md).

See [AGENTS.md](AGENTS.md) for the development process and evidence policy.

## Documentation

Fetch the development dependency and generate the HTML documentation:

```sh
mix deps.get
mix docs
```

Open `doc/index.html`. To fail the build on documentation warnings, use
`mix docs --warnings-as-errors`.

Mathematics uses ExDoc's documented KaTeX integration, with `$...$` for inline
expressions and `$$...$$` for display expressions. Generated pages load pinned
KaTeX assets from a CDN; no separate Mix or npm package is needed.
