#!/bin/bash
# uso: render_frames.sh nombre1 nombre2 ...   (nombres de _tmp/esc/*.json sin extensión); registra en render/log.txt
cd /workspace/mixing-line-v5/escenas-b
for n in "$@"; do
  /workspace/tools/blender-4.2.3-linux-x64/blender -b -P _gen/render_esc.py -- _tmp/esc/$n.json 2>&1 | grep -E "RENDER|Error|Traceback|rror" >> render/log.txt
done
echo "FIN $*" >> render/log.txt
