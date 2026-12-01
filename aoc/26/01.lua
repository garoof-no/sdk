local fname
if not web then
  local f
  f = function() return f end
  web = setmetatable({}, { __index = f })
  fname = arg and arg[1]
else
  fname = "input"
  web.file(fname)
  web.title("AoC-26-01")
  web.html([[<p>See <a href="https://adventofcode.com/2026/day/1">Advent of Code 2025 - Day 1: Dusty Shed</a>.</p>]])
end

local bg = 1
local linec = 6
local high = 3
local low = 4

local f <close> = fname and io.open(fname)

web.defpal(0, "11c5")
web.defgfx(0, "00410455106610551554155415541004")

local function line(t, c)
  for y = t.c, 0, -1 do
    web.pixel(t.n, y, c)
    web.yield(20)
  end
end

local function solve(it)
  local map, list = {}, {}
  for n in it do
    local t = map[n]
    if not t then
      t = { n = tonumber(n), c = 0 }
      list[#list + 1] = t
      map[n] = t
    end
    web.pixel(t.n, t.c, linec)
    web.yield(20)
    t.c = t.c + 1
  end
  table.sort(list, function(a, b) return a.c > b.c end)
  local a, b, c = list[1], list[2], list[3]
  line(a, high) ; line(b, high) ; line(c, high)
  local x, y, z = list[#list], list[#list - 1], list[#list - 2]
  line(x, low) ; line(y, low) ; line(z, low)
  web.scale(4)
  local res1, res2 = a.n * b.n * c.n, x.n * y.n * z.n
  web.string(res1, 2, 0, 184)
  web.string(res2, 1, 0, 192)
  return res1, res2
end

local example = [[57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76]]

web.size(1000, 800)
web.scale(8, 64)
web.clear(bg)

print(solve(example:gmatch("[^\n]+")))
web.yield(1000)

if f then
  web.scale(1, 64)
  web.clear(bg)
  print("\nwith file input:")
  print(solve(f:lines()))
end
