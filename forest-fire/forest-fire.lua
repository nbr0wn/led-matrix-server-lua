-- Forest Fire: trees grow, lightning ignites, fire fronts sweep and regrow.
local flr, random = math.floor, math.random
local EMPTY, TREE, FIRE = 0, 1, 2
function setup()
  W, H = width(), height()
  GW, GH = flr(W / 2), flr(H / 2)
  g, n = {}, {}
  for y = 0, GH - 1 do
    g[y], n[y] = {}, {}
    for x = 0, GW - 1 do
      g[y][x] = random() < 0.55 and TREE or EMPTY
      n[y][x] = EMPTY
    end
  end
end
function loop(t, frame)
  local P_GROW, P_LIGHT = 0.008, 0.000035
  for y = 0, GH - 1 do
    local row, out = g[y], n[y]
    local up = g[y - 1]
    local dn = g[y + 1]
    for x = 0, GW - 1 do
      local s = row[x]
      if s == FIRE then
        out[x] = EMPTY
      elseif s == TREE then
        local burn = false
        if up and up[x] == FIRE then burn = true end
        if dn and dn[x] == FIRE then burn = true end
        if x > 0 and row[x - 1] == FIRE then burn = true end
        if x < GW - 1 and row[x + 1] == FIRE then burn = true end
        if burn or random() < P_LIGHT then out[x] = FIRE else out[x] = TREE end
      else
        out[x] = random() < P_GROW and TREE or EMPTY
      end
    end
  end
  g, n = n, g
  for y = 0, GH - 1 do
    local row = g[y]
    for x = 0, GW - 1 do
      local s = row[x]
      if s == TREE then rect(x * 2, y * 2, 2, 2, 20, 150, 40)
      elseif s == FIRE then rect(x * 2, y * 2, 2, 2, 255, 130, 20)
      else rect(x * 2, y * 2, 2, 2, 20, 14, 8) end
    end
  end
end
