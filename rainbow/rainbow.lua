-- Rainbow: diagonal scrolling rainbow. Port of the built-in Rainbow mode.
-- Hue depends only on (x+y), so each diagonal is one colour: draw it as a
-- single line instead of colouring pixels one at a time.
local flr = math.floor

local function hue(h)
  h = h - flr(h)
  local x = h * 6
  local i = flr(x)
  local f = x - i
  local q = flr(255 * (1 - f))
  local w = flr(255 * f)
  if i == 0 then return 255, w, 0 elseif i == 1 then return q, 255, 0
  elseif i == 2 then return 0, 255, w elseif i == 3 then return 0, q, 255
  elseif i == 4 then return w, 0, 255 else return 255, 0, q end
end

function setup() W, H = width(), height() end

function loop(t, frame)
  local off = t * 0.2
  for d = 0, W + H - 2 do                -- one diagonal band per value of x+y
    local r, g, b = hue(d * 0.01 + off)
    local x0, y0 = d, 0
    if d >= W then x0, y0 = W - 1, d - W + 1 end
    local x1, y1 = 0, d
    if d >= H then x1, y1 = d - H + 1, H - 1 end
    line(x0, y0, x1, y1, r, g, b)
  end
end
