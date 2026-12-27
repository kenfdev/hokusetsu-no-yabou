-- koromo v2: grow your batter, fit the gate, sell high.
-- z: fly. x in oil zone: grow. gate: turns into tempura & sells.

function _init()
  cartdata("koromo_p1")
  best_total = dget(0)
  attempts = 0
  t = 0
  state = "title"
  parts = {}
  pops = {}
  solds = {}
  reset_run()
  sfx(0, 0)
  sfx(1, 1)
end

quota = 1600
gates = {
  {x=300, gap=28, cy=64, name="MINOH"},
  {x=560, gap=24, cy=48, name="IKEDA"},
  {x=820, gap=26, cy=80, name="TOYONAKA"},
  {x=1080, gap=22, cy=58, name="SUITA"},
}
rocks = {
  {x=430, y=30}, {x=460, y=96},
  {x=690, y=88}, {x=720, y=28},
  {x=950, y=36},
}
goal_x = 1210

function reset_run()
  scroll = 0
  py = 64
  vy = 0
  r = 4
  banked = 0
  sold = {}
  deadtm = 0
  go_t = 0
  result = ""
end

function price()
  local d = r * 2
  return flr(d * d * 1.5625)
end

function in_zone(wx)
  for g in all(gates) do
    if wx > g.x - 230 and wx < g.x - 70 then return true end
  end
  return false
end

function start_count()
  reset_run()
  attempts = attempts + 1
  state = "count"
  ct = 66
  lastn = 3
  sfx(4, 2)
end

function _update60()
  t = t + 1
  if state == "title" then
    if btnp(4) or btnp(5) then start_count() end
    return
  end
  if state == "count" then
    py = 64 + sin(t / 18) * 2.5
    ct = ct - 1
    local n = flr(ct / 22) + 1
    if n < lastn and n >= 1 then
      lastn = n
      sfx(4, 2)
    end
    if ct <= 0 then
      state = "play"
      go_t = 25
      sfx(5, 2)
    end
    return
  end
  if state == "dead" then
    deadtm = deadtm + 1
    upd_fx()
    if deadtm > 15 and (btnp(4) or btnp(5)) then start_count() end
    return
  end
  if state == "end" then
    upd_fx()
    if btnp(4) or btnp(5) then state = "title" end
    return
  end
  if go_t > 0 then go_t = go_t - 1 end
  scroll = scroll + 1.15
  local wx = scroll + 30
  if btn(4) then vy = vy - 0.34 else vy = vy + 0.19 end
  vy = mid(-3.1, vy, 3.4)
  py = py + vy
  if in_zone(wx) and btn(5) then
    r = min(13, r + 0.045)
    if t % 6 == 0 then
      add(parts, {x=30 + rnd(14) - 7, y=py + r, vx=0, vy=-0.7, t=0, c=9})
    end
  end
  if py - r < 10 or py + r > 118 then die() return end
  for g in all(gates) do
    local gx = g.x - scroll
    if gx > -12 and gx < 46 then
      local gt = g.cy - g.gap / 2
      local gb = g.cy + g.gap / 2
      if circle_rect(30, py, r, gx, 10, 7, gt - 10) or
         circle_rect(30, py, r, gx, gb, 7, 118 - gb) then
        die() return
      end
      if not sold[g.x] and wx >= g.x then
        if py - r >= gt and py + r <= gb then
          sold[g.x] = price()
          banked = banked + price()
          popup("+" .. price(), 44, py - 16)
          add(solds, {x=gx, y=py, t=0})
          sfx(2, 2)
          r = 4
        else
          die() return
        end
      end
    end
  end
  for rk in all(rocks) do
    local rx = rk.x - scroll
    if rx > -14 and rx < 46 then
      if circle_rect(30, py, r, rx, rk.y, 9, 9) then die() return end
    end
  end
  upd_fx()
  if wx >= goal_x then
    if banked >= quota then
      result = "CLEAR"
      if banked > best_total then best_total = banked dset(0, best_total) end
    else
      result = "SHORT"
    end
    state = "end"
  end
end

function circle_rect(cx, cy, cr, rx, ry, rw, rh)
  local nx = mid(rx, cx, rx + rw)
  local ny = mid(ry, cy, ry + rh)
  local dx = cx - nx
  local dy = cy - ny
  return dx * dx + dy * dy < cr * cr
end

function die()
  for i=1,16 do
    add(parts, {x=30, y=py, vx=rnd(4)-2, vy=rnd(3)-2, t=0, c=({8, 9, 10, 7})[1 + (i % 4)]})
  end
  sfx(3, 3)
  state = "dead"
  deadtm = 0
end

