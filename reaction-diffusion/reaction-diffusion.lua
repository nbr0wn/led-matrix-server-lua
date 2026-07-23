-- Reaction-Diffusion: Gray-Scott Turing patterns on a coarse grid.
local flr, random = math.floor, math.random
function setup()
  W, H = width(), height()
  S = 4
  GW, GH = flr(W / S), flr(H / S)
  u, v, u2, v2 = {}, {}, {}, {}
  for y = 0, GH - 1 do
    u[y], v[y], u2[y], v2[y] = {}, {}, {}, {}
    for x = 0, GW - 1 do u[y][x] = 1; v[y][x] = 0; u2[y][x] = 1; v2[y][x] = 0 end
  end
  for i = 1, 14 do
    local sx, sy = random(2, GW - 3), random(2, GH - 3)
    for dy = -1, 1 do for dx = -1, 1 do v[sy + dy][sx + dx] = 1 end end
  end
  F, K = 0.037, 0.06
end
function loop(t, frame)
  F = 0.030 + 0.014 * (0.5 + 0.5 * math.sin(t * 0.05))
  local DU, DV = 0.16, 0.08
  for step = 1, 4 do
    for y = 1, GH - 2 do
      local uu, vv = u[y], v[y]
      local uup, vup = u[y - 1], v[y - 1]
      local udn, vdn = u[y + 1], v[y + 1]
      local ou, ov = u2[y], v2[y]
      for x = 1, GW - 2 do
        local a, b = uu[x], vv[x]
        local lu = uup[x] + udn[x] + uu[x - 1] + uu[x + 1] - 4 * a
        local lv = vup[x] + vdn[x] + vv[x - 1] + vv[x + 1] - 4 * b
        local abb = a * b * b
        ou[x] = a + DU * lu - abb + F * (1 - a)
        ov[x] = b + DV * lv + abb - (F + K) * b
      end
    end
    u, u2 = u2, u
    v, v2 = v2, v
  end
  for y = 0, GH - 1 do
    local vv = v[y]
    for x = 0, GW - 1 do
      local b = vv[x] * 3
      if b > 1 then b = 1 elseif b < 0 then b = 0 end
      rect(x * S, y * S, S, S,
           flr(20 + 235 * b), flr(10 + 90 * b), flr(60 + 160 * (1 - b)))
    end
  end
end
