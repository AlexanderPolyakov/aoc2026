pattern = ~c"roygbv"
len = length(pattern)
pmap = Enum.with_index(pattern) |> Map.new()
instr = fn fname -> File.read!(fname) |> String.to_charlist() |> Enum.drop(-1) end

s01 = fn fname ->
  instr.(fname) |> Enum.reduce(0, &(if rem(&2, len) == pmap[&1], do: &2 + len, else: &2 + rem(pmap[&1] + len - rem(&2, len), len)))
end

s02 = fn fname ->
  freq = instr.(fname) |> Enum.frequencies()
  order = Enum.drop(pattern, 1) |> Enum.reverse()
  full_moves = freq |> Enum.reduce(0, fn {x, n}, acc -> if x == ?r, do: acc + n * len, else: acc + (n - 1) * len end)
  transitions = order |> Enum.reduce({0, ?r}, fn x, {v, prev} -> if Map.has_key?(freq, x), do: {v + rem(pmap[x] + len - pmap[prev], len), x}, else: {v, prev} end)
  full_moves + elem(transitions, 0)
end

System.argv() |> Enum.each(fn arg -> IO.puts("s01(#{arg}) = #{s01.(arg)}") end)
System.argv() |> Enum.each(fn arg -> IO.puts("s02(#{arg}) = #{s02.(arg)}") end)
