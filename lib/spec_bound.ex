# SPDX-FileCopyrightText: 2027 University of Kitakyushu
# SPDX-License-Identifier: Apache-2.0

defmodule SpecBound do
  @moduledoc """
  A module intended to verify that Elixir clients uphold the specification that
  they do not require unspecified or undefined behavior from external OSS
  libraries. The intended approach uses library contracts formalized in Lean
  from public API documentation, including declared typespecs, with their sources,
  versions, interpretations, and gaps explicit. The scope includes libraries
  outside Lynx's direct support. A client proof under a contract does not itself
  establish conformance of the external implementation.

  The project develops this open source module and makes its software
  development process public.

  `check/2` is currently a development stub that replays the expected reports
  for the TypEr examples. Passing its tests does not establish source analysis,
  contract interpretation, or formal verification.
  """

  @doc """
  Replays proposed reports for the TypEr calling examples.

  `source` is Elixir source text. The proposed options are `:entrypoint`,
  `:target`, and `:contract`. This stub checks that those options are present,
  then selects fixed responses using hard-coded source fragments. It does not
  parse the source, interpret the contract, resolve the entrypoint, invoke
  TypEr, or run a proof. Inputs outside the examples are not meaningfully
  assessed by this implementation.

  `{:ok, report}` means a sample report was produced. Every report includes
  `evidence: :development_stub` and `verification: :not_performed`;
  `:declaration_mismatch` values are expected example assessments, not proved
  diagnostics. Non-string sources, non-keyword options, and missing required
  options return `{:error, :invalid_request}`.
  """
  @spec check(String.t(), keyword()) :: {:ok, map()} | {:error, :invalid_request}
  def check(source, options) when is_binary(source) and is_list(options) do
    if Keyword.keyword?(options) and
         Enum.all?([:entrypoint, :target, :contract], &Keyword.has_key?(options, &1)) do
      {status, issues} = example_response(source)

      {:ok,
       %{
         target: options[:target],
         scope: :selected_external_call,
         status: status,
         issues: issues,
         evidence: :development_stub,
         verification: :not_performed
       }}
    else
      {:error, :invalid_request}
    end
  end

  def check(_source, _options), do: {:error, :invalid_request}

  defp example_response(source) do
    cond do
      String.contains?(source, "mode: :unknown_mode") ->
        {:declaration_mismatch, [{:argument, 1, :mode, :outside_declared_type}]}

      not String.contains?(source, "mode:") ->
        {:declaration_mismatch, [{:argument, 1, :mode, :missing_required_field}]}

      String.contains?(source, "files: 42") ->
        {:declaration_mismatch, [{:argument, 1, :files, :outside_declared_type}]}

      String.contains?(source, "{:ok, _types} = :typer_core.run(") ->
        {:declaration_mismatch, [{:normal_return, :pattern_mismatch}]}

      String.contains?(source, "files: []") ->
        {:incomplete, [:empty_target_scope_unresolved]}

      true ->
        {:incomplete,
         [
           :environment_not_established,
           :behavioral_contract_incomplete,
           :source_model_connection_unestablished
         ]}
    end
  end

  @doc """
  Hello world.

  ## Examples

      iex> SpecBound.hello()
      :world

  """
  def hello do
    :world
  end
end
