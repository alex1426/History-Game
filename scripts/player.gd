extends CharacterBody2D

const WALK := 150.0
const RUN := 230.0

@onready var visual: AnimatedSprite2D = $Visual
var _flash := 0.0
var weapon: Node2D
var gun: Sprite2D
var muzzle: Marker2D
var muzzle_flash: Polygon2D

func _ready() -> void:
	if GameState.current().get("combat", false):
		_make_weapon()


func _make_weapon() -> void:
	weapon = Node2D.new()
	weapon.name = "Weapon"
	weapon.position = Vector2(6, -18)
	weapon.z_index = 4
	gun = Sprite2D.new()
	gun.texture = load("res://assets/prop_pistol.jpg")
	gun.material = Art.chroma_mat()
	gun.centered = true
	if gun.texture:
		var s := 42.0 / float(gun.texture.get_height())
		gun.scale = Vector2(s, s)
	gun.position = Vector2(18, 0)
	weapon.add_child(gun)
	muzzle = Marker2D.new()
	muzzle.name = "Muzzle"
	muzzle.position = Vector2(36, -2)
	weapon.add_child(muzzle)
	muzzle_flash = Polygon2D.new()
	muzzle_flash.color = Color(1.0, 0.85, 0.35, 0.9)
	muzzle_flash.polygon = PackedVector2Array([
		Vector2(0, -5), Vector2(18, 0), Vector2(0, 5)
	])
	muzzle_flash.position = Vector2(34, 0)
	muzzle_flash.visible = false
	weapon.add_child(muzzle_flash)
	add_child(weapon)


func muzzle_global() -> Vector2:
	if muzzle:
		return muzzle.global_position
	return global_position


func aim_dir() -> Vector2:
	if GameState.touch_move.length() > 0.2:
		return GameState.touch_move.normalized()
	var d := get_global_mouse_position() - global_position
	if d.length() < 0.1:
		return Vector2.RIGHT
	return d.normalized()


func _physics_process(delta: float) -> void:
	if GameState.notebook_open or GameState.ended or GameState.dialogue_open:
		velocity = Vector2.ZERO
		move_and_slide()
		_play_idle()
		return
	var input := Vector2(
		Input.get_axis("move_left", "move_right"),
		Input.get_axis("move_up", "move_down")
	)
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		input.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		input.x += 1.0
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		input.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		input.y += 1.0
	input += GameState.touch_move
	if input.length() > 1.0:
		input = input.normalized()
	var running := Input.is_action_pressed("sprint") or GameState.touch_sprint
	var speed := RUN if running else WALK
	velocity = input * speed
	move_and_slide()
	var combat: bool = GameState.current().get("combat", false)
	if combat:
		var dir := aim_dir()
		visual.flip_h = dir.x < 0.0
		if weapon:
			weapon.visible = true
			weapon.rotation = dir.angle()
			weapon.scale.y = -1.0 if dir.x < 0.0 else 1.0
	else:
		if absf(velocity.x) > 8.0:
			visual.flip_h = velocity.x < 0.0
		if weapon:
			weapon.visible = false
	if velocity.length() > 12.0:
		if visual.animation != "walk":
			visual.play("walk")
		visual.speed_scale = 1.35 if running else 1.0
		Sfx.step(true)
	else:
		_play_idle()
	if _flash > 0.0:
		_flash -= delta
		visual.modulate = Color(1.4, 1.2, 0.7)
		if muzzle_flash:
			muzzle_flash.visible = _flash > 0.08
	else:
		visual.modulate = Color.WHITE
		if muzzle_flash:
			muzzle_flash.visible = false


func _play_idle() -> void:
	if visual.animation != "idle":
		visual.play("idle")
	visual.speed_scale = 1.0


func flash() -> void:
	_flash = 0.16
