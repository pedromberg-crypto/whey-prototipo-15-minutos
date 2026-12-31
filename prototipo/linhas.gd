class_name Linhas
extends Node3D
## Terceira etapa: a fábrica roda sozinha. Receptor de leite, depósito de ovos, e os canos e esteiras que o jogador liga à mão.
## Os comandos são os do jogo: segurar o botão esquerdo, arrastar e soltar. O direito cancela. R vira a esquina.

const PRECO_METRO := 40.0
const CABE_LEITE := 240.0
const CABE_OVOS := 48
const VAZAO := 12.0           # litros por segundo da vaca para o receptor
const OVO_ANDA_S := 0.4       # segundos entre dois ovos que entram no depósito
const PACIENCIA_S := 5.0      # quanto a panela espera encher antes de aceitar menos leite
const IMA := 1.5              # a que distância a ponta gruda na entrada ou na saída
const LONGE := 14.0           # até onde dá para mirar no chão
const ALTO := {"cano": 0.45, "esteira": 0.62}
const LARGO := {"cano": 0.4, "esteira": 1.0}
const LIGA := {"cano": [["vaca", "receptor"], ["receptor", "panela"]], "esteira": [["galinheiro", "deposito"], ["deposito", "panela"]]}
const NOMES := {"vaca": "da ordenhadeira", "receptor": "do receptor", "panela": "do misturador", "galinheiro": "do galinheiro", "deposito": "do depósito"}
const LUGARES := {
	"receptor": [Vector3(-3.5, 0, -36.5), Vector3(-1, 0, -34), Vector3(2, 0, -36), Vector3(-4, 0, -30), Vector3(4, 0, -26)],
	"deposito": [Vector3(-9, 0, -36.5), Vector3(-9.5, 0, -32), Vector3(-7, 0, -30), Vector3(-12, 0, -28), Vector3(-4, 0, -24)]}
const LEITE_ENTRA := Vector3(-4.6, 0, -42.6)
const OVO_ENTRA := Vector3(-9.2, 0, -42.6)

var jogo: Prototipo
var pecas := {}               # receptor e deposito
var corpos := {}
var marcas := {}
var leite := 0.0
var ovos := 0
var linhas: Array[Dictionary] = []      # {tipo, de, sai, para, pontos, nos, pago}. para vazio: ainda solta
var lote_auto := false        # o leite que está na panela veio pelo cano
var metros := 0
var vira := false
var _traco := {}              # o trecho na mão: {linha, novo}
var _espera := 0.0
var _anda := 0.0
var _corre := 0.0
var _moldes: Array[MeshInstance3D] = []
var _sinais := {}
var _na_mao := {}


func _ready() -> void:
	for i in 2:
		var m := Malhas.caixa(self, Vector3.ONE, Vector3.ZERO, Color.WHITE)
		m.visible = false
		_moldes.append(m)
	var c := Formas.grupo(jogo.camera, Vector3(0.42, -0.38, -0.8))
	Formas.vara(c, Vector3(0, 0, 0.3), Vector3(-0.12, 0.05, -0.35), 0.06, Color("4aa3cf"))
	Formas.vara(c, Vector3(-0.11, 0.045, -0.31), Vector3(-0.125, 0.052, -0.37), 0.085, Color("142b38"))
	_na_mao.cano = c
	var e := Fazenda3D.por(jogo.camera, "pecas/esteira_1", Vector3(0.45, -0.55, -0.85))
	e.scale = Vector3.ONE * 0.36
	e.rotation_degrees = Vector3(12, 20, 0)
	_na_mao.esteira = e


# ------------------------------------------------------------------ peças

