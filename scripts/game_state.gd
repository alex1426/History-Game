extends Node

signal notebook_changed
signal hud_changed
signal game_ended(kind: String)
signal objectives_changed

var at_title := true
var chapter := 0
var flags: Dictionary = {}
var ammo := 0
var health := 3
var dialogue_open := false
var notebook_open := false
var ended := false
var left_spawn := false
var entries: Array[Dictionary] = []
var unlocked: Dictionary = {}
var touch_move := Vector2.ZERO
var touch_sprint := false

const CATALOG := {
	"causas": {
		"id": "causas", "title": "Polarización (fines de los 70)", "kind": "HECHO", "date": "1979",
		"body": "Antes de los disparos masivos en tu cuadra ya había huelga, desigualdad agraria, protesta y represión. El país se partía en dos relatos. Entender eso es el primer hecho: la guerra no nació de un videojuego ni de un solo día.",
		"source": "Contexto histórico público (diseño didáctico)."
	},
	"volante": {
		"id": "volante", "title": "Volante de calle", "kind": "RUMOR", "date": "1979",
		"body": "Un papel promete milagros o amenaza infiernos. Puede haber verdad adentro. El Cuaderno lo marca rumor hasta contrastarlo con otra voz.",
		"source": "Objeto de misión (ficticio)."
	},
	"romero": {
		"id": "romero", "title": "Monseñor Óscar Arnulfo Romero", "kind": "HECHO", "date": "24 mar 1980",
		"body": "Arzobispo de San Salvador. En su última homilía pidió, en nombre de Dios, que cesara la represión. Fue asesinado el 24 de marzo de 1980. El funeral masivo mostró que el país ya no volvía atrás. Este juego no recrea el disparo: recrea la noticia.",
		"source": "Hecho documentado; homilías y prensa de época."
	},
	"iglesia": {
		"id": "iglesia", "title": "La Iglesia en la guerra", "kind": "HECHO", "date": "1980",
		"body": "Parte de la Iglesia acompañó a pobres y denunció violaciones. Eso la puso en la mira. Romero no es un 'power-up': es una figura histórica que polarizó aún más los bandos.",
		"source": "Historia pública de El Salvador."
	},
	"desplazamiento": {
		"id": "desplazamiento", "title": "Desplazados internos", "kind": "HECHO", "date": "~1981",
		"body": "Cientos de miles dejaron cantones por miedo a ambos fuegos. No 'cambiaron de mapa': perdieron milpa, muertos y nombre. El Mozote y otras masacres se recuerdan como testimonio, nunca como oleada jugable.",
		"source": "Comisión de la Verdad (1993); memoria rural."
	},
	"toque": {
		"id": "toque", "title": "Toque de queda", "kind": "HECHO", "date": "Años 80",
		"body": "De noche la calle no era de nadie. Quien quedaba afuera se exponía a un retén, a un disparo, a desaparecer. No era consejo de vecino. Era orden con fuerza de armas.",
		"source": "Prensa de época; testimonios urbanos."
	},
	"reten": {
		"id": "reten", "title": "Retenes urbanos", "kind": "HECHO", "date": "Años 80",
		"body": "Un retén no era solo papeles. Era una línea: de un lado la casa, del otro el poder de detenerte.",
		"source": "Memoria urbana de San Salvador."
	},
	"rumor": {
		"id": "rumor", "title": "Operativo esta noche", "kind": "RUMOR", "date": "Barrio",
		"body": "Rosa y Teresita oyen operativo. Puede ser cierto o miedo que se contagia. Se guarda como rumor hasta contrastar.",
		"source": "Testimonio de pulpería (ficticio)."
	},
	"radio": {
		"id": "radio", "title": "Radio y versión oficial", "kind": "HECHO", "date": "Noticiero",
		"body": "La radio habla de tranquilidad u operaciones. En la cuadra se oye otra cosa. Comparar voces es aprender historia.",
		"source": "Contraste propaganda / vida cotidiana."
	},
	"vecinos": {
		"id": "vecinos", "title": "Red de vecinos", "kind": "TESTIMONIO", "date": "Esta noche",
		"body": "Chepe vive porque alguien le llevó vendas. En guerra mucha gente no combatió: se cuidó.",
		"source": "Decisión del jugador."
	},
	"disparo": {
		"id": "disparo", "title": "Hoy disparé", "kind": "TESTIMONIO", "date": "Crisis",
		"body": "Un civil con pistola no se vuelve ejército. El juego no da puntos por bajas.",
		"source": "Acción del jugador."
	},
	"ofensiva": {
		"id": "ofensiva", "title": "Ofensiva hasta el tope", "kind": "HECHO", "date": "Nov 1989",
		"body": "La guerrilla llevó la guerra al corazón de San Salvador. El costo civil fue enorme. No es una misión de 'tomar el mapa': es entender que la capital también sangró.",
		"source": "Hecho documentado (nov 1989)."
	},
	"chapultepec": {
		"id": "chapultepec", "title": "Acuerdos de Chapultepec", "kind": "HECHO", "date": "16 ene 1992",
		"body": "Se firmó la paz en México. Terminar la guerra no borra desaparecidos, viudas ni cantones vacíos. Sobrevivir no es ganar.",
		"source": "Acuerdos de paz, 16 de enero de 1992."
	}
}


