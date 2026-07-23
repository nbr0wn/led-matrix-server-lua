-- Crystal (DLA): diffusion-limited aggregation. Random walkers stick to the
-- growing cluster; the frame buffer persists, so only new crystal is drawn.
local flr, random = math.floor, math.random
local WALKERS, STEPS = 20, 280
function setup()
  W, H = width(), height()
  GW, GH = flr(W / 2), flr(H / 2)
  occ = {}
  for y = 0, GH - 1 do
    occ[y] = {}
    for x = 0, GW - 1 do occ[y][x] = false end
  end
  cx, cy = flr(GW / 2), flr(GH / 2)
  occ[cy][cx] = true
  clear(0, 0, 0)
  rect(cx * 2, cy * 2, 2, 2, 255, 255, 255)
  grown, radius = 1, 3
  walkers = {}
  for i = 1, WALKERS do walkers[i] = false end
end
local function spawn()
  local a = random() * 6.2832
  return { x = cx + flr(math.cos(a) * radius), y = cy + flr(math.sin(a) * radius) }
end
function loop(t, frame)
  for i = 1, WALKERS do
    if not walkers[i] then walkers[i] = spawn() end
  end
  for s = 1, STEPS do
    for i = 1, WALKERS do
      local wk = walkers[i]
      if wk then
        wk.x = wk.x + random(0, 2) - 1
        wk.y = wk.y + random(0, 2) - 1
        if wk.x < 1 or wk.x > GW - 2 or wk.y < 1 or wk.y > GH - 2 then
          walkers[i] = spawn()
        elseif occ[wk.y - 1][wk.x] or occ[wk.y + 1][wk.x]
            or occ[wk.y][wk.x - 1] or occ[wk.y][wk.x + 1] then
          occ[wk.y][wk.x] = true
          grown = grown + 1
          local d = flr(math.sqrt((wk.x - cx) ^ 2 + (wk.y - cy) ^ 2))
          if d + 4 > radius then radius = d + 4 end
          local f = grown / 900
          if f > 1 then f = 1 end
          rect(wk.x * 2, wk.y * 2, 2, 2,
               flr(90 + 165 * f), flr(200 - 90 * f), flr(255 - 120 * f))
          walkers[i] = spawn()
        end
      end
    end
  end
  if radius > GH * 0.52 or grown > 1600 then setup() end   -- filled: regrow
end
