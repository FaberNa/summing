defmodule DigitMath do
  @moduledoc """
  Decimal arithmetic on non-negative integers represented as tuples of digits.

  Addition works from right to left, one digit at a time, passing the carry to the next column.
  Multiplication adds the first number repeatedly for each digit of the second, then shifts and sums the partial results.
  """

  @doc """
  Adds two tuples of decimal digits, most significant digit first.

  Returns a canonical tuple, with `{0}` representing zero.
  """
  def add(left, right) do
    left = reversed_digits(left)
    right = reversed_digits(right)

    left |> add_digits(right, 0) |> canonical_tuple()
  end

  defp add_digits([], [], 0), do: []
  defp add_digits([], [], 1), do: [1]
  defp add_digits([], [_ | _] = right, carry), do: add_digits([0], right, carry)
  defp add_digits([_ | _] = left, [], carry), do: add_digits(left, [0], carry)

  defp add_digits([a | left], [b | right], carry) do
    pair_sum = a + b
    column_sum = rem(pair_sum, 10) + carry
    next_carry = if pair_sum >= 10 or column_sum >= 10, do: 1, else: 0

    [rem(column_sum, 10) | add_digits(left, right, next_carry)]
  end

  @doc """
  Multiplies two non-negative integers represented as tuples of decimal digits.

  Digits are ordered most significant first. Leading zeros are accepted in
  either operand, and the result is canonical, with `{0}` representing zero.
  """
  def multiply(left, right) do
    multiplicand = reversed_digits(left)

    right
    |> reversed_digits()
    |> multiply_digits(multiplicand, [], [])
    |> canonical_tuple()
  end

  defp multiply_digits([], _multiplicand, _place_zeros, total), do: total

  defp multiply_digits([0 | digits], multiplicand, place_zeros, total) do
    multiply_digits(digits, multiplicand, [0 | place_zeros], total)
  end

  defp multiply_digits([digit | digits], multiplicand, place_zeros, total) do
    partial = repeat_add(digit, multiplicand, [])
    total = add_digits(total, place_zeros ++ partial, 0)
    multiply_digits(digits, multiplicand, [0 | place_zeros], total)
  end

  defp repeat_add(0, _digits, partial), do: partial

  defp repeat_add(count, digits, partial) do
    repeat_add(count - 1, digits, add_digits(partial, digits, 0))
  end

  @doc """
  Returns the factorial of a non-negative integer as a canonical tuple of digits.

  Each factor is converted to a digit tuple and applied with `multiply/2`.
  """
  def factorial(n) when n in [0, 1], do: {1}

  def factorial(n) when is_integer(n) and n >= 2 do
    Enum.reduce(2..n, {1}, fn factor, product ->
      factor_digits = factor |> Integer.digits() |> List.to_tuple()
      multiply(product, factor_digits)
    end)
  end

  defp reversed_digits(tuple), do: tuple |> Tuple.to_list() |> Enum.reverse()

  defp canonical_tuple(reversed) do
    case reversed |> Enum.reverse() |> Enum.drop_while(&(&1 == 0)) do
      [] -> {0}
      digits -> List.to_tuple(digits)
    end
  end
end
