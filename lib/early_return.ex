defmodule EarlyReturn do
  @moduledoc """
  Early return support for Elixir functions.

  `use EarlyReturn` in a module to enable the `return` macro inside `def` and `defp` functions.

      defmodule MyModule do
        use EarlyReturn

        def find_first(list, target) do
          Enum.each(list, fn item ->
            if item == target, do: return item
          end)

          nil
        end
      end

  ## How it works

  `use EarlyReturn` replaces `Kernel.def/2` and `Kernel.defp/2` with versions that
  wrap function bodies in a `catch` block. The `return` macro expands to a `throw`,
  which is caught by the wrapping `catch` and returned as the function's result.

  User-defined `catch` and `rescue` blocks on the function are preserved.

  ## Caveats

  - **`return` inside anonymous functions performs a non-local return.** A `return`
    inside a `fn` will return from the enclosing `def`, not from the `fn` itself.
    This is similar to Ruby's `return` inside blocks.

  - **`return` inside spawned processes will crash the process.** Since `throw` does
    not cross process boundaries, using `return` inside `spawn`, `Task.async`, etc.
    will result in a `{:nocatch, {:early_return, value}}` error in the child process.

  - **`return` inside a user-defined `try/catch` may be intercepted.** If you write
    your own `try/catch` inside the function body with a catch-all clause, it will
    catch the `return` throw before it reaches the function-level handler.

  ## Formatter

  To keep parentheses on `return` calls, add `:early_return` to your formatter's
  `:import_deps`:

      # .formatter.exs
      [
        import_deps: [:early_return]
      ]
  """

  defmacro __using__(_opts) do
    quote do
      import Kernel, except: [def: 2, defp: 2]
      import unquote(__MODULE__), only: [def: 2, defp: 2, return: 0, return: 1]
    end
  end

  @doc """
  Defines a public function with early return support.

  Behaves identically to `Kernel.def/2`, but enables the `return` macro within the
  function body. User-defined `catch` and `rescue` blocks are preserved.
  """
  defmacro def(expr, body) do
    body = inject_return_catch(body)
    quote do: Kernel.def(unquote(expr), unquote(body))
  end

  @doc """
  Defines a private function with early return support.

  Behaves identically to `Kernel.defp/2`, but enables the `return` macro within the
  function body. User-defined `catch` and `rescue` blocks are preserved.
  """
  defmacro defp(expr, body) do
    body = inject_return_catch(body)
    quote do: Kernel.defp(unquote(expr), unquote(body))
  end

  @doc """
  Returns a value from the enclosing function early.

  `return` with no arguments returns `nil`. `return value` returns `value`.

      def example(x) do
        if x > 10, do: return :big
        :small
      end

  See the module documentation for caveats around anonymous functions,
  spawned processes, and user-defined `try/catch` blocks.
  """
  defmacro return(value \\ nil) do
    quote do: throw({:early_return, unquote(value)})
  end

  defp inject_return_catch(body) do
    {:try, _, [[do: _, catch: [return_clause, rethrow_clause]]]} =
      quote do
        try do
        catch
          {:early_return, value} -> value
          value -> throw(value)
        end
      end

    catch_block =
      case Keyword.get(body, :catch, []) do
        [] -> [return_clause, rethrow_clause]
        user_catch -> [return_clause | user_catch]
      end

    Keyword.delete(body, :catch) ++ [catch: catch_block]
  end
end
