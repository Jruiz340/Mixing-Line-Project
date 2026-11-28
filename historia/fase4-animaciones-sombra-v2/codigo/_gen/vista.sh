#!/bin/bash
# uso: vista.sh nombre [samples]  -> /tmp/<nombre>_v.jpg (frente, 3/4, lado, atrás)
cd /workspace/mixing-line-v5/animaciones-sombra
python3 _gen/build.py $1 >/dev/null && /workspace/tools/blender-4.2.3-linux-x64/blender -b -P _gen/render_sombra.py -- vistas modelo render/tmp ${2:-24} $1 2>&1 | grep -E "Error|rror"
python3 - <<PY
from PIL import Image
ims=[Image.open(f"/workspace/mixing-line-v5/animaciones-sombra/render/tmp/$1_{v}.png").convert("RGBA") for v in ("frente","34","lado","atras")]
sh=Image.new("RGB",(2000,500),(120,110,100))
for k,i in enumerate(ims):
    i=i.resize((500,500)); sh.paste(i,(k*500,0),i)
import time; sh.save(f"/tmp/$1_v{int(time.time())%1000}.jpg"); print(f"/tmp/$1_v{int(time.time())%1000}.jpg")
PY
