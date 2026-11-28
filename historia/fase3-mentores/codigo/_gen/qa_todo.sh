#!/bin/bash
# QA de poses: congela poses de clips y las renderiza (rapido, 3/4).  uso: qa_todo.sh
cd /workspace/mixing-line-v5/personajes-mentores
B=/workspace/tools/blender-4.2.3-linux-x64/blender
cd _gen
python3 qa_pose_m.py concha soplar_texto@0.5 lampara@0.5 asomarse@0.5 >/dev/null
python3 qa_pose_m.py tarabita senalar_al_otro_lado@0.5 girar_manivela@0.3 asomar_por_ventana@0.5 >/dev/null
python3 qa_pose_m.py diapason golpear_diapason@0.5 brindar@0.5 mirar_horizonte@0.5 >/dev/null
python3 qa_pose_m.py cantera tocar_roca@0.5 cargar_soga@0.5 idle_escuchar_piedra@0.5 >/dev/null
python3 qa_pose_m.py barlovento leer_nubes@0.5 soltar@0.75 bufanda_al_viento@0.3 >/dev/null
python3 qa_pose_m.py pinta feliz@0.4 zumbar_voz@0.1 enojado@0.5 >/dev/null
cd ..
for n in concha-soplar_texto concha-lampara concha-asomarse tarabita-senalar_al_otro_lado tarabita-girar_manivela tarabita-asomar_por_ventana diapason-golpear_diapason diapason-brindar diapason-mirar_horizonte cantera-tocar_roca cantera-cargar_soga cantera-idle_escuchar_piedra barlovento-leer_nubes barlovento-soltar barlovento-bufanda_al_viento pinta-feliz pinta-zumbar_voz pinta-enojado; do
  $B -b -P _gen/render_mentor.py -- rapido modelo_qa render/qa 16 $n 2>&1 | grep -E "rror"
done
echo QA_LISTO
