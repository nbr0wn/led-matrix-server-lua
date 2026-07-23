-- Vortex: hypnotic rotating multi-arm spiral, half-res field.
local flr, sin, cos, sqrt, atan = math.floor, math.sin, math.cos, math.sqrt, math.atan
local ARMS = 5
function setup()
  W, H = width(), height()
  GW, GH = flr(W / 2), flr(H / 2)
  ang, rad = {}, {}
  local cx, cy = W / 2, H / 2
  for gy = 0, GH - 1 do
    local ra, rr = {}, {}
    for gx = 0, GW - 1 do
      local dx, dy = gx * 2 - cx, gy * 2 - cy
      ra[gx] = atan(dy, dx)
      rr[gx] = sqrt(dx * dx + dy * dy)
    end
    ang[gy], rad[gy] = ra, rr
  end
end
function loop(t, frame)
  for gy = 0, GH - 1 do
    local ra, rr = ang[gy], rad[gy]
    local py = gy * 2
    for gx = 0, GW - 1 do
      local v = sin(ra[gx] * ARMS + rr[gx] * 0.22 - t * 2.2)
      local f = (v + 1) * 0.5
      local d = rr[gx] * 0.011
      if d > 1 then d = 1 end
      local sh = 1 - d * 0.55
      rect(gx * 2, py, 2, 2,
           flr(255 * f * sh), flr(60 * f * sh), flr(200 * (1 - f) * sh))
    end
  end
end
