class_name Formas
## As peças do protótipo. Os modelos ficam em modelos/fazenda/inicio (pedido em producao/3d). Corda, jato e paredes são feitos aqui.

const FERRO := Color("8d9698")
const ESCURO := Color("454b4d")
const TABUA := Color("9a6b3f")
const LEITE := Color("fbf7ea")
const PANELA := Vector3(-0.15, 0.88, 0)      # onde a panela fica no fogão


static func grupo(pai: Node3D, pos := Vector3.ZERO, giro := 0.0) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	n.rotation_degrees.y = giro
	pai.add_child(n)
	return n


static func parede(pai: Node3D, tam: Vector3, pos: Vector3) -> StaticBody3D:
	var c := StaticBody3D.new()
	c.collision_layer = 1
	Malhas.colisao(c, tam, pos)
	pai.add_child(c)
	return c


## Uma vara entre dois pontos: corda, tubo ou jato de leite.
static func vara(pai: Node3D, a: Vector3, b: Vector3, raio: float, cor: Color) -> MeshInstance3D:
	var m := Malhas.cilindro(pai, raio, 1.0, (a + b) / 2.0, cor)
	var y := (b - a)
	var x := y.normalized().cross(Vector3.FORWARD if absf(y.normalized().z) < 0.9 else Vector3.RIGHT).normalized()
	m.basis = Basis(x, y, x.cross(y).normalized())
	return m


static func corda(pai: Node3D, a: Vector3, b: Vector3, folga: float, cor := Color("d9bd85")) -> void:
	var antes := a
	for i in range(1, 9):
		var t := i / 8.0
		var p := a.lerp(b, t) - Vector3(0, sin(t * PI) * folga, 0)
		p.y = maxf(p.y, 0.04)
		vara(pai, antes, p, 0.022, cor)
		antes = p


## Estaca fincada no chão, com o nó da corda.
static func estaca(pai: Node3D, pos: Vector3) -> void:
	Fazenda3D.por(pai, "inicio/estaca", pos)


## Balde de lata. O nó "leite" sobe conforme enche.
static func balde(pai: Node3D, esc := 1.0) -> Node3D:
	var n := Fazenda3D.por(pai, "inicio/balde")
	n.scale = Vector3.ONE * esc
	return n


static func encher(b: Node3D, parte: float) -> void:
	var l: MeshInstance3D = b.get_node("leite")
	l.visible = parte > 0.01
	l.position.y = lerpf(0.03, 0.27, parte)
	l.scale = Vector3(lerpf(0.84, 1.05, parte), 1, lerpf(0.84, 1.05, parte))


## Carrinho de mão com três latões. Os nós tampa_0 a tampa_2 mudam de cor quando enchem.
static func carrinho(pai: Node3D) -> Node3D:
	return Fazenda3D.por(pai, "inicio/carrinho")


static func banquinho(pai: Node3D, pos: Vector3) -> Node3D:
	return Fazenda3D.por(pai, "inicio/banquinho", pos)


## Caixote aberto que leva os potes de whey.
static func caixote(pai: Node3D) -> Node3D:
	return Fazenda3D.por(pai, "inicio/caixote")


## Corda enrolada na mão, para levar a vaca.
static func laco(pai: Node3D) -> Node3D:
	return Fazenda3D.por(pai, "inicio/corda")


## O pote de um produto: whey, ovo, nobre, soja, hiper, oleo, amendoim, omega ou colageno. O zero fica no meio dele.
static func pote(pai: Node3D, pos: Vector3, produto := "whey") -> Node3D:
	var n := grupo(pai, pos)
	Fazenda3D.por(n, "mao/pote_" + produto, Vector3(0, -0.21, 0)).scale = Vector3.ONE * 0.85
	return n


## A venda da beira da estrada.
static func venda(pai: Node3D, pos: Vector3) -> Node3D:
	var n := Fazenda3D.por(pai, "inicio/venda", pos)
	parede(n, Vector3(5.0, 3.0, 2.9), Vector3(0, 1.5, -0.75))
	return n


## O fogão de fora, na varanda da cozinha. A panela aparece quando é comprada.
static func fogao(pai: Node3D, pos: Vector3) -> Node3D:
	var n := Fazenda3D.por(pai, "inicio/cozinha", pos)
	(n.get_node("fogo") as Node3D).visible = false
	parede(n, Vector3(2.7, 2.0, 1.1), Vector3(-0.45, 1.0, 0))
	return n


static func panela(pai: Node3D, grande: bool) -> Node3D:
	var n := Fazenda3D.por(pai, "inicio/panela_grande" if grande else "inicio/panela_pequena", PANELA)
	(n.get_node("leite") as Node3D).visible = false
	return n


## A primeira ordenhadeira. A mangueira do modelo já chega na vaca, que fica a (-1,7, 0, -0,9) dela.
static func ordenhadeira(pai: Node3D, pos: Vector3) -> Node3D:
	return Fazenda3D.por(pai, "inicio/ordenhadeira", pos)