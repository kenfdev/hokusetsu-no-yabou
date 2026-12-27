## 1. ART DIRECTION

**「紅葉地獄」— The Vermilion Gorge.** Minoh at the last moment before sunset, rendered like a woodblock print brought to life, with a molten peach sky, distant violet mountains, blood-red maple canopies and almost-black indigo foreground silhouettes. The waterfall cuts through this warm landscape like a bolt of cold white light. The hero is a determined little festival vendor with a streaming headband, oversized sleeves, white lapels and a defiant expression. The signature visual trick is a series of diagonal, dithered shafts of sunlight passing through independently scrolling layers of twisted trees, creating an illusion of atmospheric depth far beyond the screen's resolution.

## 2. SPRITES

### Hero — 16×16

```python
HEAD = [
    ".....kkk.kk.....",
    "....kkkkkkkk....",
    "rr.rrrrrrrrrr...",
    ".rrrrkksssskk...",
    "rr..ksnssskwss..",
    "....kknssrsssk..",
    ".....kknnsssk...",
]

BODY_HAPPI = [
    "....kbbwwkbk....",
    "...kbbbkwwkbko..",
    "..kbbwbkkwksyyo.",
    "..kwkkbbbbkkso..",
    "...sskkwwrrk....",
    "..kbbbwkkbbwk...",
]

BODY_FUNDOSHI = [
    "....knsswnsk....",
    "...ksssnssnsko..",
    "..kssknssnksyyo.",
    "..knnksssnkkso..",
    "...sskwwwwwk....",
    "....knnwwwnk....",
]

BODY_HAPPI_THROW = [
    "....kbbwwkbbwwss",
    "...kbbbkwwbbkkns",
    "..kbbwbkkwkk....",
    ".kswkkbbbbbk....",
    "..nkkkwwwrrk....",
    ".kbbbbwkkbbwk...",
]

BODY_FUNDOSHI_THROW = [
    "....knsswsssswss",
    "...ksssnnnnnnnns",
    "..kssknssnsk....",
    ".ksnkksssnsk....",
    "..n..kwwwwwk....",
    "....knnwwwnk....",
]

LEGS_STAND = [
    "....kns..knsk...",
    "...kkww..kwwk...",
    "...kkkk..kkkkk..",
]

LEGS_RUNA = [
    "..wnns....knss..",
    ".kwk.......kwwk.",
    ".kk.........kkkk",
]

LEGS_RUNB = [
    ".....knssnsk....",
    "......kwwkkw....",
    ".....kkkk.kkk...",
]
```

### Enemies

The monkey has a red Japanese macaque face, protruding ears and long, grasping arms. Its compact silhouette also works upside down for falling baby monkeys. The crow has a red eye, hooked golden beak and grey-purple flight feathers.

```python
monkey = [
    "..knnnk.",
    ".knosnnk",
    "nnrssrnn",
    "snksskns",
    ".knrrnk.",
    "nknssknk",
    "s.knnk.s",
    ".kn..nk.",
]

crow_a = [
    "..k..kk.........",
    "..kkk13kk.......",
    "...k13311k..kk..",
    ".k..k1111kkkrko.",
    ".3kkk11111111koo",
    "..kk11113311k...",
    ".k...kk11kk.....",
    "......n..n......",
]

crow_b = [
    "................",
    "............kk..",
    ".k33kk..kkkkrko.",
    "..kk111111111koo",
    ".kkk11331111k...",
    "...k11311kk.....",
    "..k1131kk.......",
    ".k1k1kk.........",
]
```

### Weapons and pickups

The tempura uses a golden batter crust, a white oil glint and separated maple lobes. The takoyaki uses dark sauce, a mayonnaise streak, green aonori and an exposed diagonal skewer. Both `_b` frames are exact clockwise 90-degree rotations.

