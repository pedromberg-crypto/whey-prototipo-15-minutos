class_name Praca
extends Node3D
## A pracinha do meio da fazenda. Muda com a patente: poço, fonte de pedra, fonte de dois andares e a fonte do pote de ouro.
## Ela nunca atrapalha a fábrica: não ocupa lugar na grade, e o enfeite que ficar embaixo de uma peça some até ela sair.
## Só o jogador bate nela. Os potes e as vacas passam, para nada travar a produção.

const CENTRO := Vector3(-10, 0, 0)      # a fábrica do começo da partida já ocupa o meio exato
const RAIOS := [3.6, 4.4, 5.2, 6.0]
const NOMES := ["Largo do poço", "Pracinha da fonte", "Praça da fazenda", "Praça do pote de ouro"]
const CAMADA := 32
const PEDRA := Color("b9b2a3")
const AGUA := Color(0.42, 0.72, 0.82, 0.8)
const OURO := Color("f0b429")
const MADEIRA := Color("7a4b28")
const FOLHA := Color("5f8f3f")
const FERRO := Color("39474d")

var patente := 0
var ocupado := func() -> Array: return []      # -> [Rect2] do chão que tem peça ou vaca, em metros
var quem: Callable                             # -> o jogador, para um enfeite não voltar em cima dele
var enfeites: Array[StaticBody3D] = []

var _lampadas: Array[MeshInstance3D] = []
var _jatos: Array[Node3D] = []
var _luz := OmniLight3D.new()
var _olha := 0.0


static func criar(n: int) -> Praca:
	var p := Praca.new()
	p.patente = n
	p.position = CENTRO
	p._piso()
	p._centro()
	p._em_volta()
	p._luz.light_color = Color("ffd99a")
	p._luz.light_energy = 1.6
	p._luz.omni_range = RAIOS[n] + 5.0
	p._luz.position.y = 3.4
	p.add_child(p._luz)
	return p


func _process(dt: float) -> void:
	var noite := Ceu.escuro(Partida.hora()) > 0.45
	_luz.visible = noite and patente > 0
	for l in _lampadas:
		l.material_override = Malhas.material(Color("ffe6a8"), 3.0 if noite else 0.0)
	var t := Time.get_ticks_msec() * 0.005
	for i in _jatos.size():
		_jatos[i].scale.y = 1.0 + 0.12 * sin(t + i * 1.7)
	_olha -= dt
	if _olha <= 0.0:
		_olha = 0.5
		conferir()


## Esconde o que está embaixo de uma peça, e devolve o que ficou livre.
func conferir() -> void:
	var rs: Array = ocupado.call()
	var j: Node3D = quem.call() if quem.is_valid() else null
	for e in enfeites:
		var r: Rect2 = e.get_meta("chao")
		var livre := not rs.any(func(q: Rect2) -> bool: return q.intersects(r))
		if livre and not e.visible and is_instance_valid(j) and r.grow(0.4).has_point(Vector2(j.global_position.x, j.global_position.z)):
			continue
		if livre != e.visible:
			e.visible = livre
			e.collision_layer = CAMADA if livre else 0


# ------------------------------------------------------------------ chão

func _piso() -> void:
	var r: float = RAIOS[patente]
	var cor: Color = [Color("a9835c"), Color("b98a68"), Color("c4bba8"), Color("e6e0d2")][patente]
	_disco(r, 0.024, cor.darkened(0.22))
	_disco(r - 0.3, 0.028, cor)
	if patente >= 1:
		_disco(r * 0.62, 0.031, cor.darkened(0.14))
		_disco(r * 0.62 - 0.16, 0.034, cor.lightened(0.08))
	if patente == 3:
		_disco(r * 0.42, 0.037, OURO)
		_disco(r * 0.42 - 0.1, 0.04, cor)
	if patente == 0:      # pedras soltas em volta
		for i in 22:
			var p := Vector3(r, 0.05, 0).rotated(Vector3.UP, i * TAU / 22.0)
			Malhas.caixa(self, Vector3(0.42, 0.16, 0.3), p, PEDRA.darkened(0.08 * (i % 3)), Vector3(0, rad_to_deg(i * TAU / 22.0) + 90 + (i % 4) * 9, 0))
	else:      # raios no calçamento
		for i in 12:
			var a := i * TAU / 12.0
			Malhas.caixa(self, Vector3(r * 0.36, 0.004, 0.07), Vector3(r * 0.8, 0.029, 0).rotated(Vector3.UP, a), cor.darkened(0.25), Vector3(0, rad_to_deg(a), 0))


func _disco(raio: float, topo: float, cor: Color) -> void:
	var m := Malhas.cilindro(self, raio, 0.02, Vector3(0, topo - 0.01, 0), cor)
	(m.mesh as CylinderMesh).radial_segments = 48
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


# ------------------------------------------------------------------ meio

func _centro() -> void:
	if patente == 0:
		_poco()
	else:
		_fonte()


