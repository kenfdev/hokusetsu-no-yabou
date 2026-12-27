# Build hokusetsu_v1.p8 from lua source + generated gfx/gff/map
sheet = [[0]*128 for _ in range(128)]
def blit(rows, ox, oy, cmap):
    for y,row in enumerate(rows):
        for x,ch in enumerate(row):
            sheet[oy+y][ox+x] = cmap[ch]

HERO = {'3':3,'5':5,'7':7,'v':3,'g':11,'d':4,'e':5,'r':8,'s':15,'k':1,'b':12,'w':7,'o':9,'y':10,'n':4,'.':0,'h':4,'a':10,'1':1,'9':9}
HEAD = [
".....kkk.kk.....",
"....kkkkkkkk....",
"rr.rrrrrrrrrr...",
".rrrrkksssskk...",
"rr..ksnssskwss..",
"....kknssrsssk..",
".....kknnsssk..."
]
BODY_HAPPI = [
"....kbbwwkbk....",
"...kbbbkwwkbko..",
"..kbbwbkkwksyyo.",
"..kwkkbbbbkkso..",
"...sskkwwrrk....",
"..kbbbwkkbbwk..."
]
BODY_FUNDOSHI = [
"....knsswnsk....",
"...ksssnssnsko..",
"..kssknssnksyyo.",
"..knnksssnkkso..",
"...sskwwwwwk....",
"....knnwwwnk...."
]
BODY_HAPPI_THROW = [
"....kbbwwkbbwwss",
"...kbbbkwwbbkkns",
"..kbbwbkkwkk....",
".kswkkbbbbbk....",
"..nkkkwwwrrk....",
".kbbbbwkkbbwk..."
]
BODY_FUNDOSHI_THROW = [
"....knsswsssswss",
"...ksssnnnnnnnns",
"..kssknssnsk....",
".ksnkksssnsk....",
"..n..kwwwwwk....",
"....knnwwwnk...."
]
LEGS_STAND = [
"....kns..knsk...",
"...kkww..kwwk...",
"...kkkk..kkkkk.."
]
LEGS_RUNA = [
"..wnns....knss..",
".kwk.......kwwk.",
".kk.........kkkk"
]
LEGS_RUNB = [
".....knssnsk....",
"......kwwkkw....",
".....kkkk.kkk..."
]
def hero(body, legs):
    rows = HEAD + body + legs
    assert len(rows)==16 and all(len(r)==16 for r in rows), rows
    return rows
blit(hero(BODY_HAPPI, LEGS_STAND), 0, 0, HERO)      # spr 0
blit(hero(BODY_HAPPI, LEGS_RUNA), 16, 0, HERO)      # spr 2
blit(hero(BODY_HAPPI, LEGS_RUNB), 32, 0, HERO)      # spr 4
blit(hero(BODY_FUNDOSHI, LEGS_STAND), 48, 0, HERO)  # spr 6
blit(hero(BODY_FUNDOSHI, LEGS_RUNA), 64, 0, HERO)   # spr 8
blit(hero(BODY_FUNDOSHI, LEGS_RUNB), 80, 0, HERO)   # spr 10
blit(hero(BODY_HAPPI_THROW, LEGS_STAND), 96, 0, HERO)     # spr 12
blit(hero(BODY_FUNDOSHI_THROW, LEGS_STAND), 112, 0, HERO) # spr 14

SM = {'r':8,'1':1,'n':4,'s':15,'k':1,'w':7,'o':9,'9':9,'7':7,'8':8,'v':11,'a':10,'4':4,'b':12,'r':8,'e':6,'g':3,'v':11,'.':0,'1':1,'3':13}
monkey = [
"..knnnk.",
".knosnnk",
"nnrssrnn",
"snksskns",
".knrrnk.",
"nknssknk",
"s.knnk.s",
".kn..nk."
]
crow    = ["........",".11.....","1111199.",".11111..","..111...",".13.13..","........","........"]
tempura = [
"...o....",
"o..ao.o.",
"oa.asa.o",
".oaawao.",
"soaaaaoo",
".noaon..",
".onn.o..",
"...n...."
]
takoyaki = [
"......so",
"...nnnos",
"..nwsrn.",
"..nnsvn.",
"..osnoo.",
".nooon..",
"so.nn...",
"n......."
]
tako_pic = [
".....so.",
"....nrnn",
"....swvn",
"..nnooo.",
".nwsnn..",
".ovon...",
".oon....",
"s......."
]
temp_pic = [
"...r....",
"r..o..r.",
"oroaroo.",
".oawao.r",
"rooaoor.",
"..ror...",
".ro.or..",
"...n...."
]
tempura_b = [
"...s.oo.",
".onooa..",
".noaa...",
"nnaaaaao",
"..oawso.",
".onaaa..",
"...oo.o.",
"...o.o.."
]
takoyaki_b = [
"ns......",
".on.....",
"..oonn..",
".nosnwn.",
".nonssn.",
"..novrn.",
"...onnos",
"......so"
]
for rows in (monkey,crow,tempura,takoyaki,tako_pic,temp_pic,tempura_b,takoyaki_b):
    assert len(rows)==8 and all(len(r)==8 for r in rows)
