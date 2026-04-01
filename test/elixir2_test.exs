defmodule Elixir2Test do
  use ExUnit.Case
  use Elixir2

  doctest Elixir2

  def something() do
    return("hello")
  end

  test "returns early" do
    assert "hello" = something()
  end
end
