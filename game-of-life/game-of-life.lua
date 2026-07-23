-- Game of Life: Conway's Life on a half-res grid, cells tinted by age.
local flr, random, min = math.floor, math.random, math.min
function setup()
  W, H = width(), height()
  GW, GH = flr(W / 2), flr(H / 2)
  cell, age, nxt = {}, {}, {}
  for y = 0, GH - 1 do
    cell[y], age[y], nxt[y] = {}, {}, {}
    for x = 0, GW - 1 do
      cell[y][x] = random() < 0.35 and 1 or 0
      age[y][x] = 0
      nxt[y][x] = 0
    end
  end
  gen = 0
end
local function reseed()
  for y = 0, GH - 1 do
    local c, a = cell[y], age[y]
    for x = 0, GW - 1 do c[x] = random() < 0.35 and 1 or 0; a[x] = 0 end
  end
  gen = 0
end
function loop(t, frame)
  local live = 0
  for y = 0, GH - 1 do
    local up = cell[(y - 1) % GH]
    local mid = cell[y]
    local dn = cell[(y + 1) % GH]
    local out, a = nxt[y], age[y]
    for x = 0, GW - 1 do
      local xl, xr = (x - 1) % GW, (x + 1) % GW
      local n = up[xl] + up[x] + up[xr] + mid[xl] + mid[xr] + dn[xl] + dn[x] + dn[xr]
      local alive = mid[x]
      local v = (alive == 1 and (n == 2 or n == 3)) and 1 or ((alive == 0 and n == 3) and 1 or 0)
      out[x] = v
      if v == 1 then
        a[x] = min(255, a[x] + 12)
        live = live + 1
      else
        a[x] = 0
      end
    end
  end
  cell, nxt = nxt, cell
  gen = gen + 1
  if live < 12 or gen > 900 then reseed() end
  clear(0, 0, 0)
  for y = 0, GH - 1 do
    local c, a = cell[y], age[y]
    for x = 0, GW - 1 do
      if c[x] == 1 then
        local g = a[x]
        rect(x * 2, y * 2, 2, 2, 40 + g, 255 - flr(g * 0.6), 90 + flr(g * 0.4))
      end
    end
  end
end
