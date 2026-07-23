-- Wa-Tor: fish/shark predator-prey with oscillating population waves.
local flr, random = math.floor, math.random
local EMPTY, FISH, SHARK = 0, 1, 2
local FBREED, SBREED, SSTARVE = 3, 12, 9
function setup()
  W, H = width(), height()
  GW, GH = flr(W / 4), flr(H / 4)
  cell, age, energy = {}, {}, {}
  for y = 0, GH - 1 do
    cell[y], age[y], energy[y] = {}, {}, {}
    for x = 0, GW - 1 do
      local r = random()
      cell[y][x] = (r < 0.30) and FISH or ((r < 0.36) and SHARK or EMPTY)
      age[y][x] = random(0, 3)
      energy[y][x] = SSTARVE
    end
  end
  tick = 0
end
local DX = { 0, 1, 0, -1 }
local DY = { -1, 0, 1, 0 }
function loop(t, frame)
  if (tick % 2) == 0 then                   -- step the ocean every other frame
    for y = 0, GH - 1 do
      for x = 0, GW - 1 do
        local s = cell[y][x]
        if s ~= EMPTY then
          local d = random(1, 4)
          local nx, ny = (x + DX[d]) % GW, (y + DY[d]) % GH
          local target = cell[ny][nx]
          if s == SHARK then
            energy[y][x] = energy[y][x] - 1
            if energy[y][x] <= 0 then
              cell[y][x] = EMPTY
            elseif target == FISH or target == EMPTY then
              local e = energy[y][x] + (target == FISH and 4 or 0)
              local a = age[y][x] + 1
              cell[ny][nx] = SHARK; energy[ny][nx] = e; age[ny][nx] = a
              if a >= SBREED then
                cell[y][x] = SHARK; energy[y][x] = SSTARVE; age[y][x] = 0
                age[ny][nx] = 0
              else
                cell[y][x] = EMPTY
              end
            end
          elseif target == EMPTY then
            local a = age[y][x] + 1
            cell[ny][nx] = FISH; age[ny][nx] = a
            if a >= FBREED then
              cell[y][x] = FISH; age[y][x] = 0
              age[ny][nx] = 0
            else
              cell[y][x] = EMPTY
            end
          else
            age[y][x] = age[y][x] + 1
          end
        end
      end
    end
    local fish = 0
    for y = 0, GH - 1 do
      for x = 0, GW - 1 do if cell[y][x] == FISH then fish = fish + 1 end end
    end
    if fish < 4 then setup() end            -- ocean collapsed: reseed
  end
  tick = tick + 1
  clear(0, 6, 22)
  for y = 0, GH - 1 do
    local row = cell[y]
    for x = 0, GW - 1 do
      local s = row[x]
      if s == FISH then rect(x * 4, y * 4, 4, 4, 30, 200, 120)
      elseif s == SHARK then rect(x * 4, y * 4, 4, 4, 255, 90, 70) end
    end
  end
end