function popup(txt, x, y)
  add(pops, {txt=txt, x=x, y=y, t=0})
end

function upd_fx()
  for pt in all(parts) do
    pt.t = pt.t + 1
    pt.x = pt.x + pt.vx
    pt.y = pt.y + pt.vy
    if pt.t > 24 then del(parts, pt) end
  end
  for pu in all(pops) do
    pu.t = pu.t + 1
    pu.y = pu.y - 0.5
    if pu.t > 50 then del(pops, pu) end
  end
  for sd in all(solds) do
    sd.t = sd.t + 1
    sd.y = sd.y - 0.85
    if sd.t > 42 then del(solds, sd) end
  end
end

lobes = {-1.3, -0.65, 0, 0.65, 1.3}

function draw_leaf(cx, cy, r)
  line(cx, cy + r * 0.8, cx - 1, cy + r + 3, 4)
  for pass=0,1 do
    local sc = 1
    local col = 9
    if pass == 1 then sc = 0.74 col = 10 end
    circfill(cx, cy, max(1, r * 0.60 * sc), col)
    for i=1,#lobes do
      local a = lobes[i]
      local lx = cx + sin(a) * r * 0.48 * sc
      local ly = cy - cos(a) * r * 0.48 * sc
      local lr = r * 0.44 * sc
      if a == 0 then lr = r * 0.50 * sc end
      circfill(lx, ly, max(1, lr), col)
    end
  end
  line(cx, cy + r * 0.4, cx, cy - r * 0.8, 9)
  line(cx, cy, cx - r * 0.5, cy - r * 0.45, 9)
  line(cx, cy, cx + r * 0.5, cy - r * 0.45, 9)
  circfill(cx - r * 0.3, cy - r * 0.35, max(1, r * 0.16), 7)
end

function _draw()
  if state == "title" then draw_title() return end
  draw_world()
  if state == "count" then draw_count() end
  if state == "play" and go_t > 0 then
    print("GO!", 58, 30, 10)
  end
  if state == "dead" then draw_dead() end
  if state == "end" then draw_end() end
end

function draw_world()
  cls(0)
  rectfill(0, 10, 127, 34, 1)
  for i=0,2 do
    local cx = (i * 300 + 80 - scroll * 0.4) % 420 - 70
    local cy = 15 + (i * 13) % 12
    rectfill(cx, cy, cx + 16, cy + 3, 1)
    rectfill(cx + 3, cy - 2, cx + 12, cy - 1, 1)
  end
  for i=0,17 do
    local hx = i * 8 - flr(scroll * 0.3) % 8
    local h = 4 + (i * 29) % 8
    rectfill(hx, 112 - h, hx + 7, 112, 1)
  end
  rectfill(0, 112, 127, 118, 1)
  line(0, 112, 127, 112, 5)
  local tx = goal_x + 55 - scroll
  if tx > -20 and tx < 148 then
    rectfill(tx - 10, 80, tx + 10, 112, 1)
    rectfill(tx - 6, 60, tx + 6, 80, 1)
    circfill(tx, 52, 9, 1)
    circfill(tx, 52, 4, 5)
  end
  local wx = scroll + 30
  for g in all(gates) do
    local zx = g.x - 230 - scroll
    if zx > -165 and zx < 128 then
      fillp(23130)
      rectfill(max(0, zx), 10, min(127, zx + 160), 112, 5)
      fillp()
      for i=0,5 do
        local bx = zx + (i * 41 + g.x) % 155
        local by = 106 - ((t + i * 23) % 88)
        pset(bx, by, 6)
        pset(bx + 2, by + 3, 6)
      end
      print("OIL", zx + 72, 14, 6)
    end
  end
  for rk in all(rocks) do
    local rx = rk.x - scroll
    if rx > -14 and rx < 132 then
      circfill(rx + 4, rk.y + 4, 5, 8)
      circfill(rx + 2, rk.y + 2, 3, 8)
      circfill(rx + 6, rk.y + 6, 3, 2)
    end
  end
  for g in all(gates) do
    local gx = g.x - scroll
    if gx > -24 and gx < 140 then
      local gt = g.cy - g.gap / 2
      local gb = g.cy + g.gap / 2
      rectfill(gx - 1, 10, gx + 7, gt, 3)
      rectfill(gx - 1, gb, gx + 7, 112, 3)
      teeth(gx, gt, true)
      teeth(gx, gb, false)
      rectfill(gx - 2, gt - 3, gx + 8, gt - 1, 11)
      rectfill(gx - 2, gb + 1, gx + 8, gb + 3, 11)
      rectfill(gx - 15, gt - 10, gx + 21, gt - 4, 3)
      print(g.name, gx - 13, gt - 9, 7)
      if sold[g.x] then print("SOLD", gx - 4, gt - 20, 11) end
    end
  end
  local fx = goal_x - scroll
  if fx > -8 and fx < 132 then
    rectfill(fx, 10, fx + 2, 112, 11)
    print("GOAL", fx - 6, 14, 11)
  end
  if state == "play" or state == "count" then
    draw_leaf(30, py, r)
  end
  for sd in all(solds) do
    spr(34, sd.x, sd.y)
    pset(sd.x + (sd.t * 7) % 9 - 1, sd.y + (sd.t * 3) % 9, 10)
  end
  for pt in all(parts) do pset(pt.x, pt.y, pt.c) end
  for pu in all(pops) do print(pu.txt, pu.x, pu.y, 9) end
  rectfill(0, 0, 127, 9, 0)
  print("Y" .. banked .. "/" .. quota, 2, 1, 7)
  local pc = 10
  if in_zone(wx) then pc = 9 end
  print("NOW Y" .. price(), 56, 1, pc)
  rectfill(0, 121, 127, 127, 0)
  line(4, 124, 120, 124, 5)
  for g in all(gates) do
    local gx2 = 4 + flr(g.x / goal_x * 116)
    rectfill(gx2, 122, gx2 + 1, 126, 11)
  end
  local mx = 4 + flr(wx / goal_x * 116)
  rectfill(mx, 122, mx + 1, 126, 10)
