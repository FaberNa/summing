defmodule DigitMathTest do
  use ExUnit.Case, async: true

  test "propagates a carry when adding the incoming carry reaches ten" do
    assert DigitMath.add({9, 1}, {9}) == {1, 0, 0}
  end

  test "multiplies 15 by 2" do
    assert DigitMath.multiply({1, 5}, {2}) == {3, 0}
  end

  test "returns canonical zero for a zero operand" do
    assert DigitMath.multiply({0, 0}, {1, 5}) == {0}
    assert DigitMath.multiply({1, 5}, {0, 0}) == {0}
  end

  test "accepts leading zeros on both operands" do
    assert DigitMath.multiply({0, 0, 1, 5}, {0, 2}) == {3, 0}
  end

  test "propagates consecutive carries" do
    assert DigitMath.multiply({9, 9, 9}, {9}) == {8, 9, 9, 1}
    assert DigitMath.multiply({9, 1}, {1, 1}) == {1, 0, 0, 1}
  end

  test "adds shifted partial products for multi-digit operands" do
    assert DigitMath.multiply({1, 2, 3}, {4, 5, 6}) == {5, 6, 0, 8, 8}
    assert DigitMath.multiply({1, 5}, {1, 0, 2}) == {1, 5, 3, 0}
  end
end
