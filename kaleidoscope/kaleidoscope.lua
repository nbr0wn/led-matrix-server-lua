-- Kaleidoscope: 6-fold mirrored, folded plasma.
local flr, sin, cos, sqrt, atan, abs = math.floor, math.sin, math.cos, math.sqrt, math.atan, math.abs
function setup()
  W, H = width(), height()
  S = 2
  GW, GH = flr(W / S), flr(H / S)
  fa, fr = {}, {}
  local cx, cy = W / 2, H / 2
  local SEG = 3.14159265 / 3                    -- 6-fold wedge
  for gy = 0, GH - 1 do
    local ra, rr = {}, {}
    for gx = 0, GW - 1 do
      local dx, dy = gx * S - cx, gy * S - cy
      local a = atan(dy, dx) % SEG
      if a > SEG * 0.5 then a = SEG - a end      -- mirror inside the wedge
      ra[gx] = a
      rr[gx] = sqrt(dx * dx + dy * dy)
    end
    fa[gy], fr[gy] = ra, rr
  end
  HR, HG, HB = {}, {}, {}
  for i = 0, 511 do
    local h = i / 512
    local x = h * 6
    local k = flr(x)
    local f = x - k
    local q, w = flr(255 * (1 - f)), flr(255 * f)
    if k == 0 then HR[i], HG[i], HB[i] = 255, w, 0
    elseif k == 1 then HR[i], HG[i], HB[i] = q, 255, 0
    elseif k == 2 then HR[i], HG[i], HB[i] = 0, 255, w
    elseif k == 3 then HR[i], HG[i], HB[i] = 0, q, 255
    elseif k == 4 then HR[i], HG[i], HB[i] = w, 0, 255
    else HR[i], HG[i], HB[i] = 255, 0, q end
  end
end
function loop(t, frame)
  for gy = 0, GH - 1 do
    local ra, rr = fa[gy], fr[gy]
    local y = gy * S
    for gx = 0, GW - 1 do
      local a, r = ra[gx], rr[gx]
      local v = sin(r * 0.16 - t * 1.4) + sin(a * 7 + t) + sin(r * 0.07 + a * 3 - t * 0.6)
      local i = flr((v + 3) * 85)
      if i < 0 then i = 0 elseif i > 511 then i = 511 end
      rect(gx * S, y, S, S, HR[i], HG[i], HB[i])
    end
  end
end
