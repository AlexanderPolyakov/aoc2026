read_lines = fn fname -> File.read!(fname) |> String.split("\n") |> Enum.drop(-1) end

build_freq_list = fn lines ->
  lines |> Enum.map(fn s -> String.to_integer(s) end)
        |> Enum.frequencies()
        |> Map.to_list()
end

s01 = fn fname ->
  map = read_lines.(fname) |> build_freq_list.()
  map = Enum.sort_by(map, fn {_, v} -> v end, :desc)
  Enum.slice(map, 0..2) |> Enum.map(fn {k, _} -> k end) |> Enum.reduce(fn x, acc -> x * acc end)
end

s02 = fn fname ->
  map = read_lines.(fname) |> build_freq_list.()
  map = Enum.sort_by(map, fn {_, v} -> v end)
  Enum.slice(map, 0..2) |> Enum.map(fn {k, _} -> k end) |> Enum.reduce(fn x, acc -> x * acc end)
end

System.argv() |> Enum.each(fn arg -> IO.puts("s01(#{arg}) = #{s01.(arg)}") end)
System.argv() |> Enum.each(fn arg -> IO.puts("s02(#{arg}) = #{s02.(arg)}") end)
