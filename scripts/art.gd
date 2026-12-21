class_name Art
extends Object

static var _chroma: ShaderMaterial


static func chroma_mat() -> ShaderMaterial:
	if _chroma == null:
		_chroma = ShaderMaterial.new()
		_chroma.shader = load("res://assets/chroma.gdshader")
	return _chroma


static func make_frames(path: String, count: int = 4) -> SpriteFrames:
	var sheet: Texture2D = load(path)
	var frames := SpriteFrames.new()
	if sheet == null:
		push_error("No hay textura: " + path)
		return frames
	var w := sheet.get_width()
	var h := sheet.get_height()
	var wide := w > int(h * 1.4)
	var n := count if wide else 1
	var fw := w / n
	var textures: Array[Texture2D] = []
	for i in n:
		var atlas := AtlasTexture.new()
		atlas.atlas = sheet
		atlas.filter_clip = true
		atlas.region = Rect2(i * fw, 0, fw, h)
		textures.append(atlas)
	frames.add_animation("idle")
	frames.add_frame("idle", textures[0])
	frames.set_animation_loop("idle", true)
	frames.set_animation_speed("idle", 1.0)
	frames.add_animation("walk")
	for t in textures:
		frames.add_frame("walk", t)
	frames.set_animation_loop("walk", true)
	frames.set_animation_speed("walk", 7.0)
	return frames


static func animated(path: String, height: float) -> AnimatedSprite2D:
	var a := AnimatedSprite2D.new()
	a.name = "Visual"
	a.sprite_frames = make_frames(path)
	a.material = chroma_mat()
	a.centered = true
	a.play("idle")
	var tex := a.sprite_frames.get_frame_texture("idle", 0)
	if tex:
		var s := height / float(tex.get_height())
		a.scale = Vector2(s, s)
		a.offset = Vector2(0, -float(tex.get_height()) * 0.5)
	return a
