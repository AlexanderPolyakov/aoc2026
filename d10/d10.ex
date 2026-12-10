
defmodule Dijkstra do
  def can_visit(room, x, y) do
    line = Enum.at(room, y)
    if line == nil do
      false
    else
      v = Enum.at(line, x)
      case v do
        nil -> false
        ?# -> false
        _ -> true
      end
    end
  end
  def step(room, map, visited) do

    unvisited =
      map
      |> Enum.filter(fn {k, _} -> not MapSet.member?(visited, k) end)
    if length(unvisited) == 0 do
      map
    else
      {{x, y}, dist} =
        unvisited
        |> Enum.min_by(fn {_, v} -> v end)
      new_coords =
        [{x-1, y}, {x+1, y}, {x, y-1}, {x, y+1}]
        |> Enum.filter(fn {xx, yy} -> can_visit(room, xx, yy) and not MapSet.member?(visited, {xx, yy}) end)
        |> Map.from_keys(dist+1)
      map = Map.merge(map, new_coords)
      step(room, map, visited |> MapSet.put({x, y}))
    end
  end

  def solve(room) do
    robots =
      room
      |> Enum.with_index()
      |> Enum.flat_map(fn {line, y} -> line |> Enum.with_index() |> Enum.flat_map(fn {c, x} -> if c == ?@, do: [{x, y}], else: [] end) end)
    shelters =
      room
      |> Enum.with_index()
      |> Enum.flat_map(fn {line, y} -> line |> Enum.with_index() |> Enum.flat_map(fn {c, x} -> if c == ?S, do: [{x, y}], else: [] end) end)
    rmap = Map.from_keys(robots, 0)
    rmap = step(room, rmap, MapSet.new())
    shelters |> Enum.reduce(0, fn k, acc -> acc + rmap[k] end)
  end
end

s01 = fn fname ->
  rooms = File.read!(fname) |> String.slice(0..-2//1) |> String.split("\n\n") |> Enum.map(&(String.split(&1, "\n") |> Enum.map(fn str -> str |> String.to_charlist() end)))
  rooms |> Enum.map(&(Dijkstra.solve(&1))) |> Enum.reduce(1, fn k, acc -> acc * k end)
end

defmodule AStar do
  def step(room, rmap, smap, open_set, closed_set) do
    dist = fn x0, y0, x1, y1 ->
      dx = x1 - x0
      dy = y1 - y0
      Float.pow((dx * dx + dy * dy) * 1.0, 0.5)
    end

    h = fn robots ->
      Enum.zip(robots, smap)
      |> Enum.reduce(0, fn {{rx, ry}, {sx, sy}}, acc -> acc + dist(rx, ry, sx, sy) end)
    end

    {nrobots, ng} =
      open_set
      |> Enum.min_by(fn {robots, g} -> g + h(robots) end)

    [{-1, 0}, {1, 0}, {0, -1}, {0, 1}]
    |> Enum.flat_map(fn {dx, dy} ->
      
    end)
  end
  def solve(room) do
    robots =
      room
      |> Enum.with_index()
      |> Enum.flat_map(fn {line, y} -> line |> Enum.with_index() |> Enum.flat_map(fn {c, x} -> if c == ?@, do: [{x, y}], else: [] end) end)
    shelters =
      room
      |> Enum.with_index()
      |> Enum.flat_map(fn {line, y} -> line |> Enum.with_index() |> Enum.flat_map(fn {c, x} -> if c == ?S, do: [{x, y}], else: [] end) end)
    rmap = robots |> List.to_tuple()
    smap = shelters |> List.to_tuple()
    step(room, rmap, smap, MapSet.new([{rmap, 0}]), MapSet.new())
  end
end

s02 = fn fname ->
  rooms = File.read!(fname) |> String.slice(0..-2//1) |> String.split("\n\n") |> Enum.map(&(String.split(&1, "\n") |> Enum.map(fn str -> str |> String.to_charlist() end)))
  rooms |> Enum.map(&(AStar.solve(&1))) |> Enum.reduce(1, fn k, acc -> acc * k end)
end

System.argv() |> Enum.each(fn arg -> IO.puts("s01(#{arg}) = #{inspect(s01.(arg))}") end)
System.argv() |> Enum.each(fn arg -> IO.puts("s02(#{arg}) = #{inspect(s02.(arg))}") end)
