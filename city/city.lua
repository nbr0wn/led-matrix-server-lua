-- City: top-down city. Cars drive a street grid, blocks grow buildings, and
-- night lights the windows, streetlights and headlights.
local flr, sin, random = math.floor, math.sin, math.random
local BLK, ROAD = 16, 4
function setup()
  W, H = width(), height()
  CX, CY = flr(W / BLK), flr(H / BLK)
  blk = {}
  for by = 0, CY - 1 do
    blk[by] = {}
    for bx = 0, CX - 1 do
      blk[by][bx] = { h = random() < 0.22 and 0 or random(1, 8), park = random() < 0.14,
                      hue = random(0, 2) }
    end
  end
  cars = {}
  for i = 1, 26 do
    local horiz = random() < 0.5
    cars[i] = { horiz = horiz,
                lane = random(0, (horiz and CY or CX) - 1),
                p = random() * (horiz and W or H),
                sp = (random() < 0.5 and 1 or -1) * (14 + random() * 26),
                em = random() < 0.12 }
  end
  grow = 0
end
function loop(t, frame)
  local day = 0.5 + 0.5 * sin(t * 0.07)
  local night = day < 0.42
  local lite = 0.30 + 0.70 * day
  grow = grow + 1
  if grow > 90 then
    grow = 0
    local b = blk[random(0, CY - 1)][random(0, CX - 1)]
    if b.h < 8 then b.h = b.h + 1 else b.h = 0 end
  end
  clear(flr(26 * lite), flr(26 * lite), flr(30 * lite))
  for by = 0, CY - 1 do
    for bx = 0, CX - 1 do
      local b = blk[by][bx]
      local x0, y0 = bx * BLK + ROAD, by * BLK + ROAD
      local s = BLK - ROAD
      if b.park then
        rect(x0, y0, s, s, flr(20 * lite), flr(90 * lite), flr(30 * lite))
      elseif b.h > 0 then
        local v = 40 + b.h * 14
        local r, g, bl = v, v, v + 10
        if b.hue == 1 then r, g, bl = v + 14, v - 6, v - 10
        elseif b.hue == 2 then r, g, bl = v - 8, v, v + 18 end
        rect(x0, y0, s, s, flr(r * lite), flr(g * lite), flr(bl * lite))
        if night then                                  -- lit windows
          for wy = y0 + 1, y0 + s - 2, 3 do
            for wx = x0 + 1, x0 + s - 2, 3 do
              if ((wx * 7 + wy * 13 + b.h) % 5) < 2 then
                setpixel(wx, wy, 255, 220, 130)
              end
            end
          end
        end
      else
        rect(x0, y0, s, s, flr(46 * lite), flr(42 * lite), flr(38 * lite))
      end
    end
  end
  if night then
    for by = 0, CY - 1 do
      for bx = 0, CX - 1 do
        setpixel(bx * BLK + 1, by * BLK + 1, 255, 230, 160)
      end
    end
  end
  for i = 1, #cars do
    local c = cars[i]
    c.p = c.p + c.sp / 60
    local span = c.horiz and W or H
    if c.p < 0 then c.p = c.p + span elseif c.p >= span then c.p = c.p - span end
    local r, g, b = 200, 200, 210
    if c.em then
      if (flr(t * 6) % 2) == 0 then r, g, b = 255, 40, 40 else r, g, b = 40, 80, 255 end
    end
    local px, py
    if c.horiz then
      px, py = flr(c.p), c.lane * BLK + 1 + (c.sp > 0 and 0 or 2)
    else
      px, py = c.lane * BLK + 1 + (c.sp > 0 and 0 or 2), flr(c.p)
    end
    setpixel(px, py, r, g, b)
    if night then                                    -- headlight throw
      local d = c.sp > 0 and 1 or -1
      if c.horiz then setpixel(px + d, py, 255, 245, 190)
      else setpixel(px, py + d, 255, 245, 190) end
    end
  end
end
