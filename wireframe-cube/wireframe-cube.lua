-- Wireframe Cube: rotating 3D cubes drawn as projected edges.
local flr, sin, cos, random = math.floor, math.sin, math.cos, math.random
local V = { {-1,-1,-1},{1,-1,-1},{1,1,-1},{-1,1,-1},{-1,-1,1},{1,-1,1},{1,1,1},{-1,1,1} }
local E = { {1,2},{2,3},{3,4},{4,1},{5,6},{6,7},{7,8},{8,5},{1,5},{2,6},{3,7},{4,8} }
function setup()
  W, H = width(), height()
  cubes = {}
  for i = 1, 1 + random(0, 4) do
    cubes[i] = { cx = random(flr(W*0.2), flr(W*0.8)), cy = random(flr(H*0.25), flr(H*0.75)),
                 s = 10 + random(0, 18), sx = random() * 1.4 + 0.3, sy = random() * 1.4 + 0.3,
                 r = random(120,255), g = random(120,255), b = random(120,255) }
  end
end
function loop(t, frame)
  clear(0, 0, 0)
  for i = 1, #cubes do
    local c = cubes[i]
    local a, b2 = t * c.sx, t * c.sy
    local ca, sa, cb, sb = cos(a), sin(a), cos(b2), sin(b2)
    local px, py = {}, {}
    for k = 1, 8 do
      local x, y, z = V[k][1], V[k][2], V[k][3]
      local x1 = x * ca - z * sa
      local z1 = x * sa + z * ca
      local y1 = y * cb - z1 * sb
      local z2 = y * sb + z1 * cb
      local d = 3.2 / (3.2 + z2)
      px[k] = flr(c.cx + x1 * c.s * d)
      py[k] = flr(c.cy + y1 * c.s * d)
    end
    for k = 1, 12 do
      local e = E[k]
      line(px[e[1]], py[e[1]], px[e[2]], py[e[2]], c.r, c.g, c.b)
    end
  end
end
