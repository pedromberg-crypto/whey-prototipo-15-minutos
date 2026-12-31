class_name Rodagem
extends Node3D
## O que faz um veículo parecer de verdade, igual para a caminhonete e para os caminhões: o corpo na suspensão,
## as rodas que giram e viram, a poeira e as luzes de freio e de ré. Quem diz onde ele está é o Trajeto.

const POEIRA_VEL := 3.0       # m/s em que a poeira começa

var molas := Molas.new()
var _frente: Array[Node3D] = []
var _tras: Array[Node3D] = []
var _base := {}               # giro de fábrica de cada roda
var _raio := 0.35
var _eixos := 2.8
var _metros := 0.0
var _poeira: CPUParticles3D
var _freio: Array[Node3D] = []
var _re: Array[Node3D] = []

static var _malhas := {}


## corpo: o que balança. fundo: canto traseiro direito, onde vão as luzes.
static func por(carro: Node3D, corpo: Array, frente: Array, tras: Array, raio: float, eixos: float, fundo: Vector3) -> Rodagem:
	var r := Rodagem.new()
	carro.add_child(r)
	r.add_child(r.molas)
	for n: Node3D in corpo:
		r.molas.receber(n)
	r._frente.assign(frente)
	r._tras.assign(tras)
	for n: Node3D in frente + tras:
		r._base[n] = n.rotation.y
	r._raio = raio
	r._eixos = eixos
	for l: float in [-1.0, 1.0]:
		r._freio.append(r._luz(Vector3(fundo.x * l, fundo.y, fundo.z), Vector3(0.2, 0.12, 0.05), Color("ff3a24")))
		r._re.append(r._luz(Vector3((fundo.x - 0.24) * l, fundo.y, fundo.z), Vector3(0.12, 0.12, 0.05), Color("fff6da")))
	r._por_poeira(Vector3(fundo.x, 0.12, tras[-1].position.z if tras[-1].get_parent() == carro else fundo.z - 0.8))
	return r


func _luz(onde: Vector3, tam: Vector3, cor: Color) -> Node3D:
	if not _malhas.has(cor):
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = cor
		var b := BoxMesh.new()
		b.size = tam
		b.material = m
		_malhas[cor] = b
	var n := MeshInstance3D.new()
	n.mesh = _malhas[cor]
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.position = onde
	n.visible = false
	add_child(n)
	molas.receber(n)
	return n


func _por_poeira(onde: Vector3) -> void:
	if not _malhas.has("poeira"):
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
		var b := SphereMesh.new()
		b.radius = 0.5
		b.height = 1.0
		b.radial_segments = 7
		b.rings = 3
		b.material = m
		_malhas.poeira = b
	_poeira = CPUParticles3D.new()
	_poeira.mesh = _malhas.poeira
	_poeira.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_poeira.position = Vector3(0, onde.y, onde.z)
	_poeira.emitting = false
	_poeira.amount = 20
	_poeira.lifetime = 0.9
	_poeira.randomness = 0.5
	_poeira.local_coords = false
	_poeira.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_poeira.emission_box_extents = Vector3(onde.x, 0.05, 0.2)
	_poeira.direction = Vector3.UP
	_poeira.spread = 50.0
	_poeira.gravity = Vector3(0, 0.3, 0)
	_poeira.initial_velocity_min = 0.4
	_poeira.initial_velocity_max = 1.1
	_poeira.scale_amount_min = 0.5
	_poeira.scale_amount_max = 1.0
	var c := Curve.new()
	c.add_point(Vector2(0, 0.3))
	c.add_point(Vector2(1, 1))
	_poeira.scale_amount_curve = c
	var g := Gradient.new()
	g.set_color(0, Color(0.72, 0.55, 0.38, 0.5))
	g.set_color(1, Color(0.80, 0.68, 0.52, 0.0))
	_poeira.color_ramp = g
	add_child(_poeira)


## Parado na vaga: a mola assenta, as rodas endireitam e as luzes apagam.
func parar(dt: float, carga: float) -> void:
	_metros = 0.0
	molas.passo(dt, 0.0, 0.0, carga)
	_virar(dt, 0.0)
	_sinais(0.0, 0.0, 1)


## Andando. e vem de Trajeto.em().
func andar(dt: float, e: Dictionary, carga: float) -> void:
	molas.passo(dt, e.acelera, e.lado, carga, e.metros, e.vel)
	var andou := maxf(0.0, e.metros - _metros)      # no começo da volta a conta recomeça
	_metros = e.metros
	for n in _frente + _tras:
		n.rotation.x = fposmod(n.rotation.x - andou / _raio * e.sentido, TAU)
	_virar(dt, atan(_eixos * e.curvo))
	_sinais(e.vel, e.acelera * e.sentido, e.sentido)


func _virar(dt: float, quanto: float) -> void:
	for n in _frente:
		n.rotation.y = move_toward(n.rotation.y, _base[n] + quanto, dt * 2.5)


func _sinais(vel: float, ganha: float, sentido: int) -> void:
	_poeira.emitting = vel > POEIRA_VEL
	for n in _freio:
		n.visible = ganha < -1.0
	for n in _re:
		n.visible = sentido < 0
