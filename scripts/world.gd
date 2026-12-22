extends Node2D

const PlayerScript := preload("res://scripts/player.gd")
const NpcScript := preload("res://scripts/npc.gd")
const EnemyScript := preload("res://scripts/enemy.gd")
const BulletScript := preload("res://scripts/bullet.gd")

var player: CharacterBody2D
var enemy: CharacterBody2D
var hud_ammo: Label
var hud_hp: Label
var hud_year: Label
var hud_obj: RichTextLabel
var hud_hint: Label
var hud_notes: Label
var hp_box: ColorRect
var hp_fill: ColorRect
var gun_hud: Sprite2D
var mira: Node2D
var combat_hud: Control
var hud_safe: Label
var refugio_flag: ColorRect
var refuge_placed := false
var dialog_layer: CanvasLayer
var dialog_text: RichTextLabel
var dialog_title: Label
var choices_box: VBoxContainer
var notebook_layer: CanvasLayer
var notebook_list: RichTextLabel
var notebook_dim: ColorRect
var notebook_title: Label
var notebook_close: Button
var end_layer: CanvasLayer
var end_text: RichTextLabel
var quiz_index := 0
var quiz_correct := 0
var current_choices: Array = []
var nearby: Node = null
var interiors: Array[Rect2] = []
var safe_marker := Vector2(400, 400)
var map_tex: Texture2D
var map_scale := Vector2.ONE
var map_mod := Color.WHITE
var hud_layer: CanvasLayer
var hud_bar: ColorRect
var menu_btn: Button
var title_layer: CanvasLayer
var title_buttons: VBoxContainer
var title_help: Panel
var touch_ui: CanvasLayer
var hud_missions_bg: ColorRect
var dialog_dim: ColorRect
var dialog_panel: ColorRect
var orient_layer: CanvasLayer

func _ready() -> void:
	randomize()
	GameState.reset_level()
	y_sort_enabled = true
	_build_map()
	_build_actors()
	_build_hud()
	_build_dialog()
	_build_notebook()
	_build_end()
	_build_title()
	_build_touch()
	_build_orient()
	GameState.hud_changed.connect(_refresh_hud)
	GameState.notebook_changed.connect(_refresh_notebook)
	GameState.objectives_changed.connect(_refresh_hud)
	GameState.game_ended.connect(_on_ended)
	_refresh_hud()
	get_viewport().size_changed.connect(_layout_hud)
	_layout_hud()
	if GameState.at_title:
		_show_title()
	else:
		_begin_year()
		if touch_ui and touch_ui.has_method("enable_for_game"):
			touch_ui.enable_for_game()


func _ch() -> Dictionary:
	return GameState.current()


func _build_map() -> void:
	var ch := _ch()
	var ground := Sprite2D.new()
	map_tex = load(str(ch.map))
	ground.texture = map_tex
	ground.centered = false
	ground.z_index = -20
	ground.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var gs: Vector2 = map_tex.get_size()
	map_scale = Vector2(Campaign.MAP_W / gs.x, Campaign.MAP_H / gs.y)
	ground.scale = map_scale
	map_mod = Color(1.05, 1.02, 0.95) if ch.day else Color(0.62, 0.64, 0.78)
	ground.modulate = map_mod
	add_child(ground)
	_wall(Rect2(0, 0, Campaign.MAP_W, 28))
	_wall(Rect2(0, Campaign.MAP_H - 28, Campaign.MAP_W, 28))
	_wall(Rect2(0, 0, 28, Campaign.MAP_H))
	_wall(Rect2(Campaign.MAP_W - 28, 0, 28, Campaign.MAP_H))
	var mapn := str(ch.map)
	if mapn.ends_with("parroquia.jpg"):
		_house(Rect2(780, 80, 840, 420), Rect2(860, 140, 680, 200))
		interiors.append(Rect2(700, 640, 900, 380))
		safe_marker = Vector2(1180, 980)
		_hotspot(Vector2(640, 700), "radio", "Radio del atrio", "res://assets/prop_radio.jpg", 72.0)
		_hotspot(Vector2(1580, 760), "flyer", "Tablón", "res://assets/prop_board.jpg", 90.0)
	elif mapn.ends_with("canton.jpg"):
		_house(Rect2(240, 480, 400, 260), Rect2(280, 580, 320, 120))
		_house(Rect2(1560, 520, 440, 280), Rect2(1620, 620, 320, 130))
		interiors.append(Rect2(320, 700, 280, 180))
		interiors.append(Rect2(1520, 800, 280, 120))
		safe_marker = Vector2(440, 760)
		_hotspot(Vector2(1180, 780), "flyer", "Rastro", "res://assets/prop_shoe.jpg", 56.0)
	else:
		# Visual = techo (y-sort). Colisión = base al sur, sin tapar el cruce de calles.
		_house(Rect2(20, 120, 480, 340), Rect2(50, 220, 400, 160))
		_house(Rect2(680, 10, 820, 380), Rect2(760, 80, 680, 220))
		_house(Rect2(1840, 70, 520, 320), Rect2(1900, 140, 420, 180))
		_house(Rect2(20, 500, 420, 300), Rect2(50, 600, 360, 160))
		_house(Rect2(480, 480, 440, 300), Rect2(520, 600, 380, 150))
		_house(Rect2(280, 740, 440, 300), Rect2(320, 840, 360, 160))
		_house(Rect2(1320, 470, 480, 300), Rect2(1380, 600, 400, 150))
		_house(Rect2(1320, 740, 480, 300), Rect2(1380, 840, 400, 160))
		_house(Rect2(1840, 470, 460, 300), Rect2(1900, 600, 380, 150))
		_house(Rect2(1840, 740, 460, 300), Rect2(1900, 840, 380, 160))
		interiors.append(Rect2(1900, 320, 200, 80))
		safe_marker = Vector2(1180, 500)
		_hotspot(Vector2(220, 460), "radio", "Radio", "res://assets/prop_radio.jpg", 70.0)
		_hotspot(Vector2(1280, 500), "flyer", "Volante", "res://assets/prop_flyer.jpg", 78.0)


func _refuge_spots() -> Array[Vector2]:
	var mapn := str(_ch().map)
	if mapn.ends_with("parroquia.jpg"):
		return [Vector2(1180, 980), Vector2(640, 900), Vector2(1680, 980), Vector2(900, 860)]
	if mapn.ends_with("canton.jpg"):
		return [Vector2(440, 760), Vector2(1680, 860), Vector2(900, 920), Vector2(1280, 700), Vector2(560, 980)]
	return [
		Vector2(200, 500),
		Vector2(1760, 500),
		Vector2(1180, 780),
		Vector2(700, 520),
		Vector2(1500, 400),
		Vector2(400, 780),
	]


func _missions_ready_for_refuge() -> bool:
	for o in _ch().get("objectives", []):
		if str(o.id) == "reach_safe":
			continue
		if not GameState.has_flag(str(o.id)):
			return false
	return true


func _try_spawn_refuge() -> void:
	if refuge_placed or GameState.ended or player == null:
		return
	if not _missions_ready_for_refuge():
		return
	var spots := _refuge_spots()
	spots.shuffle()
	var pos: Vector2 = spots[0]
	for s in spots:
		if player.global_position.distance_to(s) > 220.0:
			pos = s
			break
	_place_safe(pos)


func _place_safe(pos: Vector2) -> void:
	refuge_placed = true
	safe_marker = pos
	var n := Node2D.new()
	n.name = "Refugio"
	n.position = pos
	n.z_index = 7
	var pole := ColorRect.new()
	pole.size = Vector2(7, 56)
	pole.position = Vector2(-3, -56)
	pole.color = Color(0.18, 0.22, 0.16)
	n.add_child(pole)
	refugio_flag = ColorRect.new()
	refugio_flag.size = Vector2(36, 22)
	refugio_flag.position = Vector2(4, -56)
	refugio_flag.color = Color(0.32, 0.78, 0.38, 0.95)
	n.add_child(refugio_flag)
	var lab := Label.new()
	lab.text = "REFUGIO"
	lab.position = Vector2(-42, -80)
	lab.add_theme_font_size_override("font_size", 14)
	lab.add_theme_color_override("font_color", Color(0.65, 0.95, 0.6))
	lab.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 1))
	lab.add_theme_constant_override("shadow_offset_x", 1)
	n.add_child(lab)
	add_child(n)


