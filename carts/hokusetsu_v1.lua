function _init()
  state = "title"
  reset_run()
end
function reset_run()
  p = {x=16, y=168, vx=0, vy=0, face=1, lockvx=0,
       hits=2, inv=0, cd=0, ground=false, anim=0}
  weapon = 1
  throws = 0
  hitshots = 0
  deaths = 0
  timef = 0
  cpx, cpy = 16, 168
  cp_hit = false
  maxx = 0
  deathfx = 0
  throwtm = 0
  camx = 0
  camy = 104
  shots = {}
  parts = {}
  popups = {}
  init_foes()
  init_items()
end
function init_items()
  items = {
    {t=2, x=62*8, y=19*8-12, taken=false},
    {t=1, x=76*8, y=15*8-12, taken=false}
  }
end
function addfoe(t, x, y)
  add(foes, {t=t, x=x, y=y, vx=0, vy=0, state=0, tm=0,
             basey=y, dead=false})
end
function init_foes()
  foes = {}
  local gm = {15,22,33,45,52,57,66,68,70,82,86}
  for i=1,#gm do addfoe("monkey", gm[i]*8, 100) end
  addfoe("drop", 26*8, 19*8)
  addfoe("drop", 38*8, 19*8)
  addfoe("drop", 47*8, 19*8)
  crowtrig = {
    {tx=27, done=false}, {tx=40, done=false},
    {tx=60, done=false}, {tx=84, done=false}
  }
end
function solid_at(px, py)
  return fget(mget(flr(px/8), flr(py/8)), 0)
end
function lethal_at(px, py)
  return fget(mget(flr(px/8), flr(py/8)), 1)
end
function box_hit(x, y)
  return solid_at(x+3, y+2) or solid_at(x+12, y+2)
      or solid_at(x+3, y+15) or solid_at(x+12, y+15)
      or solid_at(x+3, y+8) or solid_at(x+12, y+8)
end
function box_lethal(x, y)
  return lethal_at(x+3, y+15) or lethal_at(x+12, y+15)
      or lethal_at(x+7, y+15)
end
function foe_hit(x, y)
  return solid_at(x, y) or solid_at(x+7, y)
      or solid_at(x, y+7) or solid_at(x+7, y+7)
end
function foe_w(f)
  if f.t == "crow" then return 16 end
  return 8
end
function overlap(ax, ay, aw, ah, bx, by, bw, bh)
  return ax < bx+bw and bx < ax+aw and ay < by+bh and by < ay+ah
end
function popup(txt, x, y)
  add(popups, {txt=txt, x=x, y=y, t=0})
end
function burst(x, y)
  for i=1,8 do
    add(parts, {x=x, y=y, vx=rnd(2)-1, vy=rnd(2)-1.5, t=0})
  end
end
function hurt(fx)
  if p.inv > 0 then return end
  if state ~= "play" then return end
  p.hits = p.hits - 1
  if p.hits <= 0 then
    begin_death()
  else
    p.inv = 100
    p.vy = -2.5
    p.ground = false
    if p.x < fx then p.lockvx = -1.2 else p.lockvx = 1.2 end
  end
end
function begin_death()
  if state ~= "play" then return end
  deaths = deaths + 1
  burst(p.x+8, p.y+8)
  burst(p.x+8, p.y+8)
  state = "dying"
  deathfx = 46
end
function respawn()
  p.x, p.y = cpx, cpy
  p.vx, p.vy = 0, 0
  p.hits = 2
  p.inv = 60
  shots = {}
  init_foes()
  init_items()
  camx = mid(0, p.x - 44, 800 - 128)
  camy = mid(0, p.y - 70, 128)
