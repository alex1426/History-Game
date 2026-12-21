extends CanvasLayer

var pad: Control
var knob: ColorRect
var joy_index := -1
var pad_center := Vector2.ZERO
const PAD_R := 78.0
var btn_shoot: Button
var btn_sprint: Button
var btn_hablar: Button
var btn_notas: Button

func _ready() -> void:
	layer = 55
	visible = false
	_build()
	get_viewport().size_changed.connect(_layout)
	_layout()


func enable_for_game() -> void:
	visible = DisplayServer.is_touchscreen_available()
	_refresh_combat()


func disable() -> void:
	visible = false
	GameState.touch_move = Vector2.ZERO
	GameState.touch_sprint = false
	joy_index = -1


func _refresh_combat() -> void:
	if btn_shoot:
		btn_shoot.visible = bool(GameState.current().get("combat", false))


func _build() -> void:
	pad = Control.new()
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(pad)
	var ring := ColorRect.new()
	ring.color = Color(0.12, 0.12, 0.14, 0.45)
	ring.size = Vector2(PAD_R * 2.0, PAD_R * 2.0)
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.add_child(ring)
	knob = ColorRect.new()
	knob.color = Color(0.95, 0.82, 0.4, 0.75)
	knob.size = Vector2(52, 52)
	knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.add_child(knob)
	btn_sprint = _btn("Correr")
	btn_sprint.button_down.connect(func(): GameState.touch_sprint = true)
	btn_sprint.button_up.connect(func(): GameState.touch_sprint = false)
	btn_hablar = _btn("Hablar")
	btn_hablar.pressed.connect(_press_e)
	btn_notas = _btn("Notas")
	btn_notas.pressed.connect(_press_n)
	btn_shoot = _btn("Disparar")
	btn_shoot.pressed.connect(_press_shoot)


func _btn(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(96, 96)
	b.size = Vector2(96, 96)
	add_child(b)
	return b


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
	pad.position = Vector2(36, vs.y - 210)
	pad.size = Vector2(PAD_R * 2.0 + 8.0, PAD_R * 2.0 + 8.0)
	pad_center = pad.position + Vector2(PAD_R, PAD_R)
	_reset_knob()
	var x := vs.x - 118.0
	var y := vs.y - 128.0
	if btn_shoot:
		btn_shoot.position = Vector2(x, y - 110)
	if btn_hablar:
		btn_hablar.position = Vector2(x - 110, y)
	if btn_notas:
		btn_notas.position = Vector2(x, y)
	if btn_sprint:
		btn_sprint.position = Vector2(36 + PAD_R * 2.0 + 24.0, vs.y - 128.0)


func _reset_knob() -> void:
	if knob:
		knob.position = Vector2(PAD_R - 26.0, PAD_R - 26.0)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		visible = true
		_refresh_combat()
	if not visible:
		return
	if event is InputEventScreenTouch:
		_touch(event)
	elif event is InputEventScreenDrag:
		_drag(event)


func _touch(ev: InputEventScreenTouch) -> void:
	if ev.pressed:
		if ev.position.distance_to(pad_center) <= PAD_R + 36.0:
			joy_index = ev.index
			_apply(ev.position)
			get_viewport().set_input_as_handled()
	elif ev.index == joy_index:
		joy_index = -1
		GameState.touch_move = Vector2.ZERO
		_reset_knob()


func _drag(ev: InputEventScreenDrag) -> void:
	if ev.index != joy_index:
		return
	_apply(ev.position)
	get_viewport().set_input_as_handled()


func _apply(pos: Vector2) -> void:
	var d := pos - pad_center
	if d.length() > PAD_R:
		d = d.normalized() * PAD_R
	GameState.touch_move = d / PAD_R
	if knob:
		knob.position = Vector2(PAD_R - 26.0, PAD_R - 26.0) + d
