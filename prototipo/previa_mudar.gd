class_name PreviaMudar
extends Control
## A prévia das linhas enquanto uma construção muda de lugar: cada cano e cada esteira aparece transparente, como vai ficar,
## com a etiqueta em cima e a conta embaixo da mira. Inteira: dá para pagar. Tracejada: falta dinheiro. Interrompida: não passa.
## Escolha do Pedro no pente fino 1, item V5, modelo A. Só desenha: quem calcula o caminho e o preço é a Regra.

const TRACO := 1.15       # metros de um traço ao outro
const ESPERA := 0.06      # refaz no máximo 16 vezes por segundo

var _mundo: Node3D
var _conta: HBoxContainer
var _etiquetas := []      # [quadro, ponto no mundo]
var _era := ""
var _refeito := -1.0


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)


## linhas: {nome: "Ovos", tipo: "esteira" ou "cano", pontos: Array[Vector3] no mundo, como em Linha3D.criar,
## metros: quanto muda (negativo encurta), preco: quanto custa (negativo devolve), motivo: "" ou por que não passa}.
## A linha sem caminho leva só os pontos até onde ela chega. Pode chamar todo quadro. mundo: onde pôr os modelos.
func mostrar(mundo: Node3D, linhas: Array, dinheiro: float) -> void:
	var agora := Time.get_ticks_msec() / 1000.0
	var chave := "%s %s" % [linhas.map(func(l: Dictionary) -> Array: return [l.nome, l.tipo, l.motivo, l.preco, l.metros, l.pontos.map(func(p: Vector3) -> Vector3: return p.snappedf(0.1))]), dinheiro]
	if chave == _era or agora - _refeito < ESPERA:
		return
	esconder()
	_era = chave
	_refeito = agora
	if linhas.is_empty():
		return
	_mundo = Node3D.new()
	mundo.add_child(_mundo)
	_mundo.global_transform = Transform3D.IDENTITY
	var falta := total(linhas) > dinheiro
	for l: Dictionary in linhas:
		var q := sinal(l, falta)
		_linha(l, q)
		_etiqueta(l, q)
	_por_conta(linhas, dinheiro)
	_acompanhar()


func esconder() -> void:
	_era = ""
	_etiquetas.clear()
	for n in get_children():
		remove_child(n)
		n.queue_free()
	if is_instance_valid(_mundo):
		_mundo.queue_free()
	_mundo = null


static func total(linhas: Array) -> float:
	return linhas.reduce(func(s: float, l: Dictionary) -> float: return s + l.preco, 0.0)


## Dá para soltar aqui?
static func pode(linhas: Array, dinheiro: float) -> bool:
	return total(linhas) <= dinheiro and linhas.all(func(l: Dictionary) -> bool: return l.motivo == "")


static func sinal(l: Dictionary, falta: bool) -> String:
	return "nao" if l.motivo else "volta" if l.preco < 0.0 else "falta" if falta and l.preco > 0.0 else "ok"


func _linha(l: Dictionary, q: String) -> void:
	for p: Array[Vector3] in (_tracos(l.pontos) if q == "falta" else [l.pontos] as Array[Array]):
		if p.size() < 2:
			continue
		var n := Linha3D.criar(l.tipo, p, [false, false])
		_mundo.add_child(n)
		n.virar_previa(SinalMudar.CORES[q])


static func _tracos(pontos: Array[Vector3]) -> Array[Array]:
	var r: Array[Array] = []
	for i in pontos.size() - 1:
		var a := pontos[i]
		var b := pontos[i + 1]
		var n := maxi(1, roundi(a.distance_to(b) / TRACO))
		if a.distance_to(b) < 0.3:
			continue
		for k in n:
			r.append([a.lerp(b, (k + 0.17) / n), a.lerp(b, (k + 0.83) / n)] as Array[Vector3])
	return r


