class_name Completa
extends RefCounted
## A fazenda completa: oito linhas de produção, da mais simples à mais avançada, já ligadas e produzindo.
## Serve para ver os números ao vivo e ajustar. Não faz parte da partida normal: o dinheiro não acaba e nada fica trancado.
## As cinco primeiras andam de sul para norte: a lavoura no fundo, os caminhões na frente.
## As de soja, amendoim e peixe ficam no canto sudoeste e andam de leste para oeste.

const LINHAS := [
	{"nome": "Linha 1", "diz": "leite e ovos", "x": -35.8, "nivel": 1, "curral": 2, "vacas": 5, "granja": 4},
	{"nome": "Linha 2", "diz": "as mesmas máquinas, nível 2", "x": -20.6, "nivel": 2, "curral": 2, "vacas": 8, "granja": 5, "leste": 4.1},
	{"nome": "Linha 3", "diz": "com milho e ração", "x": -4.4, "nivel": 3, "curral": 3, "vacas": 8, "granja": 5, "milho": true},
	{"nome": "Linha 4", "diz": "com hipercalórico, refino e caixas", "nobre": true, "x": 14.2, "nivel": 4, "curral": 4, "vacas": 10, "granja": 5, "milho": true, "extratora": true},
	{"nome": "Linha 5", "diz": "tudo no nível 5", "nobre": true, "x": 33.6, "nivel": 5, "curral": 5, "vacas": 14, "granja": 5, "milho": true, "extratora": true}]

const OESTE := PI / 2.0      # a máquina virada: entra pelo leste, sai pelo oeste
const BEIRA := -47.0         # por onde saem os caminhões do canto
## peças: [chave, tipo, lugar, giro]. ligar: [linha, de, para]
const CANTO := [
	{"nome": "Linha 6", "diz": "soja, proteína sem animal", "grao": "soja", "nivel": 3,
		"pecas": [["lavoura", Vector3(-12, 0, 43), 0.0], ["silo", Vector3(-12, 0, 36), 0.0], ["moinho", Vector3(-18, 0, 30), OESTE], ["misturador", Vector3(-23.2, 0, 31), OESTE], ["envase", Vector3(-28.8, 0, 32), OESTE], ["doca", Vector3(-34.6, 0, 32), OESTE]],
		"ligar": [["esteira", "lavoura", "silo"], ["esteira", "silo", "moinho"], ["esteira", "moinho", "misturador"], ["cano", "misturador", "envase"], ["esteira", "envase", "doca"]]},
	{"nome": "Linha 7", "diz": "peixe: ômega-3 e colágeno", "nivel": 3,
		"pecas": [["tanque", Vector3(-19, 0, 36), OESTE], ["prensa", Vector3(-24.4, 0, 37), OESTE], ["envase", Vector3(-29.4, 0, 37), OESTE], ["doca", Vector3(-34.6, 0, 37), OESTE]],
		"ligar": [["esteira", "tanque", "prensa"], ["cano", "prensa", "envase_b"], ["cano", "prensa_b", "envase"], ["esteira", "envase", "doca"]]},
	{"nome": "Linha 8", "diz": "amendoim, a mais curta", "grao": "amendoim", "nivel": 3,
		"pecas": [["lavoura", Vector3(-18.2, 0, 43), OESTE], ["extratora", Vector3(-24.4, 0, 43), OESTE], ["envase", Vector3(-29.4, 0, 43), OESTE], ["doca", Vector3(-34.6, 0, 43), OESTE]],
		"ligar": [["esteira", "lavoura", "extratora"], ["cano", "extratora", "envase_b"], ["esteira", "envase", "doca"]]}]


