extends Control

var panel_ctrl: Panel
var buttons: VBoxContainer

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.05, 0.07, 1.0)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var accent := ColorRect.new()
	accent.color = Color(0.75, 0.45, 0.18, 0.9)
	accent.position = Vector2(0, 0)
	accent.size = Vector2(1280, 8)
	add_child(accent)
	var title := Label.new()
	title.text = "MEMORIA DE FUEGO"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position = Vector2(80, 120)
	title.size = Vector2(1120, 70)
	title.add_theme_font_size_override("font_size", 48)
	title.add_theme_color_override("font_color", Color(0.95, 0.82, 0.4))
	add_child(title)
	var sub := Label.new()
	sub.text = "El Salvador, 1979–1992\nUna civil, un cuaderno, y lo que se puede recordar."
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.position = Vector2(180, 200)
	sub.size = Vector2(920, 80)
	sub.add_theme_font_size_override("font_size", 18)
	sub.add_theme_color_override("font_color", Color(0.82, 0.8, 0.74))
	add_child(sub)
	buttons = VBoxContainer.new()
	buttons.position = Vector2(440, 330)
	buttons.size = Vector2(400, 220)
	buttons.add_theme_constant_override("separation", 16)
	add_child(buttons)
	_btn("Iniciar juego", _start)
	_btn("Ver controles", _toggle_controls)
	panel_ctrl = Panel.new()
	panel_ctrl.visible = false
	panel_ctrl.position = Vector2(340, 300)
	panel_ctrl.size = Vector2(600, 340)
	add_child(panel_ctrl)
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.08, 0.1, 0.98)
	bg.size = Vector2(600, 340)
	panel_ctrl.add_child(bg)
	var body := RichTextLabel.new()
	body.bbcode_enabled = true
	body.position = Vector2(28, 24)
	body.size = Vector2(544, 250)
	body.text = "[b]Controles[/b]\n\n[b]Celular[/b]\nTocá y arrastrá en el mapa para caminar.\nHablar: tocá a una persona o el botón Hablar.\nNotas: cuaderno. Cerrar notas para volver.\nDisparar solo si hay arma.\nPoné el teléfono en horizontal.\n\n[b]PC[/b]\nWASD moverse · Shift correr · E hablar · N cuaderno · clic disparar\n\nMunición escasa. Huir cuenta. No dispares a civiles."
	panel_ctrl.add_child(body)
	var close := Button.new()
	close.text = "Cerrar"
	close.position = Vector2(200, 280)
	close.size = Vector2(200, 36)
	close.pressed.connect(_toggle_controls)
	panel_ctrl.add_child(close)


func _btn(text: String, fn: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(400, 48)
	b.pressed.connect(fn)
	buttons.add_child(b)


func _start() -> void:
	Sfx.play("ui", -8.0)
	GameState.reset_campaign()
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func _toggle_controls() -> void:
	Sfx.play("ui", -12.0)
	panel_ctrl.visible = not panel_ctrl.visible
	buttons.visible = not panel_ctrl.visible
