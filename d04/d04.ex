read_lines = fn fname -> File.read!(fname) |> String.split("\n") |> Enum.drop(-1) end

defmodule Check do
  def fill_instr(code, instr) do
    l = length(code)
    len = length(instr)

    fill_one = fn idx ->
      idx..l-1//len |> Enum.map(&(Enum.at(code, &1)))
          |> Enum.reduce_while(??, fn x, acc -> case acc do
            ?? -> {:cont, x}
            ?! -> {:halt, ?!}
            v when x == v or x == ?? -> {:cont, v}
            _ -> {:halt, ?!}
            end
          end)
    end

    instr = instr |> Enum.with_index() |> Enum.map(fn {x, idx} -> if x != ??, do: x, else: fill_one.(idx) end)
    instr
  end

  def str(code, len) do
    l = length(code)
    if len < l do
      instr = fill_instr(code, Enum.slice(code, 0..len-1))
      all_match = code |> Enum.with_index() |> Enum.all?(fn {v, i} -> v == ?? || v == Enum.at(instr, rem(i, len)) end)
      if Enum.any?(instr, &(&1 == ?!)) || !all_match do
        IO.puts("Checking len #{len+1}")
        str(code, len+1)
      else
        len
      end
    else
      len
    end
  end
end

s01 = fn fname ->
  barcodes = read_lines.(fname)
  barcodes |> Enum.map(fn code -> Check.str(String.to_charlist(code), 1) end) |> Enum.sum()
end

s02 = fn fname ->
  barcode = read_lines.(fname) |> Enum.map(&(String.to_charlist(&1))) |> Enum.concat()
  Check.str(barcode, 1)
end

System.argv() |> Enum.each(fn arg -> IO.puts("s01(#{arg}) = #{inspect(s01.(arg))}") end)
System.argv() |> Enum.each(fn arg -> IO.puts("s02(#{arg}) = #{inspect(s02.(arg))}") end)
