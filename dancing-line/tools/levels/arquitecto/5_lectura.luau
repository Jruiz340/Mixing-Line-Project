--[[
	Lista de lectura y comandos para Claude (no modifica nada).

	Uso, desde dancing-line:
	  lune run tools/levels/arquitecto/5_lectura.luau
]]

print([[
=== LECTURA OBLIGATORIA (orden) ===
1. tools/levels/arquitecto/PARA_CLAUDE.md
2. tools/levels/arquitecto/LEEME.md
3. tools/levels/arquitecto/ANIMACIONES.md
4. tools/levels/ESTUDIO_CAMINOS.md  (§1-4, §6, §14-16.8)
5. tools/levels/MANUAL.md           (bitácora / quejas del dueño)
6. .claude/skills/hacer-nivel/SKILL.md

=== COMANDOS CLAVE ===
  lune run tools/levels/arquitecto/protege_src.luau
  lune run tools/levels/arquitecto/1_validar.luau guiones/<X>.json
  lune run tools/levels/arquitecto/2_plantilla.luau guiones/<X>.json
  lune run tools/levels/arquitecto/borradores/<Id>.luau
  lune run tools/ver/tira.luau tools/ver/salida/<Id>.luau
  lune run tools/levels/arquitecto/3_linter.luau guiones/<X>.json tools/ver/salida/<Id>.luau
  lune run tools/levels/arquitecto/claude_check.luau guiones/<X>.json
  lune run tools/levels/arquitecto/0_puerta.luau guiones/<X>.json
  lune run tools/levels/arquitecto/6_score.luau guiones/<X>.json
  lune run tools/levels/arquitecto/promover.luau guiones/<X>.json --dueño-dijo-promover

=== OJO / MOVIMIENTO ===
  lune run tools/ver/ojo.luau juicio tools/ver/salida/tira_<Id>.png
  lune run tools/ver/movimiento.luau tools/ver/salida/<Id>.luau 40
  lune run tools/ver/ojo.luau huellas guiones/<Id>.json tools/ver/salida/<Id>.luau

=== BANCOS (práctica, no niveles) ===
  lune run tools/levels/arquitecto/4_banco_vida.luau
  lune run tools/ver/banco/copia_winter.luau

=== REGLA DE ORO ===
Sin pedido explícito del dueño → no crear niveles.
Sin PUERTA abierta + tira → no enseñar.
Sin "promover" del dueño → no tocar src/.../Levels/
]])
