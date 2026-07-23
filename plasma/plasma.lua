-- Plasma: animated multi-sine colour field. Port of the built-in Plasma mode.
-- The four sine terms are split with sin(a+bt) = sin(a)cos(bt) + cos(a)sin(bt)
-- so every per-pixel trig call happens once in setup(), and each frame is just
-- multiply-adds plus a hue lookup.
local flr, sin, cos, sqrt = math.floor, math.sin, math.cos, math.sqrt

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

function setup()
  W, H = width(), height()
  S = 2                                  -- 2x2 blocks: 4x fewer draw calls
  BW, BH = flr(W / S), flr(H / S)
  HR, HG, HB = {}, {}, {}                -- 512-entry hue table
  for i = 0, 511 do
    local r, g, b = hue(i / 512)
    HR[i], HG[i], HB[i] = r, g, b
  end
  sx, cx_, sy, cy_ = {}, {}, {}, {}
  for bx = 0, BW - 1 do
    local x = bx * S
    sx[bx], cx_[bx] = sin(x * 0.11), cos(x * 0.11)
  end
  for by = 0, BH - 1 do
    local y = by * S
    sy[by], cy_[by] = sin(y * 0.13), cos(y * 0.13)
  end
  sz, cz, sr, cr = {}, {}, {}, {}        -- joint and radial terms, per block
  for by = 0, BH - 1 do
    local y = by * S
    local row_z, row_c, row_r, row_rc = {}, {}, {}, {}
    for bx = 0, BW - 1 do
      local x = bx * S
      local z = x * 0.07 + y * 0.09
      row_z[bx], row_c[bx] = sin(z), cos(z)
      local dx, dy = x * 0.5 - W * 0.25, y * 0.5 - H * 0.25
      local r = sqrt(dx * dx + dy * dy) * 0.15
      row_r[bx], row_rc[bx] = sin(r), cos(r)
    end
    sz[by], cz[by], sr[by], cr[by] = row_z, row_c, row_r, row_rc
  end
end

function loop(t, frame)
  local s1, c1 = sin(t), cos(t)
  local s2, c2 = sin(t * 0.9), cos(t * 0.9)
  local s3, c3 = sin(t * 0.7), cos(t * 0.7)
  for by = 0, BH - 1 do
    local zs, zc, rs, rc = sz[by], cz[by], sr[by], cr[by]
    local syb, cyb = sy[by], cy_[by]
    local t2 = syb * c2 - cyb * s2
    local y = by * S
    for bx = 0, BW - 1 do
      local v = sx[bx] * c1 + cx_[bx] * s1
              + t2
              + zs[bx] * c3 + zc[bx] * s3
              + rs[bx] * c1 + rc[bx] * s1
      local i = flr((v + 4) * 64)
      if i < 0 then i = 0 elseif i > 511 then i = 511 end
      rect(bx * S, y, S, S, HR[i], HG[i], HB[i])
    end
  end
end
