from PIL import Image, ImageDraw

# --- load generated cart data from the .p8 (reuse build outputs) ---
txt=open("/home/hatch/workspace/pico8-first-game/carts/hokusetsu_v1.p8").read()
def section(name):
    part=txt.split("__%s__\n"%name)[1]
    lines=[]
    for l in part.split("\n"):
        if l.startswith("__"): break
        if l: lines.append(l)
    return lines
gfx=section("gfx"); gff=section("gff"); mp=section("map")
lua=txt.split("__lua__\n")[1].split("__gfx__")[0].rstrip("\n")

# sheet pixels (undo nibble swap)
sheet=[[0]*128 for _ in range(128)]
for y,l in enumerate(gfx):
    for i in range(64):
        sheet[y][i*2+1]=int(l[i*2],16); sheet[y][i*2]=int(l[i*2+1],16)

data=bytearray(0x8000)
# gfx 0x0000-0x1fff
for y in range(128):
    for xb in range(64):
        data[y*64+xb]= sheet[y][xb*2] | (sheet[y][xb*2+1]<<4)
# map 0x2000-0x2fff
for y in range(32):
    for x in range(128):
        data[0x2000+y*128+x]=int(mp[y][x*2:x*2+2],16)
# gff 0x3000
for half in range(2):
    for i in range(64):
        data[0x3000+half*64+i]=int(gff[half][i*2:i*2+2],16)
# code 0x4300 (plain, no compression header)
code=lua.encode("ascii")
assert len(code) < 0x3d00, len(code)
data[0x4300:0x4300+len(code)]=code

# --- label artwork 160x205 ---
PAL=[(0,0,0),(29,43,83),(126,37,83),(0,135,81),(171,82,54),(95,87,79),(194,195,199),(255,241,232),(255,0,77),(255,163,0),(255,236,39),(0,228,54),(41,173,255),(131,118,156),(255,119,168),(255,204,170)]
lab=Image.new("RGB",(160,205),(29,43,83))
d=ImageDraw.Draw(lab)
d.rectangle([0,150,160,205],fill=(0,135,81))         # ground
d.rectangle([118,20,150,150],fill=(194,195,199))     # falls column
d.rectangle([124,20,132,150],fill=(255,241,232))
d.rectangle([138,20,146,150],fill=(255,241,232))
# hero (happi) pasted big
for y in range(16):
    for x in range(16):
        c=sheet[y][x]
        if c: d.rectangle([20+x*4,86+y*4,20+x*4+3,86+y*4+3],fill=PAL[c])
d.rectangle([0,0,160,14],fill=(255,0,77))
lab=lab.convert("RGBA")
px=lab.load()
for i in range(0x8000):
    x,y=i%160,i//160
    r,g,b,a=px[x,y]
    byte=data[i]
    px[x,y]=((r&0xFC)|(byte&3), (g&0xFC)|((byte>>2)&3), (b&0xFC)|((byte>>4)&3), 0xFC|((byte>>6)&3))
lab.save("/home/hatch/workspace/pico8-first-game/carts/hokusetsu_v1.p8.png")

# --- verify: decode back and compare ---
img=Image.open("/home/hatch/workspace/pico8-first-game/carts/hokusetsu_v1.p8.png").convert("RGBA")
assert img.size==(160,205)
ipx=img.load(); back=bytearray(0x8000)
for i in range(0x8000):
    r,g,b,a=ipx[i%160,i//160]
    back[i]=(r&3)|((g&3)<<2)|((b&3)<<4)|((a&3)<<6)
assert back==data, "roundtrip mismatch"
print("p8.png written and roundtrip-verified, code bytes:", len(code))
