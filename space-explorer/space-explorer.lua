-- Space Explorer: an AI ship roams a scrolling solar system, mines planets for
-- fuel and ammo, fights enemies, and warps onward. Camera follows the ship.
local flr, sin, cos, sqrt, atan, random = math.floor, math.sin, math.cos, math.sqrt, math.atan, math.random
local WW, WH = 560, 400
function setup()
  W, H = width(), height()
  ship = { x = WW / 2, y = WH / 2, vx = 0, vy = 0, a = 0, fuel = 1, hp = 1, ammo = 12, cd = 0 }
  planets = {}
  for i = 1, 7 do
    planets[i] = { x = random(40, WW - 40), y = random(40, WH - 40), r = random(6, 13),
                   kind = random(0, 1), res = 1 }
  end
  enemies = {}
  for i = 1, 4 do
    enemies[i] = { x = random(40, WW - 40), y = random(40, WH - 40),
                   vx = 0, vy = 0, hp = 3, cd = random(0, 60) }
  end
  bullets = {}
  stars = {}
  for i = 1, 120 do
    stars[i] = { x = random() * WW, y = random() * WH, v = 60 + random(0, 180) }
  end
  target = nil
end
local function nearest(list, x, y, pred)
  local best, bd = nil, 1e18
  for i = 1, #list do
    local o = list[i]
    if (not pred) or pred(o) then
      local d = (o.x - x) ^ 2 + (o.y - y) ^ 2
      if d < bd then bd = d; best = o end
    end
  end
  return best, sqrt(bd)
