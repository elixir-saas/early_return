defmodule EarlyReturnTest do
  use ExUnit.Case
  use EarlyReturn

  doctest EarlyReturn

  test "version in README matches mix.exs" do
    mix_version = EarlyReturn.MixProject.project()[:version]
    readme_content = File.read!("README.md")

    version_regex = ~r/\{:early_return, "~> ([^"]+)"/

    assert [_, readme_version] = Regex.run(version_regex, readme_content),
           "Could not find version in README.md installation section"

    assert readme_version == mix_version,
           "Version mismatch: mix.exs has '#{mix_version}' but README has '#{readme_version}'"
  end

  test "returns early" do
    assert add(1, 2) == 3
  end

  test "returns nil" do
    assert return_if_true(true) == nil
  end

  test "bypasses return in if" do
    assert return_if_true(false) == "value was not true"
  end

  test "return in a loop returns from the function" do
    assert first_even([1, 3, 4, 6]) == 4
  end

  test "regular throw still works" do
    assert catch_throw(do_throw()) == :not_a_return
  end

  test "raise still works" do
    assert_raise RuntimeError, "boom", fn -> do_raise() end
  end

  test "function without return works normally" do
    assert no_return() == :ok
  end

  test "return with complex value" do
    assert return_map() == %{key: "value"}
  end

  test "user-defined catch block works" do
    assert with_user_catch(:hello) == {:caught, :hello}
  end

  test "return still works with user-defined catch" do
    assert with_user_catch(:early_return) == :early
  end

  test "user-defined rescue block works" do
    assert with_user_rescue("boom") == {:rescued, "boom"}
  end

  test "return still works with user-defined rescue" do
    assert with_user_rescue(nil) == :early
  end

  test "return works in defp" do
    assert private_return(42) == 42
  end

  ## Helpers

  def add(a, b) do
    return a + b

    raise "never"
  end

  def return_if_true(value) do
    if value do
      return()
    end

    "value was not true"
  end

  def first_even(list) do
    Enum.each(list, fn x ->
      if rem(x, 2) == 0, do: return(x)
    end)

    nil
  end

  def do_throw do
    throw(:not_a_return)
  end

  def do_raise do
    raise "boom"
  end

  def no_return do
    :ok
  end

  def return_map do
    return %{key: "value"}
    :unreachable
  end

  def with_user_catch(val) do
    if val == :early_return, do: return(:early)
    throw(val)
  catch
    x -> {:caught, x}
  end

  def with_user_rescue(val) do
    if val == nil, do: return(:early)
    raise RuntimeError, val
  rescue
    e in RuntimeError -> {:rescued, e.message}
  end

  defp private_return(val) do
    return val
    :unreachable
  end
end
