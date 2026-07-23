-- Water Ripples: height-field water with random raindrops, half-res grid.
local flr, random = math.floor, math.random
function setup()
  W, H = width(), height()
  GW, GH = flr(W / 2), flr(H / 2)
  a, b = {}, {}
  for y = 0, GH - 1 do
    a[y], b[y] = {}, {}
    for x = 0, GW - 1 do a[y][x] = 0; b[y][x] = 0 end
  end
end
function loop(t, frame)
  if random() < 0.28 then
    local dx, dy = random(2, GW - 3), random(2, GH - 3)
    a[dy][dx] = 900
    a[dy][dx - 1] = 600; a[dy][dx + 1] = 600
    a[dy - 1][dx] = 600; a[dy + 1][dx] = 600
  end
  for y = 1, GH - 2 do
    local up, mid, dn, out = a[y - 1], a[y], a[y + 1], b[y]
    for x = 1, GW - 2 do
      local v = (up[x] + dn[x] + mid[x - 1] + mid[x + 1]) * 0.5 - out[x]
      out[x] = v - v * 0.03125            -- damping
    end
  end
  a, b = b, a
  for y = 1, GH - 2 do
    local mid = a[y]
    for x = 1, GW - 2 do
      local v = mid[x]
      local sh = flr(v * 0.35)             -- height -> blue-cyan shade
      local r = 10 + sh
      if r < 0 then r = 0 elseif r > 120 then r = 120 end
      local g = 60 + sh
      if g < 0 then g = 0 elseif g > 255 then g = 255 end
      local bl = 120 + sh
      if bl < 20 then bl = 20 elseif bl > 255 then bl = 255 end
      rect(x * 2, y * 2, 2, 2, r, g, bl)
    end
  end
end
