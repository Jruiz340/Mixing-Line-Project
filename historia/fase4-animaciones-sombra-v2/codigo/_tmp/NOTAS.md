# NOTAS Fase 4 · animaciones de historia (Sordina, Mudos, Batuta)
- Inicio 28/11/2026 ~01:40. Carpeta nueva animaciones-sombra/ (copia de personajes-sombra/_gen+modelo+roblox). Los clips nuevos se suman en _gen/clips_historia.py (hook al final de clips_extra.extras) y se regeneran en roblox/Clips/sombra_<n>.lua (superset de la Fase 2; mismos nombres).
- Duraciones en segundos reales (cl() divide por T). Signos verificados: body/head -rx = inclinarse al frente; brazos +rx = adelante; armR +rz = afuera.
- Correcciones Fase 2: Batuta saludar (body/head rx signo invertido), Sordina apagar/shhh head rx.
- 01:55 clips_historia.py escrito y generado (sordina 76, batuta 63, dormida 43, raso 48, plomo 51, polilla 53 c/alias). Falta: QA de poses (render), indice EscenasClips.lua, test, wrapper Sombra.lua actualizado, zips, LISTO.

## Fase 4 cerrada
- Mudos QA vistos OK; Sordina sentarse/apagar_dudando corregidos (qa_sordina_1_v2.jpg).
- Clips regenerados, EscenasClips regenerado, test_historia y test_sombra TODO BIEN.
- Zips en entrega/ (animaciones-sombra.zip, qa-poses-sombra.zip). Falta solo reportar.
- 02:45 v2: osc_v aplicado a clips_sombra.py, Clips regenerados, tests OK; _tmp/clips_v1 = originales
