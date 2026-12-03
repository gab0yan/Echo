class_name PostFX
extends CanvasLayer

var _mat: ShaderMaterial
var _rect: ColorRect
var _glitch := 0.0
var _hurt := 0.0


func _ready() -> void:
	layer = 4
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rect = ColorRect.new()
	_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mat = Props.shader_mat("res://shaders/post.gdshader")
	_rect.material = _mat
	add_child(_rect)
	_sync()
	Game.settings_changed.connect(_sync)


func _sync() -> void:
	# the full-screen pass costs a screen copy, so Low quality (phones) skips it
	visible = Game.high_quality()


func set_vignette(v: float) -> void:
	_mat.set_shader_parameter("vignette", v)


func glitch(amount := 1.0) -> void:
	_glitch = maxf(_glitch, amount)


func hurt(amount := 1.0) -> void:
	_hurt = maxf(_hurt, amount)


func _process(delta: float) -> void:
	if _glitch > 0.0 or _hurt > 0.0:
		_glitch = maxf(0.0, _glitch - delta * 2.2)
		_hurt = maxf(0.0, _hurt - delta * 1.6)
	_mat.set_shader_parameter("glitch", _glitch * _glitch)
	_mat.set_shader_parameter("hurt", _hurt)
