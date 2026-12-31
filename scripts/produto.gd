class_name Produto
extends RigidBody3D
## Pote de whey, com física.

const LATERAL := 128      # a lateral das esteiras, que não puxa (peca.gd)
const BATE := 1 | 4 | 16 | LATERAL

var segurado := false
var espera := false       # parado na esteira, porque o caminhão está fora ou o da frente espera
var giro_esteira := -1   # sentido da última esteira, para saber quando fez uma curva
var queda := Vector3.ZERO   # para onde vai cair, se escorregar na curva
var pulo := Vector3.INF     # cercado de peças na curva: cai pulando até este ponto de chão livre
var caindo := false      # escorregou: nem esteira nem máquina o pegam até o jogador recolher


static func criar() -> Produto:
	var p := Produto.new()
	p.collision_layer = 4
	p.collision_mask = BATE
	p.can_sleep = true
	var c := CollisionShape3D.new()
	p.mass = 1.0
	var s := CylinderShape3D.new()
	s.radius = 0.17
	s.height = 0.42
	c.shape = s
	Fazenda3D.por(p, "mao/pote")
	p.add_child(c)
	return p


func nome() -> String:
	return "Pote de whey"