blit(monkey,0,16,SM); blit(crow,8,16,SM); blit(tempura,16,16,SM)
crow_a = [
"..k..kk.........",
"..kkk13kk.......",
"...k13311k..kk..",
".k..k1111kkkrko.",
".3kkk11111111koo",
"..kk11113311k...",
".k...kk11kk.....",
"......n..n......"
]
crow_b = [
"................",
"............kk..",
".k33kk..kkkkrko.",
"..kk111111111koo",
".kkk11331111k...",
"...k11311kk.....",
"..k1131kk.......",
".k1k1kk........."
]
for rows in (crow_a, crow_b):
    assert len(rows)==8 and all(len(r)==16 for r in rows)
blit(crow_a,0,32,SM); blit(crow_b,16,32,SM)
blit(takoyaki,24,16,SM); blit(tako_pic,32,16,SM); blit(temp_pic,40,16,SM)
blit(tempura_b,48,16,SM); blit(takoyaki_b,56,16,SM)

T = {'g':11,'d':4,'e':5,'s':6,'w':7,'n':4,'v':3,'r':8,'o':9,'b':12,'.':0,'1':1,'3':3,'7':7,'a':9,'5':5}
grass = [
"oowsssoo",
"rddeeesd",
"dr11eeed",
"1111d11e",
"eee11111",
"eeeee11d",
"1eeee111",
"11111e11"
]
grass2 = [
"oossoooo",
"ddsoorrr",
"eedd11rd",
"1ee11111",
"11e11eee",
"d111eeee",
"111eeee1",
"11e11111"
]
dirt = [
"111111ee",
"11eeeeee",
"1eeeee11",
"1ee11111",
"1111de11",
"11eee111",
"1eee1111",
"11111111"
]
dirt2 = [
"ee111111",
"ee111111",
"1111eeee",
"111eeeee",
"1eeee111",
"1ee11111",
"1111111d",
"11111111"
]
stone = [
"osssssss",
"ssseeees",
"eeee1eee",
"eee111ee",
"ee111eee",
"11eeeee1",
"eeeee111",
"11111111"
]
stone2 = [
"ssssssso",
"eeeseeee",
"eeeee1ee",
"ee11111e",
"111ee111",
"1eeeeee1",
"eee11111",
"11111111"
]
trunk = [
"11e11ddo",
"11e11ddd",
"1e111ded",
"1e11dd1d",
"111dd11d",
"11dd111e",
"11d111de",
"11e11ddo"
]
leaves = [
"rrdrrroo",
"drrrrroo",
"rrroorro",
"drroorrr",
"ddrrrrdr",
"1ddrrddd",
"d1ddrd1d",
"rrddrrdr"
]
leaves2 = [
"oorrooro",
"osooooor",
"oooorroo",
"roroorrr",
"rrroorro",
"drrroorr",
"rrdrrrrd",
"rroorrrr"
]
leaves3 = [
"ddrdrrdd",
"1ddrrrdd",
"11ddrddd",
"1ddddd11",
"ddd1111d",
"rd1111dd",
"dd11dddr",
"1dddrrdd"
]
water = [
"bbssbbbb",
"11bbbwbb",
"e111111b",
"11bbb111",
"b11111ee",
"111ee111",
"111111bb",
"bb111111"
]
shrine = [
"...oo...",
".ddrrdd.",
"11111111",
".dowwod.",
".d1rr1d.",
".drwwrd.",
".droord.",
"ee1111ee"
]
falls = [
"bswwsbsw",
"bswwsbsw",
"sswwsbss",
"swwwsbss",
"swwssbbw",
"swwsbbww",
"sswsbsww",
"bswsbsww"
]
falls2 = [
"wsbswwss",
"wsbswwss",
"ssbswwws",
"sbbswwws",
"sbsswwsw",
"wbswwssw",
"wbswwsbw",
"wsbswwss"
]
sign = [
"......1.",
".dddddo1",
"1ooowwoo",
"1owwwwwo",
"1ooowwoo",
".1111d11",
"...1d...",
"...1d..."
]
for rows in (grass,grass2,dirt,dirt2,stone,stone2,trunk,leaves,leaves2,leaves3,water,shrine,falls,falls2,sign):
    assert len(rows)==8 and all(len(r)==8 for r in rows)
