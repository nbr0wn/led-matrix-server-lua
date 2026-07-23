-- Langton's Ant: the cellular automaton that builds emergent "highways".
-- The frame buffer persists between frames, so only the cells the ants touch
-- get redrawn -- thousands of steps per frame stay cheap.
local flr, random = math.floor, math.random
local ANTS, STEPS = 3, 2200
function setup()
  W, H = width(), height()
  grid = {}
  for y = 0, H - 1 do
    local row = {}
    for x = 0, W - 1 do row[x] = 0 end
    grid[y] = row
  end
  ants = {}
  for i = 1, ANTS do
    ants[i] = { x = flr(W / 2) + random(-20, 20), y = flr(H / 2) + random(-12, 12),
                d = random(0, 3), r = random(120, 255), g = random(120, 255), b = random(120, 255) }
  end
  clear(0, 0, 0)
  steps = 0
end
local DX = { [0] = 0, 1, 0, -1 }
local DY = { [0] = -1, 0, 1, 0 }
function loop(t, frame)
  for s = 1, STEPS do
    for i = 1, ANTS do
      local a = ants[i]
      local row = grid[a.y]
      if row[a.x] == 0 then
        row[a.x] = i
        a.d = (a.d + 1) % 4
        setpixel(a.x, a.y, a.r, a.g, a.b)
      else
        row[a.x] = 0
        a.d = (a.d + 3) % 4
        setpixel(a.x, a.y, 0, 0, 0)
      end
      a.x = (a.x + DX[a.d]) % W
      a.y = (a.y + DY[a.d]) % H
    end
  end
  steps = steps + STEPS
  if steps > 900000 then setup() end          -- start a fresh colony now and then
  for i = 1, ANTS do
    local a = ants[i]
    setpixel(a.x, a.y, 255, 255, 255)          -- the ant itself
  end
end
