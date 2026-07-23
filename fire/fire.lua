-- Fire: Doom-style rising fire. Heat propagates up a half-resolution grid,
-- drawn as 2x2 blocks so the whole frame is a few thousand draw calls.
local flr, random, min = math.floor, math.random, math.min
function setup()
  W, H = width(), height()
  GW, GH = flr(W / 2), flr(H / 2)
  heat = {}
  for y = 0, GH - 1 do
    local row = {}
    for x = 0, GW - 1 do row[x] = 0 end
    heat[y] = row
  end
end
function loop(t, frame)
  local bottom = heat[GH - 1]
  for x = 0, GW - 1 do bottom[x] = 255 end
  for y = GH - 1, 1, -1 do
    local src, dst = heat[y], heat[y - 1]
    for x = 0, GW - 1 do
      local decay = random(0, 2)
      local v = src[x] - decay * 12
      if v < 0 then v = 0 end
      local dx = x
      if decay ~= 0 then
        dx = x + random(0, 2) - 1
        if dx < 0 then dx = 0 elseif dx > GW - 1 then dx = GW - 1 end
      end
      dst[dx] = v
    end
  end
  for y = 0, GH - 1 do
    local row = heat[y]
    for x = 0, GW - 1 do
      local v = row[x]
      local r = min(255, v * 3)
      local g = v < 85 and 0 or min(255, (v - 85) * 3)
      local b = v < 170 and 0 or min(255, (v - 170) * 3)
      rect(x * 2, y * 2, 2, 2, r, g, b)
    end
  end
end
