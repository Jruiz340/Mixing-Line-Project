# Compone una hoja de contacto con etiquetas.  uso: python3 qa_sheet.py salida.jpg ancho_celda archivo1.png:etiqueta ...
import sys
from PIL import Image, ImageDraw, ImageFont
out, W = sys.argv[1], int(sys.argv[2]); items = [a.split(":", 1) for a in sys.argv[3:]]
F = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 22)
cols = min(len(items), 4 if W <= 400 else 3); filas = -(-len(items)//cols)
sh = Image.new("RGB", (cols*W, filas*(W+32)), (30, 24, 20)); d = ImageDraw.Draw(sh)
for i, (f, l) in enumerate(items):
    im = Image.open(f).convert("RGB").resize((W, W), Image.LANCZOS); x, y = (i % cols)*W, (i//cols)*(W+32)
    sh.paste(im, (x, y+32)); d.text((x+8, y+4), l, font=F, fill=(240, 225, 200))
sh.save(out, quality=84); print(out, sh.size)
