extends RefCounted
## As cenas do lote 3 do Vivo: esteiras, canos, bocas e junções, montadas com as mesmas peças e o mesmo código do jogo.
## Cada cena: [o que montar, de onde a câmera olha, para onde, abertura]. O zero é o meio da cena, no chão.

const E := 0.6
const C := 0.35
const AMARELO := Color("f2b632")
const AZUL := Color("3d9bd6")

const FOLHAS := {
	"esteira": ["perto", "curva", "desvio", "subida"],
	"cano": ["cano_perto", "cano_curva", "cano_ponte", "cano_alto"],
	"boca": ["boca_esteira_entrada", "boca_esteira_saida", "boca_cano_entrada", "boca_cano_saida"],
	"ligada": ["ligada_esteira_entrada", "ligada_esteira_saida", "ligada_cano_entrada", "ligada_cano_saida"],
	"juncao": ["mesa", "mesas", "derivacao", "pontas"],
	"junto": ["junto"]}

var vivo := false
var mat: ShaderMaterial
var linhas: Array[Linha3D] = []
var chao: Array = []      # o que abre a terra: Rect2 no zero da cena


func montar(nome: String) -> Array:
	Linha3D.vivo = vivo
	linhas = []
	chao = []
	var n := Node3D.new()
	var ver := [Vector3(2.9, 2.3, 3.6), Vector3(0, 0.35, 0), 46.0]
	match nome:
		"perto":
			_linha(n, "esteira", [Vector3(-5, E, 0), Vector3(5, E, 0)])
			ver = [Vector3(0.9, 1.45, 1.75), Vector3(-0.1, 0.42, 0), 46.0]
		"curva":
			_linha(n, "esteira", [Vector3(-6, E, 0.6), Vector3(0.6, E, 0.6), Vector3(0.6, E, -5)])
			ver = [Vector3(2.4, 2.2, 3.4), Vector3(-0.1, 0.35, 0.1), 46.0]
		"desvio":
			_linha(n, "esteira", [Vector3(-6, E, -0.5), Vector3(-0.1, E, -0.5), Vector3(-0.1, E, 0.5), Vector3(6, E, 0.5)])
			ver = [Vector3(1.6, 2.5, 3.6), Vector3(-0.1, 0.35, 0), 46.0]
		"subida":
			_linha(n, "esteira", [Vector3(-6, E, 0), Vector3(-2.4, E, 0), Vector3(-0.2, E + 0.8, 0), Vector3(6, E + 0.8, 0)], [], [[Vector2(1.1, -6), Vector2(1.1, 6), 0.5]])
			_linha(n, "esteira", [Vector3(1.1, E, -6), Vector3(1.1, E, 6)])
			ver = [Vector3(3.6, 2.7, 4.6), Vector3(-0.2, 0.6, 0), 50.0]
		"cano_perto":
			_linha(n, "cano", [Vector3(-5, C, 0), Vector3(5, C, 0)])
			ver = [Vector3(0.8, 1.05, 1.35), Vector3(-0.05, 0.3, 0), 46.0]
		"cano_curva":
			_linha(n, "cano", [Vector3(-6, C, 0.6), Vector3(0.6, C, 0.6), Vector3(0.6, C, -5)])
			ver = [Vector3(2.2, 1.7, 2.9), Vector3(-0.1, 0.25, 0.2), 46.0]
		"cano_ponte":
			_linha(n, "cano", [Vector3(-6, C, 0), Vector3(-0.8, C, 0), Vector3(-0.8, C + 0.8, 0), Vector3(1.2, C + 0.8, 0), Vector3(1.2, C, 0), Vector3(6, C, 0)])
			_linha(n, "esteira", [Vector3(0.2, E, -6), Vector3(0.2, E, 6)])
			ver = [Vector3(2.8, 2.0, 3.3), Vector3(0.1, 0.55, 0), 46.0]
		"cano_alto":
			_linha(n, "cano", [Vector3(-1.2, C, 5), Vector3(-1.2, C, 0), Vector3(-1.2, C + 2.0, 0), Vector3(6, C + 2.0, 0)])
			ver = [Vector3(3.4, 1.7, 4.6), Vector3(0.0, 1.25, 0), 50.0]
		"mesa":
			_linha(n, "esteira", [Vector3(-6, E, 0), Vector3(-0.5, E, 0)])
			_linha(n, "esteira", [Vector3(0.5, E, 0), Vector3(6, E, 0)])
			_linha(n, "esteira", [Vector3(0, E, 0.5), Vector3(0, E, 6)])
			_no(n, Linha3D.no_alto("esteira_mesa", 0.0)).rotation.y = PI / 2.0
			ver = [Vector3(1.9, 2.1, 2.6), Vector3(0.0, 0.4, 0), 46.0]
		"mesas":
			for z: float in [0.5, -0.5]:
				_linha(n, "esteira", [Vector3(-6, E, z), Vector3(-0.5, E, z)])
			_linha(n, "esteira", [Vector3(0.5, E, 0.5), Vector3(6, E, 0.5)])
			_linha(n, "esteira", [Vector3(0, E, -1.0), Vector3(0, E, -6)])
			_no(n, MesaEsteira.criar([Vector3(0, 0, 0.5), Vector3(0, 0, -0.5)], true)).position.z = 0.5
			ver = [Vector3(2.0, 2.3, 3.0), Vector3(0.0, 0.4, 0), 46.0]
		"derivacao":
			_linha(n, "cano", [Vector3(-6, C, 0), Vector3(-0.2, C, 0)])
			_linha(n, "cano", [Vector3(0.2, C, 0), Vector3(6, C, 0)])
			_linha(n, "cano", [Vector3(0, C, 0.2), Vector3(0, C, 6)])
			_no(n, Linha3D.no_alto("cano_juncao", 0.0))
			ver = [Vector3(1.4, 1.4, 1.9), Vector3(0.0, 0.3, 0), 46.0]
		"pontas":
			_linha(n, "esteira", [Vector3(-6, E, 0.7), Vector3(0.2, E, 0.7)])
			var p := _no(n, Linha3D.no_alto("ponta_esteira", 0.0))
			p.position = Vector3(0.2, 0, 0.7)
			p.rotation.y = PI / 2.0
			_linha(n, "cano", [Vector3(-6, C, -0.8), Vector3(0.6, C, -0.8)])
			p = _no(n, Linha3D.no_alto("ponta_cano", 0.0))
			p.position = Vector3(0.6, 0, -0.8)
			p.rotation.y = PI / 2.0
			ver = [Vector3(3.3, 1.9, 2.6), Vector3(-0.2, 0.4, 0), 46.0]
		"junto":
			for x: Array in [["fabrica/misturador_3", Vector3(-3.2, 0, -0.6)], ["pecas/embaladora_3", Vector3(2.6, 0, -0.6)], ["fabrica/deposito_ovos_3", Vector3(-3.2, 0, 4.0)]]:
				_modelo(n, x[0], x[1])
			_boca(n, "boca_cano_saida", Vector3(-2.7, 0, 0.37), 0.0, false)
			_boca(n, "boca_cano_entrada", Vector3(2.1, 0, 0.37), 0.0, false)
			_linha(n, "cano", [Vector3(-2.7, C, 0.37), Vector3(-2.7, C, 1.5), Vector3(2.1, C, 1.5), Vector3(2.1, C, 0.37)], [true, true])
			_boca(n, "boca_esteira_saida", Vector3(3.1, 0, 0.37), 0.0, false)
			_linha(n, "esteira", [Vector3(3.1, E, 0.37), Vector3(3.1, E, 3.0), Vector3(9, E, 3.0)], [true, false])
			_boca(n, "boca_esteira_saida", Vector3(-2.23, 0, 4.0), PI / 2.0, false)
			_boca(n, "boca_esteira_entrada", Vector3(-4.17, 0, -0.6), -PI / 2.0, false)
			_linha(n, "esteira", [Vector3(-2.23, E, 4.0), Vector3(-0.6, E, 4.0), Vector3(-0.6, E, 2.6), Vector3(-5.6, E, 2.6), Vector3(-5.6, E, -0.6), Vector3(-4.17, E, -0.6)], [true, true])
			ver = [Vector3(1.6, 4.4, 9.4), Vector3(-0.5, 0.6, 1.1), 44.0]
		_:      # as bocas, na frente de uma máquina
			var qual := nome.replace("ligada", "boca")
			var liga := nome.begins_with("ligada")
			_modelo(n, "pecas/embaladora_3" if "cano_entrada" in nome or "esteira_saida" in nome else "fabrica/misturador_3", Vector3(0, 0, -0.97))
			_boca(n, qual, Vector3.ZERO, 0.0, not liga)
			if liga:
				var t := "cano" if "cano" in nome else "esteira"
				var y := C if t == "cano" else E
				var p: Array = [Vector3(0, y, 0), Vector3(0, y, 1.6), Vector3(-6, y, 1.6)]
				if "entrada" in nome:
					p.reverse()
				_linha(n, t, p, [true, true])
			ver = [Vector3(1.9, 1.9, 3.7), Vector3(-0.1, 0.72, 0.2), 46.0] if liga else [Vector3(1.0, 1.35, 2.5), Vector3(0, 0.75, 0), 46.0]
	Linha3D.vivo = false
	return [n, ver]


