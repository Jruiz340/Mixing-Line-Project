#!/bin/bash
# uso: vista.sh nombre [samples]  -> /tmp/<nombre>_vNNN.jpg (frente, 3/4, lado, atrás)
cd /workspace/mixing-line-v5/personajes-mentores
python3 _gen/build.py $1 >/dev/null && /workspace/tools/blender-4.2.3-linux-x64/blender -b -P _gen/render_mentor.py -- vistas modelo render/tmp ${2:-24} $1 2>&1 | grep -E "rror"
python3 - <<PY
from PIL import Image
import time
ims=[Image.open(f"/workspace/mixing-line-v5/personajes-mentores/render/tmp/$1_{v}.png").convert("RGBA") for v in ("frente","34","lado","atras")]
sh=Image.new("RGB",(2000,500),(120,110,100))
for k,i in enumerate(ims):
    i=i.resize((500,500)); sh.paste(i,(k*500,0),i)
n=int(time.time())%1000; sh.save(f"/tmp/$1_v{n}.jpg"); print(f"/tmp/$1_v{n}.jpg")
PY
