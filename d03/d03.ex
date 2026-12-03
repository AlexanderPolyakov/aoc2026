read_lines = fn fname -> File.read!(fname) |> String.split("\n") |> Enum.drop(-1) end

defmodule CountSquares do
  def count(x, y, offs, grid, len) when x + offs < len and y + offs < len do
    case Map.has_key?(grid, {x+offs, y+offs}) and Map.has_key?(grid, {x+offs, y}) and Map.has_key?(grid, {x, y+offs}) do
      true -> 1 + count(x, y, offs+1, grid, len)
      false -> count(x, y, offs+1, grid, len)
    end
  end
  def count(_x, _y, _offs, _grid, _len), do: 0
end

defmodule CountRotSquares do
  def count(x, y, dist, grid, len) when x + dist < len and y + dist < len do
    is_in = fn map, key -> Map.has_key?(map, key) end
    check = fn offs -> if is_in.(grid, {x+dist, y+offs}) and is_in.(grid, {x-offs, y+dist}) and is_in.(grid, {x+dist-offs, y+offs+dist}), do: 1, else: 0 end
    (Enum.map((-dist+1)..dist, fn offs -> check.(offs) end) |> Enum.sum()) + count(x, y, dist + 1, grid, len)
  end
  def count(_x, _y, _dist, _grid, _len), do: 0
end

read_gridmap = fn fname ->
  grid = read_lines.(fname) |> Enum.map(fn line -> String.to_charlist(line) end)
  len = length(grid)
  gridmap = Enum.with_index(grid)
            |> Enum.map(fn {row, y} -> Enum.with_index(row)
                                       |> Enum.filter(fn {v, _x} -> v == ?# end)
                                       |> Enum.map(fn {_v, x} -> {x, y} end) end)
            |> Enum.concat()
            |> Map.from_keys(true)
  {gridmap, len}
end

s01 = fn fname ->
  {gridmap, len} = read_gridmap.(fname)
  gridmap |> Enum.map(fn {{x, y}, _v} -> CountSquares.count(x, y, 1, gridmap, len) end) |> Enum.sum()
end

s02 = fn fname ->
  {gridmap, len} = read_gridmap.(fname)
  gridmap |> Enum.map(fn {{x, y}, _v} -> CountRotSquares.count(x, y, 1, gridmap, len) end) |> Enum.sum()
end

System.argv() |> Enum.each(fn arg -> IO.puts("s01(#{arg}) = #{inspect(s01.(arg))}") end)
System.argv() |> Enum.each(fn arg -> IO.puts("s02(#{arg}) = #{inspect(s02.(arg))}") end)
