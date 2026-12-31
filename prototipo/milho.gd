class_name Milho
extends Node
## Quarta etapa: a lavoura enche o silo, e o silo serve dois destinos. O jogador escolhe quem recebe primeiro.
## Ração: vacas e galinhas dão 50% mais. Hipercalórico: um pote que vale $ 300, sem gastar leite nem ovo.
## As peças, os canos e as esteiras são de linhas.gd. Aqui fica só o que o milho faz.

const POR_LAVOURA := 12.0     # sacas por minuto
const IRRIGA := 1.5           # quanto a irrigação multiplica, nas duas lavouras
const CABE_SILO := 60.0
const PRENSA_2 := 40.0        # a extratora dupla
const MOI := 24.0             # sacas por minuto que o moinho e a extratora aguentam, cada um
const COCHO := 3.0            # sacas de ração que cada criação guarda
const POR_VACA := 1.0         # sacas por minuto
const POR_GALINHEIRO := 5.0
const RACAO := 1.5            # quanto a criação rende com ração
const VALE := 300.0           # o pote de hipercalórico
const LOTE := 4               # potes de cada vez, para a tela não encher de números
const META := 21000.0         # $ por minuto
const FIRME_S := 20.0
const CRIACAO := ["curral", "curral2", "galinheiro", "granja"]
const PRIMEIRO := ["ração primeiro", "hipercalórico primeiro", "metade para cada"]
const PO := [Color("e9a25a"), Color("c97f3c")]      # o que corre no cano da extratora

var jogo: Prototipo
var graos := 0.0
var primeiro := 0
var cocho := {}               # criação -> sacas de ração
var feitos: Array[float] = [] # quando saiu cada hipercalórico, no último minuto
var total := 0
var pronto := false
var rota := ""                # para o robô: "racao" ou "produto"
var moendo := false
var prensando := false
var _nutrida := {}           # de 0 a 1: quanto do que ela precisa está comendo
var _po := 0.0
var _firme := 0.0
var _fase := {}
var _plantas := {}


func aberto() -> bool:
	return jogo.tem.has("cento")


## Uma peça desta etapa acabou de ser colocada. Verdadeiro quando ela é daqui.
func montou(id: String, n: Node3D) -> bool:
	match id:
		"lavoura", "lavoura2":
			_plantas[id] = Fazenda3D.por(n, "fabrica/plantas_milho")
			_fase[id] = 0.4
			if id == "lavoura":
				jogo.telas.anunciar("LAVOURA DE MILHO", "Dá 12 sacas por minuto. Falta o silo para guardar")
			else:
				jogo.telas.anunciar("SEGUNDA LAVOURA", "Ligue a esteira dela no silo")
		"silo": jogo.telas.anunciar("SILO", "Agora escolha: moinho de ração ou extratora")
		"moinho": jogo.telas.anunciar("MOINHO DE RAÇÃO", "Ligue nos currais e galinheiros: eles dão 50% mais")
		"extratora": jogo.telas.anunciar("EXTRATORA", "Cada saca vira um hipercalórico de $ 300")
		_: return false
	return true


func usar(q: String) -> bool:
	if q == "silo":
		primeiro = (primeiro + 1) % PRIMEIRO.size()
		jogo.telas.avisar("No silo: " + PRIMEIRO[primeiro])
		return true
	if Linhas.tipo_de(q) in ["lavoura", "moinho", "extratora"]:
		jogo.telas.avisar(comandos(q)[0][1])
		return true
	return false


func comandos(q: String) -> Array:
	var li := jogo.linhas
	match Linhas.tipo_de(q):
		"lavoura": return [["", "%d sacas por minuto" % roundi(por_lavoura()) if li.ligada(q, "silo") else "Falta ligar no silo" if li.pecas.has("silo") else "Falta o silo. A venda tem"]]
		"silo": return [["", "%d de %d sacas" % [int(graos), int(CABE_SILO)]], ["E", "Trocar: " + PRIMEIRO[primeiro]]]
		"moinho":
			var n := _comem().size()
			return [["", "Falta ligar o silo aqui" if not li.ligada("silo", "moinho") else "Ligue no curral ou no galinheiro" if n == 0 else "Ração para %d %s" % [n, "criação" if n == 1 else "criações"] if moendo else "Cochos cheios" if graos >= 1.0 else "Esperando milho"]]
		"extratora":
			return [["", "Falta ligar o silo aqui" if not li.ligada("silo_b", "extratora") else "Falta o cano até a envasadora" if not li.ligada("extratora", "envasadora") else "%d por minuto, a %s" % [feitos.size(), Dados.dinheiro(VALE)] if prensando else "Esperando milho"]]
	return []


func por_lavoura() -> float:
	return POR_LAVOURA * (IRRIGA if jogo.tem.has("irrigacao") else 1.0)


## Quanto esta criação rende agora: comer metade do que precisa dá metade do ganho.
func rende(q: String) -> float:
	return 1.0 + (RACAO - 1.0) * _nutrida.get(q, 0.0)


func _comem() -> Array:
	return CRIACAO.filter(func(q: String) -> bool: return jogo.linhas.ligada("moinho", q))


## Sacas por minuto que as criações ligadas no moinho comem.
func come_tudo() -> float:
	return _comem().reduce(func(s: float, q: String) -> float: return s + _gasta(q), 0.0)


func _gasta(q: String) -> float:
	return jogo.linhas.vacas[q] * POR_VACA if jogo.linhas.vacas.has(q) else POR_GALINHEIRO