end
function _update60()
  if state == "title" then
    if btnp(4) then state = "play" end
    return
  end
  if state == "dying" then
    deathfx = deathfx - 1
    for pt in all(parts) do
      pt.t = pt.t + 1
      pt.x = pt.x + pt.vx
      pt.y = pt.y + pt.vy
      pt.vy = pt.vy + 0.1
      if pt.t > 25 then del(parts, pt) end
    end
    if deathfx <= 0 then state = "dead" end
    return
  end
  if state == "dead" then
    if btnp(4) then respawn() state = "play" end
    if btnp(5) then state = "title" reset_run() end
    return
  end
  if state == "clear" then
    if btnp(4) then state = "title" reset_run() end
    return
  end
  timef = timef + 1
  if p.x > maxx then maxx = p.x end
  if throwtm > 0 then throwtm = throwtm - 1 end
  if p.inv > 0 then p.inv = p.inv - 1 end
  if p.cd > 0 then p.cd = p.cd - 1 end
  local move = 0
  if btn(0) then move = move - 1 end
  if btn(1) then move = move + 1 end
  if p.ground then
    p.vx = move * 1.5
    p.lockvx = p.vx
    if move ~= 0 then
      p.face = move
      p.anim = p.anim + abs(p.vx)
    else
      p.anim = 0
    end
    if btnp(4) then
      p.vy = -5.4
      p.ground = false
    end
  else
    p.vx = p.lockvx
  end
  p.vy = p.vy + 0.35
  if p.vy > 4.5 then p.vy = 4.5 end
  if p.vx ~= 0 then
    local nx = p.x + p.vx
    if not box_hit(nx, p.y) then
      p.x = nx
    else
      local s = sgn(p.vx)
      while not box_hit(p.x + s*0.5, p.y) do p.x = p.x + s*0.5 end
    end
  end
  if p.x < camx then p.x = camx end
  local was_ground = p.ground
  p.ground = false
  if p.vy ~= 0 then
    local ny = p.y + p.vy
    if not box_hit(p.x, ny) then
      p.y = ny
    else
      local s = sgn(p.vy)
      while not box_hit(p.x, p.y + s*0.5) do p.y = p.y + s*0.5 end
      if p.vy > 0 then p.ground = true end
      p.vy = 0
    end
  end
  if p.ground == false and was_ground == false then
  end
  if box_lethal(p.x, p.y) or p.y > 250 then begin_death() end
  if btnp(5) and p.cd <= 0 then
    throws = throws + 1
    throwtm = 8
    local sx = p.x + 8 + p.face * 6
    if weapon == 1 then
      add(shots, {x=sx, y=p.y+4, vx=p.face*2.3, vy=-2.4, t=1, tm=0})
      p.cd = 20
    else
      add(shots, {x=sx, y=p.y+5, vx=p.face*4.2, vy=0, t=2, tm=0})
      p.cd = 9
    end
  end
  update_shots()
  update_items()
  update_foes()
  if not cp_hit and p.x >= 50*8 then
    cp_hit = true
    cpx, cpy = 50*8, 168
    popup("CHECKPOINT!", p.x - 8, p.y - 14)
  end
  if p.x >= 97*8 then state = "clear" end
  camx = mid(0, p.x - 44, 800 - 128)
  local tcy = mid(0, p.y - 70, 128)
  camy = camy + (tcy - camy) * 0.3
  for pt in all(parts) do
    pt.t = pt.t + 1
    pt.x = pt.x + pt.vx
    pt.y = pt.y + pt.vy
    pt.vy = pt.vy + 0.1
    if pt.t > 25 then del(parts, pt) end
  end
  for pu in all(popups) do
    pu.t = pu.t + 1
    pu.y = pu.y - 0.3
    if pu.t > 70 then del(popups, pu) end
  end
end
function update_shots()
  for s in all(shots) do
    s.tm = s.tm + 1
    if s.t == 1 then s.vy = s.vy + 0.22 end
    s.x = s.x + s.vx
    s.y = s.y + s.vy
    local dead = false
    if solid_at(s.x+4, s.y+4) then dead = true end
    if s.x < camx - 16 or s.x > camx + 144 or s.y > 250 then dead = true end
    if not dead then
      for f in all(foes) do
        if not f.dead and overlap(s.x, s.y, 8, 8, f.x, f.y, foe_w(f), 8) then
          f.dead = true
          hitshots = hitshots + 1
          burst(f.x+4, f.y+4)
          dead = true
          break
        end
      end
    end
    if dead then del(shots, s) end
  end
end
function update_items()
  for it in all(items) do
    if not it.taken and overlap(p.x+3, p.y+2, 10, 14, it.x, it.y, 8, 8) then
      if weapon ~= it.t then
        weapon = it.t
        if weapon == 2 then popup("TAKOYAKI!", it.x - 12, it.y - 10)
        else popup("TEMPURA!", it.x - 12, it.y - 10) end
      end
      it.taken = true
    end
  end