func spawn_ammo_drop(pos: Vector2) -> void:
	var a := Area2D.new()
	a.set_script(preload("res://scripts/ammo_drop.gd"))
	a.position = pos
	a.z_index = 6
	add_child(a)


func _wall(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = rect.position
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	col.shape = shape
	col.position = rect.size * 0.5
	body.add_child(col)
	add_child(body)


func _house(visual: Rect2, collide: Rect2 = Rect2()) -> void:
	# El techo es visual; chocás contra la base (sur) para no bloquear la calle ni subirte al tejado.
	if collide.size == Vector2.ZERO:
		collide = Rect2(
			visual.position.x + 28.0,
			visual.position.y + visual.size.y * 0.52,
			maxf(40.0, visual.size.x - 56.0),
			maxf(40.0, visual.size.y * 0.40)
		)
	collide = _clip_streets(collide)
	if collide.size.x > 24.0 and collide.size.y > 24.0:
		_wall(collide)
	if map_tex == null:
		return
	var sort := Node2D.new()
	sort.z_index = 0
	sort.y_sort_enabled = true
	sort.position = Vector2(visual.position.x + visual.size.x * 0.5, visual.position.y + visual.size.y)
	var spr := Sprite2D.new()
	spr.texture = map_tex
	spr.region_enabled = true
	spr.centered = false
	spr.modulate = map_mod
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	spr.region_rect = Rect2(visual.position / map_scale, visual.size / map_scale)
	spr.scale = map_scale
	spr.position = Vector2(-visual.size.x * 0.5, -visual.size.y)
	sort.add_child(spr)
	add_child(sort)


func _clip_streets(r: Rect2) -> Rect2:
	# Cruce: calle vertical (centro) y horizontal (plaza).
	var v := Rect2(1080, 0, 240, Campaign.MAP_H)
	var h := Rect2(0, 370, Campaign.MAP_W, 180)
	if r.intersects(v):
		if r.position.x < v.position.x:
			r.size.x = minf(r.size.x, v.position.x - r.position.x)
		elif r.end.x > v.end.x:
			var left := maxf(r.position.x, v.end.x)
			r.size.x = r.end.x - left
			r.position.x = left
		else:
			r.size = Vector2.ZERO
	if r.size == Vector2.ZERO:
		return r
	if r.intersects(h):
		if r.position.y < h.position.y:
			r.size.y = minf(r.size.y, h.position.y - r.position.y)
		elif r.end.y > h.end.y:
			var top := maxf(r.position.y, h.end.y)
			r.size.y = r.end.y - top
			r.position.y = top
		else:
			r.size = Vector2.ZERO
	return r


func _hotspot(pos: Vector2, kind: String, title: String, tex_path: String, height: float) -> void:
	var area := Area2D.new()
	area.set_script(preload("res://scripts/prop.gd"))
	area.position = pos
	area.z_index = 0
	area.y_sort_enabled = true
	area.add_to_group("interact")
	area.set_meta("kind", kind)
	var rcol := CollisionShape2D.new()
	var rshape := CircleShape2D.new()
	rshape.radius = 52
	rcol.shape = rshape
	area.add_child(rcol)
	add_child(area)
	area.call("setup", tex_path, height)
	var lab := Label.new()
	lab.name = "Label"
	lab.text = title
	lab.position = Vector2(-48, -height - 8)
	lab.size = Vector2(96, 18)
	lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lab.clip_text = true
	lab.add_theme_font_size_override("font_size", 12)
	lab.add_theme_color_override("font_color", Color(0.95, 0.88, 0.7))
	lab.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
	lab.visible = false
	area.add_child(lab)


func _label_at(pos: Vector2, text: String) -> void:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.z_index = 1
	l.add_theme_font_size_override("font_size", 14)
	l.add_theme_color_override("font_color", Color(0.95, 0.88, 0.7))
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	add_child(l)


func _make_char(script: Script, pos: Vector2, tex_path: String, height: float) -> CharacterBody2D:
	var n := CharacterBody2D.new()
	n.set_script(script)
	n.position = pos
	n.z_index = 0
	n.y_sort_enabled = true
	n.collision_layer = 2
	n.collision_mask = 1
	n.add_child(Art.animated(tex_path, height))
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(18, 12)
	col.shape = shape
	col.position = Vector2(0, -4)
	n.add_child(col)
	return n


func _attach_reach(n: Node2D, height: float, title: String) -> void:
	var lab := Label.new()
	lab.name = "Label"
	lab.text = title
	lab.position = Vector2(-50, -height * 0.72)
	lab.size = Vector2(100, 20)
	lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lab.clip_text = true
	lab.add_theme_font_size_override("font_size", 13)
	lab.add_theme_color_override("font_color", Color(1, 0.92, 0.75))
	lab.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
	lab.add_theme_constant_override("shadow_offset_x", 1)
	lab.visible = false
	n.add_child(lab)
	var area := Area2D.new()
	area.name = "Reach"
	area.add_to_group("interact")
	area.set_meta("kind", "npc")
	area.set_meta("npc", n)
	var ac := CollisionShape2D.new()
	var ash := CircleShape2D.new()
	ash.radius = 54
	ac.shape = ash
	area.add_child(ac)
	n.add_child(area)


func _make_npc(id: String, title: String, pos: Vector2, tex_path: String, height: float, does_wander: bool, rad: float) -> void:
	var n := _make_char(NpcScript, pos, tex_path, height)
	n.npc_id = id
	n.label_text = title
	n.wander = does_wander
	n.collision_layer = 4
	_attach_reach(n, height, title)
	n.requested.connect(_on_npc)
	add_child(n)
	n.call("setup_home", pos, rad)


func _build_actors() -> void:
	var ch := _ch()
	var y := str(ch.year)
	player = _make_char(PlayerScript, ch.spawn, "res://assets/elena_walk.jpg", 92.0)
	player.add_to_group("player")
	var cam := Camera2D.new()
	cam.enabled = true
	cam.zoom = Vector2(0.95, 0.95)
	cam.position_smoothing_enabled = true
	player.add_child(cam)
	add_child(player)
	match y:
		"1979":
			_make_npc("tia", "Tía Marta", Vector2(1020, 400), "res://assets/rosa_walk.jpg", 90.0, true, 40.0)
			_make_npc("rosa", "Doña Rosa", Vector2(1760, 420), "res://assets/rosa_walk.jpg", 90.0, true, 50.0)
			_make_npc("teresita", "Teresita", Vector2(180, 500), "res://assets/teresita_walk.jpg", 70.0, true, 70.0)
		"1980":
			_make_npc("padre", "Padre Nacho", Vector2(1200, 700), "res://assets/chepe_idle.jpg", 82.0, false, 10.0)
			_make_npc("tia", "Tía Marta", Vector2(1680, 980), "res://assets/rosa_walk.jpg", 90.0, true, 40.0)
			_make_npc("teresita", "Teresita", Vector2(760, 980), "res://assets/teresita_walk.jpg", 70.0, true, 90.0)
		"1981":
			_make_npc("chepe", "Don Chepe", Vector2(1680, 860), "res://assets/chepe_idle.jpg", 78.0, false, 10.0)
			_make_npc("teresita", "Teresita", Vector2(900, 780), "res://assets/teresita_walk.jpg", 70.0, true, 100.0)
			_spawn_soldier(Vector2(1100, 620), Vector2(1500, 640))
		"1984":
			_make_npc("rosa", "Doña Rosa", Vector2(1760, 420), "res://assets/rosa_walk.jpg", 90.0, true, 50.0)
			_make_npc("chepe", "Don Chepe", Vector2(1180, 780), "res://assets/chepe_idle.jpg", 78.0, false, 10.0)
			_make_npc("teresita", "Teresita", Vector2(180, 500), "res://assets/teresita_walk.jpg", 70.0, true, 70.0)
			_spawn_soldier(Vector2(200, 430), Vector2(520, 500))
		"1989":
			_make_npc("rosa", "Doña Rosa", Vector2(1760, 420), "res://assets/rosa_walk.jpg", 90.0, true, 40.0)
			_make_npc("tia", "Tía Marta", Vector2(1100, 430), "res://assets/rosa_walk.jpg", 90.0, false, 10.0)
			_spawn_soldier(Vector2(200, 430), Vector2(700, 500))
		"1992":
			_make_npc("tia", "Tía Marta", Vector2(1100, 430), "res://assets/rosa_walk.jpg", 90.0, true, 40.0)
			_make_npc("rosa", "Doña Rosa", Vector2(1760, 420), "res://assets/rosa_walk.jpg", 90.0, true, 50.0)
			_make_npc("chepe", "Don Chepe", Vector2(1180, 780), "res://assets/chepe_idle.jpg", 78.0, false, 10.0)
			_make_npc("teresita", "Teresita", Vector2(180, 500), "res://assets/teresita_walk.jpg", 70.0, true, 70.0)


func _spawn_soldier(a: Vector2, b: Vector2) -> void:
	enemy = _make_char(EnemyScript, a, "res://assets/soldado_walk.jpg", 92.0)
	enemy.collision_layer = 16
	enemy.npc_id = "sargento"
	enemy.label_text = "Sargento"
	_attach_reach(enemy, 92.0, "Sargento")
	add_child(enemy)
	enemy.call("setup", player, self, a, b)


func _style_label(l: Label, size: int) -> void:
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", Color(0.93, 0.9, 0.82))
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 1)
	l.clip_text = true