func comprar(id: String) -> void:
	var onde: Vector3 = LUGARES[id][-1]
	for p: Vector3 in LUGARES[id]:
		if jogo.vago(Transform3D(Basis(), p), Vector3(2.4, 1.4, 4.0)) and not tapa(p, 2.4, ""):
			onde = p
			break
	var n := Fazenda3D.por(self, "pecas/receptor_1" if id == "receptor" else "fabrica/deposito_ovos_1", onde)
	pecas[id] = n
	corpos[id] = Formas.parede(n, Vector3(2.0, 2.6, 2.0), Vector3(0, 1.3, 0))
	marcas[id] = Malhas.cilindro(n, 1.7, 0.02, Vector3(0, 0.05, 0), Color.WHITE)
	marcas[id].visible = false
	_mostrar()
	if id == "receptor":
		jogo.telas.anunciar("RECEPTOR DE LEITE", "Tecla 6: ligue a ordenhadeira nele, e ele no misturador")
	else:
		jogo.telas.anunciar("DEPÓSITO DE OVOS", "Tecla 7: ligue o galinheiro nele, e ele no misturador")


func alvos() -> Array:
	return pecas.keys().map(func(q: String) -> Array: return [q, pecas[q].to_global(Vector3(0, 1.1, 0))])


func no_chao() -> Array:
	return pecas.values().map(func(n: Node3D) -> Rect2: return Rect2(n.position.x - 1.6, n.position.z - 1.6, 3.2, 3.2))


## No tamanho exato, para o gramado abrir a terra em volta.
func construido() -> Array:
	return pecas.values().map(func(n: Node3D) -> Array: return [Transform2D(-n.global_rotation.y, Vector2(n.global_position.x, n.global_position.z)), Vector2(2.0, 2.0)])


## Guarda ali o que o jogador trouxe na mão. Serve enquanto falta ligar um lado.
func usar(q: String) -> void:
	if q == "receptor":
		var l := cabe_da_mao()
		if l < 0.1:
			jogo.telas.avisar("O receptor tem %d de %d L" % [int(leite), int(CABE_LEITE)])
			return
		var falta := l
		for f: String in ["carrinho", "balde"]:
			var sai := minf(jogo.cargas[f], falta)
			if sai > 0.0:
				jogo._misturar("receptor", leite, sai, jogo.capim.get(f, 0.0))
				leite += sai
				jogo.cargas[f] -= sai
				falta -= sai
		jogo._mostrar_carga()
	else:
		var n := mini(jogo.e2.ovos_cesta, CABE_OVOS - ovos)
		if n <= 0:
			jogo.telas.avisar("O depósito tem %d de %d ovos" % [ovos, CABE_OVOS])
			return
		ovos += n
		jogo.e2.ovos_cesta -= n
	_mostrar()


func cabe_da_mao() -> float:
	return minf(jogo.cargas.carrinho + jogo.cargas.balde, CABE_LEITE - leite)


# ------------------------------------------------------------------ entradas e saídas

## As pontas onde este tipo de linha encosta. Só o que já existe.
func portas(tipo: String) -> Array[Dictionary]:
	var l: Array[Dictionary] = []
	for par: Array in LIGA[tipo]:
		for i in 2:
			var p := porta(tipo, par[i], i == 0)
			if p:
				l.append(p)
	return l


func porta(tipo: String, q: String, sai: bool) -> Dictionary:
	var pos := Vector3.ZERO
	match q:
		"vaca": pos = jogo.vaca_em(Vector3(1.7, 0, 2.3))
		"galinheiro":
			if not jogo.e2.casa_das_galinhas():
				return {}
			pos = jogo.e2.casa_das_galinhas().to_global(Vector3(2.6, 0, -0.2))
		"panela": pos = LEITE_ENTRA if tipo == "cano" else OVO_ENTRA
		_:
			if not pecas.has(q):
				return {}
			pos = pecas[q].to_global(Vector3(-0.5, 0, -1.6 if sai else 1.6))
	pos.y = 0.0
	return {"q": q, "sai": sai, "pos": pos}


func _ocupada(tipo: String, p: Dictionary) -> bool:
	return linhas.any(func(l: Dictionary) -> bool: return l.tipo == tipo and (l.de == p.q and l.sai == p.sai or l.para == p.q and l.sai != p.sai))


