-- Fireworks: rockets that launch, burst, and fade. The built-in mode leaves
-- glowing trails via a fade buffer; here each spark draws a short streak from
-- where it was last frame, which reads the same on the panel.
local flr, sin, cos, random, sqrt = math.floor, math.sin, math.cos, math.random, math.sqrt
function setup()
  W, H = width(), height()
  parts, rockets = {}, {}
end
local function launch()
  rockets[#rockets + 1] = { x = random(flr(W * 0.15), flr(W * 0.85)), y = H - 1,
                            vy = -(1.6 + random() * 0.9), tgt = random(flr(H * 0.15), flr(H * 0.55)),
                            r = random(150, 255), g = random(150, 255), b = random(150, 255) }
end
function loop(t, frame)
  clear(0, 0, 0)
  if random() < 0.05 or #rockets == 0 and random() < 0.2 then launch() end
  for i = #rockets, 1, -1 do
    local k = rockets[i]
    local py = k.y
    k.y = k.y + k.vy
    line(flr(k.x), flr(py), flr(k.x), flr(k.y), flr(k.r * 0.7), flr(k.g * 0.7), flr(k.b * 0.5))
    if k.y <= k.tgt then
      for j = 1, 60 do
        local a = random() * 6.2832
        local sp = 0.4 + random() * 1.9
        parts[#parts + 1] = { x = k.x, y = k.y, vx = cos(a) * sp, vy = sin(a) * sp,
                              life = 1.0, r = k.r, g = k.g, b = k.b }
      end
      table.remove(rockets, i)
    end
  end
  for i = #parts, 1, -1 do
    local p = parts[i]
    local px, py = p.x, p.y
    p.vy = p.vy + 0.028
    p.vx = p.vx * 0.985
    p.x = p.x + p.vx
    p.y = p.y + p.vy
    p.life = p.life - 0.016
    if p.life <= 0 or p.y > H then
      table.remove(parts, i)
    else
      local f = p.life
      line(flr(px), flr(py), flr(p.x), flr(p.y),
           flr(p.r * f), flr(p.g * f), flr(p.b * f))
    end
  end
end