func _build_hud() -> void:
	hud_layer = CanvasLayer.new()
	var layer := hud_layer
	layer.layer = 10
	add_child(layer)
	hud_bar = ColorRect.new()
	hud_bar.color = Color(0.05, 0.05, 0.06, 0.88)
	hud_bar.size = Vector2(1280, 52)
	layer.add_child(hud_bar)
	hud_year = Label.new()
	hud_year.position = Vector2(16, 12)
	hud_year.size = Vector2(280, 28)
	_style_label(hud_year, 18)
	hud_year.add_theme_color_override("font_color", Color(0.98, 0.8, 0.4))
	layer.add_child(hud_year)
	combat_hud = Control.new()
	combat_hud.name = "CombatHud"
	combat_hud.position = Vector2(310, 8)
	combat_hud.size = Vector2(260, 36)
	layer.add_child(combat_hud)
	hp_box = ColorRect.new()
	hp_box.position = Vector2(0, 8)
	hp_box.size = Vector2(150, 20)
	hp_box.color = Color(0.12, 0.1, 0.1, 0.95)
	combat_hud.add_child(hp_box)
	var hp_lab := Label.new()
	hp_lab.text = "VIDA"
	hp_lab.position = Vector2(4, -2)
	hp_lab.add_theme_font_size_override("font_size", 9)
	combat_hud.add_child(hp_lab)
	hp_fill = ColorRect.new()
	hp_fill.position = Vector2(4, 14)
	hp_fill.size = Vector2(142, 8)
	hp_fill.color = Color(0.35, 0.72, 0.38)
	combat_hud.add_child(hp_fill)
	gun_hud = Sprite2D.new()
	gun_hud.texture = load("res://assets/prop_pistol.jpg")
	gun_hud.material = Art.chroma_mat()
	gun_hud.position = Vector2(178, 18)
	gun_hud.centered = true
	if gun_hud.texture:
		var gs := 28.0 / float(gun_hud.texture.get_height())
		gun_hud.scale = Vector2(gs, gs)
	combat_hud.add_child(gun_hud)
	hud_ammo = Label.new()
	hud_ammo.position = Vector2(580, 12)
	hud_ammo.size = Vector2(160, 28)
	_style_label(hud_ammo, 16)
	layer.add_child(hud_ammo)
	hud_hp = Label.new()
	hud_hp.visible = false
	layer.add_child(hud_hp)
	hud_notes = Label.new()
	hud_notes.position = Vector2(720, 12)
	hud_notes.size = Vector2(180, 28)
	hud_notes.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_style_label(hud_notes, 15)
	layer.add_child(hud_notes)
	menu_btn = Button.new()
	menu_btn.text = "Menú"
	menu_btn.position = Vector2(1090, 8)
	menu_btn.size = Vector2(174, 36)
	menu_btn.pressed.connect(_to_menu)
	layer.add_child(menu_btn)
	mira = Node2D.new()
	mira.name = "Mira"
	mira.z_index = 80
	layer.add_child(mira)
	_draw_mira(mira)
	hud_missions_bg = ColorRect.new()
	hud_missions_bg.color = Color(0.04, 0.04, 0.05, 0.82)
	hud_missions_bg.position = Vector2(16, 64)
	hud_missions_bg.size = Vector2(300, 200)
	layer.add_child(hud_missions_bg)
	hud_obj = RichTextLabel.new()
	hud_obj.position = Vector2(24, 70)
	hud_obj.size = Vector2(284, 188)
	hud_obj.bbcode_enabled = true
	hud_obj.scroll_active = true
	layer.add_child(hud_obj)
	hud_hint = Label.new()
	hud_hint.position = Vector2(16, 678)
	hud_hint.size = Vector2(700, 28)
	hud_hint.clip_text = true
	hud_hint.add_theme_font_size_override("font_size", 15)
	hud_hint.add_theme_color_override("font_color", Color(0.9, 0.82, 0.6))
	hud_hint.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	layer.add_child(hud_hint)
	hud_safe = Label.new()
	hud_safe.position = Vector2(720, 678)
	hud_safe.size = Vector2(540, 28)
	hud_safe.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hud_safe.clip_text = true
	hud_safe.add_theme_font_size_override("font_size", 16)
	hud_safe.add_theme_color_override("font_color", Color(0.55, 0.9, 0.55))
	hud_safe.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
	layer.add_child(hud_safe)


func _play_rect() -> Rect2:
	var vs := get_viewport().get_visible_rect().size
	var want := 16.0 / 9.0
	var have := vs.x / maxf(vs.y, 1.0)
	if have > want:
		var w := vs.y * want
		return Rect2((vs.x - w) * 0.5, 0.0, w, vs.y)
	var h := vs.x / want
	return Rect2(0.0, (vs.y - h) * 0.5, vs.x, h)


func _is_portrait() -> bool:
	var vs := get_viewport().get_visible_rect().size
	return vs.y > vs.x * 1.08