## Dá para ligar a linha que começou ali com esta outra ponta?
func _combina(l: Dictionary, p: Dictionary) -> bool:
	if p.sai == l.sai or _ocupada(l.tipo, p):
		return false
	return ([l.de, p.q] if l.sai else [p.q, l.de]) in LIGA[l.tipo]


func ligada(de: String, para: String) -> bool:
	return linhas.any(func(l: Dictionary) -> bool: return l.para != "" and ([l.de, l.para] if l.sai else [l.para, l.de]) == [de, para])


## Quantas das quatro ligações já estão feitas.
func ligadas() -> int:
	return linhas.filter(func(l: Dictionary) -> bool: return l.para != "").size()


# ------------------------------------------------------------------ desenhar

func tipo_na_mao() -> String:
	return jogo.ferramenta if jogo.ferramenta in LIGA else ""


## Onde o jogador mira no chão.
func mira() -> Vector3:
	var de := jogo.camera.global_position
	var d := -jogo.camera.global_basis.z
	var plano := Vector2(d.x, d.z)
	var t := -de.y / d.y if d.y < -0.02 else INF
	t = minf(t, LONGE / maxf(plano.length(), 0.01))
	return Vector3(de.x + d.x * t, 0, de.z + d.z * t)


## O fim do trecho: gruda na entrada ou na saída que serve.
func _fim(l: Dictionary) -> Dictionary:
	var m := mira()
	var melhor := {"pos": m, "q": ""}
	var perto := IMA
	for p in portas(l.tipo):
		if _combina(l, p) and p.pos.distance_to(m) < perto:
			perto = p.pos.distance_to(m)
			melhor = p
	return melhor


## Uma ponta solta, ou uma entrada ou saída livre, perto da mira.
func _comeco(tipo: String) -> Dictionary:
	var m := mira()
	var perto := IMA
	var achou := {}
	for l in linhas:
		if l.tipo == tipo and l.para == "" and l.pontos[-1].distance_to(m) < perto:
			perto = l.pontos[-1].distance_to(m)
			achou = l
	for p in portas(tipo):
		if not _ocupada(tipo, p) and p.pos.distance_to(m) < perto:
			perto = p.pos.distance_to(m)
			achou = {"tipo": tipo, "de": p.q, "sai": p.sai, "para": "", "pontos": [p.pos], "nos": [], "pago": 0.0}
	return achou


func apertou() -> void:
	if _traco:
		return
	var l := _comeco(tipo_na_mao())
	if l:
		_traco = {"linha": l, "novo": true}
	else:
		jogo.telas.avisar("Comece em uma SAÍDA amarela ou em uma ENTRADA azul")


## Soltou no mesmo lugar: só marcou o começo. Soltou longe: constrói o trecho.
func soltou() -> void:
	if not _traco:
		return
	var l: Dictionary = _traco.linha
	var f := _fim(l)
	if f.pos.distance_to(l.pontos[-1]) < 0.8:
		_traco.novo = false
		return
	_traco.novo = false
	var erro := construir(l, f, vira)
	if erro:
		jogo.telas.avisar(erro)
	elif l.para:
		_traco = {}
	vira = false


## O botão direito larga o trecho. Sem trecho na mão, guarda a linha mirada e devolve o dinheiro.
func cancelar() -> void:
	if _traco:
		_traco = {}
		return
	var m := mira()
	for l in linhas:
		if l.tipo == tipo_na_mao():
			for i in l.pontos.size() - 1:
				if Geometry3D.get_closest_point_to_segment(m, l.pontos[i], l.pontos[i + 1]).distance_to(m) < 0.8:
					jogo.telas.avisar("%s de volta: %s" % ["Cano" if l.tipo == "cano" else "Esteira", Dados.dinheiro(l.pago)])
					_guardar(l)
					return


func largar() -> void:
	_traco = {}


