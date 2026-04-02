defmodule Elixir2 do
  @moduledoc """
  Documentation for `Elixir2`.
  """

  defmacro __using__(_opts) do
    quote do
      import Kernel, except: [def: 2, defp: 2]
      import unquote(__MODULE__), only: [def: 2, defp: 2, return: 0, return: 1]
    end
  end

  defmacro def(expr, body) do
    body = inject_return_catch(body)
    quote do: Kernel.def(unquote(expr), unquote(body))
  end

  defmacro defp(expr, body) do
    body = inject_return_catch(body)
    quote do: Kernel.defp(unquote(expr), unquote(body))
  end

  defp inject_return_catch(body) do
    {:try, _, [[do: _, catch: [return_clause, rethrow_clause]]]} =
      quote do
        try do
        catch
          {:elixir2_return, value} -> value
          value -> throw(value)
        end
      end

    user_catch = Keyword.get(body, :catch, [])
    body = Keyword.delete(body, :catch)

    catch_block =
      if user_catch == [],
        do: [return_clause, rethrow_clause],
        else: [return_clause | user_catch]

    body ++ [catch: catch_block]
  end

  defmacro return(value \\ nil) do
    quote do: throw({:elixir2_return, unquote(value)})
  end
end
