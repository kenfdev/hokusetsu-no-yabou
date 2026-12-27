# Build hokusetsu_v1.p8 from lua source + generated gfx/gff/map
sheet = [[0]*128 for _ in range(128)]
def blit(rows, ox, oy, cmap):
    for y,row in enumerate(rows):
        for x,ch in enumerate(row):
            sheet[oy+y][ox+x] = cmap[ch]

HERO = {'r':8,'s':15,'k':1,'b':12,'w':7,'o':9,'y':10,'n':4,'.':0}
HEAD = [
"................",
"....rrrrrrrrr...",
"...r.rrrrrrrr...",
".....ssssssss...",
".....ssssssskss.",
".....sssssssss..",
"......ssssss....",
]
LEGS_STAND = [
"....sss..sss....",
"....ss....ss....",
"...nnn....nnnn..",
]
LEGS_RUNA = [
"....sss...sss...",
"...ss......sss..",
"..nnn......nnnn.",
]
LEGS_RUNB = [
".....ss.ss......",
".....ss.ss......",
"....nnn.nnn.....",
]
BODY_HAPPI = [
"....bbbbbbbb....",
"....bbbbbbbb.oo.",
"....bbwbbwbb.oy.",
"....bbbbbbbb....",
"....wwwwwwww....",
"....bbbbbbbb....",
]
BODY_FUNDOSHI = [
"....ssssssss....",
"....ssssssss.oo.",
"....ssssssss.oy.",
"....ssssssss....",
"....wwwwwwww....",
"....wwwwssww....",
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
BODY_HAPPI_THROW = [
"....bbbbbbbb....",
"....bbbbbbbb.ss.",
"....bbbbbbbb....",
"....bbwbbwbb....",
"....wwwwwwww....",
"....bbbbbbbb....",
]
BODY_FUNDOSHI_THROW = [
"....ssssssss....",
"....ssssssss.ss.",
"....ssssssss....",
"....ssssssss....",
"....wwwwwwww....",
"....wwwwssww....",
]
blit(hero(BODY_HAPPI_THROW, LEGS_STAND), 96, 0, HERO)     # spr 12
blit(hero(BODY_FUNDOSHI_THROW, LEGS_STAND), 112, 0, HERO) # spr 14

SM = {'n':4,'s':15,'k':1,'w':7,'o':9,'9':9,'7':7,'b':12,'r':8,'e':6,'g':3,'v':11,'.':0,'1':1,'3':13}
monkey = ["..nnnn..",".nnnnnn.","nssssssn","nskssksn",".ssssss.","..nnnn..",".n.ss.n.",".n....n."]
crow    = ["........",".11.....","1111199.",".11111..","..111...",".13.13..","........","........"]
tempura = [".9....9.","..9999..",".999999.","..9999..",".9.99.9.","..9..9..","........","........"]
takoyaki= ["..nnnn..",".nnnnnn.",".nn77nn.",".nnnnnn.","..nnnn..","........","........","........"]
tako_pic= ["..n.....",".n7n....","..n.n...","...n7n..","....n.n.",".....n7n","......n.","........"]
temp_pic= ["..r.r...",".rrrrr..","rrrrrrr.",".rrrrr..",".r.r.r..","..r.r...","........","........"]
for rows in (monkey,crow,tempura,takoyaki,tako_pic,temp_pic):
    assert len(rows)==8 and all(len(r)==8 for r in rows)
blit(monkey,0,16,SM); blit(crow,8,16,SM); blit(tempura,16,16,SM)
crow_a = [
".....11.........",
"...1111111......",
"..1111111111199.",
".11111111111....",
"..1111111.......",
".1..1..1........",
"................",
"................"]
crow_b = [
"................",
"................",
"..111111........",
".11111111111199.",
"..1111111111....",
"...111111.......",
"..1..1..1.......",
"................"]
for rows in (crow_a, crow_b):
    assert len(rows)==8 and all(len(r)==16 for r in rows)
blit(crow_a,0,32,SM); blit(crow_b,16,32,SM)
blit(takoyaki,24,16,SM); blit(tako_pic,32,16,SM); blit(temp_pic,40,16,SM)

T = {'g':11,'d':4,'e':5,'s':6,'w':7,'n':4,'v':3,'r':8,'o':9,'b':12,'.':0,'1':1}
grass = ["gggggggg","gggggggg","gddgddgd","dddddddd","ddedddde","dddddddd","deddddde","dddddddd"]
dirt  = ["dddddddd","ddedddde","dddddddd","deddddde","dddddddd","ddedddde","dddddddd","dddddddd"]
stone = ["wwwwwwww","ssssssss","sesssses","ssssssss","sssssess","ssssssss","sessssse","ssssssss"]
trunk = ["nndddnnn","nndddnnn","nndddnnn","nndddnnn","nndddnnn","nndddnnn","nndddnnn","nndddnnn"]
leaves= ["vvvrvvvv","vvovvvrv","vrvvvovv","vvvrvvvv","vovvvrvv","vvrvvovv","vvvrvvvv","vvvvvvvv"]
water = ["bbbbbbbb","bwwbbwbb","bbbbbbbb","bbbwwbbb","bbbbbbbb","bwwbbwbb","bbbbbbbb","bbbbbbbb"]
shrine= ["rrrrrrrr","ssssssss","sswwwwss","sswrrwss","sswwwwss","ssssssss","ssssssss","ssssssss"]
falls = ["bwwbbwwb","bwwbbwwb","bwwbbwwb","bwwbbwwb","bwwbbwwb","bwwbbwwb","bwwbbwwb","bwwbbwwb"]
sign  = ["........",".nnnnnn.",".nwwwwn.",".nnnnnn.","...nn...","...nn...","...nn...","........"]
for rows in (grass,dirt,stone,trunk,leaves,water,shrine,falls,sign):
    assert len(rows)==8 and all(len(r)==8 for r in rows)
grass2 = ["gggggggg","ggfgfggg","gddgddgd","dddddddd","ddedddde","dddddddd","deddddde","dddddddd"]
dirt2  = ["dddddddd","ddddeddd","dddddadd","dddddddd","ddedddde","dddddddd","dddddddd","dddddddd"]
stone2 = ["wwwwwwww","ssssssss","ssssssse","sssessss","ssssssss","sessssss","ssssssss","ssssssss"]
falls2 = ["bbwwbbww","bbwwbbww","bbwwbbww","bbwwbbww","bbwwbbww","bbwwbbww","bbwwbbww","bbwwbbww"]
T['f']=8; T['a']=9
for rows in (grass2,dirt2,stone2,falls2):
    assert len(rows)==8 and all(len(r)==8 for r in rows)
blit(grass,0,24,T); blit(dirt,8,24,T); blit(stone,16,24,T); blit(trunk,24,24,T)
blit(grass2,72,24,T); blit(dirt2,80,24,T); blit(stone2,88,24,T); blit(falls2,96,24,T)
blit(leaves,32,24,T); blit(water,40,24,T); blit(shrine,48,24,T); blit(falls,56,24,T); blit(sign,64,24,T)

gfx_lines=[]
for y in range(128):
    row=sheet[y]; s=""
    for x in range(0,128,2):
        s += "%x%x" % (row[x+1], row[x])
    gfx_lines.append(s)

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
        for dx in (x-1,x,x+1): m[dy][dx]=LEAVES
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
