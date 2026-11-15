set -e
B=/workspace/tools/blender-4.2.3-linux-x64/blender
cd /workspace/tienda-cabana/scripts
$B -b -P build_tienda.py > /workspace/tools/tienda_build.log 2>&1; grep -E "TOTAL|MULTI" /workspace/tools/tienda_build.log
rm -f ../modelo/*.blend1
python3 make_ui_mock.py > /dev/null; python3 make_rbxmx.py
for m in dia noche mock mocknoche; do $B -b ../modelo/tienda_cabana.blend -P render.py -- $m 64 | grep SAVED; done
$B -b ../modelo/tienda_cabana.blend -P render_pieces.py -- 48 | grep -c PIECE
python3 post_pieces.py; python3 make_luau.py; python3 make_diagrams.py; python3 make_md.py
echo PIPELINE_DONE
