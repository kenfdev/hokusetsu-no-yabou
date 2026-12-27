-- momiji rise: one-button prototype v2
-- hold z/x: rise. release: sink. reach 33m.

function _init()
  cartdata("momiji_rise_p1")
  best_score = dget(0)
  best_pct = dget(1)
  attempts = 0
  t = 0
  state = "title"
  parts = {}
  pops = {}
  reset_run()
end

function reset_run()
  alt = 0
  py = 64
  vy = 0
  score = 0
  grazes = 0
  mult = 1
  deadtm = 0
  lastpct = 0
  obs = {}
  nextseg = 0
  spawn_until(400)
end

pats = {
  {t="ledge", side=0, w=46},
  {t="ledge", side=1, w=52},
  {t="ledge", side=0, w=30},
  {t="crow"},
  {t="ledge", side=1, w=38},
  {t="hand", side=0},
  {t="ledge", side=0, w=56},
  {t="crow"},
  {t="ledge", side=1, w=30},
  {t="hand", side=1},
  {t="ledge", side=0, w=40},
  {t="ledge", side=1, w=58},
}

function spawn_until(limit)
  while nextseg * 46 < limit do
    local i = nextseg
    local pat = pats[(i % #pats) + 1]
    local o = {t=pat.t, side=pat.side or 0, wy=(i + 4) * 46, grazed=false}
    if pat.w then o.w = pat.w + ((i * 37) % 13) - 6 end
    add(obs, o)
    nextseg = nextseg + 1
  end
end

goal_alt = 33 * 24

function _update60()
  t = t + 1
  if state == "title" then
    if btnp(4) or btnp(5) then
      state = "learn"
      lstep = 1
      lt = 0
      py = 64
      vy = 0
    end
    return
  end
  if state == "learn" then
    upd_physics()
    py = mid(16, py, 108)
    if lstep == 1 then
      if btn(4) or btn(5) then lt = lt + 1 else lt = 0 end
      if lt > 25 then lstep = 2 lt = 0 end
    else
      if not (btn(4) or btn(5)) then lt = lt + 1 else lt = 0 end
      if lt > 25 then
        reset_run()
        attempts = attempts + 1
        state = "play"
      end
    end
    return
  end
  if state == "dead" then
    deadtm = deadtm + 1
    upd_fx()
    if deadtm > 25 and (btnp(4) or btnp(5)) then
      reset_run()
      attempts = attempts + 1
      state = "play"
    end
    return
  end
  if state == "clear" then
    upd_fx()
    if btnp(4) or btnp(5) then
      reset_run()
      state = "title"
    end
    return
  end
  local spd = 1.15 + min(0.85, alt / 2600)
  alt = alt + spd
  score = score + spd * mult * 0.1
  spawn_until(alt + 400)
  upd_physics()
  if py < 6 or py > 114 then die() return end
  for o in all(obs) do
    local sy = 110 - (o.wy - alt)
    if sy < -30 then
      del(obs, o)
    else
      local hit, near = ob_hit(o, sy)
      if hit then die() return end
      if near and not o.grazed then
        o.grazed = true
        grazes = grazes + 1
        mult = min(9, 1 + flr(grazes / 4))
        popup("KASURI!", 52, py - 12)
        for i=1,5 do
          add(parts, {x=48, y=py, vx=rnd(2)-1, vy=rnd(2)-1.5, t=0, c=10})
        end
      end
    end
  end
  upd_fx()
  if alt >= goal_alt then
    state = "clear"
    if score > best_score then best_score = flr(score) dset(0, best_score) end
    dset(1, 100)
    best_pct = 100
  end
end

function upd_physics()
  if btn(4) or btn(5) then
    vy = vy - 0.34
  else
    vy = vy + 0.19
  end
  vy = mid(-3.1, vy, 3.4)
  py = py + vy
end

function ob_box(o, sy)
  if o.t == "ledge" then
    if o.side == 0 then return 0, sy, o.w, 9 end
    return 128 - o.w, sy, o.w, 9
  end
  if o.t == "hand" then
    local dist = o.wy - alt
    local ext = 0
    if dist < 150 then ext = min(40, (150 - dist) * 0.75) end
    if o.side == 0 then return 0, sy - 2, ext, 10 end
    return 128 - ext, sy - 2, ext, 10
  end
  if o.t == "crow" then
    local cx = 132 - ((o.wy * 2 + alt) % 176)
    return cx, sy - 3, 14, 7
  end
  return 0, 0, 0, 0
end

function ob_hit(o, sy)
  local bx, by, bw, bh = ob_box(o, sy)
  if bw <= 0 then return false, false end
  local hit = overlap(44, py, 9, 8, bx, by, bw, bh)
  local near = not hit and overlap(38, py - 6, 21, 20, bx, by, bw, bh)
  return hit, near
end

function overlap(ax, ay, aw, ah, bx, by, bw, bh)
  return ax < bx + bw and bx < ax + aw and ay < by + bh and by < ay + ah
end

function die()
  lastpct = flr(alt * 100 / goal_alt)
  if score > best_score then best_score = flr(score) dset(0, best_score) end
  if lastpct > best_pct then best_pct = lastpct dset(1, best_pct) end
  for i=1,18 do
    add(parts, {x=48, y=py + 4, vx=rnd(4)-2, vy=rnd(3)-2.5, t=0, c=({8, 9, 10, 7})[1 + (i % 4)]})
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
    pt.vy = pt.vy + 0.08
    if pt.t > 26 then del(parts, pt) end
  end
  for pu in all(pops) do
    pu.t = pu.t + 1
    pu.y = pu.y - 0.4
    if pu.t > 45 then del(pops, pu) end
  end
end

function arrow_up(x, y, c)
  line(x + 3, y, x + 3, y + 7, c)
  line(x, y + 3, x + 3, y, c)
  line(x + 6, y + 3, x + 3, y, c)
end

function arrow_dn(x, y, c)
  line(x + 3, y, x + 3, y + 7, c)
  line(x, y + 4, x + 3, y + 7, c)
  line(x + 6, y + 4, x + 3, y + 7, c)
end

function _draw()
  if state == "title" then draw_title() return end
  if state == "learn" then draw_learn() return end
  draw_world()
  if state == "dead" then draw_dead() end
  if state == "clear" then draw_clear() end
end

function draw_world()
  cls(15)
  rectfill(0, 0, 127, 30, 9)
  rectfill(0, 30, 127, 62, 15)
  local fo = flr(alt / 2) % 8
  for ty=-1,16 do
    local ft = 55
    if (ty + flr(alt / 16)) % 2 == 0 then ft = 60 end
    spr(ft, 100, ty * 8 - fo)
    spr(ft, 108, ty * 8 - fo)
  end
  rectfill(0, 0, 9, 127, 1)
  rectfill(118, 0, 127, 127, 1)
  for i=0,7 do
    local by = i * 16 - (flr(alt / 2) % 16)
    pset(10, by + (i * 37) % 9, 3)
    pset(117, by + (i * 53) % 9, 3)
  end
  local remain = goal_alt - alt
  if remain < 150 then
    local gy = 110 - remain
    rectfill(24, gy - 14, 27, gy, 8)
    rectfill(92, gy - 14, 95, gy, 8)
    rectfill(20, gy - 18, 99, gy - 14, 8)
    print("GOAL", 52, gy - 26, 8)
  end
  for o in all(obs) do
    local sy = 110 - (o.wy - alt)
    if sy > -30 and sy < 140 then draw_ob(o, sy) end
  end
  if state == "play" then
    local fr = 34
    if (flr(alt / 6) % 2) == 1 then fr = 38 end
    spr(fr, 44, py)
    if alt < 120 then
      print("YOU", 42, py - 16, 7)
      line(47, py - 7, 49, py - 7, 7)
      pset(48, py - 5, 7)
    end
    if vy < -1 then
      pset(47, py + 9, 7)
      pset(49, py + 10, 7)
    end
  end
  for pt in all(parts) do pset(pt.x, pt.y, pt.c) end
  for pu in all(pops) do print(pu.txt, pu.x, pu.y, 10) end
  fillp(23130)
  rectfill(0, 0, 127, 5, 7)
  rectfill(0, 120, 127, 127, 7)
  fillp()
  rectfill(0, 6, 127, 13, 1)
  local m = flr(alt / 24)
  local pct = min(100, flr(alt * 100 / goal_alt))
  print(m .. "M  " .. pct .. "%  X" .. mult, 2, 7, 7)
  line(125, 16, 125, 118, 5)
  local my = 118 - flr(pct * 1.02)
  rectfill(123, my, 127, my + 1, 10)
  line(125, 16, 125, 10, 8)
  line(125, 10, 131, 12, 8)
  line(131, 12, 125, 14, 8)
end

function draw_ob(o, sy)
  local bx, by, bw, bh = ob_box(o, sy)
  if o.t == "ledge" then
    rectfill(bx, by, bx + bw - 1, by + bh - 1, 1)
    line(bx, by, bx + bw - 1, by, 8)
    for i=0, flr(bw / 7) do
      pset(bx + (i * 7 + o.wy) % bw, by + 1, 9)
    end
  elseif o.t == "hand" then
    if bw > 2 then
      local mx = bx
      if o.side == 1 then mx = bx + bw - 8 end
      spr(32, mx, by + 1, 1, 1, o.side == 1)
      rectfill(bx, by + 4, bx + bw - 1, by + 5, 4)
    end
  elseif o.t == "crow" then
    local fr = 64
    if (flr(alt / 5) % 2) == 1 then fr = 66 end
    spr(fr, bx, by, 2, 1)
  end
end

function draw_title()
  cls(1)
  print("MOMIJI RISE", 34, 24, 8)
  local bob = flr(sin(t / 30) * 3)
  spr(34, 22, 46 + bob)
  arrow_up(36, 42 + bob, 10)
  print("HOLD Z/X", 48, 44, 7)
  print("= UP", 48, 54, 6)
  spr(38, 22, 76 - bob)
  arrow_dn(36, 80 - bob, 12)
  print("RELEASE", 48, 74, 7)
  print("= DOWN", 48, 84, 6)
  print("REACH THE TOP: 33M", 22, 102, 10)
  print("PRESS Z/X", 42, 114, 7)
  if best_pct > 0 then print("BEST " .. best_pct .. "%", 44, 58, 6) end
end

function draw_learn()
  cls(15)
  rectfill(0, 0, 127, 30, 9)
  rectfill(0, 0, 9, 127, 1)
  rectfill(118, 0, 127, 127, 1)
  local fr = 34
  if (t % 20) < 10 then fr = 38 end
  spr(fr, 44, py)
  print("YOU", 42, py - 14, 1)
  if lstep == 1 then
    print("1) HOLD Z/X", 30, 24, 1)
    arrow_up(60, 40, 8)
    if lt > 0 then print("OK...", 56, 100, 3) end
  else
    print("2) NOW RELEASE", 26, 24, 1)
    arrow_dn(60, 40, 12)
    if lt > 0 then print("OK...", 56, 100, 3) end
  end
  print("HOLD = UP", 34, 112, 1)
  print("RELEASE = DOWN", 24, 120, 1)
end

function draw_dead()
  rectfill(24, 44, 104, 84, 1)
  print("CRASHED", 46, 50, 8)
  print(lastpct .. "%", 56, 62, 7)
  print("SCORE " .. flr(score), 38, 72, 6)
  if deadtm > 25 then print("Z/X: RETRY", 40, 92, 10) end
  print("ATTEMPT " .. attempts, 40, 102, 5)
end

function draw_clear()
  rectfill(16, 40, 112, 88, 1)
  print("TOP OF THE FALLS!", 22, 48, 10)
  print("SCORE " .. flr(score), 36, 62, 7)
  print("GRAZES " .. grazes, 38, 72, 7)
  print("Z/X: TITLE", 42, 96, 6)
end