func _poco() -> void:
	var e := _enfeite(Vector3.ZERO, Vector3(1.9, 1.0, 1.9))
	for i in 12:
		var a := i * TAU / 12.0
		for y in 3:
			Malhas.caixa(e, Vector3(0.24, 0.27, 0.44), Vector3(0.8, 0.14 + y * 0.28, 0).rotated(Vector3.UP, a + y * 0.26), PEDRA.darkened(0.07 * ((i + y) % 3)), Vector3(0, rad_to_deg(a + y * 0.26), 0))
	Malhas.cilindro(e, 0.7, 0.02, Vector3(0, 0.5, 0), AGUA)
	for x: float in [-0.8, 0.8]:
		Malhas.caixa(e, Vector3(0.12, 2.1, 0.12), Vector3(x, 1.05, 0), MADEIRA)
	Malhas.cilindro(e, 0.07, 1.6, Vector3(0, 1.6, 0), MADEIRA.lightened(0.1), Vector3(0, 0, 90))
	Formas.vara(e, Vector3(0, 1.6, 0), Vector3(0, 1.05, 0), 0.02, Color("d9bd85"))
	Malhas.cilindro(e, 0.12, 0.22, Vector3(0, 0.95, 0), Color("8d9698"), Vector3.ZERO, 0.15)
	for l: float in [-1.0, 1.0]:
		Malhas.caixa(e, Vector3(2.1, 0.07, 0.95), Vector3(0, 2.25, l * 0.38), Color("a8553c"), Vector3(l * 32, 0, 0))


func _fonte() -> void:
	var r: float = [0.0, 1.3, 1.7, 2.1][patente]
	var pedra: Color = [PEDRA, PEDRA, Color("d3c9b4"), Color("f1ece0")][patente]
	var e := _enfeite(Vector3.ZERO, Vector3(r * 1.75, 1.6, r * 1.75))
	Malhas.cilindro(e, r, 0.5, Vector3(0, 0.25, 0), pedra, Vector3.ZERO, r * 0.95)
	Malhas.cilindro(e, r * 1.04, 0.1, Vector3(0, 0.5, 0), OURO if patente == 3 else pedra.darkened(0.12))
	Malhas.cilindro(e, r * 0.86, 0.04, Vector3(0, 0.545, 0), AGUA)
	var alto := 0.55
	var bacia := r * 0.5
	for i in patente if patente < 3 else 2:      # uma bacia por andar
		Malhas.cilindro(e, 0.14, 0.75, Vector3(0, alto + 0.37, 0), pedra, Vector3.ZERO, 0.11)
		alto += 0.75
		Malhas.cilindro(e, 0.14, 0.2, Vector3(0, alto, 0), pedra.darkened(0.06), Vector3.ZERO, bacia)
		Malhas.cilindro(e, bacia * 0.88, 0.02, Vector3(0, alto + 0.1, 0), AGUA)
		for k in 8:      # a água que escorre da borda
			var p := Vector3(bacia * 0.98, alto - 0.3, 0).rotated(Vector3.UP, k * TAU / 8.0)
			_jatos.append(Malhas.cilindro(e, 0.025, 0.75, p, Color(0.85, 0.95, 1.0, 0.7)))
		alto += 0.1
		bacia *= 0.6
	if patente == 3:      # o pote de ouro
		Malhas.cilindro(e, 0.3, 0.12, Vector3(0, alto + 0.06, 0), pedra)
		Malhas.cilindro(e, 0.36, 0.8, Vector3(0, alto + 0.52, 0), OURO).material_override = Malhas.material(OURO, 0.25)
		Malhas.cilindro(e, 0.365, 0.34, Vector3(0, alto + 0.5, 0), Color("fffaf0"))
		Malhas.cilindro(e, 0.38, 0.18, Vector3(0, alto + 1.0, 0), OURO.darkened(0.2))
		for g in 4:
			var t := Malhas.texto(e, "WHEY", Vector3(0, alto + 0.5, 0.375).rotated(Vector3.UP, g * PI / 2.0), 30, Color("7a4b10"), Vector3(0, g * 90, 0))
			t.outline_size = 0
	else:
		var j := Malhas.cilindro(e, 0.05, 0.5, Vector3(0, alto + 0.25, 0), Color(0.85, 0.95, 1.0, 0.75), Vector3.ZERO, 0.015)
		_jatos.append(j)


# ------------------------------------------------------------------ em volta

func _em_volta() -> void:
	var r: float = RAIOS[patente]
	# bancos virados para o meio
	for i in [2, 4, 4, 4][patente]:
		var a: float = i * TAU / float([2, 4, 4, 4][patente])
		_banco(Vector3(r * 0.8, 0, 0).rotated(Vector3.UP, a), a)
	# canteiros nas diagonais
	for i in 4:
		var a := PI / 4.0 + i * PI / 2.0
		_canteiro(Vector3(r * 0.82, 0, 0).rotated(Vector3.UP, a), i)
	# postes de luz
	if patente >= 1:
		var n: int = [0, 2, 4, 8][patente]
		for i in n:
			_poste(Vector3(r * 0.97, 0, 0).rotated(Vector3.UP, PI / 8.0 + i * TAU / n))
	else:
		_placa(Vector3(r * 0.82, 0, 0).rotated(Vector3.UP, -PI / 2.0))


