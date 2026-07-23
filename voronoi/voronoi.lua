-- Voronoi: animated Voronoi cells with glowing edges. Nearest-site search on a
-- quarter-res grid, which is all the detail the cell edges need.
local flr, sin, cos, random, sqrt = math.floor, math.sin, math.cos, math.random, math.sqrt
local N = 9
function setup()
  W, H = width(), height()
  S = 3
  GW, GH = flr(W / S), flr(H / S)
  site = {}
  for i = 1, N do
    site[i] = { ax = random() * 6.28, ay = random() * 6.28,
                sx = 0.16 + random() * 0.4, sy = 0.18 + random() * 0.42,
                rx = W * 0.34, ry = H * 0.34,
                r = random(60, 255), g = random(60, 255), b = random(60, 255) }
  end
end
function loop(t, frame)
  local px, py = {}, {}
  for i = 1, N do
    local s = site[i]
    px[i] = W * 0.5 + cos(s.ax + t * s.sx) * s.rx
    py[i] = H * 0.5 + sin(s.ay + t * s.sy) * s.ry
  end
  for gy = 0, GH - 1 do
    local y = gy * S
    for gx = 0, GW - 1 do
      local x = gx * S
      local b1, b2, bi = 1e18, 1e18, 1
      for i = 1, N do
        local dx, dy = x - px[i], y - py[i]
        local d = dx * dx + dy * dy
        if d < b1 then b2 = b1; b1 = d; bi = i
        elseif d < b2 then b2 = d end
      end
      local s = site[bi]
      -- how close the two nearest sites are == how close we are to an edge
      local edge = sqrt(b2) - sqrt(b1)
      if edge < 1.0 then
        rect(x, y, S, S, 255, 255, 255)
      else
        local f = 0.55 + 0.45 / (1 + b1 * 0.0022)
        rect(x, y, S, S, flr(s.r * f), flr(s.g * f), flr(s.b * f))
      end
    end
  end
end