end
function update_foes()
  for ct in all(crowtrig) do
    if not ct.done and p.x > ct.tx * 8 then
      ct.done = true
      addfoe("crow", p.x + 140, p.y - 26)
    end
  end
  for f in all(foes) do
    if f.dead then
    elseif abs(f.x - p.x) > 180 and f.t ~= "crow" then
    elseif f.t == "crow" then
      f.tm = f.tm + 1
      f.x = f.x - 1.25
      f.y = f.basey + sin(f.tm * 0.03) * 7
      if f.x < camx - 24 then f.dead = true end
      if overlap(p.x+3, p.y+2, 10, 14, f.x, f.y, 16, 8) then hurt(f.x) end
    elseif f.t == "drop" and f.state == 0 then
      if p.x > f.x - 46 then f.state = 1 f.tm = 0 end
    elseif f.t == "drop" and f.state == 1 then
      f.tm = f.tm + 1
      if f.tm > 25 then f.state = 2 end
    else
      f.tm = f.tm + 1
      f.vy = f.vy + 0.3
      if f.vy > 4 then f.vy = 4 end
      local ny = f.y + f.vy
      if not foe_hit(f.x, ny) then f.y = ny else f.vy = 0 end
      if f.y > 260 then f.dead = true end
      local cyc = f.tm % 90
      if cyc < 60 then
        local dir = 1
        if p.x < f.x then dir = -1 end
        local nx = f.x + dir * 0.45
        if not foe_hit(nx, f.y) then f.x = nx end
        f.face = dir
      end
      if overlap(p.x+3, p.y+2, 10, 14, f.x, f.y, foe_w(f), 8) then hurt(f.x) end
    end
  end
end
function _draw()
  if state == "title" then draw_title() return end
  if state == "clear" then draw_clear() return end
  if state == "dead" then draw_dead() return end
  draw_bg(camx, camy, timef)
  map(0, 0, 0, 0, 128, 32)
  local ft = 55
  if (flr(timef / 14) % 2) == 1 then ft = 60 end
  for wy=4,18 do
    spr(ft, 97*8, wy*8)
    spr(ft, 98*8, wy*8)
  end
  local fr2 = 3 + (flr(timef / 10) % 2)
  circfill(97*8+4, 19*8-2, fr2, 7)
  circfill(97*8+11, 19*8-1, fr2+1, 7)
  circfill(98*8+4, 19*8-2, fr2, 7)
  for it in all(items) do
    if not it.taken then
      local bob = sin(timef * 0.02 + it.x) * 2
      if it.t == 2 then spr(36, it.x, it.y + bob) else spr(37, it.x, it.y + bob) end
    end
  end
  for f in all(foes) do
    if not f.dead then
      if f.t == "crow" then
        spr(64 + (flr(f.tm / 9) % 2) * 2, f.x, f.y, 2, 1)
      elseif f.t == "drop" and f.state == 0 then
        spr(32, f.x, f.y)
      elseif f.t == "drop" and f.state == 1 then
        spr(32, f.x + rnd(2) - 1, f.y)
      else
        spr(32, f.x, f.y, 1, 1, f.face == 1)
      end
    end
  end
  for s in all(shots) do
    local base = 34
    if s.t == 2 then base = 35 end
    local fr = base + (flr(s.tm / 5) % 2) * 4
    spr(fr, s.x, s.y)
  end
  local blink = state == "dying" or (p.inv > 0 and (flr(p.inv / 3) % 2) == 0)
  if not blink then
    local base = 0
    if p.hits == 1 then base = 6 end
    local fr = base
    local dy = 0
    if throwtm > 0 then
      fr = base + 12
    elseif not p.ground then
      fr = base + 2
    elseif p.anim > 0 then
      local ph = flr(p.anim / 6) % 3
      fr = base + ph * 2
      if ph == 2 then dy = 1 end
    end
    spr(fr, p.x, p.y + dy, 2, 2, p.face < 0)
  end
  for pt in all(parts) do pset(pt.x, pt.y, 7) end
  for pu in all(popups) do print(pu.txt, pu.x, pu.y, 7) end
  camera(0, 0)
  rectfill(0, 0, 127, 8, 1)
  local wname = "TEMPURA"
  if weapon == 2 then wname = "TAKOYAKI" end
  local tsec = flr(timef / 60)
  print(wname .. "  " .. tsec .. "S  DEATH " .. deaths, 2, 1, 7)
  if p.hits == 2 then print("HAPPI", 104, 1, 11) else print("FUNDOSHI", 96, 1, 8) end
  if state == "dying" and deathfx > 38 then
    rectfill(0, 0, 127, 127, 8)
  end
