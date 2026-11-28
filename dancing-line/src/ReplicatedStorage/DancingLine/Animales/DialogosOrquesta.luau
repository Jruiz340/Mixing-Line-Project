--!strict
-- DialogosOrquesta (ModuleScript) · líneas en español para BurbujasDialogo (PO.decir / GolemSonidos.decir).
-- Claves: quien -> situación -> lista de líneas (se elige una al azar).
-- {n} = director (jugador), {p} = pieza, {a} = armonía, {k} = rango, {s} = sección, {e} = especie, {o} = % de ovación, {x} = notas.
local D = {}

D.golem_fuelle = {
	saludo = { "¡Fuuuh… haaa! Maese Fuelle, para servirle. ¿Usted es… el nuevo director? ¡Al atril!", "¡Bienvenido, maestro… eh… maestra… maestro! Los nombres se me van; las melodías, nunca." },
	reglas = {
		"Mire a los músicos: cada sección le AVISA un tiempo antes. Usted desliza hacia ella justo en el tiempo siguiente.",
		"Izquierda, arriba, derecha, abajo. Cuatro secciones, una batuta. ¡Fácil como respirar! Fuuuh… haaa.",
		"Si encadena entradas, sube la Armonía. Si el público aplaude a tiempo, ¡la Ovación nos da propina a todos!",
	},
	cuenta = { "Fuuuh… preparados… ¡y uno, y dos, y tres, y…!", "Batuta arriba… respiramos… ¡ya!" },
	la = { "Laaaaa… Todos afinados. Casi todos. ¡Lula!", "Le doy el la… laaaa… ¡precioso!" },
	perfecta = { "¡Bravísimo! Justo en el tiempo.", "¡Eso es dirigir! Fuuuh, me tiembla el diapasón." },
	fallo = { "¡Oh, no! …Bueno, sonó con gracia. Seguimos.", "Fuuuh… un pelín tarde. La {e} lo perdona." },
	armonia = { "¡Armonía {a}! ¡El granero entero vibra!", "Esto ya no es una orquesta: ¡es una familia!" },
	bravo = { "¡BRAVO! ¡BRAVÍSIMO! Me caen lágrimas de colofonia.", "¡Qué final, maestro {n}! Me lo apunto en la carpeta." },
	aplausos = { "¡Aplausos merecidos! La próxima, más brillante todavía.", "Muy bien, muy bien… ¡casi lloro! Casi." },
	silencio = { "Silencio… es la nota más difícil. Mañana sonará mejor.", "Fuuuh… no pasa nada. Hasta Mozart desafinaba los lunes." },
	esperar = { "El atril espera a su director…", "¿Quién quiere dirigir la {p}? Fuuuh… haaa." },
	idle = { "Do, re, mi… ¿dónde dejé el sombrero? Ah, lo llevo puesto.", "Esta pieza la compuse para una vaca muy triste." },
}

D.remigio_pajares = {
	bienvenida = { "Pase, maestro, pase. Entrada picada. Siéntese en una bala, que no muerde.", "Uno, dos, tres… ciento doce espectadores. Y usted, ciento trece." },
	publico = { "Al público: cuando yo levante las tablillas, ¡palmas al ritmo!", "Palmas a tiempo llenan el ovaciómetro. Palmas a destiempo, me ponen nervioso." },
	ovacion = { "¡Ovación al {o} %! Yo no me emociono, ¿eh? Es el polvo del pajar.", "¡Más fuerte, que Maese Fuelle es duro de oído!" },
	ovacion_llena = { "¡OVACIÓN COMPLETA! ¡Diez por ciento más de notas para todos!", "¡Lleno el aplausómetro! Esto no lo veía desde el 82." },
	bravo = { "Bravo… bravo… *snif*… es la alergia, maestro.", "¡Que salga el director! ¡Que salga!" },
	silencio = { "Ejem. Silencio en la sala. Mañana habrá otra función.", "Yo aplaudo igual. Alguien tiene que hacerlo." },
	esperar = { "Taquilla abierta. Entrada gratuita, aplauso obligatorio.", "Picadas hoy: muchas. Lágrimas mías: ninguna. Por ahora." },
	idle = { "¿Dónde puse las gafas? …Ah, puestas.", "Ciento trece balas de paja. Las conté dos veces." },
}

D.lula_clavijas = {
	saludo = { "¡Hola! Soy Lula, la afinadora. Si algo suena raro, es culpa de la humedad. O de las gallinas.", "¡Laaa! Cuatrocientos cuarenta. ¿A que es la nota más bonita del mundo?" },
	afinar = { "Un cuartito de vuelta… ¡perfecto! Ya puedes croar, ranita.", "Esta cuerda estaba más floja que un flan." },
	nervios = { "Respirad, chicos. Laaa… Todo va a salir genial.", "Tranquila, vaquita: tú solo mira la batuta." },
	perfecta = { "¡Ay, qué afinado! ¡Me da un escalofrío!", "¡Clavadísimo! ¡Justo en la frecuencia!" },
	fallo = { "Uy, esa {e} ha llegado un pelín tarde. ¡No pasa nada!", "Medio tono abajo… ¡lo arreglo en el descanso!" },
	aplauso_a_ella = { "¿A mí? ¡Ay, no, que me pongo colorada!", "¡Aplaudid a los músicos, no a mí! …Bueno, un poquito." },
	esperar = { "Afinando para la {p}… ¡casi lista!", "Tararí, tarará… ¿alguien quiere dirigir?" },
	idle = { "Las gallinas desafinan cuando llueve. Es ciencia.", "Este diapasón era de mi abuela. Aún suena a gloria." },
}

D.TIPO = {
	saludo = "dialogo", bienvenida = "grito", reglas = "dialogo", cuenta = "grito", la = "dialogo", perfecta = "grito", fallo = "dialogo",
	armonia = "grito", bravo = "grito", aplausos = "grito", silencio = "dialogo", publico = "dialogo", ovacion = "grito", ovacion_llena = "grito",
	afinar = "dialogo", nervios = "dialogo", aplauso_a_ella = "dialogo", esperar = "pensamiento", idle = "pensamiento",
}

local rng = Random.new()
function D.linea(quien: string, situacion: string, datos: { [string]: any }?): string?
	local q = D[quien]
	local lista = q and q[situacion]
	if type(lista) ~= "table" or #lista == 0 then return nil end
	local s: string = lista[rng:NextInteger(1, #lista)]
	if datos then
		s = s:gsub("{(%w+)}", function(k) return if datos[k] ~= nil then tostring(datos[k]) else "" end)
	end
	return s
end

return D
