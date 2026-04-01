defmodule Elixir2 do
  @moduledoc """
  Documentation for `Elixir2`.
  """

  defmacro __using__(_opts) do
    quote do
      import Kernel, except: [def: 2]
      import unquote(__MODULE__), only: [def: 2, return: 0, return: 1]
    end
  end

  defmacro def(expr, body) do
    {:try, [], [[do: _, catch: catch_block]]} =
      quote do
        try do
        catch
          {:elixir2_return, value} -> value
          value -> throw(value)
        end
      end

    body = body ++ [catch: catch_block]

    quote do
      Kernel.def(unquote(expr), unquote(body))
    end
  end

  defmacro return(value \\ nil) do
    quote do: throw({:elixir2_return, unquote(value)})
  end
end
