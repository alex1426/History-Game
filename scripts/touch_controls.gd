extends CanvasLayer

var held := {"l": false, "r": false, "u": false, "d": false}
var pad: Control
var knob: ColorRect
var pad_center := Vector2.ZERO
var joy_index := -1
var mouse_held := false
const PAD_R := 88.0
var btn_shoot: Button
var btn_sprint: Button
var btn_hablar: Button
var btn_notas: Button
var arrows: Dictionary = {}

func _ready() -> void:
	layer = 70
	visible = false
	_build()
	get_viewport().size_changed.connect(_layout)
	_layout()


func enable_for_game() -> void:
	visible = true
	_refresh_combat()
	_layout()


func disable() -> void:
	visible = false
	GameState.touch_sprint = false
	_stop_stick()
	held = {"l": false, "r": false, "u": false, "d": false}
	_apply_arrows()


func _refresh_combat() -> void:
	if btn_shoot:
		btn_shoot.visible = bool(GameState.current().get("combat", false))


func _build() -> void:
	pad = Control.new()
	pad.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(pad)
	var ring := ColorRect.new()
	ring.color = Color(0.05, 0.05, 0.07, 0.75)
	ring.size = Vector2(PAD_R * 2.0, PAD_R * 2.0)
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.add_child(ring)
	var ring2 := ColorRect.new()
	ring2.color = Color(0.95, 0.78, 0.28, 0.35)
	ring2.position = Vector2(6, 6)
	ring2.size = Vector2(PAD_R * 2.0 - 12.0, PAD_R * 2.0 - 12.0)
	ring2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.add_child(ring2)
	knob = ColorRect.new()
	knob.color = Color(0.98, 0.82, 0.28, 1.0)
	knob.size = Vector2(64, 64)
	knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.add_child(knob)
	var cap := Label.new()
	cap.name = "MoverLab"
	cap.text = "ARRASTRÁ PARA MOVER"
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cap.add_theme_font_size_override("font_size", 15)
	cap.add_theme_color_override("font_color", Color(1, 0.9, 0.45))
	cap.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 1))
	add_child(cap)
	arrows["u"] = _dir_btn("↑", "u")
	arrows["l"] = _dir_btn("←", "l")
	arrows["d"] = _dir_btn("↓", "d")
	arrows["r"] = _dir_btn("→", "r")
	btn_sprint = _act("Correr")
	btn_sprint.button_down.connect(func(): GameState.touch_sprint = true)
	btn_sprint.button_up.connect(func(): GameState.touch_sprint = false)
	btn_hablar = _act("Hablar")
	btn_hablar.pressed.connect(_press_e)
	btn_notas = _act("Notas")
	btn_notas.pressed.connect(_press_n)
	btn_shoot = _act("Disparar")
	btn_shoot.pressed.connect(_press_shoot)


func _dir_btn(text: String, key: String) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(72, 72)
	b.size = Vector2(72, 72)
	b.add_theme_font_size_override("font_size", 28)
	b.button_down.connect(func():
		held[key] = true
		_apply_arrows()
	)
	b.button_up.connect(func():
		held[key] = false
		_apply_arrows()
	)
	add_child(b)
	return b


func _act(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(100, 88)
	b.size = Vector2(100, 88)
	add_child(b)
	return b


func _apply_arrows() -> void:
	var v := Vector2.ZERO
	if held["l"]:
		v.x -= 1.0
	if held["r"]:
		v.x += 1.0
	if held["u"]:
		v.y -= 1.0
	if held["d"]:
		v.y += 1.0
	if v.length() > 0.1:
		GameState.touch_move = v.normalized()
	elif joy_index < 0 and not mouse_held:
		GameState.touch_move = Vector2.ZERO


func _press_e() -> void:
	if GameState.dialogue_open or GameState.ended:
		return
	var w := get_parent()
	if w and w.has_method("_try_interact"):
		w._try_interact()


func _press_n() -> void:
	if GameState.dialogue_open or GameState.ended:
		return
	GameState.notebook_open = not GameState.notebook_open
	var w := get_parent()
	if w:
		w.notebook_layer.visible = GameState.notebook_open
		if w.has_method("_refresh_notebook"):
			w._refresh_notebook()


func _press_shoot() -> void:
	var w := get_parent()
	if w and w.has_method("_try_shoot"):
		w._try_shoot()


func _layout() -> void:
	var vs := get_viewport().get_visible_rect().size
	var px := 16.0
	var py := vs.y - 200.0
	pad.position = Vector2(px, py)
	pad.size = Vector2(PAD_R * 2.0, PAD_R * 2.0)
	pad_center = pad.position + Vector2(PAD_R, PAD_R)
	var lab := get_node_or_null("MoverLab") as Label
	if lab:
		lab.position = Vector2(px, py - 28.0)
		lab.size = Vector2(PAD_R * 2.0, 26)
	_reset_knob()
	var ax := px + PAD_R * 2.0 + 18.0
	var ay := vs.y - 230.0
	if arrows.has("u"):
		arrows["u"].position = Vector2(ax + 72, ay)
		arrows["l"].position = Vector2(ax, ay + 72)
		arrows["d"].position = Vector2(ax + 72, ay + 72)
		arrows["r"].position = Vector2(ax + 144, ay + 72)
	var x := vs.x - 118.0
	var y := vs.y - 118.0
	if btn_shoot:
		btn_shoot.position = Vector2(x, y - 100)
	if btn_hablar:
		btn_hablar.position = Vector2(x - 110, y)
	if btn_notas:
		btn_notas.position = Vector2(x, y)
	if btn_sprint:
		btn_sprint.position = Vector2(ax, ay - 96)


func _reset_knob() -> void:
	if knob:
		knob.position = Vector2(PAD_R - 32.0, PAD_R - 32.0)


func _stop_stick() -> void:
	joy_index = -1
	mouse_held = false
	_reset_knob()
	_apply_arrows()


func _left_zone(pos: Vector2) -> bool:
	var vs := get_viewport().get_visible_rect().size
	return pos.x < vs.x * 0.52 and pos.y > vs.y * 0.28


func _input(event: InputEvent) -> void:
	if not visible or GameState.at_title or GameState.notebook_open or GameState.ended:
		return
	if event is InputEventScreenTouch:
		_touch(event)
	elif event is InputEventScreenDrag:
		if event.index == joy_index:
			_apply_stick(event.position)
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and _left_zone(event.position):
			mouse_held = true
			_apply_stick(event.position)
			get_viewport().set_input_as_handled()
		elif not event.pressed and mouse_held:
			_stop_stick()
	elif event is InputEventMouseMotion and mouse_held:
		_apply_stick(event.position)
		get_viewport().set_input_as_handled()


func _touch(ev: InputEventScreenTouch) -> void:
	if ev.pressed:
		if _left_zone(ev.position):
			joy_index = ev.index
			_apply_stick(ev.position)
			get_viewport().set_input_as_handled()
	elif ev.index == joy_index:
		_stop_stick()


func _apply_stick(pos: Vector2) -> void:
	var d := pos - pad_center
	if d.length() > PAD_R:
		d = d.normalized() * PAD_R
	GameState.touch_move = d / PAD_R
	if knob:
		knob.position = Vector2(PAD_R - 32.0, PAD_R - 32.0) + d