```python
tempura = [
    "...o....",
    "o..ao.o.",
    "oa.asa.o",
    ".oaawao.",
    "soaaaaoo",
    ".noaon..",
    ".onn.o..",
    "...n....",
]

tempura_b = [
    "...s.oo.",
    ".onooa..",
    ".noaa...",
    "nnaaaaao",
    "..oawso.",
    ".onaaa..",
    "...oo.o.",
    "...o.o..",
]

takoyaki = [
    "......so",
    "...nnnos",
    "..nwsrn.",
    "..nnsvn.",
    "..osnoo.",
    ".nooon..",
    "so.nn...",
    "n.......",
]

takoyaki_b = [
    "ns......",
    ".on.....",
    "..oonn..",
    ".nosnwn.",
    ".nonssn.",
    "..novrn.",
    "...onnos",
    "......so",
]

tako_pic = [
    ".....so.",
    "....nrnn",
    "....swvn",
    "..nnooo.",
    ".nwsnn..",
    ".ovon...",
    ".oon....",
    "s.......",
]

temp_pic = [
    "...r....",
    "r..o..r.",
    "oroaroo.",
    ".oawao.r",
    "rooaoor.",
    "..ror...",
    ".ro.or..",
    "...n....",
]
```

### Terrain — fallen maple leaves and volcanic rock

The `grass` slots now represent maple-covered cliff edges. Warm, thin highlights define walkable surfaces, while the rock beneath falls rapidly into indigo shadow.

```python
grass = [
    "oowsssoo",
    "rddeeesd",
    "dr11eeed",
    "1111d11e",
    "eee11111",
    "eeeee11d",
    "1eeee111",
    "11111e11",
]

grass2 = [
    "oossoooo",
    "ddsoorrr",
    "eedd11rd",
    "1ee11111",
    "11e11eee",
    "d111eeee",
    "111eeee1",
    "11e11111",
]

dirt = [
    "111111ee",
    "11eeeeee",
    "1eeeee11",
    "1ee11111",
    "1111de11",
    "11eee111",
    "1eee1111",
    "11111111",
]

dirt2 = [
    "ee111111",
    "ee111111",
    "1111eeee",
    "111eeeee",
    "1eeee111",
    "1ee11111",
    "1111111d",
    "11111111",
]

stone = [
    "osssssss",
    "ssseeees",
    "eeee1eee",
    "eee111ee",
    "ee111eee",
    "11eeeee1",
    "eeeee111",
    "11111111",
]

stone2 = [
    "ssssssso",
    "eeeseeee",
    "eeeee1ee",
    "ee11111e",
    "111ee111",
    "1eeeeee1",
    "eee11111",
    "11111111",
]
```

### Maple trees — three lighting values

Use `leaves2` for sunlit upper crowns, `leaves` for the main foliage and `leaves3` for hanging shadow masses.

```python
trunk = [
    "11e11ddo",
    "11e11ddd",
    "1e111ded",
    "1e11dd1d",
    "111dd11d",
    "11dd111e",
    "11d111de",
    "11e11ddo",
]

leaves = [
    "rrdrrroo",
    "drrrrroo",
    "rrroorro",
    "drroorrr",
    "ddrrrrdr",
    "1ddrrddd",
    "d1ddrd1d",
    "rrddrrdr",
]

leaves2 = [
    "oorrooro",
    "osooooor",
    "oooorroo",
    "roroorrr",
    "rrroorro",
    "drrroorr",
    "rrdrrrrd",
    "rroorrrr",
]

leaves3 = [
    "ddrdrrdd",
    "1ddrrrdd",
    "11ddrddd",
    "1ddddd11",
    "ddd1111d",
    "rd1111dd",
    "dd11dddr",
    "1dddrrdd",
]
```

### River and waterfall

The river is an ink-dark surface broken by horizontal reflections. The waterfall reverses that value structure into predominantly white, irregular vertical ribbons.

```python
water = [
    "bbssbbbb",
    "11bbbwbb",
    "e111111b",
    "11bbb111",
    "b11111ee",
    "111ee111",
    "111111bb",
    "bb111111",
]

falls = [
    "bswwsbsw",
    "bswwsbsw",
    "sswwsbss",
    "swwwsbss",
    "swwssbbw",
    "swwsbbww",
    "sswsbsww",
    "bswsbsww",
]

falls2 = [
    "wsbswwss",
    "wsbswwss",
    "ssbswwws",
    "sbbswwws",
    "sbsswwsw",
    "wbswwssw",
    "wbswwsbw",
    "wsbswwss",
]
```

### Daruma shrine and trail sign

