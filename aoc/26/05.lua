local bg = 3
web.defpal(0, "11c5")
web.defgfx(0, "00410455106610551554155415541004")

-- can remove line below to skip animations
local yield = 50

local function render(buttons, b, s, k, r)
  if not yield then return end
  web.clear(bg)
  web.string(buttons.str, 0, 8, 200)
  web.string(s, 0, 126, 160, true)
  web.string(r, k and 0 or 1, 126, 168, true)
  web.gfx(0, 0, b.x + 8, 192)
  web.yield(yield)
end

local fname
if not web then
  local f
  f = function() return f end
  web = setmetatable({}, { __index = f })
  fname = arg and arg[1]
else
  fname = "input"
  web.file(fname)
  web.title("AoC-26-05")
  web.html([[<p>See <a href="https://adventofcode.com/2026/day/5">Advent of Code 2026 - Day 5: Rhythmic Factory</a>.</p>]])
end

local f <close> = fname and io.open(fname)

local function app(str)
  local n = str:match("^(%d)$")
  return n and function(str) return str == "0" and n or str .. n end
end

local function mul(str)
  local n = str:match("^[*](%d)$")
  if not n then return end
  n = tonumber(n)
  return function(str) return tostring(tonumber(str) * n) end
end

local function div(str)
  local n = str:match("^/(%d)$")
  if not n then return end
  n = tonumber(n)
  return function(str) return tostring(tonumber(str) // n) end
end

local function repl(str)
  local a, b = str:match("^(%d)->(%d)$")
  return a and function(str) return (str:gsub(a, b)) end
end

local function oct(str)
  return str == "oct" and function(str) return ("%o"):format(str) end
end

local function bksp(str)
  return
    str == "bksp" and
    function (str)
      str = str:sub(1, #str - 1)
      return str == "" and "0" or str
    end
end


local function parse(str)
  return
    app(str) or mul(str) or div(str) or repl(str) or oct(str) or bksp(str)
    or error("bad: " .. str)
end

local function press1(buttons, b, s, keep)
  local r = b.f(s)
  local k = keep(r)
  render(buttons, b, s, k, r)
  return r, k
end

local function press(values, buttons, keep)
  local dirty = false
  local new = {}
  for s, _ in pairs(values) do
    new[s] = true
    for i, b in ipairs(buttons) do
      local r, k = press1(buttons, b, s, keep)
      if k then
        if not values[r] then dirty = true end
        new[r] = true
      end
    end
  end
  return new, dirty
end

local function sum(t)
  local res = 0
  for s, _ in pairs(t) do
    res = res + tonumber(s)
  end
  return res
end

local function three(buttons)
  local res = { ["0"] = true }
  for _ = 1, 3 do
    res = press(res, buttons, function() return true end)
  end
  return sum(res)
end

local function infinitish(buttons)
  local res = { ["0"] = true }
  local dirty = true
  while dirty do
    res, dirty = press(res, buttons, function(s) return #s <= 4 end)
  end
  return sum(res)
end

local function solve(str)
  local buttons = { str = "" }
  local x = 8
  for s in str:gmatch("(%b[])") do
    buttons[#buttons + 1] = { f = parse(s:sub(2, #s - 1)), x = x }
    x = x + (#s * 8)
    buttons.str = buttons.str .. s
  end
  web.clear(bg)
  local res1 = three(buttons)
  print("", "part 1", res1)
  web.string(res1, 3, 126, 176, true)
  if yield then web.yield(2000) end
  web.clear(bg)
  web.yield(1)
  local res2 = infinitish(buttons)
  print("", "part 2", res2)
  web.string(res2, 3, 126, 176, true)
  return res1, res2
end

local example = "[9] [*9] [/2] [1->9] [oct] [bksp]"

web.scale(2)

print("example:")
solve(example)

if f then
  print("\nwith file input:")
  solve(f:read("*all"))
end
