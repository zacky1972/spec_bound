# SPDX-FileCopyrightText: 2027 University of Kitakyushu
# SPDX-License-Identifier: Apache-2.0

defmodule MissingSig.Prototypes.TypErProbe do
  @moduledoc """
  A development prototype that prints TypEr's results for an Elixir source file.

  Compiles the supplied file for Erlang debug forms, writes those forms as
  Erlang source, and invokes TypEr with the supplied PLT. It preserves existing
  specifications and does not explicitly call an input entrypoint or run tests.

  Compilation can execute module-body code and macros. Use reviewed inputs;
  this is not a parser for untrusted code or a certified inference component.
  """

  @spec run(Path.t(), Path.t(), Path.t()) :: :ok
  def run(source_path, plt_path, output_directory) do
    File.mkdir_p!(output_directory)

    files =
      for {module, beam} <- Code.compile_file(Path.expand(source_path)) do
        {:ok, {^module, [abstract_code: {:raw_abstract_v1, forms}]}} =
          :beam_lib.chunks(beam, [:abstract_code])

        content =
          forms
          |> :erl_syntax.form_list()
          |> :erl_prettypr.format()
          |> :unicode.characters_to_binary()

        file = Path.join(output_directory, "#{module}.erl")
        File.write!(file, content <> "\n")
        String.to_charlist(Path.expand(file))
      end

    :typer_core.run(%{
      mode: :show,
      plt: String.to_charlist(Path.expand(plt_path)),
      files: files
    })
  end
end
