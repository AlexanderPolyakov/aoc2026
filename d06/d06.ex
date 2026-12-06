defmodule Dijkstra do
  def comp(edges, unvisited, dist) do
    if MapSet.size(unvisited) == 0 do
      dist
    else
      node = unvisited |> Enum.min_by(fn n -> dist[n] end)
      adj = edges[node]
      dist = dist |> Enum.map(fn {n, d} -> {n, (if MapSet.member?(adj, n), do: min(d, dist[node] + 1), else: d)} end) |> Map.new()
      comp(edges, MapSet.difference(unvisited, MapSet.new([node])), dist)
    end
  end
end

read_file = fn fname ->
  conn = File.read!(fname) |> String.split("\n") |> Enum.drop(-1) |> Enum.map(fn s -> String.split(s, "-") end) |> Enum.flat_map(fn p -> hd(tl(p)) |> String.split(",") |> Enum.flat_map(&([{hd(p), &1}, {&1, hd(p)}])) end) |> Map.from_keys(true)
  all_num_l = conn |> Enum.map(fn {{l, _r}, _} -> l end) |> Enum.uniq()
  all_num = all_num_l |> MapSet.new()
  edges = all_num |> Enum.map(fn v -> {v, conn |> Enum.filter(fn {{l, _r}, _} -> l == v end) |> Enum.map(fn {{_l, r}, _} -> r end) |> MapSet.new()} end) |> Map.new()
  {edges, all_num_l, all_num}
end

s01 = fn fname ->
  {edges, all_num_l, all_num} = read_file.(fname)
  corners = edges |> Enum.filter(fn {_, set} -> MapSet.size(set) == 2 end) |> Enum.map(fn {v, _} -> v end) |> MapSet.new()
  dist = all_num_l |> Enum.map(fn node -> if MapSet.member?(corners, node), do: {node, 0}, else: {node, MapSet.size(all_num)} end) |> Map.new()
  Dijkstra.comp(edges, all_num, dist) |> Enum.max_by(fn {_, v} -> v end)
end

s02 = fn fname ->
  {edges, all_num_l, all_num} = read_file.(fname)
  corners = edges |> Enum.filter(fn {_, set} -> MapSet.size(set) == 2 end) |> Enum.map(fn {v, _} -> v end) |> MapSet.new()
  start_points = [{"1", {47,30}}, {"2", {29,59}}, {"3", {56,35}}]
  corners_from_start_pts = start_points |> Enum.map(fn {node, coord} -> {Dijkstra.comp(edges, all_num, all_num_l |> Enum.map(fn n -> if node == n, do: {n, 0}, else: {n, MapSet.size(all_num)} end) |> Map.new()) |> Enum.filter(fn {n, _} -> MapSet.member?(corners, n) end) |> Map.new(), coord} end)
  find_coord_set = fn dist, {xx, yy} ->
    xx-dist..xx+dist |> Enum.flat_map(fn x -> yy-dist..yy+dist |> Enum.map(fn y -> {x, y} end) end) |> Enum.filter(fn {x, y} -> abs(x-xx) + abs(y-yy) == dist end) |> MapSet.new()
  end
  potential_corner_coords = corners
                            |> Enum.map(fn node -> corners_from_start_pts
                                                   |> Enum.map(fn {distances, coord} -> find_coord_set.(distances[node], coord) end)
                                                   |> Enum.reduce(fn set, acc -> MapSet.intersection(set, acc) end) end)
  wd = round(Float.pow(MapSet.size(all_num) * 1.0, 0.5))
  top_left_list = potential_corner_coords |> Enum.with_index()
    |> Enum.flat_map(fn {iset, idx} -> iset |> MapSet.to_list() |> Enum.map(fn coord -> {idx, coord} end)
      |> Enum.filter(fn {_, {x, y}} -> Enum.all?(potential_corner_coords |> Enum.map(fn set -> MapSet.equal?(set, iset) or Enum.member?(set, {x+wd-1, y}) or Enum.member?(set, {x, y+wd-1}) or Enum.member?(set, {x+wd-1, y+wd-1}) end)) end) end)
  {tl_idx, {tlx, tly}} = hd(top_left_list) # It should be only one
  tr_idx = potential_corner_coords |> Enum.with_index() |> Enum.filter(fn {set, _} -> MapSet.member?(set, {tlx+wd-1, tly}) end) |> Enum.map(fn {_, idx} -> idx end) |> hd()
  bl_idx = potential_corner_coords |> Enum.with_index() |> Enum.filter(fn {set, _} -> MapSet.member?(set, {tlx, tly+wd-1}) end) |> Enum.map(fn {_, idx} -> idx end) |> hd()
  br_idx = potential_corner_coords |> Enum.with_index() |> Enum.filter(fn {set, _} -> MapSet.member?(set, {tlx+wd-1, tly+wd-1}) end) |> Enum.map(fn {_, idx} -> idx end) |> hd()

  corner_tuple = MapSet.to_list(corners) |> List.to_tuple()
  corner_pts = [{elem(corner_tuple, tl_idx), {tlx, tly}}, {elem(corner_tuple, tr_idx), {tlx+wd-1, tly}}, {elem(corner_tuple, bl_idx), {tlx, tly+wd-1}}, {elem(corner_tuple, br_idx), {tlx+wd-1, tly+wd-1}}]
  dist_from_corners = corner_pts |> Enum.map(fn {node, coord} -> {Dijkstra.comp(edges, all_num, all_num_l |> Enum.map(fn n -> if node == n, do: {n, 0}, else: {n, MapSet.size(all_num)} end) |> Map.new())["2026"], coord} end)
  dist_from_corners |> Enum.map(fn {distance, coord} -> find_coord_set.(distance, coord) end) |> Enum.reduce(fn set, acc -> MapSet.intersection(set, acc) end)
end

System.argv() |> Enum.each(fn arg -> IO.puts("s01(#{arg}) = #{inspect(s01.(arg))}") end)
System.argv() |> Enum.each(fn arg -> IO.puts("s02(#{arg}) = #{inspect(s02.(arg))}") end)
