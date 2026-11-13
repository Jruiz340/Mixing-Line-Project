#!/usr/bin/env python3
"""Ejecuta las pruebas offline de LineSkins con el intérprete de Luau (sin Roblox).

Uso:  python tests/run_tests.py [ruta/al/ejecutable/luau] [id_de_skin]
Descarga luau desde https://github.com/luau-lang/luau/releases si no lo tienes.

Simula el API de Roblox (mock.luau, con validación estricta de propiedades y
enums), construye las 25 skins, las anima con giros, caídas, muerte, revive,
escala x2.5, modo vitrina y modo ViewportFrame, y falla si aparece cualquier
error, NaN o nombre de hueso/referencia inexistente.
"""
import os, subprocess, sys, tempfile

here = os.path.dirname(os.path.abspath(__file__))
src = os.path.join(here, "..", "src", "LineSkins")
luau = sys.argv[1] if len(sys.argv) > 1 else "luau"
only = sys.argv[2] if len(sys.argv) > 2 else None
main = open(os.path.join(here, "tests.luau"), encoding="utf-8").read()
if only:
    main = main.replace("local ONLY = nil", f'local ONLY = "{only}"', 1)
with tempfile.TemporaryDirectory() as tmp:
    mp = os.path.join(tmp, "main.luau")
    open(mp, "w", encoding="utf-8").write(main)
    out = os.path.join(tmp, "bundle.luau")
    subprocess.run([sys.executable, os.path.join(here, "bundle.py"), src, mp, out], check=True, stdout=subprocess.DEVNULL)
    r = subprocess.run([luau, out])
    sys.exit(r.returncode)
