-- Orbital Colony: a modular station spins and grows above a rotating planet;
-- shuttles dock, satellites orbit.
local flr, sin, cos, random, sqrt = math.floor, math.sin, math.cos, math.random, math.sqrt
function setup()
  W, H = width(), height()
  cx, cy = flr(W / 2), flr(H * 0.34)
  mods = {}
  for i = 1, 7 do                                   -- start as a real station
    mods[i] = { a = random() * 6.2832, r = 8 + random() * 20, kind = random(0, 3) }
  end
  grow = 0
  sats = {}
  for i = 1, 5 do
    sats[i] = { a = random() * 6.2832, r = 46 + random() * 26, sp = 0.2 + random() * 0.5,
                sq = 0.55 + random() * 0.4 }
  end
  shuttle = { t = 0, live = false }
end
function loop(t, frame)
  grow = grow + 1
  if grow > 150 and #mods < 16 then
    grow = 0
    mods[#mods + 1] = { a = random() * 6.2832, r = 8 + random() * 20, kind = random(0, 3) }
  end
  clear(0, 0, 0)
  for i = 1, 70 do                                  -- starfield
    local sx = (i * 71) % W
    local sy = (i * 37) % H
    local v = 60 + (i * 53) % 150
    setpixel(sx, sy, v, v, v + 20)
  end
  -- planet below, with a terminator and night-side city lights
  -- the planet fills the bottom edge; only its upper limb is on screen
  local pr = flr(H * 1.15)
  local pcx, pcy = flr(W / 2), H + pr - flr(H * 0.26)
  for y = -pr, pr, 1 do
    local py = pcy + y
    if py >= 0 and py < H then
      local half = flr(sqrt(pr * pr - y * y))
      for x = -half, half, 1 do
        local px = pcx + x
        local lit = (x * 0.7 - y * 0.3) / pr + sin(t * 0.05)
        if lit > 0 then
          local f = lit
          if f > 1 then f = 1 end
          setpixel(px, py, flr(30 + 60 * f), flr(70 + 110 * f), flr(50 + 70 * f))
        else
          setpixel(px, py, 6, 12, 20)
          if ((px * 13 + py * 7) % 37) == 0 then setpixel(px, py, 220, 180, 90) end
        end
      end
    end
  end
  local spin = t * 0.35
  for i = 1, #mods do
    local m = mods[i]
    local a = m.a + spin
    local mx, my = flr(cx + cos(a) * m.r), flr(cy + sin(a) * m.r * 0.75)
    line(cx, cy, mx, my, 90, 100, 120)
    if m.kind == 0 then rect(mx - 2, my - 2, 5, 5, 190, 200, 215)       -- habitat
    elseif m.kind == 1 then                                             -- solar wing
      local sa = t * 0.2
      line(flr(mx - cos(sa) * 6), flr(my - sin(sa) * 4),
           flr(mx + cos(sa) * 6), flr(my + sin(sa) * 4), 60, 90, 220)
    elseif m.kind == 2 then rect(mx - 3, my - 1, 7, 3, 200, 120, 90)    -- radiator
    else circle(mx, my, 3, 90, 220, 120) end                            -- greenhouse
    if (flr(t * 3) % 2) == 0 then setpixel(mx, my, 255, 120, 120) end
  end
  circle(cx, cy, 4, 220, 225, 235)
  for i = 1, #sats do
    local s = sats[i]
    local a = s.a + t * s.sp
    setpixel(flr(cx + cos(a) * s.r), flr(cy + sin(a) * s.r * s.sq), 180, 255, 200)
  end
  if not shuttle.live then
    if random() < 0.01 then shuttle.live = true; shuttle.t = 0 end
  else
    shuttle.t = shuttle.t + 0.006
    if shuttle.t >= 1 then shuttle.live = false end
    local u = shuttle.t
    local sx = flr(-10 + u * (cx + 10))
    local sy = flr(H * 0.9 - u * (H * 0.9 - cy))
    line(sx - 3, sy, sx, sy, 255, 200, 90)
    setpixel(sx, sy, 255, 255, 220)
  end
end
