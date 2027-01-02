class_name Paisagem
extends Node3D
## Tudo que o jogador vê e não alcança: cerca, estrada, casa, celeiro, lago, mata e serra.
## Usa MultiMesh (um desenho repetido) para pesar pouco no computador.

var _r := RandomNumberGenerator.new()
var _pas: Node3D
var _serra: MeshInstance3D
var _lampadas: MultiMeshInstance3D
var _janelas: Array[MeshInstance3D] = []
var _subindo := false
var _tween: Tween
var _da_cerca: Node3D
var patente := 0
var _casa: Node3D
var _celeiro: Node3D
var _estrada: Node3D      # só o asfalto, no Diamante
var _trechos: Node3D
var enfeites: Array[Node3D] = []      # os prêmios das missões, na ordem
var _luzes: Array[MeshInstance3D] = []      # postes da estrada

var moderna: bool:
	get: return patente >= 1

const OURO := Color("f0b429")
const CERCA := 50.3
## O chão que o modelo da casa de cada patente ocupa, em volta do ponto zero dele: x, z, largura e fundo.
const CASAS := [Rect2(-8.2, -4.1, 18.0, 10.8), Rect2(-8.5, -4.6, 20.3, 12.3), Rect2(-14.9, -5.5, 29.9, 16.0), Rect2(-18.0, -5.5, 33.0, 15.9)]
const CASA_DENTRO := 0.3      # a parte do fundo da casa que fica do lado de dentro da cerca

var dentro := false      # o jogador deste computador está dentro da casa

var _parede_casa: StaticBody3D
var _interior: Interior
var praca: Praca
var ocupado := func() -> Array: return []      # o chão com peças, para a praça sair da frente
var quem: Callable                             # -> o jogador
var gramado := Gramado.new()
## O que abre a terra no gramado, no formato de Gramado.construido. Sem dizer, vale o "ocupado".
var construido := func() -> Array: return ocupado.call().map(func(r: Rect2) -> Array: return no_gramado(r))


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS      # as pás e o balão se mexem até na tela de início
	_r.seed = 2026
	_chao()
	_cerca()
	_fazenda()
	_plantas()
	_relevo()


func _process(dt: float) -> void:
	if not get_tree().paused or _subindo:
		_pas.rotate_object_local(Vector3(0, 0, 1), dt * 0.7)
	if enfeites.size() > 14:      # o balão sobe e desce devagar
		enfeites[14].position = Enfeites.ONDE[14][0] + Vector3(sin(Partida.tempo * 0.03) * 14.0, sin(Partida.tempo * 0.11) * 2.5, 0)
	var noite := Ceu.escuro(Partida.hora()) > 0.45
	_lampadas.material_override = Malhas.material(Color("ffe08a"), 3.0 if noite else 0.0)
	for l in _luzes:
		l.material_override = _lampadas.material_override
	for j in _janelas:
		j.material_override = Malhas.material(Color("ffd873") if noite else Color("9fc4d3"), 1.8 if noite else 0.0)


func _chao() -> void:
	gramado.construido = _no_chao
	Malhas.caixa(self, Vector3(3000, 0.1, 3000), Vector3(0, -0.13, 0), Color.WHITE).material_override = gramado.material("chao")
	add_child(gramado)
	var terra := Color("bd7d58")
	_ruas(1)
	Malhas.caixa(self, Vector3(300, 0.04, 6), Vector3(100, -0.055, 92), terra)
	Malhas.caixa(self, Vector3(6, 0.04, 102), Vector3(248, -0.05, 42), terra)


## Um retângulo do chão, como o gramado pede.
static func no_gramado(r: Rect2) -> Array:
	return [Transform2D(0.0, r.get_center()), r.size]


## Tudo que tira a grama: as construções, a casa e a praça.
func _no_chao() -> Array:
	return construido.call() + [no_gramado(casa_em(patente).grow(-0.3)), [Transform2D(0.0, Vector2(Praca.CENTRO.x, Praca.CENTRO.z)), Vector2(-Praca.RAIOS[patente], 0)]].slice(0, 1 if praca and not praca.visible else 2)