blit(grass,0,24,T); blit(dirt,8,24,T); blit(stone,16,24,T); blit(trunk,24,24,T)
blit(leaves,32,24,T); blit(water,40,24,T); blit(shrine,48,24,T); blit(falls,56,24,T); blit(sign,64,24,T)
blit(grass2,72,24,T); blit(dirt2,80,24,T); blit(stone2,88,24,T); blit(falls2,96,24,T)
blit(leaves2,104,24,T); blit(leaves3,112,24,T)

gfx_lines=[]
for y in range(128):
    row=sheet[y]; st=""
    for x in range(0,128,2):
        st += "%x%x" % (row[x+1], row[x])
    gfx_lines.append(st)

flags=[0]*128
for i in (48,49,50,57,58,59): flags[i]=1
flags[53]=2
gff_lines=[]
for half in range(2):
    gff_lines.append("".join("%02x"%flags[half*64+i] for i in range(64)))

# ---- map ----
W,Hh=128,32
m=[[0]*W for _ in range(Hh)]
GRASS,DIRT,STONE,TRUNK,LEAVES,WATER,SHRINE,FALLS,SIGN=48,49,50,51,52,53,54,55,56
def ground_top(x):
    if x<11: return 24
    if x==11: return 25
    if x in (12,13): return 26
    if x==14: return 25
    if x<50: return 24
    if x<55: return 23
    if x<60: return 21
    if x<65: return 19
    if x<75: return 17
    if x<80: return 15
    if x<85: return 17
    return 19
gaps={30,31,32,42,43,44,89,90,91,92}
for x in range(100):
    if x in gaps:
        m[30][x]=WATER; m[31][x]=WATER
        continue
    t=ground_top(x)
    tile = STONE if x>=50 else GRASS
    top = tile
    if tile==GRASS and (x*13)%7==0: top=57
    if tile==STONE and (x*11)%6==0: top=59
    m[t][x]=top
    for y in range(t+1,32):
        fill = DIRT if tile==GRASS else STONE
        if fill==DIRT and (x*7+y*11)%9==0: fill=58
        if fill==STONE and (x*5+y*7)%8==0: fill=59
        m[y][x]=fill
# floating platform over the basin pool
m[16][90]=STONE; m[16][91]=STONE
# trees (decor): x, with canopy 3x3 leaves and trunk
def tree(x, monkey_tree=False):
    t=ground_top(x)
    for y in range(t-4,t): m[y][x]=TRUNK
    for dy in range(t-7,t-4):
        for dx in (x-1,x,x+1):
            m[dy][dx]=(LEAVES,61,62)[(dx+dy)%3]
for tx in (6,26,38,47,58,70): tree(tx)
# checkpoint shrine + signs
m[ground_top(50)-1][50]=SHRINE
m[ground_top(2)-1][2]=SIGN
m[ground_top(28)-1][28]=SIGN
# falls backdrop
for y in range(4,19):
    m[y][97]=FALLS; m[y][98]=FALLS
map_lines=["".join("%02x"%m[y][x] for x in range(128)) for y in range(32)]

lua=open("/home/hatch/workspace/pico8-first-game/carts/hokusetsu_v1.lua").read()
out=[]
out.append("pico-8 cartridge // http://www.pico-8.com")
out.append("version 42")
out.append("__lua__")
out.append(lua.rstrip("\n"))
out.append("__gfx__")
out.extend(gfx_lines)
out.append("__gff__")
out.extend(gff_lines)
out.append("__map__")
out.extend(map_lines)
out.append("")
open("/home/hatch/workspace/pico8-first-game/carts/hokusetsu_v1.p8","w").write("\n".join(out))
print("cart written")
