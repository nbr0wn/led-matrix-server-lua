-- Ant Colony: ants forage on evaporating pheromone trails and haul food back
-- to the queen. Pheromone lives on a quarter-res grid; ants steer by it, and
-- a laden ant always knows the way home so none get stranded.
local flr, sin, cos, random, atan = math.floor, math.sin, math.cos, math.random, math.atan
local NANT = 110
function setup()
  W, H = width(), height()
  S = 4
  GW, GH = flr(W / S), flr(H / S)
  phF, phH = {}, {}
  for y = 0, GH - 1 do
    phF[y], phH[y] = {}, {}
    for x = 0, GW - 1 do phF[y][x] = 0; phH[y][x] = 0 end
  end
  nx, ny = flr(W / 2), flr(H / 2)
  food = {}
  for i = 1, 4 do food[i] = { x = 0, y = 0, amt = 0, cap = 1 }; respawn(food[i]) end
  ants = {}
  for i = 1, NANT do
    ants[i] = { x = nx, y = ny, a = random() * 6.2832, carry = false, lost = 0 }
  end
  stores = 0
end
function respawn(f)
  repeat
    f.x = 12 + random() * (W - 24)
    f.y = 12 + random() * (H - 24)
  until (f.x - nx) ^ 2 + (f.y - ny) ^ 2 > 1600
  f.r = 4 + random() * 3
  f.amt = 220 + random() * 200
  f.cap = f.amt
end
local function sense(fld, x, y, a)
  local sx = flr((x + cos(a) * 5) / S)
  local sy = flr((y + sin(a) * 5) / S)
  if sx < 0 or sx >= GW or sy < 0 or sy >= GH then return 0 end
  return fld[sy][sx]
end
function loop(t, frame)
  for y = 0, GH - 1 do
    local rf, rh = phF[y], phH[y]
    for x = 0, GW - 1 do rf[x] = rf[x] * 0.985; rh[x] = rh[x] * 0.985 end
  end
  for i = 1, NANT do
    local a = ants[i]
    local fld = a.carry and phH or phF
    local fw = sense(fld, a.x, a.y, a.a)
    local lf = sense(fld, a.x, a.y, a.a - 0.5)
    local rt = sense(fld, a.x, a.y, a.a + 0.5)
    if fw >= lf and fw >= rt then
    elseif lf > rt then a.a = a.a - 0.4 else a.a = a.a + 0.4 end
    -- goal steering: laden ants head for the queen, foragers that have
    -- searched too long give up on the trail and beeline to the nearest pile
    local gx, gy, pull
    if a.carry then
      gx, gy = nx, ny
      pull = (fw < 8 and lf < 8 and rt < 8) and 0.34 or 0.11
    elseif a.lost > 420 then
      local best, bd = nil, 1e18
      for k = 1, 4 do
        local f = food[k]
        if f.amt > 0 then
          local d = (f.x - a.x) ^ 2 + (f.y - a.y) ^ 2
          if d < bd then bd = d; best = f end
        end
      end
      if best then gx, gy, pull = best.x, best.y, 0.30 end
    end
    if gx then
      local d = atan(gy - a.y, gx - a.x) - a.a
      while d > 3.1416 do d = d - 6.2832 end
      while d < -3.1416 do d = d + 6.2832 end
      a.a = a.a + d * pull + (random() - 0.5) * 0.18
    else
      a.a = a.a + (random() - 0.5) * 0.6
    end
    a.lost = a.carry and 0 or a.lost + 1
    a.x = a.x + cos(a.a) * 1.2
    a.y = a.y + sin(a.a) * 1.2
    if a.x < 1 then a.x = 1; a.a = 3.1416 - a.a end
    if a.x > W - 2 then a.x = W - 2; a.a = 3.1416 - a.a end
    if a.y < 1 then a.y = 1; a.a = -a.a end
    if a.y > H - 2 then a.y = H - 2; a.a = -a.a end
    local cx, cy = flr(a.x / S), flr(a.y / S)
    if cx >= 0 and cx < GW and cy >= 0 and cy < GH then
      local fld2 = a.carry and phF or phH
      local v = fld2[cy][cx] + 40
      fld2[cy][cx] = v > 255 and 255 or v
    end
    if a.carry then
      if (a.x - nx) ^ 2 + (a.y - ny) ^ 2 < 25 then
        a.carry = false; a.a = a.a + 3.1416; a.lost = 0
        stores = stores + 1
      end
    else
      for k = 1, 4 do
        local f = food[k]
        local fr = f.r * math.sqrt((f.amt > 0 and f.amt or 0) / f.cap)
        if fr < 1.2 then fr = 1.2 end
        if f.amt > 0 and (a.x - f.x) ^ 2 + (a.y - f.y) ^ 2 < fr * fr then
          a.carry = true; f.amt = f.amt - 1; a.a = a.a + 3.1416
          if f.amt <= 0 then respawn(f) end
          break
        end
      end
    end
  end
  for y = 0, GH - 1 do
    local rf, rh = phF[y], phH[y]
    for x = 0, GW - 1 do
      rect(x * S, y * S, S, S, 0, flr(rf[x]), flr(rh[x] * 0.7))
    end
  end
  for k = 1, 4 do
    local f = food[k]
    if f.amt > 0 then
      local fr = f.r * math.sqrt(f.amt / f.cap)
      if fr < 1.2 then fr = 1.2 end
      circle(flr(f.x), flr(f.y), flr(fr), 230, 200, 40)
    end
  end
  circle(nx, ny, 5, 62, 50, 40)
  local q = flr(205 + 50 * sin(t * 2))
  setpixel(nx, ny - 5, 255, 250, 225)
  rect(nx - 1, ny - 1, 3, 4, q, flr(q * 0.8), 60)
  for i = 1, NANT do
    local a = ants[i]
    if a.carry then setpixel(flr(a.x), flr(a.y), 255, 240, 120)
    else setpixel(flr(a.x), flr(a.y), 220, 60, 40) end
  end
end
