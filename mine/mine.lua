-- Mine: side-view digging colony. A pit-head winding wheel on the surface, a
-- shaft with a bobbing cart, and miners tunnelling out to ore seams.
local flr, sin, cos, random = math.floor, math.sin, math.cos, math.random
local ROCK, AIR, COAL, IRON, GOLD = 0, 1, 2, 3, 4
local ORE = { [COAL] = {40,40,44}, [IRON] = {170,120,90}, [GOLD] = {235,200,60} }
function setup()
  W, H = width(), height()
  S = 2
  GW, GH = flr(W / S), flr(H / S)
  SKY = flr(GH * 0.28)
  g = {}
  for y = 0, GH - 1 do
    g[y] = {}
    for x = 0, GW - 1 do
      if y < SKY then g[y][x] = AIR
      else
        local r = random()
        g[y][x] = (r < 0.02 and COAL) or (r < 0.032 and IRON) or (r < 0.038 and GOLD) or ROCK
      end
    end
  end
  shaft = flr(GW / 2)
  for y = SKY, GH - 3 do g[y][shaft] = AIR; g[y][shaft + 1] = AIR end
  miners = {}
  for i = 1, 7 do
    miners[i] = { x = shaft, y = SKY + 4 + i * 2, dx = random() < 0.5 and -1 or 1, dy = 0,
                  carry = 0, cd = 0 }
  end
  cart = SKY
  cartv = 1
end
function loop(t, frame)
  for i = 1, #miners do
    local m = miners[i]
    m.cd = m.cd - 1
    if m.cd <= 0 then
      m.cd = 3
      local nx2, ny2 = m.x + m.dx, m.y + m.dy
      if nx2 < 1 or nx2 > GW - 2 or ny2 < SKY or ny2 > GH - 2 then
        m.dx = -m.dx
        if random() < 0.35 then m.dy = random(0, 1); m.dx = 0 end
        if m.dx == 0 and m.dy == 0 then m.dx = 1 end
      else
        local cellv = g[ny2][nx2]
        if cellv ~= AIR then
          if cellv ~= ROCK then m.carry = cellv end
          g[ny2][nx2] = AIR
        end
        m.x, m.y = nx2, ny2
        if random() < 0.06 then                 -- change heading now and then
          if m.dx ~= 0 then m.dx, m.dy = 0, (random() < 0.5 and -1 or 1)
          else m.dx, m.dy = (random() < 0.5 and -1 or 1), 0 end
        end
      end
      if m.carry ~= 0 and random() < 0.02 then m.carry = 0 end
    end
  end
  cart = cart + cartv * 0.35
  if cart > GH - 4 then cartv = -1 elseif cart < SKY then cartv = 1 end
  clear(0, 0, 0)
  for y = 0, GH - 1 do
    local row = g[y]
    for x = 0, GW - 1 do
      local c = row[x]
      if y < SKY then
        local f = 1 - y / SKY
        rect(x * S, y * S, S, S, flr(30 + 40 * f), flr(60 + 70 * f), flr(120 + 90 * f))
      elseif c == AIR then
        rect(x * S, y * S, S, S, 12, 8, 6)
      elseif c == ROCK then
        local n = (x * 7 + y * 13) % 11
        rect(x * S, y * S, S, S, 70 + n, 56 + n, 46 + n)
      else
        local o = ORE[c]
        rect(x * S, y * S, S, S, o[1], o[2], o[3])
      end
    end
  end
  -- pit head: headframe and spinning winding wheel
  local hx = shaft * S
  local gy = SKY * S
  line(hx - 6, gy, hx - 6, gy - 14, 150, 130, 100)
  line(hx + 8, gy, hx + 8, gy - 14, 150, 130, 100)
  line(hx - 6, gy - 14, hx + 8, gy - 14, 150, 130, 100)
  local wx, wy, wr = hx + 1, gy - 16, 5
  circle(wx, wy, wr, 90, 90, 100)
  circle(wx, wy, wr - 2, 30, 26, 22)
  local a = t * 3
  line(flr(wx + cos(a) * wr), flr(wy + sin(a) * wr),
       flr(wx - cos(a) * wr), flr(wy - sin(a) * wr), 220, 200, 140)
  line(hx + 1, gy - 14, hx + 1, flr(cart) * S, 120, 110, 90)
  rect(hx - 1, flr(cart) * S, 5, 4, 190, 150, 70)
  for i = 1, #miners do
    local m = miners[i]
    rect(m.x * S, m.y * S, S, S, 255, 220, 120)
    if m.carry ~= 0 then
      local o = ORE[m.carry]
      setpixel(m.x * S, m.y * S - 1, o[1], o[2], o[3])
    end
  end
end