end

function teeth(x, y, down)
  for i=0,1 do
    local tx = x + i * 4
    if down then
      line(tx, y, tx + 3, y, 8)
      line(tx + 1, y + 1, tx + 2, y + 1, 8)
      pset(tx + 1, y + 2, 8)
      pset(tx + 2, y + 2, 8)
    else
      line(tx, y - 1, tx + 3, y - 1, 8)
      line(tx + 1, y - 2, tx + 2, y - 2, 8)
      pset(tx + 1, y - 3, 8)
      pset(tx + 2, y - 3, 8)
    end
  end
end

digits = {
  [1] = {0,1,0, 0,1,0, 0,1,0, 0,1,0, 0,1,0},
  [2] = {1,1,1, 0,0,1, 1,1,1, 1,0,0, 1,1,1},
  [3] = {1,1,1, 0,0,1, 0,1,1, 0,0,1, 1,1,1},
}

function draw_count()
  local n = flr(ct / 22) + 1
  circ(64, 56, 20, 7)
  local d = digits[n]
  if d then
    for yy=0,4 do
      for xx=0,2 do
        if d[yy * 3 + xx + 1] == 1 then
          rectfill(58 + xx * 4, 46 + yy * 4, 61 + xx * 4, 49 + yy * 4, 10)
        end
      end
    end
  end
  print("GET READY", 44, 84, 7)
end

function draw_title()
  cls(0)
  print("KOROMO", 46, 14, 10)
  print("THE FATTER, THE BETTER", 16, 24, 6)
  draw_leaf(24, 48, 4)
  print("HOLD Z: FLY", 40, 45, 7)
  draw_leaf(24, 74, 9)
  print("HOLD X IN OIL: GROW", 40, 64, 7)
  print("BIG = HIGH PRICE", 40, 74, 6)
  rectfill(16, 92, 22, 98, 11)
  rectfill(16, 106, 22, 112, 11)
  print("FIT THE GREEN GATE:", 30, 96, 7)
  print("BECOME TEMPURA, SOLD!", 30, 106, 7)
  print("QUOTA Y" .. quota .. " / 4 GATES", 24, 120, 9)
  if best_total > 0 then print("BEST Y" .. best_total, 44, 86, 6) end
end

function draw_dead()
  if deadtm < 7 then
    fillp(42405)
    rectfill(0, 0, 127, 127, 8)
    fillp()
  end
  rectfill(30, 48, 98, 76, 0)
  print("CRASHED", 46, 54, 8)
  print("SIZE Y" .. price(), 42, 64, 6)
  if deadtm > 15 then print("Z/X: RETRY", 40, 84, 10) end
  print("ATTEMPT " .. attempts, 40, 94, 5)
end

function draw_end()
  rectfill(18, 40, 110, 86, 0)
  if result == "CLEAR" then
    print("CLEAR!", 48, 48, 11)
  else
    print("NOT ENOUGH...", 30, 48, 8)
  end
  print("TOTAL Y" .. banked, 36, 60, 7)
  print("QUOTA Y" .. quota, 36, 70, 6)
  if best_total > 0 then print("BEST Y" .. best_total, 38, 78, 6) end
  print("Z/X: TITLE", 42, 94, 7)
end