```python
shrine = [
    "...oo...",
    ".ddrrdd.",
    "11111111",
    ".dowwod.",
    ".d1rr1d.",
    ".drwwrd.",
    ".droord.",
    "ee1111ee",
]

sign = [
    "......1.",
    ".dddddo1",
    "1ooowwoo",
    "1owwwwwo",
    "1ooowwoo",
    ".1111d11",
    "...1d...",
    "...1d...",
]
```

### Asset validation

```python
for rows in (HEAD,):
    assert len(rows) == 7
    assert all(len(r) == 16 and set(r) <= HERO.keys()
               for r in rows)

for rows in (BODY_HAPPI, BODY_FUNDOSHI,
             BODY_HAPPI_THROW, BODY_FUNDOSHI_THROW):
    assert len(rows) == 6
    assert all(len(r) == 16 and set(r) <= HERO.keys()
               for r in rows)

for rows in (LEGS_STAND, LEGS_RUNA, LEGS_RUNB):
    assert len(rows) == 3
    assert all(len(r) == 16 and set(r) <= HERO.keys()
               for r in rows)

for rows in (monkey, tempura, tempura_b, takoyaki,
             takoyaki_b, tako_pic, temp_pic):
    assert len(rows) == 8
    assert all(len(r) == 8 and set(r) <= SM.keys()
               for r in rows)

for rows in (crow_a, crow_b):
    assert len(rows) == 8
    assert all(len(r) == 16 and set(r) <= SM.keys()
               for r in rows)

for rows in (grass, grass2, dirt, dirt2, stone, stone2,
             trunk, leaves, leaves2, leaves3,
             water, falls, falls2, shrine, sign):
    assert len(rows) == 8
    assert all(len(r) == 8 and set(r) <= T.keys()
               for r in rows)
    if rows not in (shrine, sign):
        assert all("." not in r for r in rows)

assert tempura_b == rot90(tempura)
assert takoyaki_b == rot90(takoyaki)
```

## 3. BACKGROUND & SCENE CODE

The composition has five depth planes, a fixed setting sun, two scrolling mountain ranges, distant autumn woodland, diagonal light shafts and a much closer layer of crooked maple trunks. All geometry uses the supplied drawing primitives.

`timef` is a frame counter at 30 FPS. The function restores the world camera for the subsequent map draw. The sprite grid dimensions and rotations were checked programmatically. The Lua rendering has not been runtime-tested inside PICO-8.

