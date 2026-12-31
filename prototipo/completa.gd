class_name Completa
extends RefCounted
## A fazenda completa: cinco linhas de produção lado a lado, da mais simples à mais avançada, já ligadas e produzindo.
## Serve para ver os números ao vivo e ajustar. Não faz parte da partida normal: o dinheiro não acaba e nada fica trancado.
## Tudo anda de sul para norte: a lavoura no fundo, os caminhões na frente.

const LINHAS := [
	{"nome": "Linha 1", "diz": "leite e ovos", "x": -35.8, "nivel": 1, "curral": 2, "vacas": 5, "granja": 4},
	{"nome": "Linha 2", "diz": "as mesmas máquinas, nível 2", "x": -20.6, "nivel": 2, "curral": 2, "vacas": 8, "granja": 5},
	{"nome": "Linha 3", "diz": "com milho e ração", "x": -4.4, "nivel": 3, "curral": 3, "vacas": 8, "granja": 5, "milho": true},
	{"nome": "Linha 4", "diz": "com hipercalórico, refino e caixas", "nobre": true, "x": 14.2, "nivel": 4, "curral": 4, "vacas": 10, "granja": 5, "milho": true, "extratora": true},
	{"nome": "Linha 5", "diz": "tudo no nível 5", "nobre": true, "x": 33.6, "nivel": 5, "curral": 5, "vacas": 14, "granja": 5, "milho": true, "extratora": true}]


static func montar(jogo: Prototipo) -> void:
	var pl := jogo.planta
	var li := jogo.linhas
	pl.ligada = true
	li._calado = true
	var ligar := []
	for x: Dictionary in LINHAS:
		var n: int = x.nivel
		var c: float = -4.0 if x.curral == 2 else -4.5 if x.curral == 3 else -5.0      # o meio do curral, a partir do meio da linha
		var g: float = 5.3 if x.curral == 5 else 5.0 if x.curral == 4 else 4.5
		var q := {}
		q.curral = pl.por("curral", Vector3(x.x + c, 0, 19), x.curral)
		pl.fichas[q.curral].vacas = x.vacas
		pl._por_vacas(q.curral)
		q.granja = pl.por("granja", Vector3(x.x + g, 0, 20), x.granja)
		q.receptor = pl.por("receptor", Vector3(x.x + c, 0, 9.5), n)
		q.deposito = pl.por("deposito", Vector3(x.x + g, 0, 9.5), n)
		q.misturador = pl.por("misturador", Vector3(x.x + 1.0, 0, 2.5), n)
		var nobre: bool = x.has("nobre")
		var z: float = -9.5 if nobre else -4.5      # da envasadora: a refinadora vem antes dela
		q.envase = pl.por("envase", Vector3(x.x, 0, z), n)
		q.doca = pl.por("doca", Vector3(x.x, 0, -20.5 if nobre else -10.5), n)
		if nobre:
			q.refinadora = pl.por("refinadora", Vector3(x.x + 1.0, 0, -3.5), n)
			q.encaixotadora = pl.por("encaixotadora", Vector3(x.x, 0, -15.0), n)
		ligar.append_array([["cano", q.curral, q.receptor], ["esteira", q.granja, q.deposito], ["cano", q.receptor, q.misturador], ["esteira", q.deposito, q.misturador], ])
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
		pl.faixas.append({"nome": x.nome, "diz": x.diz, "pecas": q.values()})
		var t := Malhas.texto(jogo, "%s\n%s" % [x.nome, x.diz], Vector3(x.x, 6.4, -22.0 if nobre else -12.0), 110, Color("fffdf2"))
		t.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		t.shaded = false
		t.outline_size = 26
		t.outline_modulate = Campo.BREU
		t.font = Campo.fonte(800)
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