## O caminho reto, ou com uma esquina. Começa pelo lado mais comprido, ou pelo outro se o jogador virou.
func caminho(a: Vector3, b: Vector3, virado: bool) -> Array[Vector3]:
	var d := (b - a).abs()
	if minf(d.x, d.z) < 0.35:
		return [a, b]
	return [a, Vector3(b.x, 0, a.z) if (d.x > d.z) != virado else Vector3(a.x, 0, b.z), b]


static func _comprido(c: Array) -> float:
	var s := 0.0
	for i in c.size() - 1:
		s += c[i].distance_to(c[i + 1])
	return s


static func preco(c: Array) -> float:
	return ceilf(_comprido(c) - 0.01) * PRECO_METRO


func cabe(tipo: String, c: Array[Vector3]) -> bool:
	for i in c.size() - 1:
		var d := c[i + 1] - c[i]
		if absf(c[i + 1].x) > 47.0 or absf(c[i + 1].z) > 47.0:
			return false
		if not jogo.vago(Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)), (c[i] + c[i + 1]) / 2.0), Vector3(LARGO[tipo] * 0.9, 1.2, d.length())):
			return false
	return true


## Vazio quando deu certo. Senão, o motivo.
func construir(l: Dictionary, f: Dictionary, virado: bool) -> String:
	var c := caminho(l.pontos[-1], f.pos, virado)
	if not cabe(l.tipo, c):
		return "Tem alguma coisa no caminho. R vira a esquina, ou faça em pedaços"
	var custa := preco(c)
	if jogo.dinheiro < custa:
		return "Faltam %s para este trecho" % Dados.dinheiro(ceilf(custa - jogo.dinheiro))
	jogo.dinheiro -= custa
	l.pago += custa
	metros += roundi(custa / PRECO_METRO)
	c.remove_at(0)
	l.pontos.append_array(c)
	l.para = f.q
	if l not in linhas:
		linhas.append(l)
	_desenhar(l)
	if l.para:
		jogo.anotar("ligou_%s_%s" % [l.de, l.para], "Ligou %s %s ao %s" % ["o cano" if l.tipo == "cano" else "a esteira", NOMES[l.de if l.sai else l.para], NOMES[l.para if l.sai else l.de].substr(3)])
		if ligadas() == 4:
			jogo.telas.anunciar("TUDO LIGADO!", "Solte as ferramentas: agora a fábrica trabalha")
		else:
			jogo.telas.avisar("Ligado! Faltam %d" % (4 - ligadas()))
		jogo.relatorio()
	return ""


func _guardar(l: Dictionary) -> void:
	jogo.dinheiro += l.pago
	for n: Node in l.nos:
		n.queue_free()
	linhas.erase(l)


## A peça mudou de lugar: as linhas dela voltam para a mão, com o dinheiro.
func mudou(q: String) -> void:
	var volta := 0.0
	for l in linhas.duplicate():
		if l.de == q or l.para == q:
			volta += l.pago
			_guardar(l)
	if volta > 0.0:
		jogo.telas.avisar("As ligações foram guardadas: %s de volta. É só ligar de novo" % Dados.dinheiro(volta))


## Tem linha passando por aqui? As da própria peça não contam.
func tapa(meio: Vector3, largo: float, menos: String) -> bool:
	for l in linhas:
		if menos == "" or l.de != menos and l.para != menos:
			for i in l.pontos.size() - 1:
				if Geometry3D.get_closest_point_to_segment(Vector3(meio.x, 0, meio.z), l.pontos[i], l.pontos[i + 1]).distance_to(Vector3(meio.x, 0, meio.z)) < largo / 2.0 + 0.4:
					return true
	return false


# ------------------------------------------------------------------ aparência

