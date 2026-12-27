import re, sys
sys.path.insert(0, 'carts')
from sfx_data import sfx_text_lines

lua = open('carts/koromo.lua').read().rstrip("\n")
base = open('carts/hokusetsu_v1.p8').read()
m = re.search(r"__gfx__\n(.*?)(?=\n__|\Z)", base, re.S)
main_gfx = m.group(1).rstrip("\n").split("\n")
# keep only sprite rows 16-23 (monkey/tempura band); koromo needs spr 34 (tempura)
gfx_lines = []
for i, row in enumerate(main_gfx):
    gfx_lines.append(row if 16 <= i < 24 else "00" * 64)
gfx = "\n".join(gfx_lines)
gff = "\n".join("00" * 64 for _ in range(2))
mapz = "\n".join("00" * 128 for _ in range(32))
sfx = "\n".join(sfx_text_lines())
cart = """pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
%s
__gfx__
%s
__gff__
%s
__map__
%s
__sfx__
%s
""" % (lua, gfx, gff, mapz, sfx)
open('carts/koromo.p8', 'w').write(cart)
print("koromo cart written, lua bytes:", len(lua))
