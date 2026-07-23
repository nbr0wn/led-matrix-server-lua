-- Color Bars: scrolling vertical rainbow bars. Arguments (KEY=VALUE):
--   count = number of bars (default 8), speed = scroll px/sec (default 30)
-- Passed to setup(args); e.g. on the main page type  count=16 speed=60
arghint = "count=8 speed=30"

local flr, sin = math.floor, math.sin

local function hue(h)
  h = h - flr(h)
  local s = flr(h * 6); local f = h * 6 - s
  if s == 0 then return 255, flr(f*255), 0 elseif s == 1 then return flr((1-f)*255), 255, 0
  elseif s == 2 then return 0, 255, flr(f*255) elseif s == 3 then return 0, flr((1-f)*255), 255
  elseif s == 4 then return flr(f*255), 0, 255 else return 255, 0, flr((1-f)*255) end
end

function setup(args)
  W, H = width(), height()
  count = math.max(1, flr(tonumber(args.count) or 8))
  speed = tonumber(args.speed) or 30
  off = 0
end

function loop(t, frame)
  clear(0, 0, 0)
  off = off + speed / 60
  local bw = W / count
  for i = 0, count - 1 do
    local x = flr((i * bw + off) % W)
    local r, g, b = hue(i / count + t * 0.1)
    rect(x, 0, math.max(1, flr(bw) - 1), H, r, g, b)
  end
end
