-- Lissajous: glowing Lissajous curves that slowly morph, drawn as a fading tail.
local flr, sin, cos = math.floor, math.sin, math.cos
local TAIL = 420
function setup()
  W, H = width(), height()
  cx, cy = W / 2, H / 2
  rx, ry = W * 0.44, H * 0.44
end
function loop(t, frame)
  clear(0, 0, 0)
  local a = 3 + sin(t * 0.11) * 1.6
  local b = 2 + cos(t * 0.083) * 1.6
  local ph = t * 0.5
  for i = 0, TAIL - 1 do
    local u = t * 1.4 - i * 0.0075
    local x = cx + sin(u * a + ph) * rx
    local y = cy + sin(u * b) * ry
    local f = 1 - i / TAIL
    local h = (u * 0.05) % 1
    local r, g, bl
    if h < 0.33 then r, g, bl = 255, flr(h * 3 * 255), 60
    elseif h < 0.66 then r, g, bl = flr((0.66 - h) * 3 * 255), 255, 120
    else r, g, bl = 80, flr((1 - h) * 3 * 255), 255 end
    setpixel(flr(x), flr(y), flr(r * f), flr(g * f), flr(bl * f))
  end
end