static func montar(jogo: Prototipo) -> void:
	var pl := jogo.planta
	var li := jogo.linhas
	pl.ligada = true
	li._calado = true
	var ligar := []
	for x: Dictionary in LINHAS:
		var n: int = x.nivel
		var c: float = -4.0 if x.curral == 2 else -4.5 if x.curral == 3 else -5.0      # o meio do curral, a partir do meio da linha
		var g: float = x.get("leste", 5.3 if x.curral == 5 else 4.85 if x.curral == 4 else 4.5)      # e o do galinheiro, com espaço para a curva da esteira
		var q := {}
		q.curral = pl.por("curral", Vector3(x.x + c, 0, 19), x.curral)
		pl.fichas[q.curral].vacas = x.vacas
		pl._por_vacas(q.curral)
		q.granja = pl.por("granja", Vector3(x.x + g, 0, 20), x.granja)
		q.receptor = pl.por("receptor", Vector3(x.x + c, 0, 9.5), n)
		q.deposito = pl.por("deposito", Vector3(x.x + g, 0, 8.2 if x.has("nobre") else 9.5), n)
		q.misturador = pl.por("misturador", Vector3(x.x + 1.0, 0, 2.5), n)
		var nobre: bool = x.has("nobre")
		var z: float = -9.5 if nobre else -4.5      # da envasadora: a refinadora vem antes dela
		q.envase = pl.por("envase", Vector3(x.x, 0, z), n)
		q.doca = pl.por("doca", Vector3(x.x, 0, -20.5 if nobre else -10.5), n)
		if nobre:
			q.organizador = pl.por("organizador", Vector3(x.x + g, 0, 12.9), n)
			ligar.append_array([["esteira", q.granja, q.organizador], ["esteira", q.organizador, q.deposito]])
			q.refinadora = pl.por("refinadora", Vector3(x.x + 1.0, 0, -3.5), n)
			q.encaixotadora = pl.por("encaixotadora", Vector3(x.x, 0, -15.0), n)
		if not nobre:
			ligar.append(["esteira", q.granja, q.deposito])
		ligar.append_array([["cano", q.curral, q.receptor], ["cano", q.receptor, q.misturador], ["esteira", q.deposito, q.misturador], ])
		ligar.append_array([["cano", q.misturador, q.refinadora], ["cano", q.refinadora, q.envase], ["esteira", q.envase, q.encaixotadora], ["esteira", q.encaixotadora, q.doca]] if nobre else [["cano", q.misturador, q.envase], ["esteira", q.envase, q.doca]])
		if x.has("milho"):
			q.lavoura = pl.por("lavoura", Vector3(x.x, 0, 43), n)
			q.silo = pl.por("silo", Vector3(x.x, 0, 36), n)
			q.moinho = pl.por("moinho", Vector3(x.x, 0, 30.5), n)
			ligar.append_array([["esteira", q.lavoura, q.silo], ["esteira", q.silo, q.moinho], ["esteira", q.moinho, q.curral], ["esteira", q.moinho, q.granja]])
		if x.has("extratora"):
			q.extratora = pl.por("extratora", Vector3(x.x - 7.5, 0, 30.5), n)
			var beira: float = x.x + c - Maquinas.CURRAL_M[x.curral - 1] / 2.0 - 0.7      # o cano desce rente ao curral
			ligar.append_array([["esteira", q.silo + "_b", q.extratora], ["cano", q.extratora, q.envase + "_b", [Vector3(beira, 0, 27.5), Vector3(beira, 0, z + 3.0)]]])
		_faixa(jogo, x, q, Vector3(x.x, 6.4, -22.0 if nobre else -12.0))
	for x: Dictionary in CANTO:
		var q := {}
		for p: Array in x.pecas:
			q[p[0]] = pl.por(p[0], p[1], x.nivel, p[2])
		if x.has("grao"):
			pl.fichas[q.lavoura].grao = x.grao
			pl._semear(q.lavoura)
		pl.fichas[q.doca].beira = BEIRA
		for p: Array in x.ligar:
			ligar.append([p[0], q[p[1].trim_suffix("_b")] + ("_b" if p[1].ends_with("_b") else ""), q[p[2].trim_suffix("_b")] + ("_b" if p[2].ends_with("_b") else "")])
		_faixa(jogo, x, q, Vector3(-37, 6.4, x.pecas[-1][1].z))
	_vila(jogo)
	for i in 4:      # a física precisa conhecer as peças antes de procurar caminho
		await jogo.get_tree().physics_frame
	for p: Array in ligar:
		var erro := ""
		if p.size() > 3:
			erro = _por_paradas(li, p)
		else:
			erro = li.ligar(p[0], p[1], p[2])
		if erro:
			push_warning("fazenda completa: %s %s" % [p, erro])
	li._calado = false
	li.metros = 0


static func _faixa(jogo: Prototipo, x: Dictionary, q: Dictionary, onde: Vector3) -> void:
	for p: String in q.values():
		jogo.planta.fichas[p].faixa = jogo.planta.faixas.size()
	jogo.planta.faixas.append({"nome": x.nome, "diz": x.diz, "pecas": q.values(), "doca": q.doca})
	var t := Malhas.texto(jogo, "%s\n%s" % [x.nome, x.diz], onde, 110, Color("fffdf2"))
	t.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	t.shaded = false
	t.outline_size = 26
	t.outline_modulate = Campo.BREU
	t.font = Campo.fonte(800)


## A vila, em fila na frente da casa: o quadro de vagas, a venda e a casa da equipe, de frente para o pátio.
static func _vila(jogo: Prototipo) -> void:
	var pl := jogo.planta
	pl.casa = Fazenda3D.por(jogo, "fabrica/casa_equipe", Vector3(18.6, 0, -42.2))
	pl.casa.rotation.y = PI
	Formas.parede(pl.casa, Vector3(5.4, 3.6, 4.4), Vector3(0, 1.8, 0))
	pl.quadro = Fazenda3D.por(jogo, "fabrica/quadro_vagas", Vector3(6.4, 0, -42.6))
	pl.quadro.rotation.y = PI
	Formas.parede(pl.quadro, Vector3(2.4, 2.2, 0.5), Vector3(0, 1.1, 0))


## Uma linha por um caminho marcado, parada por parada.
static func _por_paradas(li: Linhas, p: Array) -> String:
	var l := li._solta(p[0], li.porta(p[0], p[1], true))
	var erro := ""
	for onde: Vector3 in p[3]:
		erro = li.construir(l, {"pos": onde, "q": ""}, false)
		if erro:
			erro = li.construir(l, {"pos": onde, "q": ""}, true)
		if erro:
			return erro
	var fim := li.porta(p[0], p[2], false)
	erro = li.construir(l, fim, false)
	return li.construir(l, fim, true) if erro else erro
