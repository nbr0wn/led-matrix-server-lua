-- Starfield: warp starfield, stars rushing out from the centre as streaks.
local flr, random = math.floor, math.random
local N, SPEED = 900, 6.0
local function newstar(far)
  return { x = (random() - 0.5) * 512, y = (random() - 0.5) * 256,
           z = far and random() * 256 or 256,
           r = random(160, 255), g = random(160, 255), b = random(200, 255) }
end
function setup()
  W, H = width(), height()
  cx, cy = W / 2, H / 2
  stars = {}
  for i = 1, N do stars[i] = newstar(true) end
end
function loop(t, frame)
  clear(0, 0, 0)
  for i = 1, N do
    local s = stars[i]
    local pz = s.z
    s.z = s.z - SPEED
    if s.z <= 1 then stars[i] = newstar(false); s = stars[i]; pz = s.z + SPEED end
    local k, pk = 100 / s.z, 100 / pz
    local f = 1 - s.z / W
    if f < 0 then f = 0 end
    line(flr(cx + s.x * pk), flr(cy + s.y * pk), flr(cx + s.x * k), flr(cy + s.y * k),
         flr(s.r * f), flr(s.g * f), flr(s.b * f))
  end
end
