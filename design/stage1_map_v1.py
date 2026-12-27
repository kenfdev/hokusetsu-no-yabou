from PIL import Image, ImageDraw
W,H=1200,360
img=Image.new("RGB",(W,H),(135,206,235)) # daytime sky
d=ImageDraw.Draw(img)
# sections: x ranges
secs=[(0,240,"S1-1 TAKIMICHI","flat, 1 monkey"),(240,600,"S1-2 RIVER","crow / drop monkey / gaps"),(600,960,"S1-3 STEPS","ladder / rush / takoyaki"),(960,1200,"S1-4 FALLS","goal / boss?")]
# ground profile per section (y baseline)
import math
for x in range(W):
    if x<240: gy=280
    elif x<600: gy=280 - int(10*math.sin(x/60))
    elif x<960: gy=280 - (x-600)//60*14  # steps up
    else: gy=210
    d.line([(x,gy),(x,H)],fill=(34,139,34))
    d.line([(x,gy),(x,gy+8)],fill=(101,67,33))
# gaps in S1-2
for gx in (380,500):
    d.rectangle([gx,270,gx+36,H],fill=(64,164,223))
# checkpoint at 600
d.rectangle([596,210,604,262],fill=(255,241,232))
d.ellipse([588,196,612,220],fill=(255,0,77))
d.text((560,180),"CHECKPOINT",fill=(0,0,0))
# waterfall at right
d.rectangle([1120,60,1180,210],fill=(180,230,255))
d.rectangle([1128,60,1144,210],fill=(230,245,255))
d.rectangle([1152,60,1168,210],fill=(230,245,255))
d.text((1060,40),"MINOH FALLS",fill=(0,0,0))
# section labels
for x0,x1,t,sub in secs:
    d.line([(x0,300),(x0,340)],fill=(0,0,0))
    d.text((x0+8,308),t,fill=(0,0,0))
    d.text((x0+8,326),sub,fill=(40,40,40))
# start
d.text((10,240),"START >",fill=(0,0,0))
img.save("/home/hatch/workspace/pico8-first-game/design/stage1_map_v1.png")
print("saved")
