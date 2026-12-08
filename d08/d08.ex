
defmodule PwdGen do
  def gen(seed, st, len, i) do
    if String.length(seed) >= st + len do
      String.slice(seed, st-1-i, len)
    else
      gen(String.slice(seed, 1..-1//1) <> (String.slice(seed, 0..i) |> String.reverse()), st, len, i+1)
    end
  end

  def perm(seed, st) do
    slen = String.length(seed)
    if st < slen do
      String.at(seed, st)
    else
      # n(n+1)/2 + slen - a = 0
      # 0.5n^2+0.5n+slen-a = 0
      # n = (-0.5+-sqrt(0.25-2*slen))
      # 01234 0 21 432 2043
      #                
      # -0.5 + sqrt(0.25 - 2.0 * (5-11)) = -0.5 + sqrt(0.25 + 12) = 
      n = floor(-0.5 + Float.pow(0.25 - 2.0 * (-st+slen), 0.5))
      ends_at = slen + ceil((n + 1) * (n + 2) / 2) - 1
      idx_in_perm = ends_at - st
      perm(seed, n + idx_in_perm)
    end
  end
end

s01 = fn fname ->
  {seed, st_s, len_s} = File.read!(fname) |> String.split("\n") |> Enum.drop(-1) |> Enum.map(&(elem(String.split(&1, ": ") |> List.to_tuple(), 1))) |> List.to_tuple()
  st = String.to_integer(st_s)
  len = String.to_integer(len_s)
  PwdGen.gen(seed, st, len, 0)
end

s02 = fn fname ->
  {seed, st_s, len_s} = File.read!(fname) |> String.split("\n") |> Enum.drop(-1) |> Enum.map(&(elem(String.split(&1, ": ") |> List.to_tuple(), 1))) |> List.to_tuple()
  st = String.to_integer(st_s)
  len = String.to_integer(len_s)
  0..len-1 |> Enum.map(fn i -> PwdGen.perm(seed, 100000000000000 + st + i-1) end) |> List.to_string()
end

System.argv() |> Enum.each(fn arg -> IO.puts("s01(#{arg}) = #{inspect(s01.(arg))}") end)
System.argv() |> Enum.each(fn arg -> IO.puts("s02(#{arg}) = #{inspect(s02.(arg))}") end)