func _layout_hud() -> void:
	var r := _play_rect()
	var fs := clampf(r.size.x / 48.0, 16.0, 26.0)
	if hud_bar:
		hud_bar.position = r.position
		hud_bar.size = Vector2(r.size.x, 52)
	if hud_year:
		hud_year.position = r.position + Vector2(12, 10)
		hud_year.add_theme_font_size_override("font_size", int(fs))
	if combat_hud:
		combat_hud.position = r.position + Vector2(290, 6)
	if hud_ammo:
		hud_ammo.position = r.position + Vector2(r.size.x * 0.42, 10)
		hud_ammo.add_theme_font_size_override("font_size", int(fs - 2))
	if hud_notes:
		hud_notes.position = r.position + Vector2(r.size.x - 220, 10)
		hud_notes.size = Vector2(108, 32)
		hud_notes.add_theme_font_size_override("font_size", int(fs - 2))
	if menu_btn:
		menu_btn.position = r.position + Vector2(r.size.x - 108, 8)
		menu_btn.size = Vector2(96, 36)
	if hud_missions_bg:
		hud_missions_bg.position = r.position + Vector2(12, 58)
		hud_missions_bg.size = Vector2(minf(320, r.size.x * 0.38), 200)
	if hud_obj:
		hud_obj.position = hud_missions_bg.position + Vector2(8, 6)
		hud_obj.size = hud_missions_bg.size - Vector2(16, 12)
	if hud_hint:
		hud_hint.position = r.position + Vector2(12, r.size.y - 36)
		hud_hint.add_theme_font_size_override("font_size", int(fs - 2))
	if hud_safe:
		hud_safe.position = r.position + Vector2(r.size.x - 560, r.size.y - 36)
		hud_safe.add_theme_font_size_override("font_size", int(fs - 2))
	_layout_dialog()
	_layout_notebook()
	_layout_orient()
	_layout_end()
	if touch_ui and touch_ui.has_method("layout_in"):
		touch_ui.layout_in(r)


func _build_dialog() -> void:
	dialog_layer = CanvasLayer.new()
	dialog_layer.layer = 200
	dialog_layer.visible = false
	add_child(dialog_layer)
	dialog_dim = ColorRect.new()
	dialog_dim.color = Color(0, 0, 0, 0.55)
	dialog_dim.size = Vector2(1280, 720)
	dialog_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dialog_dim.gui_input.connect(_on_dialog_dim_gui)
	dialog_layer.add_child(dialog_dim)
	dialog_panel = ColorRect.new()
	dialog_panel.color = Color(0.1, 0.09, 0.08, 0.97)
	dialog_panel.position = Vector2(140, 340)
	dialog_panel.size = Vector2(1000, 340)
	dialog_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	dialog_layer.add_child(dialog_panel)
	dialog_title = Label.new()
	dialog_title.position = Vector2(170, 355)
	dialog_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dialog_title.add_theme_font_size_override("font_size", 22)
	dialog_title.add_theme_color_override("font_color", Color(0.95, 0.78, 0.4))
	dialog_layer.add_child(dialog_title)
	dialog_text = RichTextLabel.new()
	dialog_text.position = Vector2(170, 395)
	dialog_text.size = Vector2(940, 160)
	dialog_text.bbcode_enabled = true
	dialog_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dialog_text.scroll_active = false
	dialog_layer.add_child(dialog_text)
	choices_box = VBoxContainer.new()
	choices_box.position = Vector2(170, 560)
	choices_box.size = Vector2(900, 100)
	choices_box.mouse_filter = Control.MOUSE_FILTER_STOP
	dialog_layer.add_child(choices_box)


func _layout_dialog() -> void:
	var r := _play_rect()
	var fs := clampf(r.size.x / 42.0, 18.0, 28.0)
	if dialog_dim:
		dialog_dim.position = r.position
		dialog_dim.size = r.size
	if dialog_panel:
		var pw := minf(r.size.x - 24.0, 920.0)
		var ph := minf(r.size.y * 0.42, 280.0)
		dialog_panel.position = Vector2(r.position.x + (r.size.x - pw) * 0.5, r.end.y - ph - 12.0)
		dialog_panel.size = Vector2(pw, ph)
	if dialog_title and dialog_panel:
		dialog_title.position = dialog_panel.position + Vector2(16, 10)
		dialog_title.add_theme_font_size_override("font_size", int(fs + 4))
	if dialog_text and dialog_panel:
		dialog_text.position = dialog_panel.position + Vector2(16, 44)
		dialog_text.size = Vector2(dialog_panel.size.x - 32, dialog_panel.size.y - 130)
		dialog_text.add_theme_font_size_override("normal_font_size", int(fs))
	if choices_box and dialog_panel:
		choices_box.position = dialog_panel.position + Vector2(16, dialog_panel.size.y - 88)
		choices_box.size = Vector2(dialog_panel.size.x - 32, 80)
		choices_box.z_index = 8


func _layout_orient() -> void:
	if orient_layer == null:
		return
	var vs := get_viewport().get_visible_rect().size
	var portrait := _is_portrait()
	orient_layer.visible = portrait
	if not portrait:
		return
	var dim := orient_layer.get_node_or_null("Dim") as ColorRect
	if dim:
		dim.position = Vector2.ZERO
		dim.size = vs
	var lab := orient_layer.get_node_or_null("Lab") as Label
	if lab:
		lab.position = Vector2(16, vs.y * 0.22)
		lab.size = Vector2(vs.x - 32, vs.y * 0.28)
		lab.add_theme_font_size_override("font_size", int(clampf(vs.x / 14.0, 36, 72)))
	var b := orient_layer.get_node_or_null("Full") as Button
	if b:
		b.size = Vector2(minf(vs.x - 48, 520), 80)
		b.position = Vector2((vs.x - b.size.x) * 0.5, vs.y * 0.55)
		b.add_theme_font_size_override("font_size", 26)
	var tip := orient_layer.get_node_or_null("Tip") as Label
	if tip:
		tip.position = Vector2(24, vs.y * 0.68)
		tip.size = Vector2(vs.x - 48, 120)
		tip.add_theme_font_size_override("font_size", int(clampf(vs.x / 22.0, 20, 32)))


func _go_fullscreen() -> void:
	Sfx.play("ui", -10.0)
	if OS.has_feature("web"):
		JavaScriptBridge.eval("document.documentElement.requestFullscreen&&document.documentElement.requestFullscreen();screen.orientation&&screen.orientation.lock&&screen.orientation.lock('landscape').catch(function(){});")
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


func _build_orient() -> void:
	orient_layer = CanvasLayer.new()
	orient_layer.layer = 120
	orient_layer.visible = false
	add_child(orient_layer)
	var dim := ColorRect.new()
	dim.name = "Dim"
	dim.color = Color(0.04, 0.05, 0.07, 0.97)
	orient_layer.add_child(dim)
	var lab := Label.new()
	lab.name = "Lab"
	lab.text = "Girá el celular\na horizontal ↻"
	lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lab.add_theme_color_override("font_color", Color(0.98, 0.86, 0.45))
	orient_layer.add_child(lab)
	var b := Button.new()
	b.name = "Full"
	b.text = "Seguir (girar el celular)"
	b.pressed.connect(_go_fullscreen)
	orient_layer.add_child(b)
	var tip := Label.new()
	tip.name = "Tip"
	tip.text = "En vertical no se lee. Poné el teléfono de lado."
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tip.add_theme_color_override("font_color", Color(0.85, 0.82, 0.75))
	orient_layer.add_child(tip)


func _build_notebook() -> void:
	notebook_layer = CanvasLayer.new()
	notebook_layer.layer = 250
	notebook_layer.visible = false
	add_child(notebook_layer)
	var root := Control.new()
	root.name = "Root"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	notebook_layer.add_child(root)
	notebook_dim = ColorRect.new()
	notebook_dim.color = Color(0.05, 0.04, 0.03, 0.94)
	notebook_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	notebook_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(notebook_dim)
	notebook_close = Button.new()
	notebook_close.text = "Cerrar notas"
	notebook_close.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	notebook_close.focus_mode = Control.FOCUS_NONE
	notebook_close.mouse_filter = Control.MOUSE_FILTER_STOP
	notebook_close.add_theme_font_size_override("font_size", 22)
	notebook_close.set_anchors_preset(Control.PRESET_TOP_WIDE)
	notebook_close.anchor_left = 0.0
	notebook_close.anchor_right = 1.0
	notebook_close.offset_left = 16
	notebook_close.offset_right = -16
	notebook_close.offset_top = 10
	notebook_close.offset_bottom = 78
	notebook_close.pressed.connect(_close_notebook)
	notebook_close.button_down.connect(_close_notebook)
	root.add_child(notebook_close)
	notebook_title = Label.new()
	notebook_title.text = "CUADERNO — 1979–1992"
	notebook_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	notebook_title.add_theme_font_size_override("font_size", 20)
	notebook_title.set_anchors_preset(Control.PRESET_TOP_WIDE)
	notebook_title.offset_left = 20
	notebook_title.offset_right = -20
	notebook_title.offset_top = 86
	notebook_title.offset_bottom = 120
	root.add_child(notebook_title)
	notebook_list = RichTextLabel.new()
	notebook_list.bbcode_enabled = true
	notebook_list.mouse_filter = Control.MOUSE_FILTER_STOP
	notebook_list.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	notebook_list.offset_left = 20
	notebook_list.offset_right = -20
	notebook_list.offset_top = 128
	notebook_list.offset_bottom = -20
	root.add_child(notebook_list)