func _etiqueta(l: Dictionary, q: String) -> void:
	var h := Campo.linha(self, 9)
	SinalMudar.por(h, q, 30)
	var t := Campo.coluna(h, -4)
	var m := roundi(absf(l.metros))
	Campo.texto(t, l.nome + ("" if l.motivo or m == 0 else " %s%d m" % ["+" if l.metros > 0.0 else "\u2212", m]), 20, Campo.CLARO, 700)
	var v := "sem caminho" if l.motivo else "devolve " + Dados.dinheiro(-l.preco) if l.preco < 0.0 else Dados.dinheiro(l.preco) if l.preco > 0.0 else "sem custo"
	Campo.texto(t, v, 18, Campo.CLARO if l.motivo else (SinalMudar.CORES[q] as Color).lightened(0.3), 700)
	h.reset_size()
	_etiquetas.append([h, (_meio(l.pontos) if not l.motivo else l.pontos[-1]) + Vector3(0, 0.95, 0)])


## O meio do caminho, medido em metros.
static func _meio(p: Array[Vector3]) -> Vector3:
	var falta := 0.0
	for i in p.size() - 1:
		falta += p[i].distance_to(p[i + 1])
	falta /= 2.0
	for i in p.size() - 1:
		var d := p[i].distance_to(p[i + 1])
		if d >= falta and d > 0.0:
			return p[i].lerp(p[i + 1], falta / d)
		falta -= d
	return p[-1]


func _por_conta(linhas: Array, dinheiro: float) -> void:
	var custa := total(linhas)
	var presas := linhas.filter(func(l: Dictionary) -> bool: return l.motivo != "")
	var r := ["ok", "Mudar custa " + Dados.dinheiro(custa), "1 linha acompanha" if linhas.size() == 1 else "%d linhas acompanham" % linhas.size()]
	if presas:
		r = ["nao", "A linha de %s não passa" % presas[0].nome.to_lower() if presas.size() == 1 else "%d linhas não passam" % presas.size(), presas[0].motivo if presas.size() == 1 else ", ".join(presas.map(func(l: Dictionary) -> String: return l.nome))]
	elif custa > dinheiro:
		r = ["falta", "Faltam " + Dados.dinheiro(custa - dinheiro), "Mudar custa %s, e você tem %s" % [Dados.dinheiro(custa), Dados.dinheiro(dinheiro)]]
	elif custa < 0.0:
		r[0] = "volta"
		r[1] = "Mudar devolve " + Dados.dinheiro(-custa)
	elif custa == 0.0:
		r[1] = "Mudar não custa nada"
	_conta = Campo.linha(self, 13)
	SinalMudar.por(_conta, r[0], 44)
	var t := Campo.coluna(_conta, -3)
	Campo.texto(t, r[1], 30, Campo.CLARO, 800)
	Campo.texto(t, r[2], 19, Campo.FRACO)
	_conta.reset_size()


func _process(_dt: float) -> void:
	if _etiquetas:
		_acompanhar()


## As etiquetas seguem as linhas. Se duas caem no mesmo lugar, a de trás sobe.
func _acompanhar() -> void:
	var cam := get_viewport().get_camera_3d()
	if not cam:
		return
	_conta.position = Vector2(size.x / 2.0 - _conta.size.x / 2.0, size.y / 2.0 + 225.0)
	var postos: Array[Rect2] = []
	var ordem := _etiquetas.duplicate()
	ordem.sort_custom(func(a: Array, b: Array) -> bool: return cam.global_position.distance_squared_to(a[1]) < cam.global_position.distance_squared_to(b[1]))
	for e: Array in ordem:
		var h: Control = e[0]
		h.visible = not cam.is_position_behind(e[1])
		if not h.visible:
			continue
		var r := Rect2(cam.unproject_position(e[1]) - h.size / 2.0, h.size)
		for i in postos.size():
			for o in postos:
				if r.intersects(o):
					r.position.y = o.position.y - r.size.y - 4.0
		h.position = r.position
		postos.append(r)