end
function loop(t, frame)
  -- pick a goal: fight if armed and something is close, else mine, else roam
  local foe, fd = nearest(enemies, ship.x, ship.y)
  local goal
  if foe and fd < 120 and ship.ammo > 0 then
    goal = foe
  else
    goal = nearest(planets, ship.x, ship.y, function(p) return p.res > 0.05 end)
  end
  if goal then
    local want = atan(goal.y - ship.y, goal.x - ship.x)
    local d = want - ship.a
    while d > 3.1416 do d = d - 6.2832 end
    while d < -3.1416 do d = d + 6.2832 end
    ship.a = ship.a + d * 0.09
    ship.vx = ship.vx + cos(ship.a) * 0.05
    ship.vy = ship.vy + sin(ship.a) * 0.05
  end
  ship.vx = ship.vx * 0.985; ship.vy = ship.vy * 0.985
  ship.x = ship.x + ship.vx; ship.y = ship.y + ship.vy
  if ship.x < 8 then ship.x = 8; ship.vx = -ship.vx end
  if ship.x > WW - 8 then ship.x = WW - 8; ship.vx = -ship.vx end
  if ship.y < 8 then ship.y = 8; ship.vy = -ship.vy end
  if ship.y > WH - 8 then ship.y = WH - 8; ship.vy = -ship.vy end
  ship.fuel = ship.fuel - 0.0004
  for i = 1, #planets do
    local p = planets[i]
    if p.res > 0 and (p.x - ship.x) ^ 2 + (p.y - ship.y) ^ 2 < (p.r + 6) ^ 2 then
      p.res = p.res - 0.004
      if p.kind == 0 then ship.fuel = ship.fuel + 0.004
      else ship.ammo = ship.ammo + 0.06 end
    end
    if p.res <= 0 and random() < 0.002 then p.res = 1 end
  end
  if ship.fuel > 1 then ship.fuel = 1 end
  if ship.fuel <= 0 then ship.fuel = 1; ship.hp = ship.hp - 0.2 end
  ship.cd = ship.cd - 1
  if foe and fd < 110 and ship.ammo >= 1 and ship.cd <= 0 then
    ship.cd = 14
    ship.ammo = ship.ammo - 1
    bullets[#bullets + 1] = { x = ship.x, y = ship.y,
                              vx = cos(ship.a) * 3.2, vy = sin(ship.a) * 3.2, mine = true, life = 90 }
  end
  for i = 1, #enemies do
    local e = enemies[i]
    local d = sqrt((ship.x - e.x) ^ 2 + (ship.y - e.y) ^ 2)
    if d < 150 and d > 1 then
      e.vx = e.vx + (ship.x - e.x) / d * 0.03
      e.vy = e.vy + (ship.y - e.y) / d * 0.03
      e.cd = e.cd - 1
      if e.cd <= 0 and d < 90 then
        e.cd = 60
        bullets[#bullets + 1] = { x = e.x, y = e.y, vx = (ship.x - e.x) / d * 2.2,
                                  vy = (ship.y - e.y) / d * 2.2, mine = false, life = 90 }
      end
    end
    e.vx = e.vx * 0.97; e.vy = e.vy * 0.97
    e.x = e.x + e.vx; e.y = e.y + e.vy
  end
  for i = #bullets, 1, -1 do
    local b = bullets[i]
    b.x = b.x + b.vx; b.y = b.y + b.vy; b.life = b.life - 1
    local dead = b.life <= 0
    if b.mine then
      for k = #enemies, 1, -1 do
        local e = enemies[k]
        if (e.x - b.x) ^ 2 + (e.y - b.y) ^ 2 < 25 then
          e.hp = e.hp - 1
          dead = true
          if e.hp <= 0 then
            table.remove(enemies, k)
            enemies[#enemies + 1] = { x = random(40, WW - 40), y = random(40, WH - 40),
                                      vx = 0, vy = 0, hp = 3, cd = 60 }
          end
          break
        end
      end
    elseif (ship.x - b.x) ^ 2 + (ship.y - b.y) ^ 2 < 25 then
      ship.hp = ship.hp - 0.08
      dead = true
    end
    if dead then table.remove(bullets, i) end
  end
  if ship.hp <= 0 then setup(); return end

  local camx = ship.x - W / 2
  local camy = ship.y - H / 2
  if camx < 0 then camx = 0 elseif camx > WW - W then camx = WW - W end
  if camy < 0 then camy = 0 elseif camy > WH - H then camy = WH - H end
  clear(0, 0, 0)
  for i = 1, #stars do
    local s = stars[i]
    local sx = flr(s.x - camx * (s.v / 240))
    local sy = flr(s.y - camy * (s.v / 240))
    if sx >= 0 and sx < W and sy >= 0 and sy < H then
      local v = flr(60 + s.v * 0.6)
      setpixel(sx, sy, v, v, v)
    end
  end
  for i = 1, #planets do
    local p = planets[i]
    local px, py = flr(p.x - camx), flr(p.y - camy)
    if px > -20 and px < W + 20 and py > -20 and py < H + 20 then
      local f = 0.35 + 0.65 * p.res
      if p.kind == 0 then circle(px, py, p.r, flr(30 * f), flr(180 * f), flr(70 * f))
      else circle(px, py, p.r, flr(200 * f), flr(150 * f), flr(30 * f)) end
      circle(px - flr(p.r / 3), py - flr(p.r / 3), flr(p.r / 2),
             flr(80 * f), flr(220 * f), flr(120 * f))
      if p.res > 0.05 then
        local wbar = flr(p.r * 2 * p.res)
        line(px - p.r, py - p.r - 3, px - p.r + wbar, py - p.r - 3, 90, 255, 140)
      end
    end
  end
  for i = 1, #enemies do
    local e = enemies[i]
    local ex, ey = flr(e.x - camx), flr(e.y - camy)
    if ex > -6 and ex < W + 6 and ey > -6 and ey < H + 6 then
      circle(ex, ey, 2, 255, 60, 50)
      setpixel(ex, ey, 255, 200, 120)
    end
  end
  for i = 1, #bullets do
    local b = bullets[i]
    local bx, by = flr(b.x - camx), flr(b.y - camy)
    if b.mine then setpixel(bx, by, 140, 255, 255) else setpixel(bx, by, 255, 140, 60) end
  end
  local sx, sy = flr(ship.x - camx), flr(ship.y - camy)
  local ca, sa = cos(ship.a), sin(ship.a)
  line(flr(sx + ca * 4), flr(sy + sa * 4), flr(sx - ca * 3 - sa * 2), flr(sy - sa * 3 + ca * 2), 200, 230, 255)
  line(flr(sx + ca * 4), flr(sy + sa * 4), flr(sx - ca * 3 + sa * 2), flr(sy - sa * 3 - ca * 2), 200, 230, 255)
  setpixel(sx, sy, 255, 255, 255)
  -- HUD: fuel (green) and hull (red) across the top, ammo pips bottom-left
  line(1, 1, flr(1 + (W - 3) * ship.fuel), 1, 60, 255, 90)
  line(1, 3, flr(1 + (W - 3) * ship.hp), 3, 255, 70, 60)
  local pips = flr(ship.ammo)
  if pips > 20 then pips = 20 end
  for i = 0, pips - 1 do setpixel(2 + i * 2, H - 3, 255, 230, 80) end
end