func _layout_notebook() -> void:
	if notebook_close:
		notebook_close.visible = true
		notebook_close.z_index = 30


func _close_notebook() -> void:
	GameState.notebook_open = false
	if notebook_layer:
		notebook_layer.visible = false


func _on_notebook_dim_gui(event: InputEvent) -> void:
	if not GameState.notebook_open:
		return
	var tap := false
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		tap = true
	elif event is InputEventScreenTouch and event.pressed:
		tap = true
	if tap:
		_close_notebook()


func _build_end() -> void:
	end_layer = CanvasLayer.new()
	end_layer.layer = 240
	end_layer.visible = false
	add_child(end_layer)
	var root := Control.new()
	root.name = "Root"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	end_layer.add_child(root)
	var dim := ColorRect.new()
	dim.name = "Dim"
	dim.color = Color(0.04, 0.04, 0.05, 0.97)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(dim)
	end_text = RichTextLabel.new()
	end_text.name = "Story"
	end_text.bbcode_enabled = true
	end_text.scroll_active = true
	end_text.mouse_filter = Control.MOUSE_FILTER_STOP
	end_text.set_anchors_preset(Control.PRESET_TOP_WIDE)
	end_text.anchor_left = 0.0
	end_text.anchor_right = 1.0
	end_text.offset_left = 24
	end_text.offset_right = -24
	end_text.offset_top = 20
	end_text.offset_bottom = 200
	root.add_child(end_text)
	var qbox := VBoxContainer.new()
	qbox.name = "Quiz"
	qbox.add_theme_constant_override("separation", 12)
	qbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	qbox.anchor_left = 0.0
	qbox.anchor_right = 1.0
	qbox.anchor_top = 0.0
	qbox.anchor_bottom = 1.0
	qbox.offset_left = 24
	qbox.offset_right = -24
	qbox.offset_top = 210
	qbox.offset_bottom = -24
	root.add_child(qbox)


func _layout_end() -> void:
	var vs := get_viewport().get_visible_rect().size
	if end_text:
		end_text.offset_left = 24
		end_text.offset_right = -24
		end_text.offset_top = 16
		end_text.offset_bottom = minf(vs.y * 0.32, 220)
		end_text.add_theme_font_size_override("normal_font_size", int(clampf(vs.x / 32.0, 18, 26)))
		end_text.add_theme_font_size_override("bold_font_size", int(clampf(vs.x / 26.0, 22, 32)))
	var box := end_layer.get_node_or_null("Root/Quiz") as VBoxContainer
	if box:
		box.offset_left = 24
		box.offset_right = -24
		box.offset_top = minf(vs.y * 0.32, 220) + 8
		box.offset_bottom = -20


func _draw_mira(root: Node2D) -> void:
	var col := Color(0.95, 0.82, 0.35, 0.95)
	for p in [
		[Vector2(-14, 0), Vector2(-5, 0)],
		[Vector2(5, 0), Vector2(14, 0)],
		[Vector2(0, -14), Vector2(0, -5)],
		[Vector2(0, 5), Vector2(0, 14)],
	]:
		var ln := Line2D.new()
		ln.width = 2.0
		ln.default_color = col
		ln.add_point(p[0])
		ln.add_point(p[1])
		root.add_child(ln)
	var ring := Line2D.new()
	ring.width = 1.5
	ring.default_color = Color(0.95, 0.82, 0.35, 0.55)
	ring.closed = true
	for i in 16:
		var a := TAU * float(i) / 16.0
		ring.add_point(Vector2(cos(a), sin(a)) * 11.0)
	root.add_child(ring)


func _refresh_hud() -> void:
	var ch := _ch()
	hud_year.text = "%s  ·  %s" % [ch.year, ch.title]
	var armed: bool = bool(ch.get("combat", false))
	if combat_hud:
		combat_hud.visible = armed
	if mira:
		mira.visible = armed and not GameState.dialogue_open and not GameState.notebook_open and not GameState.ended
	if armed:
		hud_ammo.text = "× %d" % GameState.ammo
		hud_hp.text = ""
		var ratio := clampf(float(GameState.health) / 3.0, 0.0, 1.0)
		hp_fill.size.x = 156.0 * ratio
		if ratio > 0.66:
			hp_fill.color = Color(0.35, 0.72, 0.38)
		elif ratio > 0.33:
			hp_fill.color = Color(0.85, 0.7, 0.2)
		else:
			hp_fill.color = Color(0.82, 0.28, 0.22)
	else:
		hud_ammo.text = "Sin arma"
	if DisplayServer.is_touchscreen_available():
		hud_notes.text = "Fichas: %d" % GameState.entries.size()
	else:
		hud_notes.text = "Fichas: %d   N cuaderno" % GameState.entries.size()
	var bb := "[b]Misiones[/b]\n[i]%s[/i]\n\n" % str(ch.subtitle)
	for o in ch.objectives:
		var ok := GameState.has_flag(str(o.id))
		bb += ("[color=#9dcc7a]✓[/color] " if ok else "[color=#c9a24a]○[/color] ") + str(o.text) + "\n"
	if GameState.objectives_complete():
		bb += "\n[color=#9dcc7a]Año listo. Volvé al punto seguro.[/color]"
	hud_obj.text = bb


func _refresh_notebook() -> void:
	var bb := "[i]Hecho / testimonio / rumor — se acumulan por año.[/i]\n\n"
	if GameState.entries.is_empty():
		bb += "Todavía no anotaste nada."
	else:
		for e in GameState.entries:
			bb += "[b]%s[/b]  [%s]  %s\n%s\n[i]%s[/i]\n\n" % [e.title, e.kind, e.date, e.body, e.source]
	notebook_list.text = bb


func _needs_safe() -> bool:
	return refuge_placed and not GameState.has_flag("reach_safe") and not GameState.ended


func _update_safe_guide(delta: float) -> void:
	if refugio_flag:
		var pulse := 0.75 + 0.25 * sin(Time.get_ticks_msec() * 0.006)
		refugio_flag.modulate = Color(pulse, 1.0, pulse, 1.0)
	if hud_safe == null or player == null:
		return
	if not _needs_safe() or GameState.ended:
		hud_safe.text = ""
		return
	var d: Vector2 = safe_marker - player.global_position
	if d.length() < 90.0:
		hud_safe.text = "Estás en el REFUGIO"
		return
	var ang := d.angle()
	var dirs := ["este", "sureste", "sur", "suroeste", "oeste", "noroeste", "norte", "noreste"]
	var i := int(round(ang / (PI * 0.25)))
	i = posmod(i, 8)
	hud_safe.text = "REFUGIO → %s  (%.0f m)" % [dirs[i], d.length() / 10.0]


func _update_world_labels() -> void:
	if player == null:
		return
	var p := player.global_position
	for n in get_tree().get_nodes_in_group("npc"):
		if n.has_node("Label"):
			n.get_node("Label").visible = p.distance_to(n.global_position) < 100.0
	for n in get_tree().get_nodes_in_group("interact"):
		if n.get_meta("kind", "") == "npc":
			continue
		if n.has_node("Label"):
			n.get_node("Label").visible = p.distance_to((n as Node2D).global_position) < 100.0


