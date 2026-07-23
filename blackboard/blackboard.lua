-- Blackboard: a slate pans slowly left while chalk doodles are drawn stroke by
-- stroke, keeping the board full. Simplified port of the built-in mode: a
-- rotating cast of line-art shapes, grainy chalk, and the tray along the bottom.
local flr, sin, cos, random = math.floor, math.sin, math.cos, math.random
local SCROLL = 5

-- Each shape is a list of polylines in a ~30-unit box.
local SHAPES = {
  { name = "house", s = { {2,12, 2,30, 26,30, 26,12}, {-1,13, 14,2, 29,13},
                          {10,30, 10,21, 16,21, 16,30}, {5,16, 5,22, 9,22, 9,16, 5,16} } },
  { name = "star",  s = { {14,2, 17,12, 27,12, 19,18, 22,28, 14,22, 6,28, 9,18, 1,12, 11,12, 14,2} } },
  { name = "boat",  s = { {1,23, 5,30, 27,30, 31,23, 1,23}, {16,23, 16,1},
                          {17,4, 28,21, 17,21}, {15,6, 5,21, 15,21} } },
  { name = "rocket",{ }, s = { {8,26, 8,10, 12,1, 16,10, 16,26, 8,26}, {8,18, 2,28, 8,26},
                          {16,18, 22,28, 16,26}, {9,26, 10,33, 12,28, 14,34, 15,26} } },
  { name = "tree",  s = { {10,32, 12,19}, {18,32, 16,19}, {14,3, 3,20, 25,20, 14,3},
                          {14,10, 6,24, 22,24, 14,10} } },
  { name = "fish",  s = { {4,14, 9,7, 16,5, 22,9, 25,14, 22,19, 16,23, 9,21, 4,14},
                          {4,14, -3,7, -2,14, -3,21, 4,14} } },
  { name = "face",  s = { {14,1, 25,7, 25,20, 14,27, 3,20, 3,7, 14,1},
                          {9,17, 14,21, 19,17}, {9,10, 10,11}, {18,10, 19,11} } },
  { name = "bolt",  s = { {16,1, 6,16, 13,16, 9,30, 22,12, 15,12, 19,1} } },
  { name = "cup",   s = { {5,10, 8,28, 20,28, 23,10, 5,10}, {23,13, 28,16, 25,22, 21,22} } },
  { name = "cloud", s = { {4,20, 8,12, 15,10, 20,14, 27,15, 28,20, 4,20},
                          {9,23, 7,29}, {16,23, 14,29}, {23,23, 21,29} } },
}
local TINT = { {236,240,232},{236,240,232},{236,240,232},{244,228,152},{246,188,198},{184,216,246} }

local function hash(x, y)
  local h = (x * 374761393 + y * 668265263) % 2147483647
  h = (h ~ (h >> 13)) * 1274126177 % 2147483647
  return h ~ (h >> 16)
end

function setup()
  W, H = width(), height()
  trayY = H - 5
  lane = { flr(trayY * 0.28), flr(trayY * 0.73) }
  cam = 0
  items = {}
  front = { 8, 8 }
  bag = {}
  active = nil
  -- prefill so the board starts full
  for i = 1, 40 do
    if not spawn(true) then break end
  end
end

function pick()
  if #bag == 0 then
    for i = 1, #SHAPES do bag[i] = i end
    for i = #bag, 2, -1 do local j = random(1, i); bag[i], bag[j] = bag[j], bag[i] end
  end
  return table.remove(bag)
end

