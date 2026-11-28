import sys
sys.path.insert(0, "/workspace/mixing-line-v5/animaciones-sombra/_gen")
import sordina
try: import mudos
except ImportError: pass
try: import batuta
except ImportError: pass
from v2lib import G
noms = sys.argv[1:] or sorted(G, key=lambda n: G[n]["num"])
for n in noms:
    info = G[n]; M, pal = info["fn"]()
    M.guardar(extra=dict(numero=info["num"], bioma=info["bioma"], silueta=info["silueta"], arquetipo=info["arq"], paleta=pal,
                         personalidad=info["personalidad"], rasgo=info["rasgo"], animacion=info["P"], version=1))