func player_is_inside() -> bool:
	var p := player.global_position
	for r in interiors:
		if r.has_point(p):
			return true
	return false


func spawn_bullet(origin: Vector2, dir: Vector2, from_player: bool) -> void:
	var b := Area2D.new()
	b.set_script(BulletScript)
	b.position = origin
	b.dir = dir.normalized()
	b.from_player = from_player
	b.collision_layer = 8
	b.collision_mask = 1 | 2 | 4 | 16
	b.monitoring = true
	b.monitorable = true
	var vis := ColorRect.new()
	vis.size = Vector2(14, 6)
	vis.color = Color(0.95, 0.85, 0.4) if from_player else Color(0.9, 0.3, 0.2)
	vis.position = Vector2(-7, -3)
	b.add_child(vis)
	var col := CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = Vector2(16, 10)
	col.shape = sh
	b.add_child(col)
	add_child(b)


func _unhandled_input(event: InputEvent) -> void:
	if GameState.ended:
		return
	if event.is_action_pressed("notebook") and not GameState.dialogue_open:
		if GameState.notebook_open:
			_close_notebook()
		else:
			GameState.notebook_open = true
			notebook_layer.visible = true
			_refresh_notebook()
			_layout_notebook()
		get_viewport().set_input_as_handled()
		return
	if GameState.dialogue_open or GameState.notebook_open:
		return
	if event.is_action_pressed("interact"):
		_try_interact()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("shoot"):
		_try_shoot()
		get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	if hud_missions_bg:
		hud_missions_bg.visible = not GameState.dialogue_open and not GameState.ended
	if hud_obj:
		hud_obj.visible = not GameState.dialogue_open and not GameState.ended
	if hud_hint:
		hud_hint.visible = not GameState.dialogue_open and not GameState.ended and not DisplayServer.is_touchscreen_available()
	if hud_layer:
		hud_layer.visible = not GameState.ended and not GameState.at_title
	if GameState.ended and touch_ui and touch_ui.has_method("disable"):
		touch_ui.disable()
	if GameState.notebook_open:
		_layout_notebook()
	if GameState.ended:
		_layout_end()
	var armed: bool = bool(_ch().get("combat", false))
	if mira:
		var show_mira := armed and not GameState.dialogue_open and not GameState.notebook_open and not GameState.ended and not DisplayServer.is_touchscreen_available()
		mira.visible = show_mira
		if show_mira:
			mira.position = get_viewport().get_mouse_position()
	_update_world_labels()
	_try_spawn_refuge()
	_update_safe_guide(_delta)
	if GameState.ended or GameState.dialogue_open:
		return
	if player.global_position.distance_to(_ch().spawn) > 90.0:
		GameState.left_spawn = true
	if refuge_placed and player.global_position.distance_to(safe_marker) < 90.0:
		GameState.set_flag("reach_safe")
	nearby = _find_nearby()
	if nearby:
		hud_hint.text = "E — " + _hint_for(nearby)
	elif player_is_inside():
		hud_hint.text = "A cubierto del retén."
	else:
		if GameState.left_spawn:
			GameState.set_flag("left_street")
		if refuge_placed:
			hud_hint.text = "Andá a la bandera verde: REFUGIO."
		else:
			hud_hint.text = "%s. Completá las misiones (panel izquierdo)." % _ch().year
	_try_finish()


func _hint_for(n: Node) -> String:
	var kind: String = str(n.get_meta("kind", ""))
	if kind == "radio":
		return "escuchar"
	if kind == "flyer":
		return "leer"
	if kind == "npc":
		return "hablar con " + str(n.get_meta("npc").label_text)
	return "usar"


func _find_nearby() -> Node:
	var best: Node = null
	var best_d := 70.0
	for n in get_tree().get_nodes_in_group("interact"):
		if not n is Node2D:
			continue
		var d: float = player.global_position.distance_to((n as Node2D).global_position)
		if n.get_meta("kind", "") == "npc":
			d = player.global_position.distance_to((n.get_parent() as Node2D).global_position)
		if d < best_d:
			best_d = d
			best = n
	return best


func _try_interact() -> void:
	if GameState.dialogue_open or GameState.ended:
		return
	var n := _find_nearby()
	if n == null:
		return
	var kind: String = str(n.get_meta("kind", ""))
	if kind == "radio":
		_use_radio()
	elif kind == "flyer":
		_use_flyer()
	elif kind == "npc":
		_on_npc(str(n.get_meta("npc").npc_id))


func _use_radio() -> void:
	Sfx.play("radio", -7.0)
	GameState.set_flag("hear_radio")
	var y := str(_ch().year)
	match y:
		"1980":
			GameState.unlock("romero")
			_open_dialog("Radio", "Se corta la música. Alguien dice el nombre de Romero. Nadie grita todavía. El silencio es el primer hecho.", [{"text": "Anotar", "fn": "_close_dialog"}], "radio")
		"1989":
			GameState.unlock("ofensiva")
			GameState.unlock("radio")
			_open_dialog("Radio", "«…combates en la capital…» La ofensiva no es un rumor de pulpería. Está en el aire y en la calle.", [{"text": "Anotar", "fn": "_close_dialog"}], "radio")
		"1992":
			GameState.unlock("chapultepec")
			_open_dialog("Radio", "16 de enero de 1992. Acuerdos de Chapultepec. La guerra termina en el papel. En el barrio, Chepe sigue cojeando.", [{"text": "Anotar", "fn": "_close_dialog"}], "radio")
		_:
			GameState.unlock("radio")
			GameState.contrast_rumor()
			_open_dialog("Radio", "Versión oficial: tranquilidad y operaciones. En la cuadra se oye otra cosa. Anotás las dos voces.", [{"text": "Cerrar", "fn": "_close_dialog"}], "radio")


func _use_flyer() -> void:
	Sfx.play("papel", -10.0)
	var y := str(_ch().year)
	if y == "1979":
		GameState.set_flag("read_flyer")
		GameState.unlock("volante")
		GameState.unlock("causas")
		_open_dialog("Volante", "Tinta corrida: tierra, sindicatos, miedo a la guerrilla, miedo al batallón. El papel es rumor; la polarización es hecho. El Cuaderno guarda los dos.", [{"text": "Anotar", "fn": "_close_dialog"}], "papel")
	elif y == "1981":
		GameState.unlock("desplazamiento")
		_open_dialog("Rastro", "Un zapato en el barro. Nadie lo convirtió en misión de disparos. Es rastro de gente que corrió. Testimonio.", [{"text": "Anotar", "fn": "_close_dialog"}], "papel")
	else:
		GameState.unlock("toque")
		GameState.set_flag("read_flyer")
		_open_dialog("Aviso", "TOQUE DE QUEDA. Quien circule se expone. Hecho, no rumor.", [{"text": "Anotar", "fn": "_close_dialog"}], "papel")


func _try_shoot() -> void:
	if not GameState.spend_ammo():
		Sfx.play("ui", -18.0, 0.6)
		return
	Sfx.play("disparo", -6.0, randf_range(0.94, 1.06))
	player.flash()
	var dir: Vector2 = player.aim_dir()
	spawn_bullet(player.muzzle_global(), dir, true)