end
function draw_bg(camx,camy,timef)
 camera(0,0)
 fillp()
 cls(15)
 local t=timef%1800
 local vy=flr(camy*0.12)
 local sy=34-vy
 local sx=91
 rectfill(0,0,127,13-vy,2)
 rectfill(0,14-vy,127,28-vy,8)
 rectfill(0,29-vy,127,48-vy,9)
 rectfill(0,49-vy,127,127,15)
 fillp(23130.5)
 rectfill(0,8-vy,127,18-vy,8)
 rectfill(0,23-vy,127,33-vy,9)
 rectfill(0,43-vy,127,54-vy,15)
 fillp()
 fillp(23130.5)
 circfill(sx,sy,23,15)
 fillp()
 circfill(sx,sy,17,15)
 circfill(sx,sy,13,10)
 circfill(sx,sy,11,7)
 for i=0,5 do
  local x=(i*47-flr(camx*0.04)
           +flr(t/45))%178-30
  local y=12+(i*17)%34-vy
  local w=13+(i*7)%23
  line(x,y,x+w,y,15)
  line(x+5,y-1,x+w-3,y-1,15)
  line(x-5,y+2,x+7,y+2,9)
 end
 local p=flr(camx*0.10)
 for x=0,127,2 do
  local u=x+p
  local y=55-vy
    +flr(9*sin(u/117))
    +flr(5*sin(u/53))
    +flr(2*cos(u/21))
  rectfill(x,y,x+1,127,13)
  line(x,y,x+1,y,14)
 end
 fillp(23130.5)
 rectfill(0,62-vy,127,75-vy,15)
 fillp()
 rectfill(0,76-vy,127,127,15)
 p=flr(camx*0.22)
 for x=0,127,2 do
  local u=x+p
  local y=71-flr(camy*0.20)
    +flr(8*sin(u/87))
    +flr(6*cos(u/139))
    +flr(3*sin(u/31))
  rectfill(x,y,x+1,127,2)
  if u%6<2 then
   line(x,y-3,x,y+1,2)
   pset(x+1,y-2,2)
  end
 end
 p=flr(camx*0.34)
 for i=-2,12 do
  local j=i+flr(p/13)
  local x=i*13-p%13
  local y=76-flr(camy*0.27)
    +flr(7*sin(j/9))
    +flr(4*cos(j/5))
  line(x,y,x-2,119,2)
  line(x+1,y,x-1,119,2)
  circfill(x,y,10,2)
  circfill(x-5,y-3,6,4)
  circfill(x+4,y-5,7,4)
  circfill(x,y-8,6,8)
  circfill(x-5,y-7,3,8)
  line(x-3,y-13,x+2,y-13,9)
  pset(x+4,y-11,9)
 end
 fillp(23130.5)
 rectfill(0,85,127,97,13)
 fillp()
 rectfill(0,98,127,127,13)
 local drift=flr(camx*0.16)%96
 fillp(23130.5)
 for i=0,2 do
  local x=35+i*96-drift
  for y=0,105 do
   local l=x-flr(y*0.48)
   local w=5+flr(y/9)
   line(l,y,l+w,y,15)
  end
 end
 fillp()
 for i=0,2 do
  local x=35+i*96-drift
  line(x,0,x-35,73,15)
 end
 p=flr(camx*0.58)
 for i=-1,3 do
  local j=i+flr(p/59)
  local x=i*59-p%59
  local bend=flr(8*sin(j/7))
  local y=43-flr(camy*0.38)
    +flr(7*cos(j/5))
  for k=-3,3 do
   line(x+k,127,x+bend+k,y+28,1)
  end
  for k=-2,2 do
   line(x+bend+k,y+28,x-5+k,y,1)
   line(x-5+k,y,x+5+k,y-25,1)
  end
  line(x+3,115,x+bend+3,y+28,4)
  line(x+bend+3,y+28,x-2,y,4)
  line(x-4,y+3,x-21,y-8,1)
  line(x-4,y+4,x-21,y-7,1)
  line(x-21,y-8,x-28,y-7,1)
  line(x-17,y-5,x-19,y-15,1)
  line(x-2,y-3,x+18,y-13,1)
  line(x-2,y-2,x+18,y-12,1)
  line(x+13,y-10,x+22,y-24,1)
  line(x+17,y-13,x+29,y-16,1)
  circfill(x-20,y-15,10,1)
  circfill(x-8,y-23,13,1)
  circfill(x+7,y-26,12,1)
  circfill(x+20,y-21,9,1)
  circfill(x-21,y-19,9,2)
  circfill(x-12,y-25,11,2)
  circfill(x+4,y-30,13,2)
  circfill(x+18,y-25,8,2)
  circfill(x-22,y-23,6,8)
  circfill(x-11,y-29,8,8)
  circfill(x+3,y-35,10,8)
  circfill(x+16,y-30,7,8)
  circfill(x-20,y-27,3,9)
  circfill(x-8,y-34,4,9)
  circfill(x+7,y-40,4,9)
  line(x+14,y-36,x+19,y-36,9)
  for k=0,4 do
   local a=x-25+k*10
   local b=y-13+flr(4*sin((j+k)/6))
   pset(a,b,8)
   pset(a+1,b,4)
   pset(a,b+1,4)
  end
 end
 for i=0,13 do
  local speed=1+i%3
  local phase=(t+i*113)%360
  local x=(i*37
    -flr(camx*(0.36+(i%2)*0.36))
    -flr(phase*speed/9)
    +flr(5*sin(phase/70+i/9)))%144-8
  local y=(i*23
    +flr(phase*speed/7)
    -flr(camy*0.4))%116
  local c=8
  if i%3==0 then c=9 end
  if i%5==0 then c=15 end
  pset(x,y,c)
  if i%2==0 then
   pset(x+1,y,c)
   if cos(phase/27)>0 then
    pset(x,y-1,c)
    pset(x-1,y+1,4)
   else
    pset(x+1,y+1,4)
   end
  end
 end
 fillp()
 camera(flr(camx),flr(camy))