## O caminho do que passa, no alto da linha e no sentido certo. Na cozinha, sobe até a panela.
func _trilho(l: Dictionary) -> Array[Vector3]:
	var c: Array[Vector3] = []
	for p: Vector3 in l.pontos:
		c.append(p + Vector3(0, ALTO[l.tipo], 0))
	if l.de == "panela" and not l.sai:
		c.reverse()
	elif not l.sai:
		c.reverse()
	if "panela" in [l.de, l.para]:
		var boca := Prototipo.FOGAO + Formas.PANELA
		if l.tipo == "cano":
			c.append(Vector3(LEITE_ENTRA.x, 1.9, LEITE_ENTRA.z))
			c.append(Vector3(boca.x + 0.3, 1.9, LEITE_ENTRA.z))
			c.append(Vector3(boca.x + 0.3, 1.9, boca.z + 0.2))
			c.append(Vector3(boca.x + 0.3, 1.45, boca.z + 0.2))
		else:
			c.append(Vector3(boca.x - 0.35, 1.5, boca.z + 0.2))
	return c


func _desenhar(l: Dictionary) -> void:
	for n: Node in l.nos:
		n.queue_free()
	l.nos = []
	var n := Formas.grupo(self)
	l.nos.append(n)
	var c := _trilho(l)
	l.trilho = c
	if l.tipo == "cano":
		for i in c.size() - 1:
			Formas.vara(n, c[i], c[i + 1], 0.11, Color("4aa3cf"))
			Malhas.esfera(n, 0.125, c[i + 1], Color("4aa3cf"))
			if c[i].y < 0.5 and c[i + 1].y < 0.5:
				var passos := maxi(1, roundi(c[i].distance_to(c[i + 1]) / 2.0))
				for k in passos:
					var p := c[i].lerp(c[i + 1], (k + 0.5) / passos)
					Malhas.caixa(n, Vector3(0.1, p.y, 0.1), Vector3(p.x, p.y / 2.0, p.z), Color("142b38"))
		for p: Vector3 in [c[0], c[-1]]:
			Malhas.esfera(n, 0.17, p, Color("142b38"))
	else:
		for i in c.size() - 1:
			var a := c[i]
			var b := c[i + 1]
			var d := (b - a).normalized()
			if i > 0 and absf(b.y - a.y) < 0.1:
				a += d * 0.5
			if i < c.size() - 2 and absf(c[i + 2].y - b.y) < 0.1:
				b += d * 0.5
			var q := maxi(1, roundi(a.distance_to(b)))
			for k in q:
				var e := Fazenda3D.por(n, "pecas/esteira_1", a.lerp(b, (k + 0.5) / q))
				e.basis = Basis.looking_at(d) * Basis.from_scale(Vector3(1.0 if absf(d.y) < 0.05 else 0.6, 1, a.distance_to(b) / q))
				e.position -= e.basis.y * ALTO.esteira
	if l.para == "":
		Malhas.esfera(n, 0.24, l.pontos[-1] + Vector3(0, ALTO[l.tipo], 0), Color("f08a24"))
		return
	# o que passa: gotas de leite ou ovos
	var vai := Formas.grupo(n)
	vai.name = "vai"
	for k in maxi(2, roundi(_comprido(c) / 1.6)):
		var m := Malhas.esfera(vai, 0.17 if l.tipo == "cano" else 0.11, Vector3.ZERO, Formas.LEITE if l.tipo == "cano" else Color("f1d9b5"))
		if l.tipo == "esteira":
			m.scale = Vector3(1, 1.25, 1)


static func _no_trilho(c: Array, s: float) -> Vector3:
	for i in c.size() - 1:
		var t: float = c[i].distance_to(c[i + 1])
		if s <= t:
			return c[i].lerp(c[i + 1], s / maxf(t, 0.001))
		s -= t
	return c[-1]


## Está passando alguma coisa por esta linha agora?
func _passa(l: Dictionary) -> bool:
	match l.de if l.sai else l.para:
		"vaca": return leite < CABE_LEITE
		"receptor": return leite >= 1.0
		"galinheiro": return ovos < CABE_OVOS
	return ovos > 0


