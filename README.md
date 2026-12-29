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

The project is refining its specification. A development stub of the proposed
API replays expected reports for the TypEr calling examples. Source analysis,
contract interpretation, Lean contracts, and proofs are not implemented.
Passing the prototype tests establishes agreement with the example responses,
not completed verification. API design and expected results remain material
for developer validation.

The module and its development record are complementary deliverables. The
record connects requirements, specifications, design decisions, usage validation,
implementation, verification evidence, and revisions. This positioning is
recorded in [decision 0001](docs/decision/0001-develop-an-open-source-module-and-its-public-development-process.md).

## Installation

For now, install SpecBound from GitHub. Use Elixir compatible with the project's
`~> 1.21-rc` requirement and a Git build with SHA-256 repository support. The
examples have been checked with Elixir 1.21.0-rc.0 and Erlang/OTP 29.2.1.

Add the dependency to your application's `mix.exs`:

```elixir
defp deps do
  [
    {:spec_bound, github: "zacky1972/spec_bound", branch: "main"}
  ]
end
```

The examples use `main`. The Usage example requires a revision containing
`SpecBound.check/2`; publish the stub changes to the selected branch first.
To use the development branch instead, change both `branch: "main"` above and
`--branch main` below to `dev`, and push that branch before fetching it.

This repository uses **SHA-256 Git object IDs**. Mix initializes Git dependencies
before fetching, which can create a SHA-1 checkout when that is Git's default.
Pre-clone this dependency so Git selects the remote repository's object format.
From your application's root, with no existing `deps/spec_bound` checkout, run:

```sh
git clone --branch main https://github.com/zacky1972/spec_bound.git deps/spec_bound
git -C deps/spec_bound rev-parse --show-object-format
mix deps.get
```

The format check should print `sha256`. This procedure applies the correct format
to this dependency without changing global Git settings or the format of other
Git dependencies. See the [Git environment-variable documentation](https://git-scm.com/docs/git)
and [Mix's Git dependency implementation](https://github.com/elixir-lang/elixir/blob/v1.21.0-rc.0/lib/mix/lib/mix/scm/git.ex).

If a previous attempt left a SHA-1 checkout and reported
`mismatched algorithms: client sha1; server sha256`, remove the generated
dependency checkout and its lock entry, then repeat the clone and fetch:

```sh
mix deps.clean spec_bound --unlock
git clone --branch main https://github.com/zacky1972/spec_bound.git deps/spec_bound
git -C deps/spec_bound rev-parse --show-object-format
mix deps.get
```

`mix deps.clean` removes fetched sources and build artifacts for this dependency.
Unlocking alone does not change an existing checkout's object format. Keep the
full commit ID that Mix writes to `mix.lock`, and commit that lockfile. To update
the dependency later, run `mix deps.update spec_bound`.

## Usage

The current `SpecBound.check/2` is a **development stub**. This example shows the
proposed interaction and its fixed response; it does not analyze the source,
interpret the contract, invoke TypEr, or perform verification.

After installing a revision containing the stub, start `iex -S mix` in your
application and enter:

```elixir
source = """
defmodule TypErClient do
  def run(plt_path, files) do
    :typer_core.run(%{
      mode: :show,
      plt: String.to_charlist(Path.expand(plt_path)),
      files: files
    })
  end
end
"""

contract = """
Target: :typer_core.run/1, Erlang/OTP 29.2.1.
Declared normal return: run(opts()) :: :ok.
The options map requires mode; :show is a declared mode.
The optional files field is a list of filenames; plt is a PLT filename.
These declarations do not establish filesystem facts or full client compliance.
"""

{:ok, report} =
  SpecBound.check(source,
    entrypoint: {TypErClient, :run, 2},
    target: {:typer_core, :run, 1},
    contract: contract
  )

report
# => %{
#      target: {:typer_core, :run, 1},
#      scope: :selected_external_call,
#      status: :incomplete,
#      issues: [
#        :environment_not_established,
#        :behavioral_contract_incomplete,
#        :source_model_connection_unestablished
#      ],
#      evidence: :development_stub,
#      verification: :not_performed
#    }
```

`source` is code as a string, not a file path; the example module is not loaded
or executed. `{:ok, report}` means a report was returned, not that compliance was
proved. The contract text illustrates the proposed input and is not a complete
formal contract. The stub only checks that the required options are present and
selects fixed reports from source fragments; it ignores the contract's contents
and does not resolve the entrypoint. The
[API and TypEr cases](docs/research/api-and-typer-input-output-cases.md)
describe the proposed assessments, their evidence boundaries, and the tests.

## Research

The notes are listed in the order carried into this project:

1. [Project background and scope](docs/research/project-background-and-scope.md).
2. [Prior work and research position](docs/research/prior-work-and-research-position.md).
3. [Specification proposal from the client developer's perspective](docs/research/client-perspective-specification-proposal.md).
4. [Undefined and unspecified behavior in API contracts](docs/research/undefined-and-unspecified-behavior-in-api-contracts.md).
5. [API proposal and TypEr input/output cases](docs/research/api-and-typer-input-output-cases.md).
6. [RubyLemma techniques for contract validation and verification](docs/research/rubylemma-techniques-for-contract-validation.md).
7. [Jev-assisted contract judgments](docs/research/jev-assisted-contract-judgments.md).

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

## License

Copyright 2027 University of Kitakyushu

Licensed under the [Apache License, Version 2.0](LICENSE.md).
