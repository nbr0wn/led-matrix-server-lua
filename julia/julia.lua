-- Julia Set: animated Julia fractal with a morphing c parameter.
-- Iterated on a half-res grid. Fast-escaping regions fade to black exactly as
-- the built-in mode does, so only the filaments near the set boundary glow.
local flr, sin, cos = math.floor, math.sin, math.cos
local MAXIT = 48

function setup()
  W, H = width(), height()
  GW, GH = flr(W / 2), flr(H / 2)
  local scale = 3.0 / H
  xs, ys = {}, {}
  for gx = 0, GW - 1 do xs[gx] = (gx * 2 - W * 0.5) * scale end
  for gy = 0, GH - 1 do ys[gy] = (gy * 2 - H * 0.5) * scale end
  PAL = {}
end

function loop(t, frame)
  local cr = 0.7885 * cos(t * 0.3)
  local ci = 0.7885 * sin(t * 0.3)
  -- Rebuild the escape-time palette each frame: the hue drifts with t.
  local off = t * 0.1
  for i = 0, MAXIT - 1 do
    local f = i / MAXIT
    local h = f + off
    h = h - flr(h)
    local x = h * 6
    local k = flr(x)
    local fr = x - k
    local q, w = 255 * (1 - fr), 255 * fr
    local r, g, b
    if k == 0 then r, g, b = 255, w, 0 elseif k == 1 then r, g, b = q, 255, 0
    elseif k == 2 then r, g, b = 0, 255, w elseif k == 3 then r, g, b = 0, q, 255
    elseif k == 4 then r, g, b = w, 0, 255 else r, g, b = 255, 0, q end
    PAL[i] = { flr(r * f), flr(g * f), flr(b * f) }
  end
  PAL[MAXIT] = { 0, 0, 0 }                     -- inside the set

  for gy = 0, GH - 1 do
    local y0 = ys[gy]
    local py = gy * 2
    for gx = 0, GW - 1 do
      local zx, zy = xs[gx], y0
      local i = 0
      while i < MAXIT do
        local x2, y2 = zx * zx, zy * zy
        if x2 + y2 > 4 then break end
        zy = 2 * zx * zy + ci
        zx = x2 - y2 + cr
        i = i + 1
      end
      local p = PAL[i]
      rect(gx * 2, py, 2, 2, p[1], p[2], p[3])
    end
  end
end