end
function draw_dead()
  cls(1)
  print("YOU DIED", 46, 18, 8)
  local tsec = flr(timef / 60)
  local acc = 0
  if throws > 0 then acc = flr(hitshots * 100 / throws) end
  local prog = flr(maxx * 100 / (97 * 8))
  print("TIME     " .. tsec .. "S", 30, 44, 6)
  print("DEATHS   " .. deaths, 30, 56, 6)
  print("PROGRESS " .. prog .. "%", 30, 68, 6)
  print("THROWS   " .. throws, 30, 80, 6)
  print("HIT      " .. acc .. "%", 30, 92, 6)
  if (flr(time() * 2) % 2) == 0 then
    print("Z: RETRY", 32, 108, 7)
  end
  print("X: QUIT TO TITLE", 32, 118, 5)
end
function draw_title()
  cls(1)
  print("HOKUSETSU", 34, 30, 7)
  print("NO YABOU", 40, 40, 8)
  spr(0, 56, 56, 2, 2)
  print("STAGE 1: MINOH", 32, 84, 6)
  if (flr(time() * 2) % 2) == 0 then
    print("PRESS Z TO START", 28, 100, 7)
  end
  print("ARROWS MOVE / Z JUMP / X THROW", 6, 116, 5)
end
function rank_title()
  if deaths == 0 then return "MINOH NO KAMI" end
  if deaths <= 5 then return "TEMPURA MEIJIN" end
  if deaths <= 12 then return "HAPPI MASTER" end
  if deaths <= 20 then return "FUNDOSHI FIGHTER" end
  return "NEVER GIVE UP"
end
function draw_clear()
  cls(1)
  print("STAGE 1 CLEAR!", 34, 8, 7)
  circfill(64, 44, 22, 8)
  circfill(64, 40, 12, 7)
  circfill(59, 38, 3, 0)
  circ(69, 38, 3, 0)
  circfill(64, 46, 2, 0)
  local tsec = flr(timef / 60)
  local acc = 0
  if throws > 0 then acc = flr(hitshots * 100 / throws) end
  print("TIME    " .. tsec .. "S", 34, 78, 6)
  print("DEATHS  " .. deaths, 34, 88, 6)
  print("THROWS  " .. throws, 34, 98, 6)
  print("HIT     " .. acc .. "%", 34, 108, 6)
  print("RANK: " .. rank_title(), 22, 118, 10)
end
