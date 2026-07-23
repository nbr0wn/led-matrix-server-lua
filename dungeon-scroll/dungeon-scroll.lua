-- Dungeon: an autonomous roguelike hero explores a big tiled map with a
-- scrolling camera, fighting monsters and taking the stairs down.
local flr, random, abs = math.floor, math.random, math.abs
local T = 8
local MW, MH = 40, 26
function setup()
  W, H = width(), height()
  VW, VH = flr(W / T), flr(H / T)
  gen()
end
function gen()
  map = {}
  for y = 0, MH - 1 do
    map[y] = {}
    for x = 0, MW - 1 do map[y][x] = 1 end          -- 1 = wall
  end
  rooms = {}
  for i = 1, 9 do
    local rw, rh = random(4, 8), random(3, 6)
    local rx, ry = random(1, MW - rw - 2), random(1, MH - rh - 2)
    for y = ry, ry + rh do for x = rx, rx + rw do map[y][x] = 0 end end
    rooms[#rooms + 1] = { x = rx + flr(rw / 2), y = ry + flr(rh / 2) }
  end
  for i = 2, #rooms do                              -- corridors
    local a, b = rooms[i - 1], rooms[i]
    local x, y = a.x, a.y
    while x ~= b.x do x = x + (b.x > x and 1 or -1); map[y][x] = 0 end
    while y ~= b.y do y = y + (b.y > y and 1 or -1); map[y][x] = 0 end
  end
  hero = { x = rooms[1].x, y = rooms[1].y, hp = 20, atk = 3, cd = 0 }
  stair = { x = rooms[#rooms].x, y = rooms[#rooms].y }
  mons = {}
  for i = 1, 9 do
    local r = rooms[random(2, #rooms)]
    mons[#mons + 1] = { x = r.x + random(-2, 2), y = r.y + random(-1, 1),
                        hp = 4, kind = random(0, 5) }
  end
  items = {}
  for i = 1, 4 do
    local r = rooms[random(1, #rooms)]
    items[#items + 1] = { x = r.x + random(-2, 2), y = r.y + random(-1, 1), kind = random(0, 3) }
  end
  level = (level or 0) + 1
  step = 0
end
local function walk(fromx, fromy, tox, toy)
  local dx = tox > fromx and 1 or (tox < fromx and -1 or 0)
  local dy = toy > fromy and 1 or (toy < fromy and -1 or 0)
  if dx ~= 0 and map[fromy] and map[fromy][fromx + dx] == 0 then return dx, 0 end
  if dy ~= 0 and map[fromy + dy] and map[fromy + dy][fromx] == 0 then return 0, dy end
  return 0, 0
end
function loop(t, frame)
  step = step + 1
  if (step % 8) == 0 then                            -- one dungeon turn
    local tx, ty = stair.x, stair.y
    local bd = 1e9
    for i = 1, #mons do                              -- fight what is close
      local m = mons[i]
      local d = abs(m.x - hero.x) + abs(m.y - hero.y)
      if d < bd then bd = d; if d < 7 then tx, ty = m.x, m.y end end
    end
    for i = 1, #items do
      local it = items[i]
      local d = abs(it.x - hero.x) + abs(it.y - hero.y)
      if d < 5 then tx, ty = it.x, it.y end
    end
    local dx, dy = walk(hero.x, hero.y, tx, ty)
    local hit = false
    for i = #mons, 1, -1 do
      local m = mons[i]
      if m.x == hero.x + dx and m.y == hero.y + dy then
        m.hp = m.hp - hero.atk
        hero.hp = hero.hp - 1
        hit = true
        if m.hp <= 0 then table.remove(mons, i) end
        break
      end
    end
    if not hit then hero.x, hero.y = hero.x + dx, hero.y + dy end
    for i = #items, 1, -1 do
      local it = items[i]
      if it.x == hero.x and it.y == hero.y then
        if it.kind == 0 then hero.hp = hero.hp + 8 else hero.atk = hero.atk + 1 end
        table.remove(items, i)
      end
    end
    for i = 1, #mons do
      local m = mons[i]
      if abs(m.x - hero.x) + abs(m.y - hero.y) < 8 and random() < 0.6 then
        local mx, my = walk(m.x, m.y, hero.x, hero.y)
        if not (m.x + mx == hero.x and m.y + my == hero.y) then m.x, m.y = m.x + mx, m.y + my end
      end
    end
    if hero.x == stair.x and hero.y == stair.y then gen() end
    if hero.hp <= 0 then level = 0; gen() end
  end
  local camx = hero.x - flr(VW / 2)
  local camy = hero.y - flr(VH / 2)
  if camx < 0 then camx = 0 elseif camx > MW - VW then camx = MW - VW end
  if camy < 0 then camy = 0 elseif camy > MH - VH then camy = MH - VH end
  clear(0, 0, 0)
  local wr = 40 + (level * 37) % 90
  local wg = 40 + (level * 61) % 70
  local wb = 60 + (level * 23) % 90
  for vy = 0, VH - 1 do
    for vx = 0, VW - 1 do
      local mx, my = camx + vx, camy + vy
      if map[my] and map[my][mx] == 1 then
        local n = ((mx * 7 + my * 13) % 5) * 6
        rect(vx * T, vy * T, T, T, wr + n, wg + n, wb + n)
        rect(vx * T, vy * T, T, 1, flr(wr * 0.6), flr(wg * 0.6), flr(wb * 0.6))
      end
    end
  end
  local function draw(gx, gy, r, g, b, small)
    local vx, vy = (gx - camx) * T, (gy - camy) * T
    if vx < -T or vx >= W or vy < -T or vy >= H then return end
    if small then rect(vx + 2, vy + 2, T - 4, T - 4, r, g, b)
    else rect(vx + 1, vy + 1, T - 2, T - 2, r, g, b) end
  end
  draw(stair.x, stair.y, 230, 230, 120)
  for i = 1, #items do
    local it = items[i]
    if it.kind == 0 then draw(it.x, it.y, 60, 240, 90, true)
    elseif it.kind == 1 then draw(it.x, it.y, 250, 160, 40, true)
    elseif it.kind == 2 then draw(it.x, it.y, 245, 110, 160, true)
    else draw(it.x, it.y, 90, 150, 250, true) end
  end
  for i = 1, #mons do
    local m = mons[i]
    local r = 200 + (m.kind * 9) % 55
    draw(m.x, m.y, r, 60 + (m.kind * 31) % 120, 60, true)
  end
  -- the hero: a little figure rather than a blob
  local hx, hy = (hero.x - camx) * T, (hero.y - camy) * T
  rect(hx + 3, hy + 1, 2, 2, 255, 225, 180)
  rect(hx + 3, hy + 3, 2, 3, 120, 190, 255)
  setpixel(hx + 2, hy + 4, 255, 225, 180)
  setpixel(hx + 5, hy + 4, 255, 225, 180)
  setpixel(hx + 3, hy + 6, 90, 90, 130)
  setpixel(hx + 4, hy + 6, 90, 90, 130)
  local hp = hero.hp
  if hp > 20 then hp = 20 end
  if hp > 0 then line(1, 1, flr(1 + (W - 3) * hp / 20), 1, 255, 60, 60) end
end
