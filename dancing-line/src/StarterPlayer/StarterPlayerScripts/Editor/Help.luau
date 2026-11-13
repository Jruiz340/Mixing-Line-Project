--[[
	Help
	El texto de la ayuda del editor (boton "?"): primeros pasos y todos los
	controles, con raton y teclado y con el dedo. Solo datos; la interfaz
	lo pinta. Si se anade un atajo o un boton, se anade aqui tambien.

	Parte del editor (ver Editor/init.luau).
]]

return {
	{
		title = "Primeros pasos",
		lines = {
			"1. Construir: elige una pieza abajo y toca el suelo para colocarla. Marca «Suelo» lo que se pisa: la línea va por donde haya suelo.",
			"2. Marcadores: pon un INICIO (la flecha dice hacia dónde sale la línea) y una META (se gana al pisarla). Nada se pone solo: lo colocas tú.",
			"3. Editar: toca una pieza para elegirla y muévela con las flechas que aparecen, o con la pestaña Transformar.",
			"4. La línea de tiempo (abajo) es la canción. Tras probar con P, el cursor dice por dónde pasó la línea en cada segundo.",
			"5. Animar: elige una pieza, pon el cursor en el golpe de la música y elige qué hace (sube, aparece...).",
			"6. Probar aquí (o P) lo juega dentro del editor sin salir; Probar lo juega en el juego de verdad y lo verifica. Guardar lo guarda en tu cuenta.",
		},
	},
	{
		-- (13/11/2026) lo nuevo del editor (PLAN_EDITOR.md, fases 1 a 7)
		title = "El taller pro (lo nuevo)",
		lines = {
			"Ctrl+K (o el botón ⌘ de arriba): buscar una acción. Escribe lo que quieres hacer (duplicar, rejilla, cámara…) y pulsa Enter. Las últimas que usaste salen primero.",
			"Esquema (derecha): todo lo que hay en el nivel, ordenado, con buscador y filtros. El ojo oculta una pieza en el editor y el candado evita elegirla sin querer. Doble clic la encuadra.",
			"Propiedades (derecha): posición, tamaño y giro de lo elegido (escribe el número o arrastra la letra del eje), el color con su código (#d9a441) y los colores del nivel, el material, Sólido, Suelo y grupo.",
			"Herramientas (derecha): reemplazar un color o un material (en lo elegido o en todo), apilar copias desplazadas, rellenar un área desde la primera pieza elegida y dispersar decorado con una semilla.",
			"Clic derecho rápido (sin arrastrar): el menú circular con copiar, pegar, duplicar, borrar, girar, centrar y más.",
			"A–B (línea de tiempo): un toque marca el principio, otro el final, y ese tramo se repite al reproducir; otro toque lo quita. La franja roja o naranja bajo la línea de tiempo: toques muy seguidos en tu última prueba.",
			"El botón Guardar dice «Guardar •» si hay cambios sin guardar y «✓ Guardado» si no.",
		},
	},
	{
		title = "Moverte (arriba: Caminar · Volar · Cámara)",
		lines = {
			"Caminar (así se abre): vas con tu personaje por tu nivel, como en Theme Park Tycoon 2. W A S D o la palanca del móvil; Espacio salta; Shift corre; las piezas se pisan.",
			"Clic derecho + mover (o arrastrar con un dedo): girar la cámara alrededor de ti. Rueda o pellizcar: alejarla mucho para ver lo que construyes.",
			"Volar (J): Espacio sube, Ctrl baja, Shift más rápido. En el móvil: el botón de saltar sube y ▼ baja. En el mando: R2 sube, L2 baja.",
			"Con tu personaje las flechas lo mueven a él; las piezas se mueven con las flechas del gizmo o Re Pág / Av Pág. Espacio salta (la canción, con su botón).",
			"Cámara: la cámara libre de antes, para planear desde arriba; tu personaje espera quieto. G la pone y encuadra el nivel entero. Al volver a Caminar apareces donde mirabas.",
		},
	},
	{
		title = "Herramientas y la barra de la pieza",
		lines = {
			"A la izquierda: 🧱 Poner, ✋ Mano (elegir y mover), 💧 Copiar (cuentagotas: toca una pieza y copias su color y material), 🖌 Pintar (toca piezas para pintarlas), 🗑 Borrar y 🎵 Ritmo.",
			"Con algo elegido sale encima una barra: ↻ girar, ▼ ▲ bajar y subir, su altura en metros, ⇔ el paso al mover, el paso de giro (90°, 45°, 15° o 5°), Se pisa, ✕ quitar y ✓ listo.",
			"Con el dedo, al poner una pieza ya sale la barra: pones, ajustas y ✓ (como en Theme Park Tycoon 2). Con el ratón sale con la Mano.",
			"🔎 Buscar (la primera pestaña del catálogo): escribe \"tubo\", \"rampa\", \"árbol\"... y salen las piezas de todas las pestañas.",
		},
	},
	{
		title = "Ratón y teclado (con Cámara libre)",
		lines = {
			"Clic: colocar / elegir / borrar según el modo (1, 2, 3, 4). Doble clic en una pieza: elegirla y encuadrarla.",
			"Al construir, mantener pulsado y arrastrar pinta una pieza en cada celda nueva; todo es UN solo deshacer.",
			"C: la capa salta a la altura de la cara que señalas (así no hay que contar con ▲▼). X: siguiente paso de rejilla.",
			"Y mantenida: borrar sin cambiar de modo; al soltarla vuelves a lo que estabas.",
			"Shift + clic: sumar o quitar de la selección. Arrastrar en vacío: barrer.",
			"Clic derecho + mover: girar la cámara. Botón central: desplazar. Rueda: acercar hacia donde apunta el ratón.",
			"W A S D: mover la cámara. I / O: subir y bajar. Shift: más rápido. Q / E: girar 45° (o la pieza, al construir).",
			"Flechas: mover la selección (Shift ×4, Alt fino). Re Pág / Av Pág: subir y bajar. R: girar 90°. T: volcar.",
			"[ / ]: bajar o subir la capa de construcción.",
			"Ctrl+Z / Ctrl+Y: deshacer / rehacer. Ctrl+C / Ctrl+V: copiar / pegar. Ctrl+D: duplicar. Ctrl+A: elegir todo.",
			"Supr: borrar. Esc: soltar. F: encuadrar lo elegido (sin nada, todo). G: ver todo el nivel. H: plegar abajo.",
			"Espacio: reproducir. , y .: marca anterior / siguiente (golpes y giros de la última prueba; con Shift, beat a beat). Inicio / Fin: principio / final.",
			"L: la cámara sigue a la línea al reproducir. P: probar aquí desde el INICIO (Shift+P desde el último checkpoint); Esc para.",
			"Ctrl+S: guardar. Ctrl+Shift+C / Ctrl+Shift+V: copiar / pegar estado (animación, grupos, color) sin mover.",
			"K (o M en Ritmo): marcar un golpe de la música (Shift+K quita). Ctrl + , . saltan entre golpes marcados.",
			"V: ver en el suelo lo que verá el jugador. Ctrl+Shift+1..4 guarda la cámara; Ctrl+1..4 vuelve a ella.",
		},
	},
	{
		title = "Con el dedo",
		lines = {
			"Tocar: colocar / elegir / borrar según el modo.",
			"Un dedo: girar la cámara. Dos dedos: desplazar. Pellizcar: acercar y alejar.",
			"↻ Girar pieza: gira la pieza antes de colocarla.",
			"Sumar: los toques suman a la selección. Barrer: arrastrar sobre el vacío elige lo que quede dentro.",
			"▼ en la línea de tiempo pliega el panel de abajo para ver más mundo.",
		},
	},
	{
		title = "Bueno saber",
		lines = {
			"No hay camino marcado: quien juega mueve la línea. Cada toque la gira 90°, un lado y luego el otro. En el aire no gira.",
			"Sin suelo debajo la línea no muere al instante: cae con la gravedad y avanza a su velocidad. Si cae a otro suelo, sigue.",
			"Giro de toque (Marcadores): si el jugador toca con la línea DENTRO de su caja, gira a su lado. De momento: si toca en su tramo de la canción. No giran solos.",
			"Velocidad: «al pisar» cambia la velocidad donde está; «en el segundo» la cambia en ese momento de la canción.",
			"Impulso: lanza la línea hacia arriba al pisarlo (en Marcador ajustas cuánto sube).",
			"Revisar (arriba a la izquierda) lista todo lo que está mal antes de publicar, y cada problema te lleva al sitio.",
			"Un nivel admite 6000 partes y 4000 objetos. Si te pasas, NO se guarda y Revisar te dice cuánto sobra.",
			"Todo se deshace: cada acción es un paso de Deshacer.",
			"Sólido (mata) y Suelo (se pisa) están en Transformar: el resto es decoración.",
			"Un grupo (número) une piezas; un Trigger anima a todo su grupo a la vez.",
			"Copias… guarda las versiones anteriores de cada guardado: puedes volver a una.",
			"Pasa el ratón por encima de un botón para ver qué hace. El botón Guía te enseña todo paso a paso.",
		},
	},
}