function spawn(prefill)
  if active then return false end
  local k = (front[2] < front[1]) and 2 or 1
  local sh = SHAPES[pick()]
  local sc = 1.5
  -- bbox
  local mnx, mxx, mny, mxy = 1e9, -1e9, 1e9, -1e9
  for i = 1, #sh.s do
    local p = sh.s[i]
    for j = 1, #p, 2 do
      if p[j] < mnx then mnx = p[j] end
      if p[j] > mxx then mxx = p[j] end
      if p[j+1] < mny then mny = p[j+1] end
      if p[j+1] > mxy then mxy = p[j+1] end
    end
  end
  sc = (trayY * 0.40) / (mxy - mny)
  if sc > 2.2 then sc = 2.2 elseif sc < 0.9 then sc = 0.9 end
  local w = (mxx - mnx) * sc
  if not prefill and front[k] + w > cam + W then return false end
  if prefill and front[k] + w > cam + W then return false end
  local tot = 0
  for i = 1, #sh.s do
    local p = sh.s[i]
    for j = 3, #p, 2 do
      local dx, dy = (p[j] - p[j-2]) * sc, (p[j+1] - p[j-1]) * sc
      tot = tot + math.sqrt(dx * dx + dy * dy)
    end
  end
  local tint = TINT[random(1, #TINT)]
  local it = { sh = sh, wx = front[k], cy = lane[k] + random(-3, 3), sc = sc,
               mnx = mnx, cyo = (mny + mxy) * 0.5, w = w,
               total = tot, drawn = prefill and tot or 0,
               rate = tot * SCROLL * 2 / (w + 6), tint = tint,
               rot = (random() - 0.5) * 0.35 }
  if it.rate < 22 then it.rate = 22 elseif it.rate > 170 then it.rate = 170 end
  front[k] = front[k] + w + 6
  items[#items + 1] = it
  if not prefill then active = it end
  return true
end

local function chalk(x, y, tint, cam0)
  x = flr(x); y = flr(y)
  if y >= trayY then return end
  local h = hash(x + flr(cam0), y)
  if (h % 16) == 0 then return end
  local g = 0.60 + 0.40 * ((h >> 9) % 256) / 255
  setpixel(x, y, flr(tint[1] * g), flr(tint[2] * g), flr(tint[3] * g))
end

function loop(t, frame)
  cam = cam + SCROLL / 60
  if active then
    active.drawn = active.drawn + active.rate / 60
    if active.drawn >= active.total then active.drawn = active.total; active = nil end
  end
  spawn(false)
  while #items > 0 and items[1].wx + items[1].w < cam - 3 do table.remove(items, 1) end

  clear(7, 22, 16)
  for y = 0, trayY - 1, 2 do                       -- faint chalk-dust haze
    for x = 0, W - 1, 4 do
      local n = hash(x + flr(cam), y) % 9
      rect(x, y, 4, 2, 7 + n, 22 + n, 16 + n)
    end
  end

  for i = 1, #items do
    local it = items[i]
    local sx0 = it.wx - cam
    if sx0 < W + 2 and sx0 + it.w > -2 then
      local budget = it.drawn
      local ca, sa = cos(it.rot), sin(it.rot)
      for k = 1, #it.sh.s do
        local p = it.sh.s[k]
        for j = 3, #p, 2 do
          if budget <= 0 then break end
          local ax, ay = (p[j-2] - it.mnx) * it.sc, (p[j-1] - it.cyo) * it.sc
          local bx, by = (p[j]   - it.mnx) * it.sc, (p[j+1] - it.cyo) * it.sc
          local rax, ray = ax * ca - ay * sa, ax * sa + ay * ca
          local rbx, rby = bx * ca - by * sa, bx * sa + by * ca
          rax, ray = sx0 + rax, it.cy + ray
          rbx, rby = sx0 + rbx, it.cy + rby
          local dx, dy = rbx - rax, rby - ray
          local len = math.sqrt(dx * dx + dy * dy)
          if len > 0.001 then
            local f = 1
            if budget < len then f = budget / len end
            local n = flr(len * f * 2)
            if n < 1 then n = 1 end
            for q = 0, n do
              local u = f * q / n
              chalk(rax + dx * u, ray + dy * u, it.tint, cam)
            end
            budget = budget - len
          end
        end
        if budget <= 0 then break end
      end
    end
  end

  for x = 0, W - 1 do                              -- the tray
    setpixel(x, trayY, 104, 72, 40)
    setpixel(x, trayY + 1, 142, 100, 58)
    setpixel(x, trayY + 2, 116, 80, 46)
    setpixel(x, trayY + 3, 78, 53, 30)
    setpixel(x, trayY + 4, 50, 34, 19)
  end
  local sticks = { {0.13, 9, 238,240,232}, {0.31, 7, 246,190,200},
                   {0.68, 10, 244,230,158}, {0.86, 6, 190,220,246} }
  for i = 1, #sticks do
    local s = sticks[i]
    for x = flr(W * s[1]), flr(W * s[1]) + s[2] do setpixel(x, trayY, s[3], s[4], s[5]) end
  end
end
