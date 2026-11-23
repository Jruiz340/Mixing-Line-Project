--[[
	FrasesNoob (22/11/2026): LO QUE DICEN LOS NOOBS.

	El dueño: "que cuando hablan se sientan vivos". Los noobs que charlan se
	turnan (uno habla, el otro escucha y contesta) con bocadillos cortos; al
	saludarlos, contestan; al entrar en casa, a veces se despiden. Frases
	cortas, de vecinos de su zona (LORE: los diálogos no explican reglas de
	juego). Sin emojis.

	F.CHARLAS[zona]: conversaciones (listas de frases que se dicen por
	turnos, empezando por el que inicia la charla). F.COMUN: las de todas
	las zonas. F.SALUDO: lo que contestan al saludarlos. F.CASA: al entrar.
]]
local F = {}

F.COMUN = {
	{ "¡Buenas!", "¡Muy buenas! ¿Qué tal todo?", "Bien, mucho trabajo hoy." },
	{ "¿Oíste la música de anoche?", "¡Claro! Bailé hasta tarde.", "Ya se te notaba." },
	{ "Mañana hay mercado.", "Tengo que llevar lo de mi huerto.", "Guárdame un poco." },
	{ "¿Viste a los viajeros en la plaza?", "Sí, vienen de muy lejos.", "Dicen que siguen la línea." },
	{ "Qué buen día hace.", "Perfecto para trabajar fuera." },
	{ "¿Me ayudas luego?", "Cuenta conmigo.", "¡Gracias, vecino!" },
}
F.CHARLAS = {
	granja = {
		{ "Las calabazas vienen enormes este año.", "Es por la lluvia de la semana pasada.", "Ojalá siga así." },
		{ "La vaca de los Molina dio el doble de leche.", "¡Qué suerte!", "Habrá queso para todos." },
		{ "¿Ya olía el pan de la panadería?", "Desde mi casa se nota.", "Voy a por uno caliente." },
		{ "El molino gira mejor con este viento.", "Y la harina sale más fina." },
	},
	otono = {
		{ "Ya caen todas las hojas.", "Me encanta este crujido.", "A mí me toca barrerlas." },
		{ "El aserradero no para hoy.", "Hace falta leña para el invierno.", "Y tablones para el puente." },
		{ "¿Probaste la miel nueva?", "Sabe a castañas.", "Es de las colmenas del bosque." },
		{ "Esta noche, fogata en la plaza.", "Llevo la guitarra.", "Yo, los malvaviscos." },
	},
	bambu = {
		{ "El té de hoy está muy bueno.", "Es de las hojas nuevas.", "Se nota la calma." },
		{ "¿Oíste el gong al amanecer?", "Siempre me despierta.", "Así empieza bien el día." },
		{ "Los koi están muy grandes.", "Les doy de comer cada mañana." },
		{ "La seda de este año es preciosa.", "Mira qué color.", "Haré un farol con ella." },
	},
	selva = {
		{ "Anoche llovió muchísimo.", "La cascada suena más fuerte.", "Y el cenote está lleno." },
		{ "¿Subiste al árbol grande?", "Desde arriba se ve el templo.", "Algún día iré a verlo." },
		{ "Los monos me robaron un plátano.", "¡A mí dos!", "Son muy listos." },
		{ "Este cacao está en su punto.", "Hoy hacemos chocolate." },
	},
	oeste = {
		{ "Dicen que hay una veta nueva en la mina.", "Yo vi brillar algo ayer.", "Mañana bajo temprano." },
		{ "El sheriff anda de buen humor.", "Será por el café del saloon.", "O porque no hay líos." },
		{ "¿Practicas tiro esta tarde?", "Siempre fallo la última lata.", "Apunta un poco más alto." },
		{ "Llegó el correo de la ciudad.", "¿Algo para mí?", "Una carta de tu prima." },
	},
	desierto = {
		{ "La caravana llegó al amanecer.", "Traen especias nuevas.", "Huele todo el bazar." },
		{ "Hoy el sol pega fuerte.", "Por eso hay que beber agua.", "La noria no para." },
		{ "¿Viste las vasijas de la alfarera?", "Son una maravilla.", "Me llevo dos." },
		{ "Dicen que la tumba guarda secretos.", "Mejor dejarlos dormir." },
	},
	sabana = {
		{ "Los elefantes pasaron cerca del agua.", "Los vi desde el mirador.", "Eran muchísimos." },
		{ "Esta noche hay tambores en la choza grande.", "¡No me lo pierdo!", "Yo llevo el mío." },
		{ "El baobab da buena sombra.", "Es el mejor sitio para charlar." },
		{ "Las jirafas comen de la acacia otra vez.", "No dejan ni una hoja.", "Ja, ja, siempre igual." },
	},
	invierno = {
		{ "Las termas están perfectas hoy.", "Voy después de cortar leña.", "Te guardo sitio." },
		{ "El lago ya está bien helado.", "¿Patinamos luego?", "¡Claro que sí!" },
		{ "Hace un frío que pela.", "Un chocolate caliente y listo.", "En la taberna lo hacen rico." },
		{ "Los pingüinos se han acercado al pueblo.", "Les gusta el pescado de la tienda." },
	},
}
F.SALUDO = {
	"¡Hola, viajero!", "¡Buen día!", "¡Qué alegría verte!", "¡Bienvenido al pueblo!",
	"¿Vienes de lejos?", "¡Hola! Pasa, pasa.", "¡Muy buenas!", "¡Saludos, amigo!",
}
F.SALUDO_ZONA = {
	granja = { "¿Quieres una manzana?", "El pan está recién hecho." },
	otono = { "Cuidado con las hojas, resbalan.", "¿Te quedas a la fogata?" },
	bambu = { "Que tengas un día sereno.", "¿Un poco de té?" },
	selva = { "¡Mira hacia arriba, hay monos!", "Bienvenido a la selva." },
	oeste = { "¡Buenas, forastero!", "No te acerques a la mina sin casco." },
	desierto = { "Bebe agua, que hace calor.", "¿Buscas algo del bazar?" },
	sabana = { "Los animales están tranquilos hoy.", "Ven a escuchar los tambores." },
	invierno = { "¡Abrígate bien!", "Las termas te esperan." },
}
F.CASA = { "¡Ahora vuelvo!", "Voy a por algo a casa.", "¡Hora de comer!", "Un descanso y sigo.", "Ya voy, ya voy." }
F.TRABAJO = { "¡Uf, qué calor!", "Ya casi termino.", "Esto quedará muy bien.", "¡Uno más!", "Poco a poco." }

local rng = Random.new()
function F.charla(zona)
	local l = F.CHARLAS[zona]
	if l and rng:NextNumber() < 0.7 then
		return l[rng:NextInteger(1, #l)]
	end
	return F.COMUN[rng:NextInteger(1, #F.COMUN)]
end
function F.saludo(zona)
	local z = F.SALUDO_ZONA[zona]
	if z and rng:NextNumber() < 0.4 then
		return z[rng:NextInteger(1, #z)]
	end
	return F.SALUDO[rng:NextInteger(1, #F.SALUDO)]
end
function F.una(lista)
	return lista[rng:NextInteger(1, #lista)]
end

return F
