extends Area2D

var bob := 0.0
var base_scale := 1.0
var spr: Sprite2D

func setup(tex_path: String, height: float) -> void:
	bob = randf() * TAU
	spr = Sprite2D.new()
	spr.name = "Visual"
	spr.texture = load(tex_path)
	spr.material = Art.chroma_mat()
	spr.centered = true
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if spr.texture:
		base_scale = height / float(spr.texture.get_height())
		spr.scale = Vector2(base_scale, base_scale)
		spr.offset = Vector2(0, -float(spr.texture.get_height()) * 0.5)
	add_child(spr)


func _process(delta: float) -> void:
	if spr == null:
		return
	bob += delta
	spr.position.y = sin(bob * 2.4) * 8.0
	spr.rotation = sin(bob * 1.7) * 0.14
	var pulse := 1.0 + sin(bob * 3.0) * 0.07
	spr.scale = Vector2(base_scale * pulse, base_scale * pulse)
