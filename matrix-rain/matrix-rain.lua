-- Matrix Rain: green "digital rain" columns with bright heads.
local flr, random = math.floor, math.random
function setup()
  W, H = width(), height()
  head, speed, len = {}, {}, {}
  for x = 0, W - 1 do
    head[x] = random(0, H - 1)
    speed[x] = 20 + random(0, 59)
    len[x] = 4 + random(0, 11)
  end
end
function loop(t, frame)
  clear(0, 0, 0)
  local dt = 1 / 60
  for x = 0, W - 1 do
    head[x] = head[x] + speed[x] * dt
    local hd = flr(head[x])
    local L = len[x]
    for i = 0, L - 1 do
      local y = hd - i
      if y >= 0 and y < H then
        if i == 0 then setpixel(x, y, 200, 255, 200)
        else setpixel(x, y, 0, flr(255 * (L - i) / L), 0) end
      end
    end
    if hd - L > H then
      head[x] = -random(0, H - 1)
      speed[x] = 20 + random(0, 59)
      len[x] = 4 + random(0, 11)
    end
  end
end
