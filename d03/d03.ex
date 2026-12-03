read_lines = fn fname -> File.read!(fname) |> String.split("\n") |> Enum.drop(-1) end

defmodule CountSquares do
  def count(x, y, offs, grid, len) when x + offs < len and y + offs < len do
    if Map.has_key?(grid, {x+offs, y+offs}) and Map.has_key?(grid, {x+offs, y}) and Map.has_key?(grid, {x, y+offs}) do
      1 + count(x, y, offs+1, grid, len)
    else
      count(x, y, offs+1, grid, len)
    end
  end
  def count(_x, _y, _offs, _grid, _len), do: 0
  def stcount(x, y, grid, len) when x < len and y < len do
    if Map.has_key?(grid, {x, y}) do
      count(x, y, 1, grid, len) + stcount(x+1, y, grid, len)
    else
      stcount(x+1, y, grid, len)
    end
  end
  def stcount(x, y, grid, len) when x == len and y < len, do: stcount(0, y+1, grid, len)
  def stcount(_x, y, _grid, len) when y == len, do: 0
end

defmodule CountRotSquares do
  def count(x, y, dist, grid, len) when x + dist < len do
    check_at = fn xx, yy -> Map.has_key?(grid, {xx, yy}) end
    check = fn offs -> if check_at.(x+dist, y+offs) and check_at.(x-offs, y+dist) and check_at.(x+dist-offs, y+offs+dist), do: 1, else: 0 end
    (Enum.map((-dist+1)..dist, fn offs -> check.(offs) end) |> Enum.sum()) + count(x, y, dist + 1, grid, len)
  end
  def count(_x, _y, _dist, _grid, _len), do: 0
  def stcount(x, y, grid, len) when x < len and y < len do
    if Map.has_key?(grid, {x, y}) do
      count(x, y, 1, grid, len) + stcount(x+1, y, grid, len)
    else
      stcount(x+1, y, grid, len)
    end
  end
  def stcount(x, y, grid, len) when x == len and y < len, do: stcount(0, y+1, grid, len)
  def stcount(_x, y, _grid, len) when y == len, do: 0
end

s01 = fn fname ->
  grid = read_lines.(fname) |> Enum.map(fn line -> String.to_charlist(line) end)
  len = length(grid)
  gridmap = Enum.with_index(grid)
            |> Enum.map(fn {row, y} -> Enum.with_index(row)
                                        |> Enum.filter(fn {v, _x} -> v == ?# end)
                                        |> Enum.map(fn {_v, x} -> {x, y} end) end)
            |> Enum.concat()
            |> Map.from_keys(true)
  CountSquares.stcount(0, 0, gridmap, len)
end

s02 = fn fname ->
  grid = read_lines.(fname) |> Enum.map(fn line -> String.to_charlist(line) end)
  len = length(grid)
  gridmap = Enum.with_index(grid)
            |> Enum.map(fn {row, y} -> Enum.with_index(row)
                                        |> Enum.filter(fn {v, _x} -> v == ?# end)
                                        |> Enum.map(fn {_v, x} -> {x, y} end) end)
            |> Enum.concat()
            |> Map.from_keys(true)
  CountRotSquares.stcount(0, 0, gridmap, len)
end

System.argv() |> Enum.each(fn arg -> IO.puts("s01(#{arg}) = #{inspect(s01.(arg))}") end)
System.argv() |> Enum.each(fn arg -> IO.puts("s02(#{arg}) = #{inspect(s02.(arg))}") end)
