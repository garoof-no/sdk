local fname
if not web then
  local f
  f = function() return f end
  web = setmetatable({}, { __index = f })
  fname = arg and arg[1]
else
  fname = "input"
  web.file(fname)
  web.title("AoC-26-04")
  web.html([[<p>See <a href="https://adventofcode.com/2026/day/4">Advent of Code 2026 - Day 4: Perilous Pier</a>.</p>]])
end

local f <close> = fname and io.open(fname)

local function checker(s)
  local list = {}
  for l in s:gmatch(".") do
    list[#list + 1] = l
  end
  return function(i, against)
    if against == "?" then return true end
    i = ((i - 1) % #list) + 1
    local l = list[i]
    if l == "?" then
      list[i] = against
      return true
    end
    return l == against
  end
end

local function check(s, line)
  local c = checker(s)
  local i = 0
  for l in line:gmatch(".") do
    i = i + 1
    if not c(i, l) then return false end
  end
  return true
end

local function solv(line)
  if line == "" then return 0 end
  for i = 1, #line do
    if check(line:sub(1, i), line) then return i end
  end
  error("um")
end

local function solve(lines, name)
  local long = {}
  local res = 0
  for l in lines do
    res = res + solv(l)
    long[#long + 1] = l
  end
  return { name = name, res = { res, solv(table.concat(long)) } }
end

local example1 = [[
rgbrgbrgbr
?rv
o??v???y
??bg?v??
??b?????
???
]]

local example2 = [[
rro??
?g
?g???
??r?????
??g?
??
yy?v?o
???v
b?g??
?y??v?or
????r?o
??
?????
?r??v?r
]]

local results =
  { solve(example1:gmatch("%S+"), "example 1:"),
    solve(example2:gmatch("%S+"), "example 2:") }

if f then results[3] = solve(f:lines(), "with file:") end

web.defpal(1, "331b")
web.defgfx(1, "0000001400590555157017d005040000")
web.defpal(0, "11c5")
web.defgfx(0, "00410455106610551554155415541004")
web.scale(6)

local frog = { x = 48, y = 64 }
local cat = { x = 72, y = 64 }

local function render()
  web.clear()
  web.gfx(1, 1, frog.x, frog.y)
  web.gfx(0, 0, cat.x, cat.y, "x")
end

local function say(str, by)
  render()
  web.yield(100)
  local x, y = by.x - (#str // 2) * 8, by.y - 24
  local old = by.y
  local prev = old
  by.y = old - 1
  for i = 1, #str do
    render()
    web.string(str:sub(1, i), 0, x, y)
    local tmp = by.y
    by.y = prev
    prev = tmp
    web.yield(100)
  end
  by.y = old
  render()
  web.string(str, 0, x, y)
  web.yield(300)
end

render()
say("hi cat", frog)
web.yield(500)
say("hi frog", cat)
web.yield(500)
say("did solve?", frog)
web.yield(500)
say("yes.", cat)
web.yield(500)
say("...", frog)
web.yield(500)
say("...", cat)
web.yield(500)
say("what is?", frog)
web.yield(500)
say("...", cat)
web.yield(500)
for _, res in ipairs(results) do
  say(res.name, cat)
  say(res.res[1] .. " and " .. res.res[2], cat)
  web.yield(500)
end

say("...", frog)
web.yield(500)
say("...", cat)
web.yield(500)
say("okay", frog)
web.yield(500)
say("okay.", cat)
web.yield(500)
render()

for _, res in ipairs(results) do
  print(res.name)
  print(res.res[1], res.res[2])
end
