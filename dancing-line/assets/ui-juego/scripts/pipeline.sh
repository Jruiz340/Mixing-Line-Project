#!/bin/bash
# Regenera todo: iconos -> piezas -> mockups -> extras -> Lua -> guía
set -e; cd "$(dirname "$0")"
python3 iconos.py && python3 piezas.py && python3 mockups.py && python3 extras.py && python3 make_luau.py && python3 make_md.py
for f in ../roblox/*.lua; do /workspace/tools/luau-compile "$f" >/dev/null; done; echo "Lua OK"