func _on_npc(id: String) -> void:
	var y := str(_ch().year)
	match id:
		"tia":
			GameState.set_flag("talk_tia")
			if y == "1979":
				GameState.unlock("causas")
				_open_dialog("Tía Marta", "—Mirá, Elena: ya no se puede hablar en la mesa sin que alguien se enoje. Unos hablan de huelga, otros de comunistas. Eso es polarización. Anotalo como hecho, no como chisme.", [{"text": "Anotar", "fn": "_close_dialog"}])
			elif y == "1980":
				GameState.unlock("romero")
				_open_dialog("Tía Marta", "—Si mataron a Romero, esto ya no es un lío de volantes. El país se partió hoy. Gracias por traerme la noticia y no un fusil.", [{"text": "Quedarme con ella", "fn": "_close_dialog"}])
			elif y == "1989":
				GameState.set_flag("talk_rosa")
				_open_dialog("Tía Marta", "—No salgás. La ofensiva no se gana desde esta cocina. Solo se sobrevive.", [{"text": "Cerrar", "fn": "_close_dialog"}])
			else:
				GameState.unlock("chapultepec")
				_open_dialog("Tía Marta", "—Firmaron la paz. Yo quiero que vos estudies. Ganar era esto: que haya mañana.", [{"text": "Cerrar", "fn": "_close_dialog"}])
		"rosa":
			GameState.set_flag("talk_rosa")
			GameState.unlock("rumor")
			if y == "1979":
				_open_dialog("Doña Rosa", "—Dicen que va a haber golpe, dicen que va a haber huelga. Yo vendo jabón. Pero el miedo ya se vende solo.", [{"text": "Cerrar", "fn": "_close_dialog"}])
			elif y == "1989":
				GameState.unlock("ofensiva")
				_open_dialog("Doña Rosa", "—Reja abajo. Hoy no hay pulpería. Hoy hay guerra en la capital.", [{"text": "Cerrar", "fn": "_close_dialog"}])
			elif y == "1992":
				_open_dialog("Doña Rosa", "—Volví a subir la reja. Eso también es historia.", [{"text": "Cerrar", "fn": "_close_dialog"}])
			else:
				GameState.unlock("toque")
				_open_dialog("Doña Rosa", "—Esta noche operativo, o eso dice la gente. Si ocupa vendas para Chepe, dígale. No me nombre.", [
					{"text": "Pedir vendas", "fn": "_rosa_bandages"},
					{"text": "Solo irse", "fn": "_close_dialog"}
				])
		"chepe":
			GameState.set_flag("talk_chepe")
			if y == "1981":
				GameState.unlock("desplazamiento")
				GameState.set_flag("help_or_reten")
				_open_dialog("Don Chepe", "—Nos sacaron del cantón. No pregunte con qué bando empezó el miedo. Empezó cuando la milpa ya no era de nadie. Llevate a la chavala a un techo.", [{"text": "Anotar", "fn": "_close_dialog"}])
			elif y == "1992":
				GameState.unlock("chapultepec")
				_open_dialog("Don Chepe", "—La paz no me devolvió el hermano. Pero ya no me piden que corra de noche. Eso anotalo.", [{"text": "Cerrar", "fn": "_close_dialog"}])
			elif GameState.has_flag("got_bandages"):
				_open_dialog("Don Chepe", "—Con esto aguanto. En esta guerra uno no gana: uno se debe un favor. Volvé a cubierto.", [
					{"text": "Ayudarlo", "fn": "_help_chepe"}
				])
			else:
				_open_dialog("Don Chepe", "—Me alcanzaron en el callejón. Traeme vendas de Rosa.", [{"text": "Voy", "fn": "_close_dialog"}])
		"teresita":
			GameState.set_flag("talk_teresita")
			GameState.unlock("rumor")
			if y == "1981":
				GameState.unlock("desplazamiento")
				_open_dialog("Teresita", "—Mamá dijo que corramos sin mirar atrás. Eso no es un juego de matar. Es correr.", [{"text": "Acompañarla", "fn": "_close_dialog"}])
			else:
				_open_dialog("Teresita", "—Mamá no ha llegado. Los niños también juntan rumores.", [{"text": "Decirle que se meta", "fn": "_close_dialog"}])
		"padre":
			GameState.set_flag("talk_padre")
			GameState.unlock("romero")
			GameState.unlock("iglesia")
			_open_dialog("Padre Nacho", "—No vamos a dramatizar el disparo. Vamos a decir el hecho: 24 de marzo de 1980, Monseñor Romero. Él pidió que cesara la represión. Llevá esa noticia, no un arma.", [{"text": "Anotar el hecho", "fn": "_close_dialog"}])
		"sargento":
			GameState.set_flag("help_or_reten")
			GameState.unlock("reten")
			_open_dialog("Sargento", "—¿Papeles? Toque de queda no es para pasear. Podés volver. Podés correr. Disparar es otra historia.", [
				{"text": "Volver", "fn": "_close_dialog"}
			])


func _rosa_bandages() -> void:
	GameState.set_flag("got_bandages")
	_close_dialog()


func _help_chepe() -> void:
	GameState.set_flag("help_or_reten")
	GameState.unlock("vecinos")
	_close_dialog()


func _open_dialog(title: String, body: String, choices: Array, sfx_id: String = "hablar") -> void:
	if sfx_id == "hablar":
		Sfx.play("hablar", -9.0, randf_range(0.92, 1.08))
	elif sfx_id != "" and sfx_id != "radio" and sfx_id != "papel":
		Sfx.play(sfx_id, -12.0)
	GameState.dialogue_open = true
	GameState.touch_move = Vector2.ZERO
	dialog_layer.visible = true
	if touch_ui and touch_ui.has_method("set_blocked"):
		touch_ui.set_blocked(true)
	dialog_title.text = title
	dialog_text.text = body
	for c in choices_box.get_children():
		c.queue_free()
	current_choices = choices
	for i in choices.size():
		var b := Button.new()
		b.text = str(i + 1) + ". " + choices[i].text
		b.custom_minimum_size = Vector2(280, 72)
		b.add_theme_font_size_override("font_size", 22)
		b.mouse_filter = Control.MOUSE_FILTER_STOP
		b.focus_mode = Control.FOCUS_NONE
		b.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
		var fn_name := str(choices[i].fn)
		b.button_down.connect(_pick_choice.bind(fn_name))
		choices_box.add_child(b)


func _pick_choice(fn_name: String) -> void:
	if not GameState.dialogue_open:
		return
	if has_method(fn_name):
		call(fn_name)


func _on_dialog_dim_gui(event: InputEvent) -> void:
	if not GameState.dialogue_open:
		return
	var tap := false
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		tap = true
	elif event is InputEventScreenTouch and event.pressed:
		tap = true
	if tap and current_choices.size() == 1:
		_pick_choice(str(current_choices[0].fn))


func _close_dialog() -> void:
	GameState.dialogue_open = false
	GameState.touch_move = Vector2.ZERO
	dialog_layer.visible = false
	if touch_ui and touch_ui.has_method("set_blocked"):
		touch_ui.set_blocked(false)
	if touch_ui:
		touch_ui.call("enable_for_game")


func _try_finish() -> void:
	if GameState.ended:
		return
	if not _missions_ready_for_refuge():
		return
	if not refuge_placed:
		return
	if player.global_position.distance_to(safe_marker) > 90.0:
		return
	GameState.set_flag("reach_safe")
	GameState.end_game("mision")


func _on_ended(kind: String) -> void:
	end_layer.visible = true
	if hud_layer:
		hud_layer.visible = false
	if touch_ui and touch_ui.has_method("disable"):
		touch_ui.disable()
	_layout_end()
	var ch := _ch()
	var story := ""
	match kind:
		"civil":
			story = "[b]Esto no es un juego de puntos.[/b]\n\nDisparaste a un civil. El año se corta. La guerra de El Salvador no se enseña sumando bajas."
		"herida":
			story = "[b]Caíste.[/b]\n\nTe pueden levantar vecinos. Reintentá el año %s." % ch.year
		_:
			story = "[b]%s — %s[/b]\n\n%s\n\nFichas en el Cuaderno: %d.\nCompletaste las misiones de este año." % [ch.year, ch.title, ch.subtitle, GameState.entries.size()]
	end_text.text = story
	quiz_index = 0
	quiz_correct = 0
	if kind == "civil" or kind == "herida":
		_show_retry()
	else:
		_show_quiz()


