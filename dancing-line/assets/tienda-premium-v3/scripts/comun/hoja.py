import sys,os
from PIL import Image, ImageDraw
d="/workspace/ui-v3-arte/render_raw"; fs=sys.argv[2:] or sorted(f[:-4] for f in os.listdir(d))
c=6; s=300; sh=Image.new("RGB",(c*s,((len(fs)+c-1)//c)*(s+20)),(70,80,70)); dr=ImageDraw.Draw(sh)
for i,f in enumerate(fs):
    im=Image.open(f"{d}/{f}.png").convert("RGBA"); im.thumbnail((s-10,s-10)); x=(i%c)*s; y=(i//c)*(s+20)
    sh.paste(im,(x+(s-im.width)//2,y+(s-im.height)//2),im); dr.text((x+5,y+s+2),f,fill=(255,255,255))
sh.save(sys.argv[1])
