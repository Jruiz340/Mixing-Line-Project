#!/bin/bash
cd /workspace/mixing-line-v5/animaciones-sombra
B=/workspace/tools/blender-4.2.3-linux-x64/blender
for n in "$@"; do
  $B -b -P _gen/render_sombra.py -- vistas modelo render/tmp 48 $n 2>&1 | grep -E "RENDER|Error"
  $B -b -P _gen/render_sombra.py -- heroe modelo render 80 $n 2>&1 | grep -E "RENDER|Error"
done
echo TODO_LISTO
