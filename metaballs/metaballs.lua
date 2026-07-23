-- Metaballs: organic merging/splitting blobs, on a half-res field.
local flr, sin, cos, random = math.floor, math.sin, math.cos, math.random
function setup()
  W, H = width(), height()
  GW, GH = flr(W / 2), flr(H / 2)
  balls = {}
  for i = 1, 5 do
    balls[i] = { ax = random() * 6.28, ay = random() * 6.28,
                 sx = 0.25 + random() * 0.5, sy = 0.3 + random() * 0.55,
                 rx = W * (0.2 + random() * 0.22), ry = H * (0.18 + random() * 0.25),
                 s = 320 + random() * 520 }
  end
end
function loop(t, frame)
  local bx, by, bs = {}, {}, {}
  for i = 1, #balls do
    local b = balls[i]
    bx[i] = W * 0.5 + cos(b.ax + t * b.sx) * b.rx
    by[i] = H * 0.5 + sin(b.ay + t * b.sy) * b.ry
    bs[i] = b.s
  end
  local n = #balls
  for gy = 0, GH - 1 do
    local y = gy * 2
    for gx = 0, GW - 1 do
      local x = gx * 2
      local v = 0
      for i = 1, n do
        local dx, dy = x - bx[i], y - by[i]
        local d = dx * dx + dy * dy
        if d < 1 then d = 1 end
        v = v + bs[i] / d
      end
      if v > 1 then
        local q = v > 3 and 3 or v
        local f = (q - 1) * 0.5
        rect(x, y, 2, 2, flr(60 + 195 * f), flr(30 + 120 * (1 - f)), flr(150 + 105 * f))
      else
        rect(x, y, 2, 2, 0, 0, flr(18 * v))
      end
    end
  end
end
