-- Flow Field: particles streaming along a noise flow field, drawn as streaks.
local flr, sin, cos, random = math.floor, math.sin, math.cos, math.random
local N = 700
function setup()
  W, H = width(), height()
  p = {}
  for i = 1, N do
    p[i] = { x = random() * W, y = random() * H, h = random() }
  end
end
function loop(t, frame)
  clear(0, 0, 0)
  local t1, t2 = t * 0.25, t * 0.17
  for i = 1, N do
    local q = p[i]
    local a = sin(q.x * 0.021 + t1) * 2.2 + cos(q.y * 0.026 - t2) * 2.2
    local px, py = q.x, q.y
    q.x = q.x + cos(a) * 1.35
    q.y = q.y + sin(a) * 1.35
    if q.x < 0 or q.x >= W or q.y < 0 or q.y >= H then
      q.x, q.y = random() * W, random() * H
      q.h = random()
      px, py = q.x, q.y
    end
    local h = (q.h + t * 0.03) % 1
    local r, g, b
    if h < 0.33 then r, g, b = 255, flr(h * 3 * 200), 90
    elseif h < 0.66 then r, g, b = flr((0.66 - h) * 3 * 200), 240, 200
    else r, g, b = 90, flr((1 - h) * 3 * 200), 255 end
    line(flr(px), flr(py), flr(q.x), flr(q.y), r, g, b)
  end
end
