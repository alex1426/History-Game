extends CharacterBody2D

@export var npc_id := "rosa"
@export var label_text := "Doña Rosa"
@export var wander := true
@export var wander_speed := 55.0

signal requested(id: String)

var home := Vector2.ZERO
var goal := Vector2.ZERO
var wait := 0.0
var radius := 90.0

func _ready() -> void:
	add_to_group("npc")
	if npc_id != "sargento":
		add_to_group("npc_person")
	if has_node("Label"):
		$Label.text = label_text
	home = global_position
	goal = home
	wait = randf_range(0.4, 1.8)


func setup_home(p: Vector2, r: float) -> void:
	home = p
	radius = r
	global_position = p
	goal = p


func interact() -> void:
	requested.emit(npc_id)


func _physics_process(delta: float) -> void:
	if not wander or GameState.dialogue_open or GameState.notebook_open or GameState.ended:
		velocity = Vector2.ZERO
		move_and_slide()
		_anim(false)
		return
	wait -= delta
	var to_goal := goal - global_position
	if wait > 0.0:
		velocity = Vector2.ZERO
		move_and_slide()
		_anim(false)
		return
	if to_goal.length() < 10.0:
		wait = randf_range(1.2, 3.5)
		var ang := randf() * TAU
		goal = home + Vector2(cos(ang), sin(ang)) * randf_range(20.0, radius)
		velocity = Vector2.ZERO
		move_and_slide()
		_anim(false)
		return
	velocity = to_goal.normalized() * wander_speed
	move_and_slide()
	_anim(true)
	if absf(velocity.x) > 4.0 and has_node("Visual"):
		$Visual.flip_h = velocity.x < 0.0


func _anim(moving: bool) -> void:
	if not has_node("Visual"):
		return
	var v: AnimatedSprite2D = $Visual
	if moving:
		if v.animation != "walk":
			v.play("walk")
	elif v.animation != "idle":
		v.play("idle")
