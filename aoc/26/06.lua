local fname
if not web then
  local f
  f = function() return f end
  web = setmetatable({}, { __index = f })
  fname = arg and arg[1]
else
  fname = "input"
  web.file(fname)
  web.title("AoC-26-06")
  web.html([[<p>See <a href="https://adventofcode.com/2026/day/6">Advent of Code 2026 - Day 6: Obscured Airfield</a>.</p>]])
end

local f <close> = fname and io.open(fname)

local bg = 3
web.defpal(0, "31c5")
web.defpal(1, "3ea5")
web.defgfx(0, "00410455106610551554155415541004")
web.size(800, 800)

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

local function rot(v)
  return vec(-v.y, v.x)
end


local function findcorner(connections)
  for k, v in pairs(connections) do
    if v.count == 2 then return v end
  end
  error("huh?")
end

local function mappy(connections)
  local light = findcorner(connections)
end

local function solve(lines, p1, p2, target, yield)
  local long = {}
  local names = {}
  local connections = {}
  local function light(id)
    local res = connections[id]
    if res then return res end
    local res = { id = id, connections = {}, count = 0 }
    connections[id] = res
    return res
  end
  local function connect(a, b)
    a, b = light(a), light(b)
    if a.connections[b] then error() end
    if b.connections[a] then error() end
    a.connections[b] = true
    a.count = a.count + 1
    b.connections[a] = true
    b.count = b.count + 1
  end

  local function remove(light)
    local res = light.connections
    connections[light.id] = nil
    local considered = 0
    local choices = {}
    local next, lowest
    for other, _ in pairs(res) do
      considered = considered + 1
      choices[other.count] = other
      if (not lowest) or lowest > other.count then
        lowest = other.count
        next = other
      end
      other.connections[light] = nil
      other.count = other.count - 3
    end
    return considered == 1, next
  end
  
  for l in lines do
    local m = l:gmatch("%d+")
    local  a = m()
    for b in m do
      connect(a, b)
    end
  end

  local res = {}
  local light = findcorner(connections)
  local sidelength
  while light do
    res[#res + 1] = light.id
    local forced, next  = remove(light)
    light = next
    if (not sidelength) and forced then sidelength = #res end
  end


  local function scale(sl)
    return sl < 8 and 8 or sl < 16 and 4 or sl < 32 and 2 or 1
  end
  web.scale(scale(sidelength))
  web.clear(bg)

  local color = 0
  local function draw(id, p)
    local x = p.x * 16 - 16
    local y = p.y * 16 - 16
    id = ("%4s"):format(id)
    web.string(id:sub(1, -3), color, x, y)
    web.string(id:sub(-2, -1), color, x, y + 8)
    color = color == 3 and 0 or color + 1
    web.yield(yield)
  end

  local map = {}
  local i = 1
  for y = 1, sidelength + 1, 2 do
    for x = 1, sidelength do
      local p = vec(x, y)
      local id = res[i]
      map[p] = id
      map[id] = p
      draw(id, p)
      local np = vec(sidelength + 1 - x, y + 1)
      local nid = res[i + sidelength]
      if np and nid then
        draw(nid, np)
        map[np] = nid
        map[nid] = np
      end
      i = i + 1
    end
    i = i + sidelength
  end

  local function foo(v1, v2, p1, p2)
    local vdiff = v2 - v1
    local xdiff = p2.x - p1.x
    local ydiff = p2.y - p1.y
    return
      vdiff == xdiff and function(p) return v1 - p1.x + p.x end
      or vdiff == -xdiff and function(p) return p1.x + v1 - p.x end
      or vdiff == ydiff and function(p) return v1 - p1.y + p.y end
      or vdiff == -ydiff and function(p) return p1.y + v1 - p.y end
      or error("hrm")
  end

  local function cat(p, pal)
    print(p)
    local x = p.x * 16 - 16
    local y = p.y * 16 - 16
    web.gfx(0, pal, x - 8, y) ; web.yield(100)
    web.gfx(0, pal, x - 8, y + 8) ; web.yield(100)
    web.gfx(0, pal, x + 16, y) ; web.yield(100)
    web.gfx(0, pal, x + 16, y + 8) ; web.yield(100)
    web.gfx(0, pal, x, y - 8) ; web.yield(100)
    web.gfx(0, pal, x + 8, y - 8) ; web.yield(100)
    web.gfx(0, pal, x, y + 16) ; web.yield(100)
    web.gfx(0, pal, x + 8, y + 16) ; web.yield(100)
  end
  local res1 = res[(#res // 2) + 1]
  cat(map[res1], 0)
  print("one:", res1)

  local a1 = map["1"]
  local a2 = map["2"]
  local t = map[target]
  local xf = foo(p1.x, p2.x, a1, a2)
  local yf = foo(p1.y, p2.y, a1, a2)
  cat(t, 1)
  local res2 = vec(xf(t), yf(t))
  print("two: ", target, vec(xf(t), yf(t)))
end

local example = [[
7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3
]]

local example2 = example .. [[

10-2
11-10
12-5,10
13-12,11
14-7,12
15-14,13
16-3
17-8,16
18-7,17
19-14,18
20-15,19
21-16
22-17,21
23-18,22
24-19,23
25-20,24
]]

local exp1 = vec(11, 20)
local exp2 = vec(10, 22)


print("example:")
solve(example:gmatch("[^\n]+"), exp1, exp2, "7", 200)
web.yield(2000)
print("extra example:")
solve(example2:gmatch("[^\n]+"), exp1, exp2, "19", 100)
web.yield(2000)

if f then
  print("\nwith file input:")
  solve(f:lines(), vec(47, 30), vec(29, 59), "2026", 15)
end