func _mostrar() -> void:
	for q: String in pecas:
		var parte := leite / CABE_LEITE if q == "receptor" else float(ovos) / CABE_OVOS
		for i in 4:
			(pecas[q].get_node(("nivel_%d" if q == "receptor" else "ovos_%d") % (i + 1)) as Node3D).visible = parte > i / 4.0 + 0.01


func _process(dt: float) -> void:
	var tipo := tipo_na_mao()
	for t: String in _na_mao:
		_na_mao[t].visible = t == tipo
	_mostrar_sinais(tipo)
	_mostrar_molde(tipo)
	if jogo.parado:
		return
	_corre += dt * 1.6
	for l in linhas:
		if l.para:
			var vai: Node3D = l.nos[0].get_node("vai")
			vai.visible = _passa(l)
			var total := _comprido(l.trilho)
			for i in vai.get_child_count():
				vai.get_child(i).position = _no_trilho(l.trilho, fposmod(_corre + i * total / vai.get_child_count(), total)) + Vector3(0, 0.0 if l.tipo == "cano" else 0.12, 0)
	_mostrar()


## Com o cano ou a esteira na mão, cada ponta livre ganha um disco e um nome.
func _mostrar_sinais(tipo: String) -> void:
	for s: Node3D in _sinais.values():
		s.visible = false
	if tipo == "" or jogo.parado:
		return
	for p in portas(tipo):
		if _ocupada(tipo, p) or _traco and not _combina(_traco.linha, p):
			continue
		var k := "%s %s %s" % [tipo, p.q, p.sai]
		if not _sinais.has(k):
			var g := Formas.grupo(self)
			var cor := Color("f2b632") if p.sai else Color("3d9bd6")
			Malhas.cilindro(g, 0.6, 0.04, Vector3(0, 0.05, 0), cor)
			var t := Malhas.texto(g, "%s\n%s" % ["SAÍDA" if p.sai else "ENTRADA", NOMES[p.q]], Vector3(0, 1.5, 0), 64, cor)
			t.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			t.no_depth_test = true
			t.shaded = false
			t.outline_size = 18
			t.outline_modulate = Color("2a1a0e")
			_sinais[k] = g
		_sinais[k].position = p.pos
		_sinais[k].visible = true
		_sinais[k].get_child(1).scale = Vector3.ONE * clampf(jogo.camera.global_position.distance_to(p.pos) / 9.0, 0.6, 3.0)


func _mostrar_molde(tipo: String) -> void:
	for m in _moldes:
		m.visible = false
	if tipo == "" or not _traco or jogo.parado:
		return
	var c := _trecho()
	var ok := cabe(tipo, c) and jogo.dinheiro >= preco(c)
	for i in c.size() - 1:
		var d := c[i + 1] - c[i]
		if d.length() > 0.05:
			_moldes[i].visible = true
			_moldes[i].basis = Basis(Vector3.UP, atan2(d.x, d.z)) * Basis.from_scale(Vector3(LARGO[tipo], ALTO[tipo], d.length()))
			_moldes[i].position = (c[i] + c[i + 1]) / 2.0 + Vector3(0, ALTO[tipo] / 2.0, 0)
			_moldes[i].material_override = Malhas.material(Color(0.25, 0.8, 0.3, 0.55) if ok else Color(0.9, 0.2, 0.15, 0.55), 0.0, true)


func _trecho() -> Array[Vector3]:
	return caminho(_traco.linha.pontos[-1], _fim(_traco.linha).pos, vira)


