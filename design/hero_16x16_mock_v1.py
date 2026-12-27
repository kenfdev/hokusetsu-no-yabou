from PIL import Image, ImageDraw

PAL = {
 'k':(0,0,0), 'b':(29,43,83), 's':(255,204,170), 'r':(255,0,77),
 'w':(255,241,232), 'o':(255,163,0), 'y':(255,236,39), 'n':(171,82,54),
 'g':(95,87,79), 'e':(194,195,199),
}
# 16x16, '.' = transparent
happi = [
"................",
"....rrrrrrrr....",
"...rrrrrrrrrr...",
"....ssssssss....",
"....skssssks....",
"....ssssssss....",
".....ssssss.....",
"..o.bbbbbbbb....",
"..oybbbbbbbb.s..",
"..o.bbwbbwbb.s..",
"....bbbbbbbb....",
"....wwwwwwww....",
"....bbb..bbb....",
"....ss....ss....",
"....ss....ss....",
"...nnn....nnn...",
]
fundoshi = [
"................",
"....rrrrrrrr....",
"...rrrrrrrrrr...",
"....ssssssss....",
"....skssssks....",
"....ssssssss....",
".....ssssss.....",
"....ssssssss....",
"...ssssssssss...",
"....ssssssss....",
"....wwwwwwww....",
"....wwwwwwww....",
"....ss....ss....",
"....ss....ss....",
"....ss....ss....",
"...nnn....nnn...",
]
for name, rows in [("happi",happi),("fundoshi",fundoshi)]:
    assert len(rows)==16, (name,len(rows))
    for r in rows: assert len(r)==16, (name,r,len(r))

SCALE=24
W=16*SCALE*2+SCALE*3
H=16*SCALE+SCALE*2
img=Image.new("RGB",(W,H),(29,43,83))
d=ImageDraw.Draw(img)
for idx,rows in enumerate([happi,fundoshi]):
    ox=SCALE+idx*(16*SCALE+SCALE)
    oy=SCALE
    # frame
    d.rectangle([ox-4,oy-4,ox+16*SCALE+3,oy+16*SCALE+3],outline=(194,195,199),width=2)
    for y,row in enumerate(rows):
        for x,ch in enumerate(row):
            if ch=='.': continue
            c=PAL[ch]
            d.rectangle([ox+x*SCALE,oy+y*SCALE,ox+(x+1)*SCALE-1,oy+(y+1)*SCALE-1],fill=c)
img.save("/home/hatch/workspace/pico8-first-game/design/hero_16x16_mock_v1.png")
print("saved", img.size)
