extends Node

var _pool: Array[AudioStreamPlayer] = []
var _i := 0
var amb: AudioStreamPlayer
var _step_cd := 0.0

func _ready() -> void:
	for _k in 10:
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		_pool.append(p)
	amb = AudioStreamPlayer.new()
	amb.bus = "Master"
	amb.volume_db = -22.0
	add_child(amb)
	var st := load("res://assets/sfx/ambiente.wav")
	if st is AudioStreamWAV:
		(st as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
	amb.stream = st
	amb.play()


func _process(delta: float) -> void:
	_step_cd = maxf(0.0, _step_cd - delta)


func play(id: String, vol_db: float = -8.0, pitch: float = 1.0) -> void:
	var path := "res://assets/sfx/%s.wav" % id
	if not ResourceLoader.exists(path):
		return
	var p: AudioStreamPlayer = _pool[_i]
	_i = (_i + 1) % _pool.size()
	p.stream = load(path)
	p.volume_db = vol_db
	p.pitch_scale = pitch
	p.play()


func step(moving: bool) -> void:
	if not moving or _step_cd > 0.0:
		return
	_step_cd = 0.38
	play("paso", -16.0, randf_range(0.92, 1.08))
