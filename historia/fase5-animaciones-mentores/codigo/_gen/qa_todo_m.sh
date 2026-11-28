#!/bin/bash
cd /workspace/mixing-line-v5/animaciones-mentores/_gen
for p in "$@"; do python3 qa_m.py $p; done
echo QA_LISTO
