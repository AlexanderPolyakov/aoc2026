defmodule Room do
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

  def find_symbols(room, char) do
    room
    |> Enum.with_index()
    |> Enum.flat_map(fn {line, y} -> line |> Enum.with_index() |> Enum.flat_map(fn {c, x} -> if c == char, do: [{x, y}], else: [] end) end)
  end
end

defmodule Dijkstra do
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
        |> Enum.filter(fn {xx, yy} -> Room.can_visit(room, xx, yy) and not MapSet.member?(visited, {xx, yy}) end)
        |> Map.from_keys(dist+1)
      map = Map.merge(map, new_coords)
      step(room, map, visited |> MapSet.put({x, y}))
    end
  end

  def solve(room) do
    robots = Room.find_symbols(room, ?@)
    shelters = Room.find_symbols(room, ?S)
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
  def step(room, dmap, shelters, open_set, closed_set) do
    h = fn robots ->
      robots
      |> Enum.map(fn {rx, ry} -> dmap[{rx, ry}] end)
      |> Enum.max()
    end

    {nrobots, ng} =
      open_set
      |> Enum.min_by(fn {robots, g} -> g + h.(robots) end)
    nlen = 1

    nh = h.(nrobots)
    if nh == 0 do
      div(ng, nlen)
    else
      closed_set = MapSet.put(closed_set, nrobots)
      neighbours =
        [{-1, 0}, {1, 0}, {0, -1}, {0, 1}]
        |> Enum.flat_map(fn {dx, dy} ->
          nrobots = nrobots |> Enum.map(fn {x, y} -> if room[{x + dx, y + dy}], do: {x + dx, y + dy}, else: {x, y} end)
          cond do
            closed_set |> MapSet.member?(nrobots) -> []
            Map.has_key?(open_set, nrobots) and open_set[nrobots] <= ng + nlen -> []
            true -> [{nrobots, ng + nlen}]
          end
        end)
      open_set = open_set |> Map.delete(nrobots) |> Map.merge(Map.new(neighbours))
      step(room, dmap, shelters, open_set, closed_set)
    end
  end

  def solve(room) do
    IO.puts("Solving room")
    room_map =
      room
      |> Enum.with_index()
      |> Enum.flat_map(fn {line, y} -> line |> Enum.with_index() |> Enum.map(fn {c, x} -> {{x, y}, c != ?#} end) end)
      |> Map.new()
    robots = Room.find_symbols(room, ?@)
    shelters = Room.find_symbols(room, ?S)
    dmap = Dijkstra.step(room, Map.from_keys(shelters, 0), MapSet.new())
    steps = step(room_map, dmap, shelters, %{robots => 0}, MapSet.new())
    IO.puts("# of steps: #{steps}")
    steps
  end
end

s02 = fn fname ->
  rooms = File.read!(fname) |> String.slice(0..-2//1) |> String.split("\n\n") |> Enum.map(&(String.split(&1, "\n") |> Enum.map(fn str -> str |> String.to_charlist() end)))
  rooms |> Enum.map(&(AStar.solve(&1))) |> Enum.reduce(1, fn k, acc -> acc * k end)
end

System.argv() |> Enum.each(fn arg -> IO.puts("s01(#{arg}) = #{inspect(s01.(arg))}") end)
System.argv() |> Enum.each(fn arg -> IO.puts("s02(#{arg}) = #{inspect(s02.(arg))}") end)
