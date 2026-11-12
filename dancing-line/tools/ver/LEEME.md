# Ver sin Studio

## Tira clásica
```text
lune run tools/ver/tira.luau tools/ver/salida/<Id>.luau
```

## Ojo (juez visual + huellas + movimiento)
```text
lune run tools/ver/ojo.luau juicio tools/ver/salida/tira_<Id>.png
lune run tools/ver/movimiento.luau tools/ver/salida/<Id>.luau 40
lune run tools/ver/ojo.luau huellas tools/levels/arquitecto/guiones/<Id>.json tools/ver/salida/<Id>.luau
```

- **juicio**: celdas de la tira demasiado iguales / cielo vacío  
- **movimiento**: 8 frames en ~2 s y diff de píxeles  
- **huellas**: un frame por sección del guion; deben verse distintas  

Motor: `Raster.luau` (compartido con `tira.luau`).
