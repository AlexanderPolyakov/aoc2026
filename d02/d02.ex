s01 = fn fname ->
  pattern = ~c"roygbv"
  len = length(pattern)
  pmap = Enum.with_index(pattern) |> Map.new()
  File.read!(fname)
    |> String.to_charlist()
    |> Enum.drop(-1)
    |> Enum.reduce(0, fn x, acc -> if Integer.mod(acc, len) == pmap[x], do: acc + len, else: acc + Integer.mod(pmap[x] + len - Integer.mod(acc, len), len) end)
end

s02 = fn fname ->
  pattern = ~c"roygbv"
  len = length(pattern)
  pmap = Enum.with_index(pattern) |> Map.new()
  freq = File.read!(fname)
    |> String.to_charlist()
    |> Enum.drop(-1)
    |> Enum.frequencies()
  order = Enum.drop(pattern, 1) |> Enum.reverse()
  full_moves = freq |> Enum.reduce(0, fn {x, n}, acc -> if x == ?r, do: acc + n * len, else: acc + (n - 1) * len end)
  transitions = order |> Enum.reduce({0, ?r}, fn x, {v, prev} -> if Map.has_key?(freq, x), do: {v + Integer.mod(pmap[x] + len - pmap[prev], len), x}, else: {v, prev} end)
  full_moves + elem(transitions, 0)
end

System.argv() |> Enum.each(fn arg -> IO.puts("s01(#{arg}) = #{s01.(arg)}") end)
System.argv() |> Enum.each(fn arg -> IO.puts("s02(#{arg}) = #{s02.(arg)}") end)
