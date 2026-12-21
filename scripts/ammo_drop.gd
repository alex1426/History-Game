extends Area2D

var amount := 3
var bob := 0.0
var spr: Label

func _ready() -> void:
	body_entered.connect(_grab)
	monitoring = true
	collision_layer = 0
	collision_mask = 2
	var col := CollisionShape2D.new()
	var sh := CircleShape2D.new()
	sh.radius = 28
	col.shape = sh
	add_child(col)
	spr = Label.new()
	spr.text = "MUNICIÓN +%d" % amount
	spr.position = Vector2(-48, -28)
	spr.add_theme_font_size_override("font_size", 13)
	spr.add_theme_color_override("font_color", Color(0.95, 0.82, 0.35))
	spr.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	add_child(spr)
	var box := ColorRect.new()
	box.size = Vector2(18, 12)
	box.position = Vector2(-9, -8)
	box.color = Color(0.45, 0.38, 0.18)
	add_child(box)


func _process(delta: float) -> void:
	bob += delta * 3.0
	if spr:
		spr.position.y = -28 + sin(bob) * 4.0


func _grab(body: Node) -> void:
	if not body.is_in_group("player"):
		return
	GameState.add_ammo(amount)
	Sfx.play("pickup", -8.0)
	queue_free()
