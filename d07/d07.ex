
defmodule Backward do
  def follow(instr, cur_instr) do
    i = instr[cur_instr]
    cond do
      String.starts_with?(i, "at ") ->
        String.slice(i, 3..-1//1) |> String.split(",") |> Enum.map(&String.to_integer(&1)) |> List.to_tuple()
      String.starts_with?(i, "between ") ->
        nodes = String.slice(i, 8..-1//1) |> String.split(" and ") |> List.to_tuple()
        {lx, ly} = follow(instr, elem(nodes, 0))
        {rx, ry} = follow(instr, elem(nodes, 1))
        {div(lx + rx, 2), div(ly + ry, 2)}
      true ->
        {offs, node} = String.split(i, " from ") |> List.to_tuple()
        {dx, dy} = String.split(offs, ",") |> Enum.map(&String.to_integer(&1)) |> List.to_tuple()
        {x, y} = follow(instr, node)
        {x+dx, y+dy}
    end
  end
end

s01 = fn fname ->
  lines = File.read!(fname) |> String.split("\n") |> Enum.drop(-1)
  instr =
    lines |> Enum.map(fn line ->
      [loc | i] = String.split(line, " is ")
      {loc, hd(i)}
    end)
    |> Map.new()
  Backward.follow(instr, "SHOVEL")
end

defmodule GaussJordanElimination do
  def step(soe, h, k) do
    if h >= length(soe) or k >= tuple_size(Enum.at(soe, 0)) do
      soe
    else
      {row, idx_max} =
        soe
        |> Enum.with_index()
        |> Enum.slice(h..-1//1)
        |> Enum.max_by(fn {v, _} -> abs(elem(v, k)) end)
      if elem(row, k) != 0.0 do
        h_row = Enum.at(soe, h)
        m = elem(row, k)
        row = row |> Tuple.to_list() |> Enum.map(&(&1/m)) |> List.to_tuple()
        new_soe =
          soe
          |> Enum.with_index()
          |> Enum.map(fn {v, idx} -> if idx == h, do: row, else: (if idx == idx_max, do: h_row, else: v) end) # swap
        new_soe =
          new_soe
          |> Enum.with_index()
          |> Enum.map(fn {r, idx} ->
            if idx == h do
              r
            else
              f = elem(r, k)
              0..tuple_size(r)-1 |> Enum.map(&(elem(r, &1) - elem(row, &1) * f)) |> List.to_tuple()
            end
          end)
        step(new_soe, h+1, k+1)
      else
        step(soe, h, k+1)
      end
    end
  end
end

s02 = fn fname ->
  lines = File.read!(fname) |> String.split("\n") |> Enum.drop(-1)
  instr = lines |> Enum.map(fn line -> String.split(line, " is ") |> List.to_tuple() end)

  all_uniq =
    instr
    |> Enum.flat_map(fn {node, i} ->
      cond do
        String.starts_with?(i, "at ") -> [node]
        String.starts_with?(i, "between ") -> [node | String.slice(i, 8..-1//1) |> String.split(" and ")]
        true ->
          {_, n} = String.split(i, " from ") |> List.to_tuple()
          [node, n]
      end
    end)
    |> Enum.uniq()
    |> Enum.with_index()
    |> Map.new()

  sz = map_size(all_uniq)
  row = 0..sz |> Enum.map(fn _ -> 0.0 end) |> List.to_tuple()

  build_row =
    fn node, i, idx ->
      cond do
        String.starts_with?(i, "at ") ->
          vals = String.slice(i, 3..-1//1) |> String.split(",") |> Enum.map(&(String.to_integer(&1) * 1.0)) |> List.to_tuple()
          row |> put_elem(all_uniq[node], 1.0) |> put_elem(sz, elem(vals, idx))
        String.starts_with?(i, "between ") ->
          {n0, n1} = String.slice(i, 8..-1//1) |> String.split(" and ") |> List.to_tuple()
          row |> put_elem(all_uniq[node], 2.0) |> put_elem(all_uniq[n0], -1.0) |> put_elem(all_uniq[n1], -1.0)
        true ->
          {offs, n} = String.split(i, " from ") |> List.to_tuple()
          vals = String.split(offs, ",") |> Enum.map(&String.to_integer(&1)) |> List.to_tuple()
          row |> put_elem(all_uniq[node], 1.0) |> put_elem(all_uniq[n], -1.0) |> put_elem(sz, elem(vals, idx))
      end
    end

  soe_x = instr |> Enum.map(fn {node, i} -> build_row.(node, i, 0) end)
  soe_y = instr |> Enum.map(fn {node, i} -> build_row.(node, i, 1) end)
  idx_x = all_uniq["X"]
  matrix_x = GaussJordanElimination.step(soe_x, 0, 0)
  matrix_y = GaussJordanElimination.step(soe_y, 0, 0)
  idx_xx = matrix_x |> Enum.find_index(&(elem(&1, idx_x) == 1.0))
  idx_xy = matrix_y |> Enum.find_index(&(elem(&1, idx_x) == 1.0))
  {round(elem(Enum.at(matrix_x, idx_xx), sz)), round(elem(Enum.at(matrix_y, idx_xy), sz))}
end

System.argv() |> Enum.each(fn arg -> IO.puts("s01(#{arg}) = #{inspect(s01.(arg))}") end)
System.argv() |> Enum.each(fn arg -> IO.puts("s02(#{arg}) = #{inspect(s02.(arg))}") end)
