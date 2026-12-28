defmodule SpecBoundTest do
  use ExUnit.Case
  doctest SpecBound

  test "greets the world" do
    assert SpecBound.hello() == :world
  end
end