func _banco(p: Vector3, a: float) -> void:
	var e := _enfeite(p, Vector3(0.5, 0.45, 1.6), a)
	if patente == 0:      # um tronco
		Malhas.cilindro(e, 0.22, 1.6, Vector3(0, 0.22, 0), MADEIRA, Vector3(90, 0, 0))
		for l: float in [-0.805, 0.805]:
			Malhas.cilindro(e, 0.19, 0.02, Vector3(0, 0.22, l), Color("c79a68"), Vector3(90, 0, 0))
		return
	var pes := OURO.darkened(0.15) if patente == 3 else FERRO
	for i in 3:
		Malhas.caixa(e, Vector3(0.13, 0.05, 1.6), Vector3(-0.17 + i * 0.16, 0.45, 0), MADEIRA.lightened(0.12))
	for i in 2:
		Malhas.caixa(e, Vector3(0.04, 0.14, 1.6), Vector3(0.25, 0.64 + i * 0.19, 0), MADEIRA.lightened(0.12))
	for l: float in [-0.68, 0.68]:
		Malhas.caixa(e, Vector3(0.45, 0.42, 0.07), Vector3(0.02, 0.21, l), pes)
		Malhas.caixa(e, Vector3(0.05, 0.9, 0.07), Vector3(0.28, 0.45, l), pes)


func _canteiro(p: Vector3, i: int) -> void:
	var t: float = [0.7, 1.0, 1.2, 1.4][patente]
	var e := _enfeite(p, Vector3(t, 0.5, t))
	var flores := [Color("d9483b"), Color("f0c63c"), Color("e78fb3"), Color("fdfaf0")]
	if patente > 0:
		Malhas.cilindro(e, t * 0.56, 0.26, Vector3(0, 0.13, 0), [PEDRA, PEDRA.darkened(0.1), Color("d3c9b4"), Color("f1ece0")][patente])
	var y := 0.0 if patente == 0 else 0.24
	Malhas.cilindro(e, t * 0.48, 0.06, Vector3(0, y + 0.02, 0), Color("5b3f28"))
	for k in 7 + patente * 2:
		var q := Vector3(t * (0.18 + 0.2 * (k % 2)), y + 0.16, 0).rotated(Vector3.UP, k * 2.4)
		Malhas.esfera(e, 0.11, q, FOLHA.darkened(0.1 * (k % 2)))
		Malhas.esfera(e, 0.055, q + Vector3(0, 0.12, 0), flores[(i + k % 2) % 4])
	if patente >= 2:      # arbusto podado; no Diamante, em dois andares
		Malhas.cilindro(e, 0.05, 0.7, Vector3(0, y + 0.35, 0), MADEIRA)
		Malhas.esfera(e, 0.42, Vector3(0, y + 0.95, 0), FOLHA)
		if patente == 3:
			Malhas.esfera(e, 0.27, Vector3(0, y + 1.55, 0), FOLHA.lightened(0.06))


func _poste(p: Vector3) -> void:
	var e := _enfeite(p, Vector3(0.3, 2.0, 0.3))
	var cor := OURO.darkened(0.2) if patente == 3 else FERRO
	Malhas.cilindro(e, 0.13, 0.25, Vector3(0, 0.12, 0), cor)
	Malhas.cilindro(e, 0.05, 2.6, Vector3(0, 1.4, 0), cor)
	_lampadas.append(Malhas.esfera(e, 0.17, Vector3(0, 2.8, 0), Color("ffe6a8")))
	Malhas.cilindro(e, 0.2, 0.1, Vector3(0, 2.98, 0), cor, Vector3.ZERO, 0.04)


func _placa(p: Vector3) -> void:
	var e := _enfeite(p, Vector3(1.4, 1.6, 0.2))
	for x: float in [-0.55, 0.55]:
		Malhas.caixa(e, Vector3(0.1, 1.5, 0.1), Vector3(x, 0.75, 0), MADEIRA)
	Malhas.caixa(e, Vector3(1.5, 0.5, 0.08), Vector3(0, 1.3, 0.05), MADEIRA.lightened(0.12))
	Malhas.texto(e, "CENTRO", Vector3(0, 1.3, 0.1), 64, Color("ffe9a8"))
	Malhas.texto(e, "CENTRO", Vector3(0, 1.3, 0.0), 64, Color("ffe9a8"), Vector3(0, 180, 0))


## Um enfeite com o seu pedaço de chão, que some inteiro se uma peça for posta ali.
func _enfeite(p: Vector3, tam: Vector3, giro := 0.0) -> StaticBody3D:
	var e := StaticBody3D.new()
	e.position = p
	e.rotation.y = giro
	e.collision_layer = CAMADA
	e.collision_mask = 0
	Malhas.colisao(e, tam, Vector3(0, tam.y / 2.0, 0))
	add_child(e)
	var c := absf(cos(giro))
	var s := absf(sin(giro))
	var t := Vector2(tam.x * c + tam.z * s, tam.x * s + tam.z * c)
	e.set_meta("chao", Rect2(Vector2(CENTRO.x + p.x, CENTRO.z + p.z) - t / 2.0, t))
	enfeites.append(e)
	return e
