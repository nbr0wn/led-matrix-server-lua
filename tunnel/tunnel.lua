-- Tunnel: demoscene checkerboard tunnel. Angle and depth per pixel never
-- change, so they are computed once in setup(); each frame is a table lookup.
local flr, sqrt, atan, min = math.floor, math.sqrt, math.atan, math.min
function setup()
  W, H = width(), height()
  GW, GH = flr(W / 2), flr(H / 2)
  ang, dep, sh = {}, {}, {}
  local cx, cy = W / 2, H / 2
  for gy = 0, GH - 1 do
    local ra, rd, rs = {}, {}, {}
    for gx = 0, GW - 1 do
      local dx, dy = gx * 2 - cx, gy * 2 - cy
      local d = sqrt(dx * dx + dy * dy)
      if d < 1 then d = 1 end
      ra[gx] = flr(atan(dy, dx) / math.pi * 16) % 32
      rd[gx] = flr(900 / d)
      rs[gx] = min(255, flr(d * 6))         -- darker toward the vanishing point
    end
    ang[gy], dep[gy], sh[gy] = ra, rd, rs
  end
end
function loop(t, frame)
  local off = flr(t * 30)
  for gy = 0, GH - 1 do
    local ra, rd, rs = ang[gy], dep[gy], sh[gy]
    local py = gy * 2
    for gx = 0, GW - 1 do
      local chk = (ra[gx] + flr((rd[gx] + off) / 8)) % 2
      local v = rs[gx]
      if chk == 0 then
        rect(gx * 2, py, 2, 2, v, flr(v * 0.35), flr(v * 0.1))
      else
        rect(gx * 2, py, 2, 2, flr(v * 0.15), flr(v * 0.25), v)
      end
    end
  end
end
