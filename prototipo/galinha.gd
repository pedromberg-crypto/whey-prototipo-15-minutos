class_name Galinha
extends Node3D
## Anda perto do galinheiro, para e bica o chão. É só enfeite: quem conta os ovos é a Etapa2.

const VEL := 0.7
const PERTO := 2.0

var casa := Vector3.ZERO
var _vai := Vector3.ZERO
var _para := 0.0
var _t := randf() * 9.0
var _m: Node3D


func _ready() -> void:
	_m = Fazenda3D.por(self, "inicio/galinha")
	position = casa
	_vai = casa


func mudar(para: Vector3) -> void:
	casa = para
	position = para
	_vai = para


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
			_vai = casa + Vector3(randf_range(-PERTO, PERTO), 0, randf_range(-PERTO, PERTO))
		return
	position = position.move_toward(_vai, VEL * dt)
	rotation.y = lerp_angle(rotation.y, atan2(-d.x, -d.z), minf(1.0, dt * 8.0))
	cabeca.rotation.x = sin(_t * 12.0) * 0.12
	_m.get_node("pe_e").rotation.x = sin(_t * 12.0) * 0.6
	_m.get_node("pe_d").rotation.x = -sin(_t * 12.0) * 0.6
