#!/bin/bash
# renders finales del Lobby 2 (dos corrientes en paralelo). Uso: bash render_todo.sh ; logs en render/log_*.txt
cd /workspace/mixing-line-v5/lobby2/_gen
( python3 prev_muelle.py estado 2,3,4,5; python3 prev_muelle.py heroe 3,5; python3 prev_muelle.py diapason 3; python3 prev_muelle.py zarpa 5 40; python3 prev_muelle.py plano 5
  python3 prev_mirador.py chico 0,1,2,3,4,5; python3 prev_mirador.py heroe 2,5; python3 prev_mirador.py torre 5; python3 prev_mirador.py pov 5; python3 prev_mirador.py plano 5 ) > ../render/log_a.txt 2>&1
echo FIN_A >> ../render/log_a.txt