func _multi(malha: Mesh, cor: Color, ts: Array[Transform3D]) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = malha
	mm.instance_count = ts.size()
	for i in ts.size():
		mm.set_instance_transform(i, ts[i])
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = Malhas.material(cor)
	add_child(n)
	return n


## Muitas cópias de um modelo de pacote, em blocos: o bloco fora da tela não é desenhado
## e o bloco distante usa a versão simples. Sombra só onde o jogador vê de perto.
func _copias(caminho: String, ts: Array, cores := {}, sombra := false, bloco := 40.0) -> void:
	var blocos := {}
	for t: Transform3D in ts:
		var k := Vector2i(floori(t.origin.x / bloco), floori(t.origin.z / bloco))
		if not blocos.has(k):
			blocos[k] = [] as Array[Transform3D]
		blocos[k].append(t)
	for k: Vector2i in blocos:
		var n := _multi(Malhas.modelo(caminho, cores), Color.WHITE, blocos[k])
		n.material_override = null
		if not sombra:
			n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _cilindro(b: float, t: float, h: float, lados := 7) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.bottom_radius = b
	c.top_radius = t
	c.height = h
	c.radial_segments = lados
	c.rings = 1
	return c


func _bola(raio: float) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = raio
	s.height = raio * 2.0
	s.radial_segments = 8
	s.rings = 5
	return s


func _bloco(t: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = t
	return b


func _em(p: Vector3, esc := 1.0, giro := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, giro).scaled(Vector3.ONE * esc), p)


## A estrada do caminhão, do portão até longe: três trechos de 60 m. 1 é de terra, 2 é de asfalto.
func _ruas(n: int) -> void:
	if _trechos:
		_trechos.free()
	_luzes.clear()
	_trechos = _grupo(Vector3.ZERO, 0)
	for x in [81.0, 141.0, 201.0]:
		_luzes.append(Fazenda3D.por(_trechos, "lugar/estrada_%d" % n, Vector3(x, -0.03, -9)).get_node("luz"))


## Cerca com um portão, o do caminhão (leste). Uma versão por patente: arame, tábua branca, muro com ripas e grade.
func _cerca() -> void:
	var antiga := _da_cerca
	_da_cerca = Node3D.new()
	add_child(_da_cerca)
	var v := patente + 1
	var vaos: Array[Transform3D] = []
	var com_luz: Array[Transform3D] = []
	var conserto: Array[Transform3D] = []
	for lado in 4:
		var b := Basis(Vector3.UP, lado * PI / 2.0)
		for i in 40:
			var meio := b * Vector3(-48.75 + i * 2.5, 0, -50.3)
			if meio.x > 50.0 and absf(meio.z + 9.0) < (6.5 if v == 4 else 5.0):
				continue      # o vão do portão
			if lado == 0 and absf(meio.x) < casa_em(patente).size.x / 2.0 - 0.6:
				continue      # aqui a parede é a da casa
			(com_luz if i % 4 == 0 else conserto if v == 1 and i % 7 == 3 else vaos).append(Transform3D(b, meio))
	_vaos("lugar/cerca_%d" % v, vaos)
	_vaos("lugar/cerca_%d_luz" % v, com_luz)
	if conserto:
		_vaos("lugar/cerca_1_conserto", conserto)
	_lampadas = _multi(Fazenda3D.malha("lugar/cerca_%d_luz" % v, "luz"), Color("ffe08a"), com_luz)
	_lampadas.reparent(_da_cerca)
	Fazenda3D.por(_da_cerca, "lugar/portao_%d" % v, Vector3(50.3, 0, -9)).rotation_degrees.y = 90.0
	if antiga:
		antiga.queue_free()


func _vaos(nome: String, onde: Array[Transform3D]) -> void:
	var n := _multi(Fazenda3D.malha(nome), Color.WHITE, onde)
	n.material_override = null      # a cor está nos vértices
	n.reparent(_da_cerca)