func current() -> Dictionary:
	return Campaign.get_chapter(chapter)


func reset_campaign() -> void:
	at_title = true
	chapter = 0
	entries.clear()
	unlocked.clear()
	reset_level()
	notebook_changed.emit()


func reset_level() -> void:
	flags.clear()
	ended = false
	dialogue_open = false
	notebook_open = false
	left_spawn = false
	touch_move = Vector2.ZERO
	touch_sprint = false
	health = 3
	ammo = 6 if bool(current().get("combat", false)) else 0
	hud_changed.emit()
	objectives_changed.emit()


func set_flag(key: String, value: bool = true) -> void:
	flags[key] = value
	objectives_changed.emit()
	hud_changed.emit()


func has_flag(key: String) -> bool:
	return bool(flags.get(key, false))


func can_shoot() -> bool:
	return bool(current().get("combat", false)) and ammo > 0 and not ended


func objectives_complete() -> bool:
	for o in current().get("objectives", []):
		if not has_flag(str(o.id)):
			return false
	return true


func unlock(id: String) -> void:
	if unlocked.get(id, false):
		return
	if not CATALOG.has(id):
		return
	unlocked[id] = true
	entries.append(CATALOG[id])
	notebook_changed.emit()
	hud_changed.emit()


func contrast_rumor() -> void:
	if not unlocked.get("rumor", false):
		return
	for i in entries.size():
		if entries[i].get("id") == "rumor":
			var e: Dictionary = entries[i].duplicate()
			e["kind"] = "TESTIMONIO"
			e["body"] = "El rumor de operativo ya no está solo: hay una versión oficial que lo niega o lo maquilla. Testimonio contrastado."
			entries[i] = e
			notebook_changed.emit()
			return


func add_ammo(n: int) -> void:
	ammo = mini(ammo + n, 12)
	hud_changed.emit()


func spend_ammo() -> bool:
	if not can_shoot():
		return false
	ammo -= 1
	set_flag("fired")
	unlock("disparo")
	hud_changed.emit()
	return true


func hurt() -> void:
	if ended:
		return
	health -= 1
	Sfx.play("golpe", -6.0, 0.9)
	hud_changed.emit()
	if health <= 0:
		end_game("herida")


func end_game(kind: String) -> void:
	if ended:
		return
	ended = true
	dialogue_open = false
	notebook_open = false
	game_ended.emit(kind)


func next_chapter() -> void:
	if chapter < Campaign.count() - 1:
		chapter += 1
	reset_level()
