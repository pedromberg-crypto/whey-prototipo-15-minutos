class_name Galinha
extends Node3D
## Anda dentro do cercado, para e bica o chão. É só enfeite: quem conta os ovos é a Etapa2.
## O cercado é filho do galinheiro: quando ele muda de lugar, a cerca e as galinhas vão junto.

const VEL := 0.7
const CERCADO := Rect2(-3.0, -4.45, 2.55, 3.1)      # x e z a partir do meio do galinheiro, em metros. É o tamanho de inicio/cercado
const FOLGA := 0.38           # da galinha até a cerca
const CABEM := 8
const CAMADA := 64           # onde nenhuma linha nem construção entra. O jogador passa

var _vai := Vector3.ZERO
var _para := randf() * 3.0
var _t := randf() * 9.0
var _m: Node3D


## A cerca com as galinhas, na frente da porta. Chamar de novo só põe mais galinhas.
static func soltar(galinheiro: Node3D, n: int) -> void:
	var c: Node3D = galinheiro.get_node_or_null("cercado")
	if not c:
		c = Fazenda3D.por(galinheiro, "inicio/cercado")
		c.name = "cercado"
		var chao := StaticBody3D.new()
		chao.name = "barrado"
		chao.collision_layer = CAMADA
		chao.collision_mask = 0
		Malhas.colisao(chao, Vector3(CERCADO.size.x + 0.1, 1.4, CERCADO.size.y + 0.1), meio() + Vector3(0, 0.7, 0))
		c.add_child(chao)
	for i in n:
		if c.get_children().filter(func(f: Node) -> bool: return f is Galinha).size() < CABEM:
			c.add_child(Galinha.new())


## O meio da cerca, a partir do galinheiro.
static func meio() -> Vector3:
	var m := CERCADO.get_center()
	return Vector3(m.x, 0, m.y)


## O chão bloqueado da cerca deste galinheiro.
static func chao(galinheiro: Node3D) -> StaticBody3D:
	return galinheiro.get_node("cercado/barrado")


## O galinheiro trocou de nível: o cercado passa para o novo.
static func mudar(de: Node3D, para: Node3D) -> void:
	var c := de.get_node_or_null("cercado")
	if c:
		c.reparent(para, false)


static func _um_lugar() -> Vector3:
	var a := CERCADO.grow(-FOLGA)
	var p := Vector3.ZERO
	for i in 8:
		p = Vector3(randf_range(a.position.x, a.end.x), 0, randf_range(a.position.y, a.end.y))
		if p.z > CERCADO.position.y + 0.95:      # o cocho e o bebedouro ficam no fundo
			break
	return p


func _ready() -> void:
	_m = Fazenda3D.por(self, "inicio/galinha")
	position = _um_lugar()
	rotation.y = randf() * TAU
	_vai = position


func _process(dt: float) -> void:
	_t += dt
	var cabeca: Node3D = _m.get_node("cabeca")
	var d := _vai - position
	if d.length() < 0.05:
		_para -= dt
		cabeca.rotation.x = -maxf(0.0, sin(_t * 5.0)) * 1.1
		_m.get_node("pe_e").rotation.x = 0.0
		_m.get_node("pe_d").rotation.x = 0.0
		if _para <= 0.0:
			_para = randf_range(1.5, 5.0)
			_vai = _um_lugar()
		return
	position = position.move_toward(_vai, VEL * dt)
	rotation.y = lerp_angle(rotation.y, atan2(-d.x, -d.z), minf(1.0, dt * 8.0))
	cabeca.rotation.x = sin(_t * 12.0) * 0.12
	_m.get_node("pe_e").rotation.x = sin(_t * 12.0) * 0.6
	_m.get_node("pe_d").rotation.x = -sin(_t * 12.0) * 0.6
