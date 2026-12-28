# SPDX-FileCopyrightText: 2027 University of Kitakyushu
# SPDX-License-Identifier: Apache-2.0

defmodule SpecBoundTest do
  use ExUnit.Case
  doctest SpecBound

  test "greets the world" do
    assert SpecBound.hello() == :world
  end
end