```lua
function draw_bg(camx,camy,timef)
 camera(0,0)
 fillp()
 cls(15)

 local t=timef%1800
 local vy=flr(camy*0.12)
 local sy=34-vy
 local sx=91

 -- 1. lacquer sunset
 rectfill(0,0,127,13-vy,2)
 rectfill(0,14-vy,127,28-vy,8)
 rectfill(0,29-vy,127,48-vy,9)
 rectfill(0,49-vy,127,127,15)

 -- transparent checkerboard transitions
 fillp(23130.5)
 rectfill(0,8-vy,127,18-vy,8)
 rectfill(0,23-vy,127,33-vy,9)
 rectfill(0,43-vy,127,54-vy,15)
 fillp()

 -- halo and sun disc
 fillp(23130.5)
 circfill(sx,sy,23,15)
 fillp()
 circfill(sx,sy,17,15)
 circfill(sx,sy,13,10)
 circfill(sx,sy,11,7)

 -- long woodblock cloud slashes
 for i=0,5 do
  local x=(i*47-flr(camx*0.04)
           +flr(t/45))%178-30
  local y=12+(i*17)%34-vy
  local w=13+(i*7)%23
  line(x,y,x+w,y,15)
  line(x+5,y-1,x+w-3,y-1,15)
  line(x-5,y+2,x+7,y+2,9)
 end

 -- 2. far folded mountains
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

 -- haze at the mountain feet
 fillp(23130.5)
 rectfill(0,62-vy,127,75-vy,15)
 fillp()
 rectfill(0,76-vy,127,127,15)

 -- 3. nearer purple ridge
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

 -- 4. distant maple crowns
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

 -- mist through the lower woodland
 fillp(23130.5)
 rectfill(0,85,127,97,13)
 fillp()
 rectfill(0,98,127,127,13)

 -- 5. shafts of late-afternoon light
 -- slant down toward the lower left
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

 -- thin illuminated edge of each shaft
 for i=0,2 do
  local x=35+i*96-drift
  line(x,0,x-35,73,15)
 end

 -- 6. crooked, near-silhouette maples
 p=flr(camx*0.58)

 for i=-1,3 do
  local j=i+flr(p/59)
  local x=i*59-p%59
  local bend=flr(8*sin(j/7))
  local y=43-flr(camy*0.38)
    +flr(7*cos(j/5))

  -- flared trunk and hooked upper stem
  for k=-3,3 do
   line(x+k,127,x+bend+k,y+28,1)
  end

  for k=-2,2 do
   line(x+bend+k,y+28,x-5+k,y,1)
   line(x-5+k,y,x+5+k,y-25,1)
  end

  -- sunset-facing bark edge
  line(x+3,115,x+bend+3,y+28,4)
  line(x+bend+3,y+28,x-2,y,4)

  -- long asymmetrical branch forks
  line(x-4,y+3,x-21,y-8,1)
  line(x-4,y+4,x-21,y-7,1)
  line(x-21,y-8,x-28,y-7,1)
  line(x-17,y-5,x-19,y-15,1)

  line(x-2,y-3,x+18,y-13,1)
  line(x-2,y-2,x+18,y-12,1)
  line(x+13,y-10,x+22,y-24,1)
  line(x+17,y-13,x+29,y-16,1)

  -- dark lobed canopy undersides
  circfill(x-20,y-15,10,1)
  circfill(x-8,y-23,13,1)
  circfill(x+7,y-26,12,1)
  circfill(x+20,y-21,9,1)

  -- vermilion crown masses
  circfill(x-21,y-19,9,2)
  circfill(x-12,y-25,11,2)
  circfill(x+4,y-30,13,2)
  circfill(x+18,y-25,8,2)

  circfill(x-22,y-23,6,8)
  circfill(x-11,y-29,8,8)
  circfill(x+3,y-35,10,8)
  circfill(x+16,y-30,7,8)

  -- broken gold rim
  circfill(x-20,y-27,3,9)
  circfill(x-8,y-34,4,9)
  circfill(x+7,y-40,4,9)
  line(x+14,y-36,x+19,y-36,9)

  -- hanging isolated leaf clusters
  for k=0,4 do
   local a=x-25+k*10
   local b=y-13+flr(4*sin((j+k)/6))
   pset(a,b,8)
   pset(a+1,b,4)
   pset(a,b+1,4)
  end
 end

 -- 7. wind-blown momiji
 -- two independent depth speeds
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
```

### Map and foreground direction

- **Break the rectangular level silhouette.** Build exposed stone paths between irregular rock outcrops. Leave open spaces underneath bridges and ledges so the distant mountains remain visible.
- **Reserve blue for the hero and water.** Keep the environment overwhelmingly vermilion, peach, aubergine and indigo. The happi coat becomes the strongest moving blue shape on screen.
- **Compose trees in masses.** Arrange foliage in uneven clusters 3–7 tiles wide, with `leaves2` concentrated on upper-right edges and `leaves3` underneath. Extend bare branches beyond the foliage with `line()`.
- **Frame the camera.** After drawing the map, add occasional black and indigo branches entering from the upper corners, plus small tapered grass silhouettes along the bottom. Keep the central combat area clear.
- **Give the shrine a presence.** Place the daruma tile on a two-tile stone plinth beneath a miniature roof. Add two thin vermilion posts, a suspended white paper streamer and a pulsing yellow spark when activated.
- **Stage the waterfall reveal.** Gradually thin the canopy before the goal. Open onto a waterfall 5–7 tiles wide extending beyond the top of the screen, with dark cliffs enclosing both sides. Alternate `falls` and `falls2` in irregular columns and scroll their texture downward independently of the map.
- **Animate the basin.** Draw overlapping white and light-grey foam circles of radius 2–5 where the waterfall meets the river. Scatter short horizontal reflections and rising spray pixels over the dark water.
- **Make the final vista count.** Reduce the falling red leaves near the basin and replace them with white spray. Keep one silhouetted maple branch across the top of the waterfall, with a handful of brilliant orange leaves catching the sunset.