# NOTAS Fase 2 · personajes de la sombra (Sordina, 3 Mudos, Batuta)
- Inicio 27/11/2026 ~23:55. Pipeline: _gen/*.py -> modelo/*.json -> roblox/PersonajesHistoriaData.lua + Clips/sombra_*.lua -> Blender (render_sombra.py) -> previews/*.jpg
- Decisiones: claves `sombra_<nombre>` (sordina, raso, plomo, polilla, batuta, batuta_dormida). Grupos de rig: body, head, armL, armR, arm2L/R, legL, legR, tail, tail2, hair, wingL/R, crit1-4 (ya existen en ORDEN de AnimalAnimator -> NO hay que tocar el animador).
- ConstruirAnimal necesita 1 línea nueva (busca también en PersonajesHistoriaData) -> se entrega parche + copia.
- Wrapper Sombra.lua con la misma API que Golem.lua.
## Progreso
- Sordina, Mudos(3), Batuta(+dormida) modelados (primer pase); falta pulir + clips + Lua + renders finales
- clips (44/39/41 c/alias), Lua data, Sombra.lua, parche ConstruirAnimal, test_sombra.luau OK. Renders finales en curso (render_todo.sh) 00:03
