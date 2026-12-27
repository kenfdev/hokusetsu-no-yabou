pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
-- star catch v0
-- a tiny pico-8 prototype led by light
-- move: arrow keys / d-pad
-- start & restart: x or z

function reset_game()
 px=60
 score=0
 lives=3
 stars={}
 spawn_t=0
 fall_spd=1.2
end

function _init()
 state="title"
 reset_game()
end

function spawn_star()
 add(stars,{x=8+rnd(112),y=-4,spd=fall_spd+rnd(0.8)})
end

function _update()
 if state=="title" then
  if btnp(4) or btnp(5) then
   reset_game()
   state="play"
  end
  return
 end

 if state=="over" then
  if btnp(4) or btnp(5) then
   state="title"
  end
  return
 end

 -- play state
 if btn(0) then px-=2 end
 if btn(1) then px+=2 end
 px=mid(4,px,116)

 spawn_t+=1
 if spawn_t>=18 then
  spawn_t=0
  spawn_star()
  fall_spd=min(3,fall_spd+0.02)
 end

 for s in all(stars) do
  s.y+=s.spd
  -- caught? player is at y=116
  if s.y>=112 and s.y<=122 and abs(s.x-px)<=9 then
   score+=10
   del(stars,s)
  elseif s.y>128 then
   lives-=1
   del(stars,s)
   if lives<=0 then state="over" end
  end
 end
end

function _draw()
 cls(1)
 -- stars in the sky (background dots)
 for i=0,20 do
  pset((i*37)%128,(i*53)%100,5)
 end

 if state=="title" then
  print("star catch",44,44,10)
  print("catch the falling stars!",22,62,7)
  print("move: arrows",40,78,6)
  print("press x to start",36,92,11)
  return
 end

 -- falling stars
 for s in all(stars) do
  circfill(s.x,s.y,2,10)
  pset(s.x,s.y,7)
 end

 -- player: a little basket / ship
 rectfill(px-8,116,px+8,120,8)
 rectfill(px-8,116,px+8,117,9)
 circfill(px,112,3,7)

 print("score:"..score,4,4,7)
 print("life:"..lives,96,4,8)

 if state=="over" then
  rectfill(24,48,104,84,0)
  print("game over",44,56,8)
  print("score:"..score,48,66,7)
  print("press x",50,76,11)
 end
end