func passo(dt: float) -> void:
	var li := jogo.linhas
	for q: String in _plantas:
		_fase[q] = fposmod(_fase[q] + dt / 18.0, 1.0)      # cresce, é colhida e brota de novo
		_plantas[q].scale = Vector3(1, lerpf(0.3, 1.0, minf(1.0, _fase[q] * 1.25)), 1)
		if li.ligada(q, "silo"):
			var colhe := minf(CABE_SILO - graos, por_lavoura() / 60.0 * dt)
			graos += colhe
			li.fluxo.conta(q, "silo", colhe)
	for q: String in cocho:
		var quer := _gasta(q) / 60.0 * dt
		var come := minf(quer, cocho[q])
		cocho[q] -= come
		_nutrida[q] = lerpf(_nutrida.get(q, 0.0), come / quer, minf(1.0, dt / 4.0))
	var comem := _comem() if li.ligada("silo", "moinho") else []
	var vaga := 0.0
	for q: String in comem:
		vaga += COCHO - cocho.get(q, 0.0)
	var limite := MOI / 60.0 * dt
	var r := minf(limite, vaga)
	var p := (PRENSA_2 if jogo.tem.has("prensa2") else MOI) / 60.0 * dt if li.ligada("silo_b", "extratora") and li.ligada("extratora", "envasadora") and _po < LOTE else 0.0
	if r + p > graos:      # não dá para os dois: vale a escolha do jogador
		match primeiro:
			0:
				r = minf(r, graos)
				p = graos - r if p > 0.0 else 0.0
			1:
				p = minf(p, graos)
				r = minf(r, graos - p)
			2:
				var k := graos / (r + p)
				r *= k
				p *= k
	graos = maxf(0.0, graos - r - p)
	moendo = r > limite * 0.05
	prensando = p > limite * 0.05
	li.fluxo.conta("silo", "moinho", r)
	li.fluxo.conta("silo", "extratora", p)
	var antes := li.fluxo.primeiro("moinho")      # quem o jogador escolheu na junção enche o cocho antes dos outros
	if antes in comem:
		var d := minf(r, COCHO - cocho.get(antes, 0.0))
		vaga -= COCHO - cocho.get(antes, 0.0)
		cocho[antes] = cocho.get(antes, 0.0) + d
		li.fluxo.conta("moinho", antes, d)
		r -= d
		comem = comem.filter(func(q: String) -> bool: return q != antes)
	for q: String in comem:
		var d: float = r * (COCHO - cocho.get(q, 0.0)) / maxf(vaga, 0.0001)
		cocho[q] = cocho.get(q, 0.0) + d
		li.fluxo.conta("moinho", q, d)
	_po += p
	if _po >= LOTE and jogo.e2.vaga_no_palete() >= LOTE:
		_po -= LOTE
		var ps: Array[Dictionary] = []
		for i in LOTE:
			ps.append({"ovo": false, "hiper": true, "auto": true, "valor": VALE})
			feitos.append(jogo.tempo)
		jogo.e2.envasar(ps)
		jogo.potes_feitos += LOTE
		total += LOTE
		li.fluxo.conta("extratora", "envasadora", LOTE)
		jogo.telas.flutuar("+%d hipercalóricos" % LOTE, li.pecas.extratora.to_global(Vector3(0, 3.2, 0)), Color("ffd84d"), 1.4)
	while feitos and feitos[0] < jogo.tempo - 60.0:
		feitos.pop_front()
	if aberto() and not pronto:
		_firme = _firme + dt if valor() >= META else 0.0
		if _firme >= FIRME_S:
			pronto = true
			jogo.anotar("dinheiro", "%s por minuto" % Dados.dinheiro(META))
			jogo.tem["porto"] = true
			jogo.terminar()


## Quanto a fábrica vale por minuto no ritmo de agora: o whey, o ovo que entra nele e o hipercalórico, até onde a caminhonete leva.
func valor() -> float:
	var t := jogo.linhas.taxas()
	var w: float = minf(t["Leite"], t["Misturador"])
	var o: float = minf(w, t["Ovos"])
	var m := float(feitos.size())
	return (Prototipo.WHEY * (o * jogo.e2.ovo_vale() + w - o) + m * VALE) * minf(1.0, t["Caminhonete"] / maxf(w + m, 1.0))


## O que a tela sugere: até o silo é um caminho só. Depois, quem escolhe é o jogador.
func sugestao() -> Dictionary:
	var ids := ["lavoura", "silo"]
	if jogo.tem.has("silo"):
		if rota == "racao" or rota == "" and jogo.tem.has("moinho"):
			ids = ["moinho", "turbo", "extratora", "lavoura2", "irrigacao"]
		elif rota == "produto" or jogo.tem.has("extratora"):
			ids = ["extratora", "lavoura2", "irrigacao", "moinho", "turbo"]
	for id: String in ids:
		if not jogo.comprado(id):
			return Prototipo.COMPRAS.filter(func(c: Dictionary) -> bool: return c.id == id)[0]
	return {}


## Está na hora de escolher entre a ração e o hipercalórico?
func escolhe() -> bool:
	return aberto() and jogo.tem.has("silo") and not jogo.comprado("moinho") and not jogo.comprado("extratora")


func _process(dt: float) -> void:
	if jogo.parado:
		return
	var ps := jogo.linhas.pecas
	if ps.has("silo"):
		ps.silo.get_node("nivel").scale.y = maxf(0.02, graos / CABE_SILO)
	if moendo:
		ps.moinho.get_node("pedra").rotation.y += dt * 4.0
	if prensando:
		ps.extratora.get_node("rosca").rotation.y += dt * 5.0
