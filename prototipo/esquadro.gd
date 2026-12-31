class_name Esquadro
extends Node3D
## O quadriculado do chão, para encaixar o que se constrói ou muda de lugar. Só aparece nessas horas e some em volta da mira.
## Cada quadro tem meio metro, que é o passo de tudo que se põe. A linha mais forte marca um metro.

const PASSO := 0.5
const LADO := 26.0

var _grade: MeshInstance3D
var _base: MeshInstance3D
var _forca := 0.0
var _quer := false
var noite := 0.0              # 0 de dia, 1 com a noite fechada


func _init() -> void:
	_grade = _plano(Vector2(LADO, LADO), 0.07)
	_base = _plano(Vector2.ONE, 0.09)
	_base.material_override = ShaderMaterial.new()
	_base.material_override.shader = preload("res://prototipo/base.gdshader")
	_grade.material_override = ShaderMaterial.new()
	_grade.material_override.shader = preload("res://prototipo/esquadro.gdshader")
	_grade.visible = false
	_base.visible = false


func _plano(tam: Vector2, y: float) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var p := PlaneMesh.new()
	p.size = tam
	m.mesh = p
	m.position.y = y
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	return m


static func encaixar(p: Vector3) -> Vector3:
	return Vector3(snappedf(p.x, PASSO), p.y, snappedf(p.z, PASSO))


## Mostra o quadriculado em volta deste ponto. origem: um ponto por onde as linhas passam.
func em(p: Vector3, origem := Vector3.ZERO) -> void:
	_quer = true
	_grade.position = Vector3(p.x, 0.07, p.z)
	_grade.material_override.set_shader_parameter("meio", Vector2(p.x, p.z))
	_grade.material_override.set_shader_parameter("origem", Vector2(origem.x, origem.z))


## A base no tamanho do que está na mão: verde cabe, vermelha não.
func base(meio: Vector3, tam: Vector2, giro: float, cabe: bool) -> void:
	_base.visible = true
	_base.position = Vector3(meio.x, 0.09, meio.z)
	_base.rotation.y = giro
	(_base.mesh as PlaneMesh).size = tam
	_base.material_override.set_shader_parameter("tam", tam)
	_base.material_override.set_shader_parameter("cor", Color(0.35, 0.95, 0.4) if cabe else Color(1.0, 0.28, 0.2))


func sem_base() -> void:
	_base.visible = false


func _process(dt: float) -> void:
	_forca = move_toward(_forca, 1.0 if _quer else 0.0, dt * 5.0)
	_quer = false      # quem quer o quadriculado pede de novo a cada imagem
	_grade.visible = _forca > 0.0
	_grade.material_override.set_shader_parameter("forca", _forca)
	_grade.material_override.set_shader_parameter("noite", noite)
