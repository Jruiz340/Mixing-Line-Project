#!/bin/bash
cd /workspace/mixing-line-v5/lobby2/_gen
( python3 prev_foso.py chico 3,4,5; python3 prev_foso.py heroe 3,4,5; python3 prev_foso.py puerta 5; python3 prev_foso.py puerta 5 abierta; python3 prev_foso.py techo 4; python3 prev_foso.py escalera 4; python3 prev_foso.py nicho 5; python3 prev_foso.py plano 5
  python3 prev_eco.py chico 3; python3 prev_eco.py chico 5 finalb; python3 prev_eco.py heroe 3; python3 prev_eco.py heroe 5 finalb; python3 prev_eco.py mural 3; python3 prev_eco.py mural5 5 finalb; python3 prev_eco.py campana 5 finalb; python3 prev_eco.py atriles 5 finalb; python3 prev_eco.py plano 5 finalb ) > ../render/log_b.txt 2>&1
echo FIN_B >> ../render/log_b.txt