func _quiz_box() -> VBoxContainer:
	return end_layer.get_node("Root/Quiz") as VBoxContainer


func _style_quiz_btn(b: Button) -> void:
	b.custom_minimum_size = Vector2(200, 64)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.add_theme_font_size_override("font_size", 20)
	b.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	b.focus_mode = Control.FOCUS_NONE


func _show_retry() -> void:
	_clear_quiz()
	var box := _quiz_box()
	var b := Button.new()
	b.text = "Reintentar este año"
	_style_quiz_btn(b)
	b.pressed.connect(_retry)
	box.add_child(b)


func _retry() -> void:
	GameState.reset_level()
	get_tree().reload_current_scene()


func _to_menu() -> void:
	Sfx.play("ui", -8.0)
	GameState.reset_campaign()
	get_tree().reload_current_scene()


func _begin_year() -> void:
	var ch: Dictionary = GameState.current()
	var how := "\n\nTocá y arrastrá en el mapa para caminar. Acercate a alguien y tocá Hablar. Notas abre el cuaderno (Cerrar notas para volver)."
	if not DisplayServer.is_touchscreen_available():
		how = "\n\nWASD caminar · E hablar · N cuaderno"
	_open_dialog("%s — %s" % [ch.year, ch.title], str(ch.intro) + how, [{"text": "Salir a la calle", "fn": "_close_dialog"}], "ui")


func _show_title() -> void:
	GameState.at_title = true
	GameState.dialogue_open = true
	if hud_layer:
		hud_layer.visible = false
	if dialog_layer:
		dialog_layer.visible = false
	if title_layer:
		title_layer.visible = true
	if title_buttons:
		title_buttons.visible = true
	if title_help:
		title_help.visible = false
	if touch_ui and touch_ui.has_method("disable"):
		touch_ui.disable()


func _start_from_title() -> void:
	Sfx.play("ui", -8.0)
	GameState.at_title = false
	if title_layer:
		title_layer.visible = false
	if hud_layer:
		hud_layer.visible = true
	_begin_year()
	if touch_ui:
		touch_ui.call_deferred("enable_for_game")


func _toggle_title_help() -> void:
	Sfx.play("ui", -12.0)
	if title_help == null:
		return
	title_help.visible = not title_help.visible
	if title_buttons:
		title_buttons.visible = not title_help.visible


func _build_title() -> void:
	title_layer = CanvasLayer.new()
	title_layer.layer = 90
	title_layer.visible = false
	add_child(title_layer)
	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.05, 0.07, 0.97)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.size = Vector2(1280, 720)
	title_layer.add_child(dim)
	var accent := ColorRect.new()
	accent.color = Color(0.75, 0.45, 0.18, 0.9)
	accent.size = Vector2(1280, 8)
	title_layer.add_child(accent)
	var title := Label.new()
	title.text = "MEMORIA DE FUEGO"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position = Vector2(80, 120)
	title.size = Vector2(1120, 70)
	title.add_theme_font_size_override("font_size", 48)
	title.add_theme_color_override("font_color", Color(0.95, 0.82, 0.4))
	title_layer.add_child(title)
	var sub := Label.new()
	sub.text = "El Salvador, 1979–1992\nUna civil, un cuaderno, y lo que se puede recordar."
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.position = Vector2(180, 200)
	sub.size = Vector2(920, 80)
	sub.add_theme_font_size_override("font_size", 18)
	sub.add_theme_color_override("font_color", Color(0.82, 0.8, 0.74))
	title_layer.add_child(sub)
	title_buttons = VBoxContainer.new()
	title_buttons.position = Vector2(440, 330)
	title_buttons.size = Vector2(400, 220)
	title_buttons.add_theme_constant_override("separation", 16)
	title_layer.add_child(title_buttons)
	var play := Button.new()
	play.text = "Iniciar juego"
	play.custom_minimum_size = Vector2(400, 48)
	play.pressed.connect(_start_from_title)
	title_buttons.add_child(play)
	var help := Button.new()
	help.text = "Ver controles"
	help.custom_minimum_size = Vector2(400, 48)
	help.pressed.connect(_toggle_title_help)
	title_buttons.add_child(help)
	title_help = Panel.new()
	title_help.visible = false
	title_help.position = Vector2(340, 300)
	title_help.size = Vector2(600, 340)
	title_layer.add_child(title_help)
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.08, 0.1, 0.98)
	bg.size = Vector2(600, 340)
	title_help.add_child(bg)
	var body := RichTextLabel.new()
	body.bbcode_enabled = true
	body.position = Vector2(28, 24)
	body.size = Vector2(544, 250)
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.text = "[b]Controles[/b]\n\n[b]Celular[/b]\nTocá y arrastrá en el mapa para caminar.\nHablar: tocá a una persona o el botón Hablar.\nNotas: cuaderno. Cerrar notas para volver.\nDisparar solo si hay arma.\nPoné el teléfono en horizontal.\n\n[b]PC[/b]\nWASD moverse · Shift correr · E hablar · N cuaderno · clic disparar\n\nMunición escasa. Huir cuenta. No dispares a civiles."
	title_help.add_child(body)
	var close := Button.new()
	close.text = "Cerrar"
	close.position = Vector2(200, 280)
	close.size = Vector2(200, 36)
	close.pressed.connect(_toggle_title_help)
	title_help.add_child(close)


func _build_touch() -> void:
	var scr: GDScript = load("res://scripts/touch_controls.gd")
	touch_ui = scr.new()
	add_child(touch_ui)


func _clear_quiz() -> void:
	var box := _quiz_box()
	if box == null:
		return
	for c in box.get_children():
		c.queue_free()


func _show_quiz() -> void:
	_clear_quiz()
	var box := _quiz_box()
	if box == null:
		return
	var quiz: Array = _ch().get("quiz", [])
	if quiz_index >= quiz.size():
		var done := Label.new()
		done.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		done.add_theme_font_size_override("font_size", 22)
		if quiz_correct < quiz.size():
			done.text = "Aprendizaje incompleto: %d / %d. Tenés que responder bien todas las preguntas para pasar de año." % [quiz_correct, quiz.size()]
			box.add_child(done)
			var again := Button.new()
			again.text = "Reintentar preguntas"
			_style_quiz_btn(again)
			again.pressed.connect(_retry_quiz)
			box.add_child(again)
		else:
			done.text = "Aprendizaje de este año: %d / %d. Podés seguir." % [quiz_correct, quiz.size()]
			box.add_child(done)
			var b := Button.new()
			if GameState.chapter >= Campaign.count() - 1:
				b.text = "Volver al menú de inicio"
				b.pressed.connect(_to_menu)
			else:
				b.text = "Siguiente año →"
				b.pressed.connect(_advance)
			_style_quiz_btn(b)
			box.add_child(b)
		return
	var item: Dictionary = quiz[quiz_index]
	var q := Label.new()
	q.text = str(item.q)
	q.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	q.add_theme_font_size_override("font_size", 24)
	q.add_theme_color_override("font_color", Color(0.98, 0.9, 0.7))
	box.add_child(q)
	var opts: Array = item.opts
	for i in opts.size():
		var b := Button.new()
		b.text = str(opts[i])
		_style_quiz_btn(b)
		b.pressed.connect(_answer.bind(i))
		box.add_child(b)


func _retry_quiz() -> void:
	Sfx.play("ui", -10.0)
	quiz_index = 0
	quiz_correct = 0
	_show_quiz()


func _answer(i: int) -> void:
	var quiz: Array = _ch().get("quiz", [])
	if i == int(quiz[quiz_index].ok):
		quiz_correct += 1
		Sfx.play("bien", -10.0)
	else:
		Sfx.play("mal", -8.0)
	quiz_index += 1
	_show_quiz()


func _advance() -> void:
	Sfx.play("bien", -8.0)
	GameState.next_chapter()
	get_tree().reload_current_scene()
