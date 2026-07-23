-- Bouncing Balls: coloured balls bouncing around the canvas.
local flr, random = math.floor, math.random
function setup()
  W, H = width(), height()
  balls = {}
  for i = 1, 14 do
    local r = 2 + random(0, 4)
    balls[i] = { x = random(r, W - r), y = random(r, H - r),
                 vx = (random() * 2 - 1) * 60, vy = (random() * 2 - 1) * 60,
                 r = r, cr = random(80, 255), cg = random(80, 255), cb = random(80, 255) }
  end
end
function loop(t, frame)
  clear(0, 0, 0)
  local dt = 1 / 60
  for i = 1, #balls do
    local b = balls[i]
    b.x = b.x + b.vx * dt
    b.y = b.y + b.vy * dt
    if b.x < b.r then b.x = b.r; b.vx = -b.vx end
    if b.x > W - 1 - b.r then b.x = W - 1 - b.r; b.vx = -b.vx end
    if b.y < b.r then b.y = b.r; b.vy = -b.vy end
    if b.y > H - 1 - b.r then b.y = H - 1 - b.r; b.vy = -b.vy end
    circle(flr(b.x), flr(b.y), b.r, b.cr, b.cg, b.cb)
  end
end
