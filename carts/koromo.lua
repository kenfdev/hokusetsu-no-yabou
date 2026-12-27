-- koromo: grow your batter, fit the gate, sell high.
-- z: fly (hold=rise). x in oil zone: grow. gates sell & reset size.

function _init()
  cartdata("koromo_p1")
  best_total = dget(0)
  attempts = 0
  t = 0
  state = "title"
  parts = {}
  pops = {}
  reset_run()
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

function _update60()
  t = t + 1
  if state == "title" then
    if btnp(4) or btnp(5) then reset_run() attempts = attempts + 1 state = "play" end
    return
  end
  if state == "dead" then
    deadtm = deadtm + 1
    upd_fx()
    if deadtm > 15 and (btnp(4) or btnp(5)) then
      reset_run()
      attempts = attempts + 1
      state = "play"
    end
    return
  end
  if state == "end" then
    upd_fx()
    if btnp(4) or btnp(5) then state = "title" end
    return
  end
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
end

function _draw()
  if state == "title" then draw_title() return end
  draw_world()
  if state == "dead" then draw_dead() end
  if state == "end" then draw_end() end
end

function draw_world()
  cls(0)
  rectfill(0, 10, 127, 118, 1)
  local wx = scroll + 30
  for g in all(gates) do
    local zx = g.x - 230 - scroll
    if zx > -165 and zx < 128 then
      fillp(0x5a5a)
      rectfill(zx, 10, zx + 160, 118, 5)
      fillp()
      for i=0,5 do
        local bx = zx + (i * 41 + g.x) % 155
        local by = 112 - ((t + i * 23) % 90)
        pset(bx, by, 6)
        pset(bx + 2, by + 3, 6)
      end
      print("OIL", zx + 44, 14, 6)
    end
  end
  for rk in all(rocks) do
    local rx = rk.x - scroll
    if rx > -14 and rx < 132 then
      for row=0,3 do
        rectfill(rx + row, rk.y + row, rx + 8 - row, rk.y + row, 8)
        rectfill(rx + row, rk.y + 8 - row, rx + 8 - row, rk.y + 8 - row, 8)
      end
    end
  end
  for g in all(gates) do
    local gx = g.x - scroll
    if gx > -16 and gx < 132 then
      local gt = g.cy - g.gap / 2
      local gb = g.cy + g.gap / 2
      rectfill(gx, 10, gx + 6, gt, 2)
      rectfill(gx, gb, gx + 6, 118, 2)
      teeth(gx, gt, true)
      teeth(gx, gb, false)
      rectfill(gx - 2, gt - 3, gx + 8, gt - 1, 11)
      rectfill(gx - 2, gb + 1, gx + 8, gb + 3, 11)
      print(g.name, gx - 8, 121, 5)
      if sold[g.x] then print("SOLD", gx - 4, gt - 12, 11) end
    end
  end
  local fx = goal_x - scroll
  if fx > -8 and fx < 132 then
    rectfill(fx, 10, fx + 2, 118, 11)
    print("GOAL", fx - 6, 14, 11)
  end
  circfill(30, py, r + 1, 0)
  circfill(30, py, r, 10)
  circfill(30, py, 2, 7)
  for pt in all(parts) do pset(pt.x, pt.y, pt.c) end
  for pu in all(pops) do print(pu.txt, pu.x, pu.y, 9) end
  rectfill(0, 0, 127, 9, 0)
  print("Y" .. banked .. "/" .. quota, 2, 1, 7)
  local pc = 10
  if in_zone(wx) then pc = 9 end
  print("NOW Y" .. price(), 52, 1, pc)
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

function draw_title()
  cls(0)
  print("KOROMO", 46, 16, 10)
  print("THE FATTER, THE BETTER", 16, 26, 6)
  circfill(24, 52, 5, 0)
  circfill(24, 52, 4, 10)
  circfill(24, 52, 2, 7)
  print("HOLD Z: FLY", 40, 49, 7)
  circfill(24, 76, 9, 0)
  circfill(24, 76, 8, 10)
  circfill(24, 76, 2, 7)
  print("HOLD X IN OIL: GROW", 40, 68, 7)
  print("BIG = HIGH PRICE", 40, 78, 6)
  rectfill(16, 94, 22, 100, 11)
  rectfill(16, 108, 22, 114, 11)
  print("FIT THE GREEN GATE TO SELL", 30, 100, 7)
  print("QUOTA Y" .. quota .. " / 4 GATES", 24, 118, 9)
  if best_total > 0 then print("BEST Y" .. best_total, 44, 108, 6) end
end

function draw_dead()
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