func _no(pai: Node3D, n: Node3D) -> Node3D:
	pai.add_child(n)
	return n


func _linha(pai: Node3D, tipo: String, pontos: Array, bocas := [], vaos := []) -> void:
	var p: Array[Vector3] = []
	p.assign(pontos)
	var l := Linha3D.criar(tipo, p, bocas if bocas else [false, false], 1.0, true, vaos)
	if tipo == "cano":
		l.pintar(Linhas.WHEY[0], Linhas.WHEY[1])
	l.andar(0.3)
	pai.add_child(l)
	linhas.append(l)
	var largo := 0.4 if tipo == "cano" else 0.9
	for i in p.size() - 1:
		if maxf(p[i].y, p[i + 1].y) < 0.7:
			chao.append(Rect2(minf(p[i].x, p[i + 1].x), minf(p[i].z, p[i + 1].z), absf(p[i].x - p[i + 1].x), absf(p[i].z - p[i + 1].z)).grow(largo / 2.0))


func _modelo(pai: Node3D, nome: String, p: Vector3) -> Node3D:
	chao.append(Rect2(p.x - 1.0, p.z - 1.0, 2.0, 2.0))
	if not vivo:
		return Fazenda3D.por(pai, nome, p)
	var n: Node3D = (load("res://modelos/fazenda/acabamento/%s.glb" % nome) as PackedScene).instantiate()
	pai.add_child(n)
	n.position = p
	for x: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		x.material_override = Malhas.material(Color("59c26a"), 1.4) if x.name == "lampada" else mat
	return n


func _boca(pai: Node3D, nome: String, p: Vector3, gira: float, fechada: bool) -> void:
	var n: Node3D
	if vivo:
		n = (load("res://modelos/fazenda/acabamento/linhas/%s.glb" % nome) as PackedScene).instantiate()
		pai.add_child(n)
		for x: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			x.material_override = mat
	else:
		n = Fazenda3D.por(pai, "linhas/" + nome)
	n.position = p
	n.rotation.y = gira
	n.get_node("brilho").free()      # só acende com o cano ou a esteira na mão
	if not fechada:
		n.get_node("tampa").free()
