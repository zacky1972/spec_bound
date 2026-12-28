# TypEr Contract Evidence for the Calling Example

Target: `{:typer_core, :run, 1}`.

Version reviewed: Erlang/OTP 29.2.1, Dialyzer 6.1.

These are reviewed declarations and documentary limitations for API examples.
This text is input data, not an executable contract, a Lean model, or a proof.

## Declarations

```text
run(opts()) :: :ok

mode() :: :show | :show_exported | :annotate | :annotate_in_place | :annotate_inc_files

opts() :: %{
  :mode => mode(),
  optional(:show_succ) => boolean(),
  optional(:no_spec) => boolean(),
  optional(:edoc) => boolean(),
  optional(:plt) => :file.filename(),
  optional(:trusted) => files(),
  optional(:files) => files(),
  optional(:files_r) => files(),
  optional(:macros) => [{atom(), term()}],
  optional(:includes) => files(),
  optional(:io) => io()
}

files() :: [:file.filename()]
io() :: %{debug: printer(_), info: printer(_), warn: printer(_), abort: printer(no_return())}
printer(return) :: (:io.format(), [term()] -> return)
```

`files`, `io`, and `printer` are local type dependencies in the reviewed module,
not additional exported remote-type APIs. Remote type names remain explicit;
this fixture does not replace every Erlang filename with an Elixir string.

## Interpretation and Limits

- The current caller supplies `:show`, a PLT filename, and generated source filenames.
- The declared normal-return value is `:ok`, not a tuple containing inferred types.
- Filename declarations do not establish file existence, readability, or PLT validity.
- A list type does not by itself require a nonempty list of files.
- CLI documentation describes printed results. Its complete correspondence to
  API options, callbacks, exact output grammar, and failures remains unresolved.
- No declaration here establishes termination, complete analysis, or compliance
  of the actual client with the full external API contract.

## Sources

- MissingSig's declared-typespec retrieval, preserved at commit
  `2b2e2ad8c8cc10caf8ed106e39b60e42ec2b65e5536a641207e0549271f0ee23`:
  https://github.com/zacky1972/missing_sig/blob/2b2e2ad8c8cc10caf8ed106e39b60e42ec2b65e5536a641207e0549271f0ee23/docs/research/typer-api-typespec-retrieval.md
- Pinned OTP declarations:
  https://github.com/erlang/otp/blob/6c3c93a67d57d665c2fe204fcf587cb22eaf328f/lib/dialyzer/src/typer_core.erl
- Documentation-based interpretation:
  https://github.com/zacky1972/missing_sig/blob/2b2e2ad8c8cc10caf8ed106e39b60e42ec2b65e5536a641207e0549271f0ee23/docs/research/documentation-based-typer-contract.md
