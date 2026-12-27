# Generalized p8.png encoder. Layout and ARGB bit packing copied verbatim
# from the verified encoder used for hokusetsu_v1 (see git history / notes).
# Usage: python3 make_png.py <in.p8> <out.p8.png>
import sys
from PIL import Image, ImageDraw

src, dst = sys.argv[1], sys.argv[2]
txt = open(src).read()
def section(name):
    part = txt.split("__%s__\n" % name)[1]
    lines = []
    for l in part.split("\n"):
        if l.startswith("__"): break
        if l: lines.append(l)
    return lines
gfx = section("gfx"); gff = section("gff"); mp = section("map")
lua = txt.split("__lua__\n")[1].split("__gfx__")[0].rstrip("\n")

sheet = [[0]*128 for _ in range(128)]
for y, l in enumerate(gfx):
    for i in range(64):
        sheet[y][i*2+1] = int(l[i*2], 16); sheet[y][i*2] = int(l[i*2+1], 16)

data = bytearray(0x8020)
for y in range(128):
    for xb in range(64):
        data[y*64+xb] = sheet[y][xb*2] | (sheet[y][xb*2+1] << 4)
for y in range(32):
    for x in range(128):
        data[0x2000+y*128+x] = int(mp[y][x*2:x*2+2], 16)
for half in range(2):
    for i in range(64):
        data[0x3000+half*64+i] = int(gff[half][i*2:i*2+2], 16)
# --- sfx: text (84 bytes/sfx) -> binary at 0x3200 (68 bytes/sfx) ---
if "__sfx__" in txt:
    sfxlines = section("sfx")
    assert len(sfxlines) == 64, len(sfxlines)
    for i, ln in enumerate(sfxlines):
        raw = bytes.fromhex(ln)
        assert len(raw) == 84, (i, len(raw))
        base = 0x3200 + i * 68
        nyb = []
        for byte in raw[4:]:
            nyb += [byte // 16, byte % 16]
        for n in range(32):
            p = nyb[n*5] * 16 + nyb[n*5+1]
            w = nyb[n*5+2]; v = nyb[n*5+3]; f = nyb[n*5+4]
            cust = 0
            if w >= 8:
                cust = 1; w -= 8
            u = p | (w << 6) | (v << 9) | (f << 12) | (cust << 15)
            data[base + n*2] = u & 0xff
            data[base + n*2 + 1] = (u >> 8) & 0xff
        data[base+64] = raw[0]
        data[base+65] = raw[1]
        data[base+66] = raw[2]
        data[base+67] = raw[3]
    print("sfx encoded: 64 patterns")
code = lua.encode("ascii")
assert len(code) < 0x3d00, len(code)
data[0x4300:0x4300+len(code)] = code
data[0x8000] = 42
data[0x8004] = 0x45

PAL = [(0,0,0),(29,43,83),(126,37,83),(0,135,81),(171,82,54),(95,87,79),(194,195,199),(255,241,232),(255,0,77),(255,163,0),(255,236,39),(0,228,54),(41,173,255),(131,118,156),(255,119,168),(255,204,170)]
lab = Image.new("RGB", (160, 205), (29, 43, 83))
d = ImageDraw.Draw(lab)
d.rectangle([0, 150, 160, 205], fill=(0, 135, 81))
d.rectangle([118, 20, 150, 150], fill=(194, 195, 199))
d.rectangle([124, 20, 132, 150], fill=(255, 241, 232))
d.rectangle([138, 20, 146, 150], fill=(255, 241, 232))
for y in range(16):
    for x in range(16):
        c = sheet[y][x]
        if c: d.rectangle([20+x*4, 86+y*4, 20+x*4+3, 86+y*4+3], fill=PAL[c])
d.rectangle([0, 0, 160, 14], fill=(255, 0, 77))
lab = lab.convert("RGBA")
px = lab.load()
for i in range(0x8020):
    x, y = i % 160, i // 160
    r, g, b, a = px[x, y]
    byte = data[i]
    px[x, y] = ((r & 0xFC) | ((byte >> 4) & 3), (g & 0xFC) | ((byte >> 2) & 3), (b & 0xFC) | (byte & 3), (a & 0xFC) | ((byte >> 6) & 3))
lab.save(dst)

img = Image.open(dst).convert("RGBA")
assert img.size == (160, 205)
ipx = img.load(); back = bytearray(0x8020)
for i in range(0x8020):
    r, g, b, a = ipx[i % 160, i // 160]
    back[i] = ((a & 3) << 6) | ((r & 3) << 4) | ((g & 3) << 2) | (b & 3)
assert back == data, "roundtrip mismatch"
assert back[0x8000] == 42 and back[0x4300:0x4300+4] == code[:4]
print("OK", dst, "code bytes:", len(code), "code@0x4300 verified")
