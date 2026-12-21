extends CharacterBody2D

enum Mode { PATROL, CHASE, RETREAT, DOWN }

var mode := Mode.PATROL
var patrol_a := Vector2.ZERO
var patrol_b := Vector2.ZERO
var toward_b := true
var alert := 0.0
var shoot_cd := 0.0
var player: Node2D
var world: Node
var npc_id := "sargento"
var label_text := "Sargento"
var hp := 3
var hp_max := 3
var bar_fill: ColorRect
var bar_root: Node2D

func _ready() -> void:
	add_to_group("enemy")
	add_to_group("npc")
	add_to_group("sargento_body")
	_make_hurtbox()
	_make_hp_bar()


func setup(p: Node2D, w: Node, a: Vector2, b: Vector2) -> void:
	player = p
	world = w
	patrol_a = a
	patrol_b = b
	global_position = a


func _make_hurtbox() -> void:
	var hurt := Area2D.new()
	hurt.name = "Hurt"
	hurt.add_to_group("enemy")
	hurt.collision_layer = 16
	hurt.collision_mask = 8
	var col := CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = Vector2(36, 56)
	col.shape = sh
	col.position = Vector2(0, -22)
	hurt.add_child(col)
	add_child(hurt)


func _make_hp_bar() -> void:
	bar_root = Node2D.new()
	bar_root.name = "HpBar"
	bar_root.position = Vector2(-22, -78)
	bar_root.z_index = 8
	var bg := ColorRect.new()
	bg.size = Vector2(44, 7)
	bg.color = Color(0.08, 0.08, 0.08, 0.9)
	bar_root.add_child(bg)
	bar_fill = ColorRect.new()
	bar_fill.position = Vector2(1, 1)
	bar_fill.size = Vector2(42, 5)
	bar_fill.color = Color(0.75, 0.28, 0.22)
	bar_root.add_child(bar_fill)
	add_child(bar_root)
	_refresh_bar()


func _refresh_bar() -> void:
	if bar_fill == null:
		return
	var r := clampf(float(hp) / float(hp_max), 0.0, 1.0)
	bar_fill.size.x = 42.0 * r
	if r > 0.66:
		bar_fill.color = Color(0.75, 0.28, 0.22)
	elif r > 0.33:
		bar_fill.color = Color(0.85, 0.55, 0.18)
	else:
		bar_fill.color = Color(0.55, 0.12, 0.1)
	if bar_root:
		bar_root.visible = mode != Mode.DOWN


func _physics_process(delta: float) -> void:
	if GameState.ended or GameState.dialogue_open:
		velocity = Vector2.ZERO
		move_and_slide()
		_anim(false)
		return
	if mode == Mode.DOWN:
		velocity = Vector2.ZERO
		move_and_slide()
		_anim(false)
		return
	shoot_cd = max(0.0, shoot_cd - delta)
	if player == null:
		return
	var to_player := player.global_position - global_position
	var dist := to_player.length()
	var sees := dist < 260.0 and not player_in_safe()
	if sees and mode == Mode.PATROL:
		alert += delta
		if alert > 0.7:
			mode = Mode.CHASE
	elif not sees:
		alert = max(0.0, alert - delta * 0.5)
	match mode:
		Mode.PATROL:
			_patrol(delta)
		Mode.CHASE:
			_chase(to_player, dist, delta)
		Mode.RETREAT:
			_retreat(delta)
	_anim(velocity.length() > 8.0)
	_face()


func player_in_safe() -> bool:
	if world and world.has_method("player_is_inside"):
		return world.player_is_inside()
	return false


func _patrol(_delta: float) -> void:
	var target := patrol_b if toward_b else patrol_a
	var d := target - global_position
	if d.length() < 8.0:
		toward_b = not toward_b
	velocity = d.normalized() * 78.0
	move_and_slide()


func _chase(to_player: Vector2, dist: float, _delta: float) -> void:
	if player_in_safe():
		mode = Mode.PATROL
		GameState.fled = true
		return
	if dist > 420.0:
		mode = Mode.PATROL
		return
	velocity = to_player.normalized() * 125.0
	move_and_slide()
	if dist < 240.0 and shoot_cd <= 0.0:
		shoot_cd = 1.35
		Sfx.play("disparo", -10.0, randf_range(0.85, 0.95))
		if world and world.has_method("spawn_bullet"):
			world.spawn_bullet(global_position + Vector2(0, -20), to_player.normalized(), false)


func _retreat(_delta: float) -> void:
	var away := (global_position - player.global_position).normalized()
	velocity = away * 95.0
	move_and_slide()


func _face() -> void:
	if absf(velocity.x) > 4.0 and has_node("Visual"):
		$Visual.flip_h = velocity.x < 0.0


func _anim(moving: bool) -> void:
	if not has_node("Visual"):
		return
	var v: AnimatedSprite2D = $Visual
	if mode == Mode.DOWN:
		v.modulate = Color(0.45, 0.4, 0.38)
		v.rotation = 1.2
		return
	if moving:
		if v.animation != "walk":
			v.play("walk")
	elif v.animation != "idle":
		v.play("idle")


func take_hit() -> void:
	if mode == Mode.DOWN:
		return
	hp -= 1
	_refresh_bar()
	mode = Mode.CHASE
	if has_node("Visual"):
		$Visual.modulate = Color(1.4, 0.5, 0.4)
		var t := get_tree().create_timer(0.12)
		t.timeout.connect(func():
			if mode != Mode.DOWN and has_node("Visual"):
				$Visual.modulate = Color.WHITE
		)
	Sfx.play("golpe", -8.0)
	if hp <= 0:
		_die()


func _die() -> void:
	mode = Mode.DOWN
	hp = 0
	velocity = Vector2.ZERO
	GameState.unlock("reten")
	GameState.set_flag("help_or_reten")
	_refresh_bar()
	if has_node("Visual"):
		var v: AnimatedSprite2D = $Visual
		v.pause()
		v.stop()
		v.modulate = Color(0.5, 0.45, 0.42)
		v.rotation = 1.55
		v.position = Vector2(8, 10)
	if has_node("Hurt"):
		$Hurt.monitoring = false
		$Hurt.monitorable = false
		$Hurt.queue_free()
	collision_layer = 0
	collision_mask = 0
	if world and world.has_method("spawn_ammo_drop"):
		world.spawn_ammo_drop(global_position + Vector2(18, 8))
	set_physics_process(false)
	set_process(false)
