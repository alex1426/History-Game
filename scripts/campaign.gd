class_name Campaign
extends Object

const MAP_W := 2400.0
const MAP_H := 1350.0

static func get_chapter(i: int) -> Dictionary:
	var list := all()
	i = clampi(i, 0, list.size() - 1)
	return list[i]


static func count() -> int:
	return all().size()


static func all() -> Array:
	return [
		{
			"year": "1979",
			"title": "Antes",
			"subtitle": "El país se parte en dos sin que nadie dispare todavía en tu cuadra.",
			"map": "res://assets/mapa_1979.jpg",
			"day": true,
			"combat": false,
			"spawn": Vector2(1200, 520),
			"intro": "San Salvador, 1979. Sos Elena. Hay huelga, miedo y volantes. Nadie te pide un fusil: te piden que entiendas qué está pasando.\n\nPC: WASD para caminar · E hablar · N cuaderno\nCelular: arrastrá el círculo MOVER (abajo a la izquierda).\nCompletá las misiones del año para seguir.",
			"objectives": [
				{"id": "talk_tia", "text": "Hablá con tu tía sobre la polarización"},
				{"id": "talk_rosa", "text": "Escuchá rumores en la pulpería"},
				{"id": "read_flyer", "text": "Leé un volante (hecho, no rumor)"},
			],
			"quiz": [
				{"q": "A fines de los 70, El Salvador estaba…", "opts": ["En paz total", "Polarizado, con protesta y represión crecientes", "Ya en los Acuerdos de Chapultepec"], "ok": 1},
				{"q": "Un volante de cantina y un hecho de archivo…", "opts": ["Son lo mismo", "Nunca importan", "No son lo mismo; el Cuaderno los distingue"], "ok": 2},
			],
		},
		{
			"year": "1980",
			"title": "El corte",
			"subtitle": "24 de marzo: la noticia parte el país. No se juega el crimen; se vive el día después.",
			"map": "res://assets/parroquia.jpg",
			"day": true,
			"combat": false,
			"spawn": Vector2(1200, 900),
			"intro": "24 de marzo de 1980. En la parroquia se corre una voz. Monseñor Romero ha sido asesinado. Tu trabajo no es disparar: es llevar la noticia con respeto y anotar el hecho.",
			"objectives": [
				{"id": "talk_padre", "text": "Escuchá al padre lo que se sabe"},
				{"id": "hear_radio", "text": "Oí la radio / el rumor en el atrio"},
				{"id": "talk_tia", "text": "Llevá la noticia a tu tía"},
			],
			"quiz": [
				{"q": "¿En qué fecha asesinaron a Monseñor Óscar Romero?", "opts": ["16 de enero de 1992", "24 de marzo de 1980", "11 de noviembre de 1989"], "ok": 1},
				{"q": "Su última homilía, en esencia, pedía…", "opts": ["Más armas para un bando", "Que cesara la represión", "Elecciones al día siguiente"], "ok": 1},
			],
		},
		{
			"year": "1981",
			"title": "El cantón",
			"subtitle": "Huida rural. La violencia contra civiles se recuerda como testimonio, no como nivel de matar.",
			"map": "res://assets/canton.jpg",
			"day": false,
			"combat": true,
			"spawn": Vector2(700, 800),
			"intro": "1981. El cantón no es un campo de batalla de videojuego. Es milpa, miedo y gente que corre. Un retén patrulla el camino. Huir cuenta. No dispares a civiles.",
			"objectives": [
				{"id": "talk_chepe", "text": "Encontrá a Chepe desplazado"},
				{"id": "talk_teresita", "text": "Acompañá a Teresita hacia un techo"},
				{"id": "reach_safe", "text": "Llegá a una casa / milpa a cubierto"},
			],
			"quiz": [
				{"q": "El desplazamiento interno en la guerra fue…", "opts": ["Un mito", "Masivo: familias enteras dejaron cantones", "Solo en San Salvador"], "ok": 1},
				{"q": "Este juego trata una masacre histórica como…", "opts": ["Oleada de enemigos", "Testimonio y memoria, no nivel de disparos", "Misión de sniper"], "ok": 1},
			],
		},
		{
			"year": "1984",
			"title": "La ciudad",
			"subtitle": "Toque de queda, retenes y dos radios: la oficial y la del barrio.",
			"map": "res://assets/mapa_1984.jpg",
			"day": false,
			"combat": true,
			"spawn": Vector2(1200, 520),
			"intro": "Mediados de los 80. Toque de queda. Si te agarran en la calle, no hay explicación que valga. Llevá vendas, contrastá rumores, sobreviví.",
			"objectives": [
				{"id": "talk_rosa", "text": "Hablá con Rosa (rumor y vendas)"},
				{"id": "hear_radio", "text": "Escuchá la radio oficial"},
				{"id": "help_or_reten", "text": "Ayudá a Chepe o enfrentá/huyas del retén"},
			],
			"quiz": [
				{"q": "El toque de queda era…", "opts": ["Una sugerencia", "Una orden con fuerza de armas", "Solo para turistas"], "ok": 1},
				{"q": "Si huís a una casa…", "opts": ["Perdés el año", "Sobrevivir cuenta; el juego no pide bajas", "Tenés que disparar sí o sí"], "ok": 1},
			],
		},
		{
			"year": "1989",
			"title": "La ofensiva",
			"subtitle": "Noviembre: la guerra entra a la capital. El costo es civil.",
			"map": "res://assets/mapa_1989.jpg",
			"day": false,
			"combat": true,
			"spawn": Vector2(1200, 520),
			"intro": "Noviembre de 1989. La ofensiva hasta el tope. En tu cuadra hay disparos lejanos y un retén nervioso. Anotá el hecho. No 'ganés' la batalla: cruzá con vida y escuchá.",
			"objectives": [
				{"id": "hear_radio", "text": "Oí el parte de la ofensiva"},
				{"id": "talk_rosa", "text": "Ves cómo el barrio se cierra"},
				{"id": "reach_safe", "text": "Llegá a cubierto después de estar en la calle"},
			],
			"quiz": [
				{"q": "La ofensiva de 1989 se recuerda sobre todo por…", "opts": ["Un desfile de paz", "El costo civil y la guerra dentro de San Salvador", "El fin inmediato de la guerra"], "ok": 1},
				{"q": "Elena en este juego es…", "opts": ["Generala", "Civil que sobrevive y recuerda", "Francotiradora"], "ok": 1},
			],
		},
		{
			"year": "1992",
			"title": "La mesa",
			"subtitle": "16 de enero: Acuerdos de Chapultepec. Sobrevivir no es ganar.",
			"map": "res://assets/mapa_1992.jpg",
			"day": true,
			"combat": false,
			"spawn": Vector2(1200, 520),
			"intro": "1992. Se firman los Acuerdos de Chapultepec. La guerra termina en el papel; las cicatrices no. Caminá el barrio de día. Escuchá. El Cuaderno es tu victoria.",
			"objectives": [
				{"id": "hear_radio", "text": "Escuchá el anuncio de paz"},
				{"id": "talk_tia", "text": "Hablá con tu tía del mañana"},
				{"id": "talk_chepe", "text": "Preguntale a Chepe qué queda"},
			],
			"quiz": [
				{"q": "Los Acuerdos de Chapultepec se firmaron…", "opts": ["24 marzo 1980", "16 enero 1992", "1979"], "ok": 1},
				{"q": "El punto de este juego es…", "opts": ["Ganar la guerra", "Reconstruir memoria: hecho, testimonio, rumor", "Sumar bajas"], "ok": 1},
			],
		},
	]
