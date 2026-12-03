local fname
if not web then
  local f
  f = function() return f end
  web = setmetatable({}, { __index = f })
  fname = arg and arg[1]
else
  fname = "input"
  web.file(fname)
  web.title("AoC-26-03")
  web.html([[<p>See <a href="https://adventofcode.com/2026/day/3">Advent of Code 2026 - Day 3: Froggy Forest</a>.</p>]])
end

local f <close> = fname and io.open(fname)

vecs = setmetatable({}, { __mode = "v" })
Vec = {}
function vec(x, y)
  local key = x .. "," .. y
  local found = vecs[key]
  if found then return found end
  local v = setmetatable({ x = x, y = y}, Vec)
  vecs[key] = v
  return v
end
function Vec.__add(a, b) return vec(a.x + b.x, a.y + b.y) end
function Vec.__sub(a, b) return vec(a.x - b.x, a.y - b.y) end
function Vec.__tostring(a) return a.x .. "," .. a.y end

web.defpal(0, "335a")
web.defgfx(0, "03c0075005d01d74175c1dd406b00280")
web.defpal(1, "331b")
web.defpal(2, "2218")
web.defgfx(1, "0000001400590555157017d005040000")
web.defgfx(2, "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa")

function mappy(lines)
  local map = {}
  local y = 0
  local w = 1
  for line in lines do
    local x = 0
    for c in line:gmatch(".") do
      if c == "#" then map[vec(x, y)] = true end
      x = x + 1
    end
    w = math.max(w, x)
    y = y + 1
  end
  return map, vec(w, y)
end

local v1 = vec(1, 1)

local function tree(p)
  local x, y = p.x * 8, p.y * 8
  web.gfx(2, 1, x, y)
  web.gfx(0, 0, x, y)
end

local function frog(p, green)
  local x, y = p.x * 8, p.y * 8
  web.gfx(2, 1, x, y)
  web.gfx(1, green and 1 or 2, x, y)
end

local function rot(v)
  return vec(-v.y, v.x)
end

local function countsquares(map, size, tl, res1, res2, y1, y2)
  if not map[tl] then return res1, res2 end
  local i = 0
  for tr, _ in pairs(map) do
    if tr ~= tl and tr.x > tl.x and tr.y >= tl.y then
      local l = tr - tl
      local line = rot(tr - tl)
      local bl = tl + line
      local br = tr + line
      if map[bl] and map[br] then
        local g = line.x == 0
        frog(tl, g) ; web.yield(y1)
        frog(tr, g) ; web.yield(y1)
        frog(br, g) ; web.yield(y1)
        frog(bl, g)
        if g then res1 = res1 + 1 end
        res2 = res2 + 1
        web.string(res1, 3, 80, size.y * 8, true)
        web.string(res2, 3, 80, size.y * 8 + 8, true)
        web.yield(y2)
        tree(tl) ; tree(tr) ; tree(br) ; tree(bl)
        web.yield(y1)
      end
    end
  end
  return res1, res2
end

local function scale(d)
  if d < 10 then web.scale(8)
  elseif d < 20 then web.scale(4)
  elseif d < 40 then web.scale(2)
  elseif d < 80 then web.scale(1)
  elseif d < 160 then web.scale(0.5)
  else web.scale(600 / (8 * d))
  end
end

local function solve(lines, y1, y2)
  local map, size = mappy(lines)
  scale(math.max(size.x, size.y))
  web.clear(1)
  for k, _ in pairs(map) do tree(k) end
  local res1, res2 = 0, 0
  for x = 0, size.x do
    for y = 0, size.y do
      res1, res2 = countsquares(map, size, vec(x, y), res1, res2, y1, y2)
    end
  end
  return res1, res2
end

local examples = { [[
#..#..#
.......
.......
#..#..#
.......
.......
#..#..#
]],
[[
#.###
.##.#
##.##
.#.#.
.##.#
]],
[[
..#....
....#..
.#....#
...#...
#....#.
..#....
....#.
]]
}


for i, x in ipairs(examples) do
  print("example " .. i .. " :")
  print(solve(x:gmatch("[^\n]+"), 100, 500))
end

if f then
  print("\nwith file input:")
  print(solve(f:lines(), 0, 0))
end
