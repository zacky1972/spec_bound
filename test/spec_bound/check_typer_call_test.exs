# SPDX-FileCopyrightText: 2027 University of Kitakyushu
# SPDX-License-Identifier: Apache-2.0

defmodule SpecBound.CheckTypErCallTest do
  use ExUnit.Case, async: true

  # Proposed acceptance cases, not evidence of completed formal verification.
  # The fixture is source text; neither it nor TypEr is compiled or invoked.
  @source_path Path.expand("../fixtures/missing_sig/typer_probe.ex.txt", __DIR__)
  @contract_path Path.expand("../fixtures/missing_sig/typer_contract.md", __DIR__)
  @external_resource @source_path
  @external_resource @contract_path
  @source File.read!(@source_path)
  @contract File.read!(@contract_path)
  @target {:typer_core, :run, 1}
  @options [
    entrypoint: {MissingSig.Prototypes.TypErProbe, :run, 3},
    target: @target,
    contract: @contract
  ]

  test "T01: the original caller retains the gaps preventing full compliance" do
    assert {:ok, report} = SpecBound.check(@source, @options)

    assert report.status == :incomplete
    assert :environment_not_established in report.issues
    assert :behavioral_contract_incomplete in report.issues
    assert :source_model_connection_unestablished in report.issues
    assert_unverified_selected_call(report)
  end

  test "T02: an unknown mode differs from the declared mode alternatives" do
    source = change_once(@source, "mode: :show", "mode: :unknown_mode")
    assert {:ok, report} = SpecBound.check(source, @options)

    assert report.status == :declaration_mismatch
    assert {:argument, 1, :mode, :outside_declared_type} in report.issues
    assert_unverified_selected_call(report)
  end

  test "T03: the declared options map requires mode" do
    source = change_once(@source, "      mode: :show,\n", "")
    assert {:ok, report} = SpecBound.check(source, @options)

    assert report.status == :declaration_mismatch
    assert {:argument, 1, :mode, :missing_required_field} in report.issues
    assert_unverified_selected_call(report)
  end

  test "T04: an integer files value differs from the declared filename list" do
    source = change_once(@source, "files: files", "files: 42")
    assert {:ok, report} = SpecBound.check(source, @options)

    assert report.status == :declaration_mismatch
    assert {:argument, 1, :files, :outside_declared_type} in report.issues
    assert_unverified_selected_call(report)
  end

  test "T05: a tuple expectation differs from the declared normal return" do
    source =
      change_once(
        @source,
        "    :typer_core.run(%{",
        "    {:ok, _types} = :typer_core.run(%{"
      )

    assert {:ok, report} = SpecBound.check(source, @options)

    assert report.status == :declaration_mismatch
    assert {:normal_return, :pattern_mismatch} in report.issues
    assert_unverified_selected_call(report)
  end

  test "T06: an empty files list leaves the useful target scope unresolved" do
    source = change_once(@source, "files: files", "files: []")
    assert {:ok, report} = SpecBound.check(source, @options)

    assert report.status == :incomplete
    assert :empty_target_scope_unresolved in report.issues
    refute {:argument, 1, :files, :outside_declared_type} in report.issues
    assert_unverified_selected_call(report)
  end

  test "T07: a PLT filename does not establish environmental facts" do
    source =
      change_once(
        @source,
        "plt: String.to_charlist(Path.expand(plt_path))",
        "plt: ~c\"/unestablished/base.plt\""
      )

    assert {:ok, report} = SpecBound.check(source, @options)

    assert report.status == :incomplete
    assert :environment_not_established in report.issues
    refute :file_not_found in report.issues
    assert_unverified_selected_call(report)
  end

  test "T08: malformed API requests are distinct from contract assessments" do
    for options <- [
          Keyword.delete(@options, :entrypoint),
          Keyword.delete(@options, :target),
          Keyword.delete(@options, :contract)
        ] do
      assert {:error, :invalid_request} = SpecBound.check(@source, options)
    end

    assert {:error, :invalid_request} = SpecBound.check(42, @options)
    assert {:error, :invalid_request} = SpecBound.check(@source, %{})
  end

  defp assert_unverified_selected_call(report) do
    assert report.target == @target
    assert report.scope == :selected_external_call
    assert report.evidence == :development_stub
    assert report.verification == :not_performed
  end

  defp change_once(source, original, replacement) do
    assert length(String.split(source, original)) == 2,
           "the expected call fragment must occur exactly once in the fixture"

    String.replace(source, original, replacement, global: false)
  end
end
