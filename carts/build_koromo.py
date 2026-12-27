lua=open('carts/koromo.lua').read().rstrip("\n")
gfx="\n".join("00"*64 for _ in range(128))
gff="\n".join("00"*64 for _ in range(2))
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
open('carts/koromo.p8','w').write(cart)
print("koromo cart written, lua bytes:", len(lua))
