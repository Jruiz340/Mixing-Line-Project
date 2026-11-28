#!/bin/bash
cd /workspace/mixing-line-v5/personajes-mentores
B=/workspace/tools/blender-4.2.3-linux-x64/blender
for n in "$@"; do
  $B -b -P _gen/render_mentor.py -- vistas modelo render/tmp 48 $n 2>&1 | grep -E "RENDER|Error"
  $B -b -P _gen/render_mentor.py -- heroe modelo render 80 $n 2>&1 | grep -E "RENDER|Error"
done
echo TODO_LISTO