## Deixa a fazenda com a cara da patente. Cada uma mantém os prêmios das anteriores.
func promover(n: int) -> void:
	var antes := patente
	patente = maxi(patente, n)
	if patente == antes:
		return
	_cerca()
	_por_casa()
	_por_praca()
	_por_celeiro()
	if antes < 3 and patente >= 3:
		_asfaltar()


## Põe na paisagem os prêmios das n primeiras missões. Com subir, o novo sai do chão.
func enfeitar(n: int, subir_novo := false) -> void:
	while enfeites.size() < n:
		var e := Enfeites.criar(self, enfeites.size())
		enfeites.append(e)
		if subir_novo and enfeites.size() - 1 != 14:
			e.position.y = -8.0
			create_tween().tween_property(e, "position:y", 0.0, 1.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Faz o prêmio da patente sair do chão, para o passeio da câmera.
func subir(n: int) -> void:
	var o: Node3D = [null, _da_cerca, _casa, _celeiro][n]
	if not o:
		return
	if _tween:
		_tween.kill()
	_subindo = true
	o.position.y = -[0.0, 3.5, 14.0, 18.0][n]
	_tween = create_tween()
	var t := _tween
	t.tween_property(o, "position:y", 0.0, 3.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_callback(func() -> void: _subindo = false)


func _grupo(pos: Vector3, giro: float) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	n.rotation_degrees.y = giro
	add_child(n)
	return n


## Onde fica a casa da patente n, vista de cima: no meio do lado norte da cerca, de frente para a fazenda.
static func casa_em(n: int) -> Rect2:
	var t: Vector2 = CASAS[n].size
	return Rect2(-t.x / 2.0, -CERCA + t.y * (CASA_DENTRO - 1.0), t.x, t.y)


## A casa da patente: sítio, casa reformada, casarão e casarão com escritório.
func _por_casa() -> void:
	if _casa:
		_demolir(_casa)
	var onde := casa_em(patente)
	var canto: Vector2 = onde.position - CASAS[patente].position
	_casa = _grupo(Vector3(canto.x, 0, canto.y), 0)
	dentro = false
	_interior = null
	_por_parede()
	_janelas.append(Fazenda3D.por(_casa, "lugar/casa_%d" % (patente + 1)).get_node("janelas"))
	# protótipo: a loja é a venda, então a casa não tem placa
	_fumaca(_casa, [Vector3(6.9, 5.8, -2), Vector3(7.7, 5.8, -2), Vector3(6.6, 9.8, -1.8), Vector3(6.6, 9.8, -1.8)][patente])


## A praça da patente, no meio da fazenda.
func _por_praca() -> void:
	if praca:
		praca.free()
	praca = Praca.criar(patente)
	praca.ocupado = func() -> Array: return ocupado.call()
	praca.quem = func() -> Node3D: return quem.call() if quem.is_valid() else null
	add_child(praca)


## A parede invisível do lado norte, com a casa no meio. De fora, a casa é um bloco só; com o jogador dentro, ela fica oca.
func _por_parede() -> void:
	if _parede_casa:
		_parede_casa.free()
	_parede_casa = StaticBody3D.new()      # fora da _casa, que sai do chão no passeio da patente
	_parede_casa.collision_layer = 16      # a mesma camada da cerca
	var r := casa_em(patente)
	var c := r.get_center()
	for l: float in [-1.0, 1.0]:
		Malhas.colisao(_parede_casa, Vector3(52.0 - r.end.x, 44, 2), Vector3(l * (52.0 + r.end.x) / 2.0, 20, -51))
	if dentro:
		for l: float in [-1.0, 1.0]:
			Malhas.colisao(_parede_casa, Vector3(0.6, 44, r.size.y), Vector3(c.x + l * (r.size.x / 2.0 - 0.3), 20, c.y))
			Malhas.colisao(_parede_casa, Vector3(r.size.x, 44, 0.6), Vector3(c.x, 20, c.y + l * (r.size.y / 2.0 - 0.3)))
		for s: Array in _interior.solidos:
			Malhas.colisao(_parede_casa, s[0], s[1] + _casa.position)
	else:
		Malhas.colisao(_parede_casa, Vector3(r.size.x, 44, r.size.y), Vector3(c.x, 20, c.y))
	add_child(_parede_casa)


## Onde a porta está para quem vem de fora: no chão, na beira da varanda. E para quem está dentro: no piso, junto dela.
func porta() -> Vector3:
	var x: float = _casa.position.x + Interior.PORTA[patente]
	if dentro:
		return Vector3(x, Interior.PISO[patente], _casa.position.z + Interior.CORPO[patente].end.y - Interior.GROSSA)
	return Vector3(x, 0, casa_em(patente).end.y)


## Perto da porta e de frente para ela.
func na_porta(quem: Node3D) -> bool:
	var v := porta() - quem.global_position
	v.y = 0.0
	return not _subindo and v.length() < 2.4 and -quem.global_basis.z.dot(v.normalized()) > 0.4


## Entra na casa ou sai dela. O modelo de fora some para quem está dentro, e as janelas mostram a fazenda de verdade.
func passar_porta(quem: CharacterBody3D, dono := "") -> void:
	dentro = not dentro
	if dentro:
		_interior = Interior.criar(patente, dono)
		_casa.add_child(_interior)
	else:
		_interior.free()
		_interior = null
	(_casa.get_child(0) as Node3D).visible = not dentro
	_por_parede()
	quem.global_position = porta() + (Vector3(0, 0.05, -1.0) if dentro else Vector3(0, 0.1, 0.8))
	quem.rotation.y = 0.0 if dentro else PI
	quem.velocity = Vector3.ZERO
	# um piscar escuro, no lugar da porta abrindo
	var tela := CanvasLayer.new()
	tela.layer = 60
	var preto := ColorRect.new()
	preto.color = Color(0.07, 0.04, 0.02)
	preto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preto.set_anchors_preset(Control.PRESET_FULL_RECT)
	tela.add_child(preto)
	add_child(tela)
	var some := tela.create_tween()
	some.tween_property(preto, "color:a", 0.0, 0.4).set_delay(0.06)
	some.tween_callback(tela.queue_free)


## Quem salvou dentro da casa, ou no lugar dela, volta na frente da porta: o jogo abre com a casa fechada.
static func fora_da_casa(p: Vector3, n := 0) -> Vector3:
	var r := casa_em(n)
	return Vector3(p.x, 0.1, r.end.y + 0.8) if r.grow(0.4).has_point(Vector2(p.x, p.z)) else p


## A placa da loja, em pé na frente da casa. As letras não escurecem à noite.
func _por_placa(onde: Rect2, canto: Vector2) -> void:
	var p := Node3D.new()
	p.position = Vector3(3.4 - canto.x, 0, onde.end.y - canto.y + 0.15)
	_casa.add_child(p)
	for x: float in [-1.15, 1.15]:
		Malhas.caixa(p, Vector3(0.14, 2.7, 0.14), Vector3(x, 1.35, 0), Color("6b4a2b"))
	Malhas.caixa(p, Vector3(2.7, 0.95, 0.1), Vector3(0, 2.15, 0.06), Color("8a5a34"))
	Malhas.caixa(p, Vector3(2.5, 0.75, 0.04), Vector3(0, 2.15, 0.12), Color("4a2f1c"))
	var l := Malhas.texto(p, "LOJA", Vector3(0, 2.15, 0.16), 128, Color("ffe9a8"))
	l.shaded = false


## O celeiro da patente, com os silos.
func _por_celeiro() -> void:
	if _celeiro:
		_demolir(_celeiro)
	_celeiro = _grupo(Vector3(-46, 0, -88), 18)
	var vidro := Fazenda3D.por(_celeiro, "lugar/celeiro_%d" % (patente + 1)).get_node_or_null("janelas")
	if vidro:
		_janelas.append(vidro)


## Tira a construção antiga. As janelas dela saem da lista das que acendem à noite.
func _demolir(n: Node3D) -> void:
	var ficam: Array[MeshInstance3D] = []
	for j in _janelas:
		if not n.is_ancestor_of(j):
			ficam.append(j)
	_janelas = ficam
	n.free()


## Diamante: asfalto, faixa amarela e postes de luz no caminho do caminhão.
func _asfaltar() -> void:
	_ruas(2)
	_estrada = _grupo(Vector3.ZERO, 0)
	var asfalto := Color("50585a")
	Malhas.caixa(_estrada, Vector3(54, 0.034, 4), Vector3(23, 0.006, -9), asfalto)
	Malhas.caixa(_estrada, Vector3(7, 0.06, 109), Vector3(248, -0.04, 42), asfalto)
	Malhas.caixa(_estrada, Vector3(306, 0.06, 7), Vector3(98, -0.045, 92), asfalto)


func _fazenda() -> void:
	_por_casa()
	_por_praca()
	_por_celeiro()
	_pas = Fazenda3D.por(self, "lugar/catavento", Vector3(32, 0, -84)).get_node("pas")
	# lago e riacho
	Fazenda3D.por(self, "lugar/lago", Vector3(88, 0, -72), false)
	Malhas.caixa(self, Vector3(3.5, 0.05, 150), Vector3(108, -0.05, -168), Color("8fbab6"), Vector3(0, -14, 0))
	# vacas soltas no pasto, só de enfeite
	var racas := ["gir", "holandesa", "pardo", "jersey"]
	for i in 14:
		var v := _grupo(Vector3(_r.randf_range(62, 130), -0.05, _r.randf_range(14, 80)), _r.randf_range(0, 360))
		Malhas.vaca(v, racas[i % 4])
	for x in range(-40, 50, 22):   # postes de luz
		var p := _grupo(Vector3(x, 0, 62), 0)
		Malhas.cilindro(p, 0.14, 8, Vector3(0, 4, 0), Color("6b5a48"))
		Malhas.caixa(p, Vector3(2, 0.14, 0.14), Vector3(0, 7.4, 0), Color("6b5a48"))


func _fumaca(pai: Node3D, pos: Vector3) -> void:
	var f := CPUParticles3D.new()
	f.position = pos
	f.amount = 14
	f.lifetime = 6.0
	f.direction = Vector3(0.3, 1, 0)
	f.spread = 8.0
	f.gravity = Vector3(0.15, 0.1, 0)
	f.initial_velocity_min = 0.8
	f.initial_velocity_max = 1.2
	f.scale_amount_min = 0.6
	f.scale_amount_max = 1.4
	f.mesh = _bola(0.5)
	f.material_override = Malhas.material(Color(1, 1, 1, 0.35), 0.0, true)
	pai.add_child(f)


## Sorteia um ponto em um anel, fora da cerca, da estrada, das construções e do lago.
func _ponto(rmin: float, rmax: float) -> Vector3:
	for _i in 60:
		var a := _r.randf_range(0, TAU)
		var d := _r.randf_range(rmin, rmax)
		var p := Vector3(cos(a) * d, 0, sin(a) * d)
		if absf(p.x) < 56 and absf(p.z) < 56:
			continue
		if p.x > 40 and absf(p.z + 9) < 9 or absf(p.x - 15) < 8 and p.z > 0 and p.z < 100 or absf(p.z - 92) < 8 and p.x > -55:
			continue
		if Rect2(-66, -112, 110, 40).has_point(Vector2(p.x, p.z)) or Rect2(44, -100, 90, 56).has_point(Vector2(p.x, p.z)) or Rect2(-130, -46, 74, 92).has_point(Vector2(p.x, p.z)) or Rect2(-32, -72, 64, 22).has_point(Vector2(p.x, p.z)):
			continue
		return p
	return Vector3(0, -50, 0)


func _plantas() -> void:
	# milho a oeste: pés detalhados na frente, simples atrás, onde uma fileira esconde a outra
	var fileiras := {"Corn_4": [], "Corn_3": [], "Corn_2": [], "Corn_1": []}
	for i in 26:
		for j in 44:
			var p := Vector3(-62.0 - i * 2.4, 0, -42.0 + j * 1.9) + Vector3(_r.randf_range(-0.2, 0.2), 0, _r.randf_range(-0.2, 0.2))
			var nome := "Corn_4" if i < 1 else ("Corn_3" if i < 4 else ("Corn_2" if i < 9 else "Corn_1"))
			fileiras[nome].append(_em(p, _r.randf_range(1.2, 1.5) * {"Corn_4": 1.0, "Corn_3": 1.55, "Corn_2": 3.0, "Corn_1": 4.9}[nome], _r.randf() * TAU))
	var verde := {"Green": Color("8f9a4a"), "DarkGreen2": Color("6b7a38"), "Yellow": Color("d9b24a")}
	for nome: String in fileiras:
		_copias("milho/" + nome, fileiras[nome], verde)
	# ipês-amarelos perto da cerca; árvores comuns no meio
	var ipe := {"Orange": Color("e3b033"), "LightOrange": Color("f0c63c"), "Wood": Color("6b4a33")}
	var folha := {"Green": Color("6f9850"), "DarkGreen": Color("4d7a3a"), "Wood": Color("6b4a33")}
	var grupos := {"CommonTree_Autumn_2": [], "CommonTree_Autumn_5": [], "CommonTree_2": [], "CommonTree_4": [], "CommonTree_5": [], "Willow_2": []}
	for i in 90:
		var p := _ponto(60, 100) if i < 22 else _ponto(95, 250)
		var nome: String = ["CommonTree_Autumn_2", "CommonTree_Autumn_5"][i % 2] if i < 22 else ["CommonTree_2", "CommonTree_4", "CommonTree_5", "Willow_2"][i % 4]
		grupos[nome].append(_em(p, _r.randf_range(2.2, 3.2), _r.randf() * TAU))
	for nome: String in grupos:
		_copias("natureza/" + nome, grupos[nome], ipe if "Autumn" in nome else folha, "Autumn" in nome)
	# capim, flores, arbustos e pedras logo depois da cerca
	var beira := {"Grass": [], "Grass_2": [], "Flowers": [], "Bush_2": [], "BushBerries_1": [], "Rock_2": [], "Rock_Moss_4": []}
	for i in 900:
		var l := _r.randi_range(0, 3)
		var p := Vector3(_r.randf_range(-62, 62), 0, -_r.randf_range(51.2, 62)).rotated(Vector3.UP, l * PI / 2.0)
		if l == 0 and absf(p.x) < casa_em(3).size.x / 2.0 + 1.0 or p.x > 0 and absf(p.z + 9) < 5 or p.z > 0 and absf(p.x - 15) < 5:
			continue
		var nome: String = "Flowers" if i % 7 == 0 else ("Bush_2" if i % 23 == 0 else ("BushBerries_1" if i % 41 == 0 else ("Rock_2" if i % 31 == 0 else ("Rock_Moss_4" if i % 53 == 0 else ["Grass", "Grass_2"][i % 2]))))
		beira[nome].append(_em(p, _r.randf_range(0.8, 1.3), _r.randf() * TAU))
	var mato := {"Green": Color("8a9a48"), "Cyan": Color("efe6d2"), "Yellow": Color("e8c04a"), "Berry": Color("b8432f"), "Rock": Color("a39a8a")}
	for nome: String in beira:
		_copias("natureza/" + nome, beira[nome], mato, "Bush" in nome)


## A serra, com a mata que sobe por ela. As árvores e o relevo saem de producao/3d/blender/paisagem.py.
func _relevo() -> void:
	_serra = Fazenda3D.por(self, "horizonte/serra", Vector3.ZERO, false).get_node("corpo")
	var rocha := ShaderMaterial.new()
	rocha.shader = load("res://scripts/serra.gdshader")
	rocha.set_shader_parameter("rocha", load("res://modelos/fazenda/horizonte/rocha.png"))
	_serra.material_override = rocha
	_serra.extra_cull_margin = 150.0      # os picos sobem no shader
	_chao_longe = Fazenda3D.malha("horizonte/serra").generate_triangle_mesh()
	# entre a fazenda e a serra: capões de mata, com campo aberto entre um e outro
	var clareira := FastNoiseLite.new()
	clareira.seed = 5
	clareira.frequency = 0.011
	var arvores := {"arvore_1": [], "arvore_2": [], "arvore_3": []}
	for i in 520:
		var p := _ponto(120, 330)
		if clareira.get_noise_2d(p.x, p.z) < 0.02 - (p.length() - 120.0) / 900.0:
			continue
		var nome := "arvore_%d" % [1, 1, 2, 3][i % 4]
		arvores[nome].append(_no_relevo(p, _r.randf_range(0.8, 1.35)))
	_espalhar(arvores, 220.0)
	# nos morros, bosques inteiros em uma peça só
	var bosques := {"bosque_1": [], "bosque_2": []}
	for i in 760:
		var p := _ponto(300, 640)
		if clareira.get_noise_2d(p.x * 0.7, p.z * 0.7) > -0.12:
			bosques["bosque_%d" % (1 + i % 2)].append(_no_relevo(p, _r.randf_range(0.85, 1.4) * remap(p.length(), 300, 640, 1.0, 1.25)))
	_espalhar(bosques, 400.0)
	# araucárias em grupos, como na natureza, e algumas sozinhas
	var pinheiros := {"araucaria_1": [], "araucaria_2": []}
	for g in 15:
		var meio := _ponto(150, 330)
		for i in _r.randi_range(1, 5):
			var p := meio + Vector3(_r.randf_range(-22, 22), 0, _r.randf_range(-22, 22))
			pinheiros["araucaria_%d" % (1 + i % 2)].append(_no_relevo(p, _r.randf_range(0.85, 1.25)))
	_espalhar(pinheiros, 220.0)
	# jerivás em volta do lago e no pasto
	var palmeiras := {"palmeira": []}
	for a: float in [0.2, 0.5, 1.9, 2.3, 3.6, 4.4, 5.5]:
		palmeiras["palmeira"].append(_em(Vector3(88, 0, -72) + Vector3(cos(a) * 34.0, 0, sin(a) * 23.0), _r.randf_range(0.85, 1.2), a * 3.0))
	for i in 12:
		palmeiras["palmeira"].append(_em(_ponto(75, 190), _r.randf_range(0.85, 1.2), _r.randf() * TAU))
	_espalhar(palmeiras, 160.0)
	# arbustos em moitas, entre a cerca e a mata
	var moitas := {"arbusto_1": [], "arbusto_2": []}
	for g in 70:
		var meio := _ponto(64, 170)
		for i in _r.randi_range(1, 4):
			moitas["arbusto_2" if g % 5 == 0 else "arbusto_1"].append(_em(meio + Vector3(_r.randf_range(-3, 3), 0, _r.randf_range(-3, 3)), _r.randf_range(0.7, 1.5), _r.randf() * TAU))
	_espalhar(moitas, 120.0)
	_chao_longe = null


var _chao_longe: TriangleMesh      # só enquanto a mata é plantada


## Em pé no chão, também onde ele já é morro.
func _no_relevo(p: Vector3, esc: float) -> Transform3D:
	var bate := _chao_longe.intersect_ray(Vector3(p.x, 900, p.z), Vector3.DOWN)
	if bate:
		p.y = maxf(0.0, bate.position.y)
	return _em(p, esc, _r.randf() * TAU)


## Muitas cópias dos modelos do horizonte, em blocos: o bloco fora da tela não é desenhado.
func _espalhar(quais: Dictionary, bloco: float) -> void:
	for nome: String in quais:
		var malha := Fazenda3D.malha("horizonte/" + nome)
		var blocos := {}
		for t: Transform3D in quais[nome]:
			(blocos.get_or_add(Vector2i(floori(t.origin.x / bloco), floori(t.origin.z / bloco)), [] as Array[Transform3D]) as Array).append(t)
		for k: Vector2i in blocos:
			var n := _multi(malha, Color.WHITE, blocos[k])
			n.material_override = null
			n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
