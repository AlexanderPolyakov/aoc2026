defmodule Button do
  def press(cur, but) do
    cond do
      but == "oct" -> String.to_integer(cur) |> Integer.to_string(8)
      but == "bksp" -> if String.length(cur) > 1, do: String.slice(cur, 0..-2//1), else: "0"
      String.starts_with?(but, "*") -> (String.to_integer(cur) * String.to_integer(String.slice(but, 1..-1//1))) |> Integer.to_string()
      String.starts_with?(but, "/") -> div(String.to_integer(cur), String.to_integer(String.slice(but, 1..-1//1))) |> Integer.to_string()
      but =~ "->" -> String.replace(cur, String.slice(but, 0..0), String.slice(but, -1..-1//1))
      cur == "0" -> but
      true -> cur <> but
    end
  end
end

defmodule Display do
  def inp(cur, instr, depth) when depth > 0 do
    bpress = &(Button.press(cur, &1))
    instr |> Enum.flat_map(fn but -> [bpress.(but) | inp(bpress.(but), instr, depth - 1)] end)
  end

  def inp(cur, _instr, _depth) do
    [cur]
  end
end

s01 = fn fname ->
  instr = File.read!(fname) |> String.split(" ") |> Enum.map(&(String.slice(String.replace(&1, "\n", ""), 1..-2//1)))
  Display.inp("0", instr, 3) |> Enum.uniq() |> Enum.map(&(String.to_integer(&1))) |> Enum.sort() |> Enum.sum()
end

defmodule DisplayInf do
  def inp(instr, memo) do
    bpress = &(Button.press(&1, &2))
    newvals = memo |> Map.keys() |> Enum.flat_map(fn cur -> instr |> Enum.flat_map(fn but ->
      ninstr = bpress.(cur, but)
      if Map.has_key?(memo, ninstr) or String.length(ninstr) > 4, do: [], else: [ninstr] end)
    end)

    memo = newvals |> Enum.flat_map(&(%{&1 => true})) |> Enum.into(memo)
    if length(newvals) == 0, do: memo, else: inp(instr, memo)
  end
end

s02 = fn fname ->
  instr = File.read!(fname) |> String.split(" ") |> Enum.map(&(String.slice(String.replace(&1, "\n", ""), 1..-2//1)))
  DisplayInf.inp(instr, %{"0" => true}) |> Map.keys() |> Enum.map(&(String.to_integer(&1))) |> Enum.sort() |> Enum.sum()
end


System.argv() |> Enum.each(fn arg -> IO.puts("s01(#{arg}) = #{inspect(s01.(arg))}") end)
System.argv() |> Enum.each(fn arg -> IO.puts("s02(#{arg}) = #{inspect(s02.(arg))}") end)