func comandos() -> Array:
	var tipo := tipo_na_mao()
	if not _traco:
		if linhas.filter(func(l: Dictionary) -> bool: return l.tipo == tipo and l.para != "").size() == 2:
			return [["", "Tudo ligado"], ["Botão direito", "Guardar esta linha"]]
		return [["Segure o esquerdo", "Puxar de uma SAÍDA até uma ENTRADA"], ["Botão direito", "Guardar uma linha"]]
	var c := _trecho()
	if c[0].distance_to(c[-1]) < 0.8:
		return [["", "Ande e mire até onde quer levar"], ["Botão direito", "Largar"]]
	var chega: bool = _fim(_traco.linha).q != ""
	var cs := [["Solte" if _traco.novo else "Clique", "%s: %s" % ["Ligar" if chega else "Pôr até aqui", Dados.dinheiro(preco(c))]]]
	if not cabe(tipo, c):
		cs = [["", "Tem alguma coisa no caminho"]]
	elif jogo.dinheiro < preco(c):
		cs = [["", "Custa %s: faltam %s" % [Dados.dinheiro(preco(c)), Dados.dinheiro(ceilf(preco(c) - jogo.dinheiro))]]]
	if c.size() > 2:
		cs.append(["R", "Virar a esquina"])
	return cs + [["Botão direito", "Largar"]]


# ------------------------------------------------------------------ passo

func passo(dt: float) -> void:
	if ligada("vaca", "receptor"):
		var l := minf(minf(jogo.tanque, VAZAO * dt), CABE_LEITE - leite)
		if l > 0.0:
			jogo._misturar("receptor", leite, l, jogo.e2.capim_em(jogo.vaca_em()))
			jogo.tanque -= l
			leite += l
	_anda += dt
	if _anda >= OVO_ANDA_S and ligada("galinheiro", "deposito") and jogo.e2.ovos_ninho > 0 and ovos < CABE_OVOS:
		_anda = 0.0
		jogo.e2.ovos_ninho -= 1
		ovos += 1
	if jogo.na_panela <= 0.0 and ligada("receptor", "panela"):
		var cabem := minf(jogo.cabe_panela(), (jogo.cabe_balcao() - jogo.potes_balcao) * Prototipo.LITROS_POTE)
		var l := floorf((minf(leite, cabem) + 0.001) / Prototipo.LITROS_POTE) * Prototipo.LITROS_POTE
		_espera = _espera + dt if l > 0.0 else 0.0
		if l > 0.0 and (l >= jogo.cabe_panela() or _espera >= PACIENCIA_S):
			_espera = 0.0
			jogo._misturar("panela", 0.0, l, jogo.capim.get("receptor", 0.0))
			leite -= l
			jogo.na_panela = l
			jogo.mexido = 0.0
			lote_auto = true
	if jogo.na_panela > 0.0 and ovos > 0 and ligada("deposito", "panela"):
		var n := clampi(roundi(jogo.na_panela / Prototipo.LITROS_POTE) - jogo.e2.ovos_panela, 0, ovos)
		ovos -= n
		jogo.e2.ovos_panela += n


## O pote que sai agora foi feito sem ninguém pôr a mão?
func sem_mao() -> bool:
	return lote_auto and ligadas() == 4


## Para os testes: liga do jeito mais simples que couber.
func ligar(tipo: String, de: String, para: String) -> String:
	var a := porta(tipo, de, true)
	var b := porta(tipo, para, false)
	if not a or not b:
		return "falta peça"
	var l := {"tipo": tipo, "de": de, "sai": true, "para": "", "pontos": [a.pos], "nos": [], "pago": 0.0}
	for virado: bool in [false, true]:
		if cabe(tipo, caminho(a.pos, b.pos, virado)):
			return construir(l, b, virado)
	for x: float in [2.0, -2.0, 4.0, -4.0, 7.0, -7.0]:
		for p: Vector3 in [a.pos + Vector3(x, 0, 0), a.pos + Vector3(0, 0, x), b.pos + Vector3(x, 0, 0), b.pos + Vector3(0, 0, x)]:
			for virado: bool in [false, true]:
				for outro: bool in [false, true]:
					var c1 := caminho(a.pos, p, virado)
					var c2 := caminho(p, b.pos, outro)
					if cabe(tipo, c1) and cabe(tipo, c2):
						if jogo.dinheiro < preco(c1) + preco(c2):
							return "Faltam para dois trechos"
						construir(l, {"pos": p, "q": ""}, virado)
						return construir(l, b, outro)
	return "sem caminho"
