import re, hashlib, zlib
base=open('carts/hokusetsu_v1.p8').read()
def section(name, txt):
    m=re.search(r"__%s__\n(.*?)(?=\n__|\Z)"%name, txt, re.S)
    return m.group(1).rstrip("\n")
gfx=section("gfx", base); gff=section("gff", base)
lua=open('carts/rise.lua').read().rstrip("\n")
mapz="\n".join("00"*128 for _ in range(32))
cart="""pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
%s
__gfx__
%s
__gff__
%s
__map__
%s
""" % (lua, gfx, gff, mapz)
open('carts/momiji_rise.p8','w').write(cart)
print("rise cart written, lua bytes:", len(lua))
