local fname
if not web then
  local f
  f = function() return f end
  web = setmetatable({}, { __index = f })
  fname = arg and arg[1]
else
  fname = "input"
  web.file(fname)
  web.title("AoC-26-02")
  web.html([[<p>See <a href="https://adventofcode.com/2026/day/1">Advent of Code 2026 - Day 2: Fulminating Farmland</a>.</p>]])
end

local f <close> = fname and io.open(fname)

web.defpal(0, "11c5")
web.defpal(1, "8815")
web.defpal(2, "aa05")
web.defpal(3, "99b5")
web.defpal(4, "3385")
web.defpal(5, "cce5")
web.defpal(6, "22c5")

web.defgfx(0, "00410455106610551554155415541004")
web.defgfx(64, "00410455106610551554155415541004")

local catpal = { { 0, 1 }, { 0, 2 }, { 0, 3 }, { 64, 0 }, { 64, 1 }, { 64, 2 } }

web.clear(7)
for i = 1, #catpal do
  web.gfx(catpal[i][1], catpal[i][2], 8 + i * 8, 8)
end

local function drawcat(n, d)
    local r = (d / 60) * math.pi
    local y = 40 + (32 * math.sin(r))
    local x = 40 + (32 * math.cos(r))
    local cp = catpal[n]
    web.gfx(cp[1], cp[2], x, y)
end

local function drawcats(middle)
  for i = 1, 6 do
    drawcat(i, i * 20)
  end
  local cp = catpal[middle]
  web.gfx(cp[1], cp[2], 40, 40)
end

local function anim(from, too, distance, total, str, yl)
  local current = from * 20
  local to = current + (distance * 20)
  local function step()
    current = current + 1
    if current == 0 then passes = passes + 1 end
  end
  local function draw()
    web.clear(7)
    drawcats(too)
    drawcat(from, current)
    web.string(str, 0, 0, 88)
    web.string(total, 0, 88, 96, true)
    web.yield(yl)
  end
  for i = 1, distance do
    for j = 1, 20 do
      draw()
      step()
    end
    total = total + 1
  end
  draw()
end

local pattern = "roygbv"
local order = pattern:sub(1, 1) .. pattern:sub(2):reverse()
local the_map = {}
for l in pattern:gmatch(".") do
  local i = #the_map + 1
  the_map[i] = l
  the_map[l] = i
end

local function distance(from, to)
  local res = the_map[to] - the_map[from]
  return res > 0 and res or res + #the_map
end

local function solve(str, yl)
  local prev = the_map[1]
  local _the_map = {}
  local res = 0
  local sub = ""
  for l in str:gmatch("%S") do
    sub = sub .. l
    if #sub > 25 then sub = sub:sub(2) end
    local d = distance(prev, l)
    anim(the_map[prev], the_map[l], d, res, sub, yl)
    res = res + d
    prev = l
    local count = _the_map[l] or 0
    count = count + 1
    _the_map[l] = count
  end
  anim(the_map[prev], the_map[prev], 0, res, sub, 0)
  prev = the_map[1]
  local res2 = 0
  for l in order:gmatch(".") do
    local c = _the_map[l]
    if c then
      res2 = res2 + distance(prev, l)
      res2 =  res2 + distance(l, l) * (c - 1)
      prev = l
    end
  end
  return res, res2
end

local examples = 
  { "obbvb", "roygbv", "vbgyor", "vvvvvv", "vrvbvg", "groovyyoyo", "roygbvroygbvroygbv" }

for _, s in ipairs(examples) do
  print(s, solve(s, 10))
  web.yield(500)
end
web.yield(1000)

if f then
  print("\nwith file input:")
  print(solve(f:read("*all"), 0))
end
