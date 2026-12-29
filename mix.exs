# SPDX-FileCopyrightText: 2027 University of Kitakyushu
# SPDX-License-Identifier: Apache-2.0

defmodule SpecBound.MixProject do
  use Mix.Project

  def project do
    [
      app: :spec_bound,
      version: "0.1.0",
      elixir: "~> 1.21-rc",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      name: "SpecBound",
      source_url: "https://github.com/zacky1972/spec_bound",
      package: [licenses: ["Apache-2.0"]],
      docs: docs()
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger]
    ]
  end

  defp deps do
    [
      {:ex_doc, "~> 0.40", only: :dev, runtime: false}
    ]
  end

  defp docs do
    [
      main: "readme",
      extras: documentation_extras(),
      groups_for_extras: [
        Overview: ["README.md", "AGENTS.md", "LICENSE.md"],
        "Design Decisions": ~r"^docs/decision/",
        Research: ~r"^docs/research/",
        Issues: ~r"^docs/issues/"
      ],
      formatters: ["html"],
      before_closing_head_tag: %{html: katex_html()}
    ]
  end

  defp documentation_extras do
    # Register research notes here in creation order when they are added.
    research_order = [
      "docs/research/project-background-and-scope.md",
      "docs/research/prior-work-and-research-position.md",
      "docs/research/client-perspective-specification-proposal.md",
      "docs/research/undefined-and-unspecified-behavior-in-api-contracts.md",
      "docs/research/api-and-typer-input-output-cases.md",
      "docs/research/rubylemma-techniques-for-contract-validation.md",
      "docs/research/jev-assisted-contract-judgments.md"
    ]

    paths =
      [
        Path.wildcard("docs/decision/[0-9]*.md"),
        research_order,
        Path.wildcard("docs/issues/[0-9]*.md"),
        Path.wildcard("docs/**/*.md")
      ]
      |> List.flatten()
      |> Enum.filter(&File.regular?/1)
      |> Enum.uniq()

    ["README.md", "AGENTS.md", "LICENSE.md" | Enum.map(paths, &documentation_extra/1)]
  end

  defp documentation_extra(path) do
    with [_, number] <- Regex.run(~r/^(\d+)-.+\.md$/, Path.basename(path)),
         [_, title] <- Regex.run(~r/^#\s+(.+)$/m, File.read!(path)) do
      {path, title: "#{number}. #{String.trim(title)}"}
    else
      _ -> path
    end
  end

  # Use ExDoc's documented HTML hook and exdoc:loaded event for KaTeX.
  defp katex_html do
    ~S"""
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/katex@0.19.2/dist/katex.min.css" integrity="sha384-pHXqrv3W6LFGpC4ffQEL90CJmTBI3rdcCWFOTfFiHrD3lMEY5zC3v4hYBhS2YGIi" crossorigin="anonymous">
    <script defer src="https://cdn.jsdelivr.net/npm/katex@0.19.2/dist/katex.min.js" integrity="sha384-e3vlPAvhDRdkx+oYeJja1PD+npQ2/+zdMck4nH0/fqHOCK2iDt9S3/RYjeuZwKFJ" crossorigin="anonymous"></script>
    <script defer src="https://cdn.jsdelivr.net/npm/katex@0.19.2/dist/contrib/auto-render.min.js" integrity="sha384-bjyGPfbij8/NDKJhSGZNP/khQVgtHUE5exjm4Ydllo42FwIgYsdLO2lXGmRBf5Mz" crossorigin="anonymous"></script>
    <script>
      window.addEventListener("exdoc:loaded", () => {
        renderMathInElement(document.body, {
          delimiters: [
            {left: "$$", right: "$$", display: true},
            {left: "$", right: "$", display: false}
          ],
          ignoredClasses: ["katex"]
        });
      });
    </script>
    """
  end
end
