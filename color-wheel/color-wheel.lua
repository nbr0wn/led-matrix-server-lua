-- Color Wheel: rotating angular hue with pulsing radial rings.
local flr, sin, sqrt, atan = math.floor, math.sin, math.sqrt, math.atan
function setup()
  W, H = width(), height()
  S = 2
  GW, GH = flr(W / S), flr(H / S)
  ha, rr = {}, {}
  local cx, cy = W / 2, H / 2
  for gy = 0, GH - 1 do
    local a, r = {}, {}
    for gx = 0, GW - 1 do
      local dx, dy = gx * S - cx, gy * S - cy
      a[gx] = (atan(dy, dx) / 6.28318) % 1
      r[gx] = sqrt(dx * dx + dy * dy)
    end
    ha[gy], rr[gy] = a, r
  end
  HR, HG, HB = {}, {}, {}
  for i = 0, 511 do
    local x = (i / 512) * 6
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
  local spin = t * 0.12
  for gy = 0, GH - 1 do
    local a, r = ha[gy], rr[gy]
    local y = gy * S
    for gx = 0, GW - 1 do
      local i = flr(((a[gx] + spin) % 1) * 512)
      if i > 511 then i = 511 end
      local ring = 0.55 + 0.45 * sin(r[gx] * 0.42 - t * 3)
      rect(gx * S, y, S, S,
           flr(HR[i] * ring), flr(HG[i] * ring), flr(HB[i] * ring))
    end
  end
end
