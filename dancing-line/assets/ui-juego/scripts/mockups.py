import sys,os; sys.path.insert(0,os.path.dirname(__file__))
from ui import *
import pantallas as P
OUT=f"{ROOT}/mockups"
def fade_scroll(cv,W):
    # bottom fade of scroll area in panel (y 792..840) to hint scrolling
    x0=(W-1920)//2+264; region=cv.crop((x0,792,x0+1392,850)); base=load(f"{ROOT}/ui_png/panel_principal.png")
def build(only=None):
    os.makedirs(OUT,exist_ok=True)
    for n,f in P.SCREENS:
        if only and n not in only: continue
        cv=render(f(),world=n.startswith("0") and "hud" in n); cv.convert("RGB").save(f"{OUT}/{n}.png"); print(n)
if __name__=="__main__": build(sys.argv[1:])
