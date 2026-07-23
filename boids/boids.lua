-- Boids: flocking swarm (separation / alignment / cohesion).
local flr, sin, cos, sqrt, random, atan = math.floor, math.sin, math.cos, math.sqrt, math.random, math.atan
local N = 90
function setup()
  W, H = width(), height()
  b = {}
  for i = 1, N do
    local a = random() * 6.2832
    b[i] = { x = random() * W, y = random() * H, vx = cos(a) * 1.2, vy = sin(a) * 1.2,
             h = random() }
  end
end
function loop(t, frame)
  clear(0, 0, 0)
  for i = 1, N do
    local me = b[i]
    local cxs, cys, vxs, vys, sxs, sys, n = 0, 0, 0, 0, 0, 0, 0
    for j = 1, N do
      if j ~= i then
        local o = b[j]
        local dx, dy = o.x - me.x, o.y - me.y
        local d2 = dx * dx + dy * dy
        if d2 < 900 then
          n = n + 1
          cxs = cxs + o.x; cys = cys + o.y
          vxs = vxs + o.vx; vys = vys + o.vy
          if d2 < 100 and d2 > 0.01 then
            sxs = sxs - dx / d2 * 14
            sys = sys - dy / d2 * 14
          end
        end
      end
    end
    if n > 0 then
      me.vx = me.vx + ((cxs / n) - me.x) * 0.0009 + ((vxs / n) - me.vx) * 0.05 + sxs * 0.02
      me.vy = me.vy + ((cys / n) - me.y) * 0.0009 + ((vys / n) - me.vy) * 0.05 + sys * 0.02
    end
    -- steer away from the edges rather than wrapping, so the flock stays whole
    if me.x < 12 then me.vx = me.vx + 0.06 elseif me.x > W - 12 then me.vx = me.vx - 0.06 end
    if me.y < 10 then me.vy = me.vy + 0.06 elseif me.y > H - 10 then me.vy = me.vy - 0.06 end
    local sp = sqrt(me.vx * me.vx + me.vy * me.vy)
    if sp > 1.7 then me.vx = me.vx / sp * 1.7; me.vy = me.vy / sp * 1.7 end
    if sp < 0.7 and sp > 0.01 then me.vx = me.vx / sp * 0.7; me.vy = me.vy / sp * 0.7 end
    me.x = me.x + me.vx
    me.y = me.y + me.vy
    if me.x < 0 then me.x = 0 elseif me.x > W - 1 then me.x = W - 1 end
    if me.y < 0 then me.y = 0 elseif me.y > H - 1 then me.y = H - 1 end
    local h = (me.h + t * 0.02) % 1
    local r, g, bl
    if h < 0.5 then r, g, bl = flr(120 + h * 2 * 135), 255, 140
    else r, g, bl = 255, flr(255 - (h - 0.5) * 2 * 150), 200 end
    -- a two-pixel body pointing along travel reads as a bird, not a dot
    local hx, hy = flr(me.x), flr(me.y)
    setpixel(hx, hy, r, g, bl)
    setpixel(hx - (me.vx > 0 and 1 or -1), hy, flr(r * 0.45), flr(g * 0.45), flr(bl * 0.45))
  end
end
