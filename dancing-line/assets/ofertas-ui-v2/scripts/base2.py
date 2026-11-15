import sys,os,json,shutil
sys.path.insert(0,"/workspace/ui-juego/scripts")
from ds import *                     # tokens ui-juego + surface()
OR="/workspace/ofertas-ui-v2"; UJ="/workspace/ui-juego"; V1="/workspace/ofertas-ui"
def LIL(sz): return font("lilita",sz)
def FR(sz,w="SemiBold"): return font("fredoka",sz,w)
def shade(h,f):
    c=cx(h)/255
    c=c*f if f<1 else c+(1-c)*(f-1)
    return '#%02X%02X%02X'%tuple(int(max(0,min(1,v))*255) for v in c)
