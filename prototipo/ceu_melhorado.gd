class_name CeuMelhorado
extends Ceu
## O céu do jogo com nuvens e pôr do sol mais forte.
## A lua continua sem sombra: ligada, ela deixou cada imagem da noite cerca de 30% mais demorada.

const POR := Color("ff8a4a")

var _mat := ShaderMaterial.new()


func _init() -> void:
	super()
	_mat.shader = preload("res://prototipo/ceu_melhorado.gdshader")
	var n := FastNoiseLite.new()
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.seed = 11
	n.frequency = 0.012
	n.fractal_octaves = 3
	var t := NoiseTexture2D.new()
	t.width = 256
	t.height = 256
	t.seamless = true
	t.noise = n
	_mat.set_shader_parameter("ruido", t)
	_amb.sky.sky_material = _mat


func atualizar(hora: float) -> void:
	super(hora)
	var ang := (hora - 6.0) / 12.0 * PI
	var noite := escuro(hora)
	var ouro := clampf(1.0 - absf(sin(ang)) * 3.0, 0.0, 1.0) * (1.0 - noite * 0.6)
	var h := _ceu.sky_horizon_color.lerp(POR, ouro * 0.45)
	_amb.fog_light_color = h
	_mat.set_shader_parameter("topo", _ceu.sky_top_color)
	_mat.set_shader_parameter("horizonte", h)
	_mat.set_shader_parameter("nuvem", Color("ffffff").lerp(Color("ffc79a"), ouro).lerp(Color("3d5579"), noite))
	_mat.set_shader_parameter("nuvem_sombra", Color("d3e4ee").lerp(Color("c58a8f"), ouro).lerp(Color("22375a"), noite))
	_mat.set_shader_parameter("cor_sol", _sol.light_color)
	_mat.set_shader_parameter("dir_sol", Vector3(cos(ang), sin(ang), 0.45).normalized())
	_mat.set_shader_parameter("brilho", ouro)
	_mat.set_shader_parameter("forca", lerpf(0.95, 0.5, noite))
	_mat.set_shader_parameter("vento", Vector2(hora / 24.0, 0.0))      # sai da hora: todos veem as mesmas nuvens, e à meia-noite elas não pulam
