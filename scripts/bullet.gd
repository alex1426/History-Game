extends Area2D

var dir := Vector2.RIGHT
var speed := 520.0
var from_player := true
var life := 1.2

func _ready() -> void:
	body_entered.connect(_on_body)
	area_entered.connect(_on_area)


func _process(delta: float) -> void:
	position += dir * speed * delta
	life -= delta
	if life <= 0.0:
		queue_free()


func _on_body(body: Node) -> void:
	if from_player and body.is_in_group("player"):
		return
	if not from_player and body.is_in_group("enemy"):
		return
	if from_player and body.is_in_group("npc_person"):
		GameState.killed_civilian = true
		GameState.end_game("civil")
		queue_free()
		return
	if from_player and body.is_in_group("enemy"):
		if body.has_method("take_hit"):
			body.take_hit()
		queue_free()
		return
	if not from_player and body.is_in_group("player"):
		GameState.hurt()
		queue_free()
		return
	if body is StaticBody2D:
		queue_free()


func _on_area(area: Node) -> void:
	if from_player and area.is_in_group("enemy"):
		if area.get_parent().has_method("take_hit"):
			area.get_parent().take_hit()
		queue_free()
