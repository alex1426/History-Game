extends CanvasLayer

## Joystick flotante: el palo aparece bajo el dedo sobre el mapa.

var held_joy := false
var joy_origin := Vector2.ZERO
var joy_index := -1
var max_drag := 0.0
var ring: ColorRect
var knob: ColorRect
var btn_hablar: Button
var btn_notas: Button
var btn_shoot: Button
var btn_full: Button
var hint: Label
const R := 70.0

func _ready() -> void:
	layer = 70
	visible = false
	ring = ColorRect.new()
	ring.color = Color(1, 1, 1, 0.18)
	ring.size = Vector2(R * 2.0, R * 2.0)
	ring.visible = false
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ring)
	knob = ColorRect.new()
	knob.color = Color(0.98, 0.82, 0.3, 0.95)
	knob.size = Vector2(48, 48)
	knob.visible = false
	knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(knob)
	hint = Label.new()
	hint.text = "Tocá y arrastrá en el mapa para caminar · tocá a alguien para hablar"
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 16)
	hint.add_theme_color_override("font_color", Color(1, 0.92, 0.7))
	hint.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 1))
	add_child(hint)
	btn_hablar = _chip("Hablar")
	btn_hablar.pressed.connect(_press_e)
	btn_notas = _chip("Notas")
	btn_notas.pressed.connect(_press_n)
	btn_shoot = _chip("Disparar")
	btn_shoot.pressed.connect(_press_shoot)
	btn_full = _chip("Pantalla completa")
	btn_full.visible = false
	btn_full.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _chip(t: String) -> Button:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size = Vector2(132, 52)
	add_child(b)
	return b


func enable_for_game() -> void:
	visible = true
	set_process_input(not GameState.dialogue_open)
	_refresh_combat()


func set_blocked(blocked: bool) -> void:
	set_process_input(not blocked)
	_stop(false)


func disable() -> void:
	visible = false
	set_process_input(false)
	_stop(false)


func layout_in(r: Rect2) -> void:
	var fs := clampf(r.size.x / 42.0, 15.0, 22.0)
	hint.add_theme_font_size_override("font_size", int(fs))
	hint.position = Vector2(r.position.x + 12, r.end.y - 40)
	hint.size = Vector2(r.size.x - 280, 36)
	var x := r.end.x - 148
	var y := r.end.y - 64
	btn_notas.position = Vector2(x, y)
	btn_hablar.position = Vector2(x - 140, y)
	btn_shoot.position = Vector2(x, y - 60)
	if btn_full:
		btn_full.visible = false
	_refresh_combat()


func _refresh_combat() -> void:
	if btn_shoot:
		btn_shoot.visible = bool(GameState.current().get("combat", false))


func _press_e() -> void:
	if GameState.ended:
		return
	var w := get_parent()
	if w and w.has_method("_try_interact"):
		w._try_interact()


func _press_n() -> void:
	if GameState.ended or GameState.dialogue_open:
		return
	var w := get_parent()
	if GameState.notebook_open:
		if w and w.has_method("_close_notebook"):
			w._close_notebook()
		return
	GameState.notebook_open = true
	if w:
		w.notebook_layer.visible = true
		if w.has_method("_refresh_notebook"):
			w._refresh_notebook()
		if w.has_method("_layout_notebook"):
			w._layout_notebook()


func _press_shoot() -> void:
	var w := get_parent()
	if w and w.has_method("_try_shoot"):
		w._try_shoot()


func _fullscreen() -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("document.documentElement.requestFullscreen&&document.documentElement.requestFullscreen();screen.orientation&&screen.orientation.lock&&screen.orientation.lock('landscape').catch(function(){});")
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


func _on_gui_button(pos: Vector2) -> bool:
	for b in [btn_hablar, btn_notas, btn_shoot, btn_full]:
		if b and b.visible and Rect2(b.position, b.size).has_point(pos):
			return true
	return false


func _process(_delta: float) -> void:
	var freeze := GameState.dialogue_open or GameState.notebook_open or GameState.at_title or GameState.ended
	if hint:
		hint.visible = visible and not freeze
	if btn_hablar:
		btn_hablar.visible = visible and not freeze
	if btn_notas:
		btn_notas.visible = visible and not freeze
	if btn_shoot:
		btn_shoot.visible = visible and not freeze and bool(GameState.current().get("combat", false))
	if btn_full:
		btn_full.visible = false
	if freeze:
		set_process_input(false)
		if held_joy:
			_stop(false)
		GameState.touch_move = Vector2.ZERO
		return
	set_process_input(true)


func _input(event: InputEvent) -> void:
	if not visible or GameState.at_title or GameState.notebook_open or GameState.ended or GameState.dialogue_open:
		_stop(false)
		GameState.touch_move = Vector2.ZERO
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			if _on_gui_button(event.position):
				return
			_start(event.position, event.index)
			get_viewport().set_input_as_handled()
		elif event.index == joy_index:
			_stop(true)
	elif event is InputEventScreenDrag and event.index == joy_index:
		_move(event.position)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and DisplayServer.is_touchscreen_available():
		if event.pressed and not _on_gui_button(event.position):
			_start(event.position, 0)
			get_viewport().set_input_as_handled()
		elif not event.pressed and held_joy:
			_stop(true)
	elif event is InputEventMouseMotion and held_joy and DisplayServer.is_touchscreen_available():
		_move(event.position)


func _start(pos: Vector2, idx: int) -> void:
	held_joy = true
	joy_index = idx
	joy_origin = pos
	ring.visible = true
	knob.visible = true
	ring.position = pos - Vector2(R, R)
	knob.position = pos - Vector2(24, 24)
	GameState.touch_move = Vector2.ZERO
	max_drag = 0.0


func _move(pos: Vector2) -> void:
	var d := pos - joy_origin
	if d.length() > R:
		d = d.normalized() * R
	GameState.touch_move = d / R
	max_drag = maxf(max_drag, d.length())
	knob.position = joy_origin + d - Vector2(24, 24)


func _stop(allow_tap := false) -> void:
	var tap := allow_tap and max_drag < 22.0
	held_joy = false
	joy_index = -1
	max_drag = 0.0
	GameState.touch_move = Vector2.ZERO
	if ring:
		ring.visible = false
	if knob:
		knob.visible = false
	if tap:
		var w := get_parent()
		if w and w.has_method("_try_interact"):
			w._try_interact()
