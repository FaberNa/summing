# Summing

## Install Erlang and Elixir with asdf

asdf installs the Erlang and Elixir versions listed in the project's `.tool-versions` file. Elixir runs on Erlang.

### 1. Install asdf

On macOS, install asdf and the Erlang build dependencies with [Homebrew](https://brew.sh/).

```sh
brew install asdf autoconf openssl@3
```

If you need Apple's command line tools, install them with `xcode-select --install`.

Add this line to `~/.zshrc`, then reopen your terminal.

```sh
export PATH="${ASDF_DATA_DIR:-$HOME/.asdf}/shims:$PATH"
```

On Linux, follow the [asdf setup guide](https://asdf-vm.com/guide/getting-started) and install the [Erlang dependencies for your distribution](https://github.com/asdf-vm/asdf-erlang#before-asdf-install).

### 2. Install Erlang and Elixir

In your terminal, go to the project folder. Add each plugin once.

```sh
asdf plugin add erlang https://github.com/asdf-vm/asdf-erlang.git
asdf plugin add elixir https://github.com/asdf-vm/asdf-elixir.git
```

On macOS, tell the Erlang build where to find OpenSSL.

```sh
export KERL_CONFIGURE_OPTIONS="--without-javac --without-wx --with-ssl=$(brew --prefix openssl@3)"
```

Install the versions listed in `.tool-versions`. Building Erlang can take a few minutes.

```sh
asdf install
```

### 3. Verify the installation

```sh
elixir --version
mix --version
```

You should see Erlang/OTP 27 and Elixir 1.18.4.

## Basic commands

Run these commands from the project folder, where `mix.exs` is located.

| Command | What it does |
| --- | --- |
| `mix compile` | Compiles the project. |
| `mix test` | Runs the ExUnit tests. |
| `mix format` | Formats the Elixir source and tests. |
| `mix format --check-formatted` | Checks formatting without editing files. |
| `iex -S mix` | Opens an interactive Elixir shell with the project loaded. |

Try a multiplication in the interactive shell.

```elixir
iex> DigitMath.multiply({1, 5}, {2})
{3, 0}
```

## How column addition works

`DigitMath.add/2` represents non-negative integers as tuples of decimal digits, with the most significant digit first. Tuples can have any number of digits. Use `{1, 5, 9}` for 159 and `{0}` for zero. The function accepts leading zeros in its inputs and removes them from the result.

### Read the digits from right to left

To add 159 and 168, the function converts `{1, 5, 9}` and `{1, 6, 8}` to lists and reverses them. The lists `[9, 5, 1]` and `[8, 6, 1]` now start at the units column.

The patterns `[a | left]` and `[b | right]` take the first digit from each list and bind the remaining digits to `left` and `right`. In the units column, `a` is `9` and `left` is `[5, 1]), while `b` is `8` and `right` is `[6, 1]`. If one list runs out first, its missing digits are treated as zero.

### Add one column at a time

Each `+` takes two single digits. First, add `a + b`. Then use `rem(pair_sum, 10)` to keep the units digit before adding the incoming carry. If either sum reaches 10, pass a carry of 1 to the next column.

| Column | First sum | Add the incoming carry | Digit | Outgoing carry |
| --- | --- | --- | --- | --- |
| Units | `9 + 8 = 17` | `7 + 0 = 7` | 7 | 1 |
| Tens | `5 + 6 = 11` | `1 + 1 = 2` | 2 | 1 |
| Hundreds | `1 + 1 = 2` | `2 + 1 = 3` | 3 | 0 |

The second sum can also produce a carry. For example, in the tens column of `91 + 9`, `9 + 0` gives `9`, and adding the incoming carry gives `10`. The function writes `0` and carries `1` into the hundreds column.

### Build the result as the recursive calls return

```elixir
[rem(column_sum, 10) | add_digits(left, right, next_carry)]
```

Here, `|` puts the current digit in front of the list returned by the recursive call. Once both input lists are empty, the function returns `[]` if the carry is zero or `[1]` if a carry remains. For `159 + 168`, the calls return in this order:

```text
Hundreds  [3 | []]     → [3]
Tens      [2 | [3]]    → [2, 3]
Units     [7 | [2, 3]] → [7, 2, 3]
```

Finally, the function reverses the list, removes any leading zeros, and returns the tuple `{3, 2, 7}`. A zero sum returns `{0}`.

## How multiplication works

`DigitMath.multiply/2` uses the same column addition to build a partial product for each digit of the multiplier, starting with the units digit. For `15 × 102`, the multiplier digits are processed in the order `[2, 0, 1]`.

The first argument to `repeat_add/3` is the number of additions left. For the units digit `2`, the call `repeat_add(2, [5, 1], [])` starts with an empty partial product representing zero. The list `[5, 1]` represents 15 in units-first order.

1. With a count of `2`, add 15 to zero and pass the partial product `[5, 1]` to the next call.
2. With a count of `1`, add 15 again and pass `[0, 3]`, which represents 30.
3. With a count of `0`, return `[0, 3]`.

Each digit is between 0 and 9, so building its partial product takes at most nine additions. After each digit, `multiply_digits/4` advances one decimal place. The tens digit `0` contributes nothing to the total, but still advances the position. The hundreds digit `1` produces 15, and prepending two zeros to its units-first list gives `[0, 0, 5, 1]`, which represents 1500.

The same column addition combines 30 and 1500. The function returns the canonical tuple `{1, 5, 3, 0}`.

## Time and space complexity

Let `m` be the number of digits in the first operand and `n` the number in the second, including any leading zeros.

- **Worst-case time — `O(mn + n²)`.** Each multiplier digit takes at most nine column additions to build its partial product, for a total of `O(mn)`. At position `i`, combining the shifted partial product with the running total can scan `O(m + i)` digits, including the shift. Summed over all positions, this costs `O(mn + n²)`.
- **Worst-case auxiliary space — `O(m + n)`.** The function keeps the operand lists, the current partial product, and the running total. The recursive column addition can also use up to `O(m + n)` stack space.

### Production enhancement

Multiplication is commutative, so a future improvement could always use the shorter operand as the multiplier. For example, given operands of 100 and 2 digits, the function would process at most two partial products regardless of argument order.

Using the shorter operand as the multiplier bounds the cost from scanning shifted positions by `O(min(m, n)²)`, which is at most `O(mn)`. The resulting worst-case time is `O(mn)`, with `O(m + n)` auxiliary space.
