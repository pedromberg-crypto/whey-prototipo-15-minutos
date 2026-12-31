class_name Exporta
extends Node
## Quinta etapa: encomendas grandes, com prazo, enviadas em contêiner. O jogador escolhe uma e adapta a fábrica.
## A esteira sai da envasadora. O que a encomenda pede é separado antes da caminhonete, que leva o resto.

const CADA_S := 0.15          # segundos para cada pote entrar no contêiner
const META := 4               # encomendas no prazo
const ATRASO := 0.8           # quanto do preço de sempre ela paga depois do prazo
const PRECO_OVO := 100.0      # o preço de sempre do whey com ovo
const RITMO_OVO := 185.0      # por minuto, com a ração em dia
const RITMO_HIPER := 24.0     # por minuto, com o silo mandando para a extratora primeiro
const TIPOS := [[360, 0], [0, 60], [240, 45]]      # wheys com ovo e hipercalóricos
const PRAZOS := [["Tranquila", 1.6, 1.25], ["Normal", 1.25, 1.6], ["Apertada", 1.0, 2.0]]      # folga e quanto paga a mais

var jogo: Prototipo
var ofertas: Array[Dictionary] = []
var ativas: Array[Dictionary] = []
var no_prazo := 0
var atrasadas := 0
var pronto := false
var carregando := false
var _anda := 0.0
var _parou := 9.0
var _sorte := RandomNumberGenerator.new()


func _init() -> void:
	_sorte.seed = 11


func aberto() -> bool:
	return jogo.tem.has("porto")


func montou(id: String) -> bool:
	if id != "conteiner":
		return false
	_gerar()
	jogo.telas.anunciar("CONTÊINER", "Ligue a esteira da envasadora nele e escolha uma encomenda")
	return true


func pronto_para_carregar() -> bool:
	return jogo.linhas.ligada("envasadora", "conteiner")


func vagas() -> int:
	return (2 if jogo.tem.has("doca2") else 1) - ativas.size()


## Três encomendas novas: cada uma pede uma coisa, com uma pressa diferente.
func _gerar() -> void:
	ofertas.clear()
	var cresce := minf(1.5, 1.0 + 0.1 * (no_prazo + atrasadas))
	var pressa := [0, 1, 2]
	for i in 2:
		var k := _sorte.randi_range(i, 2)
		var x: int = pressa[i]
		pressa[i] = pressa[k]
		pressa[k] = x
	for i in TIPOS.size():
		var ovo := roundi(TIPOS[i][0] * cresce / 6.0) * 6
		var hiper := roundi(TIPOS[i][1] * cresce / 4.0) * 4
		var p: Array = PRAZOS[pressa[i]]
		var normal := ovo * PRECO_OVO + hiper * Milho.VALE
		ofertas.append({"ovo": ovo, "hiper": hiper, "tem_ovo": 0, "tem_hiper": 0, "pressa": p[0], "vale": 0.0,
			"prazo": snappedf(maxf(ovo / RITMO_OVO, hiper / RITMO_HIPER) * 60.0 * p[1] + 10.0, 5.0),
			"paga": snappedf(normal * p[2], 500.0), "atraso": snappedf(normal * ATRASO, 500.0)})


static func pede(o: Dictionary) -> String:
	var l := []
	if o.ovo:
		l.append("%d wheys com ovo" % o.ovo)
	if o.hiper:
		l.append("%d hipercalóricos" % o.hiper)
	return " e ".join(l)


static func leva(o: Dictionary) -> String:
	var l := []
	if o.ovo:
		l.append("%d de %d wheys com ovo" % [o.tem_ovo, o.ovo])
	if o.hiper:
		l.append("%d de %d hipercalóricos" % [o.tem_hiper, o.hiper])
	return ", ".join(l)


static func falta_tempo(o: Dictionary) -> String:
	return "faltam " + Prototipo.relogio(ceilf(o.resta)) if o.resta > 0.0 else "atrasada: paga " + Dados.dinheiro(o.atraso)


func aceitar(i: int) -> bool:
	if vagas() <= 0 or not pronto_para_carregar() or i >= ofertas.size():
		return false
	var o := ofertas[i]
	ofertas.remove_at(i)
	o.resta = o.prazo
	ativas.append(o)
	jogo.anotar("aceitou", "Aceitou: %s em %s, por %s (%s). No silo: %s" % [pede(o), Prototipo.relogio(o.prazo), Dados.dinheiro(o.paga), o.pressa.to_lower(), Milho.PRIMEIRO[jogo.milho.primeiro]])
	jogo.relatorio()
	return true


## O que já entrou é vendido pelo preço de sempre.
func desistir(o: Dictionary) -> void:
	ativas.erase(o)
	if o.vale > 0.0:
		jogo.receber(o.vale, jogo.linhas.pecas.conteiner.global_position + Vector3(0, 3.2, 0))
	jogo.anotar("desistiu", "Desistiu: " + leva(o))
	_gerar()
	jogo.relatorio()


## Qual encomenda ainda precisa deste pote. Vazio: nenhuma.
func _quer(p: Dictionary) -> Dictionary:
	var k := "hiper" if p.get("hiper", false) else "ovo" if p.ovo else ""
	if k:
		for o in ativas:
			if o["tem_" + k] < o[k]:
				return o
	return {}


## O primeiro pote do palete que a caminhonete pode levar. -1: todos estão separados.
func livre(palete: Array[Dictionary]) -> int:
	if ativas.is_empty() or not pronto_para_carregar():
		return 0 if palete else -1
	for i in palete.size():
		if _quer(palete[i]).is_empty():
			return i
	return -1


func passo(dt: float) -> void:
	_parou += dt
	carregando = _parou < 1.5
	if ativas.is_empty():
		return
	for o in ativas:
		o.resta -= dt
	if not pronto_para_carregar():
		return
	_anda = minf(_anda + dt, CADA_S * 2.0)
	var palete := jogo.e2.no_palete
	while _anda >= CADA_S:
		_anda -= CADA_S
		for i in palete.size():
			var o := _quer(palete[i])
			if o.is_empty():
				continue
			var p: Dictionary = palete.pop_at(i)
			o["tem_hiper" if p.get("hiper", false) else "tem_ovo"] += 1
			o.vale += p.valor
			jogo.linhas.fluxo.conta("envasadora", "conteiner", 1)
			_parou = 0.0
			jogo.e2._mostrar_palete()
			break
	for o: Dictionary in ativas.duplicate():
		if o.tem_ovo >= o.ovo and o.tem_hiper >= o.hiper:
			_entregar(o)


func _entregar(o: Dictionary) -> void:
	ativas.erase(o)
	var bom: bool = o.resta >= 0.0
	var v: float = o.paga if bom else o.atraso
	no_prazo += int(bom)
	atrasadas += int(not bom)
	jogo.receber(v, jogo.linhas.pecas.conteiner.global_position + Vector3(0, 3.2, 0))
	jogo.anotar("encomenda", "Entregou %s: %s, %s" % ["no prazo" if bom else "com atraso", pede(o), Dados.dinheiro(v)])
	jogo.telas.anunciar("ENCOMENDA NO PRAZO!" if bom else "ENTREGOU COM ATRASO", "%s. %d de %d no prazo" % [Dados.dinheiro(v), no_prazo, META])
	_gerar()
	jogo.relatorio()
	if no_prazo >= META and not pronto:
		pronto = true
		jogo.anotar("exportou", "%d encomendas no prazo" % META)
		jogo.terminar()


## O que dizer embaixo do dinheiro.
func diz() -> String:
	if not jogo.linhas.pecas.has("conteiner") or not pronto_para_carregar():
		return ""
	if ativas.is_empty():
		return "Escolha uma encomenda no contêiner"
	return "\n".join(ativas.map(func(o: Dictionary) -> String: return "%s\nEncomenda: %s" % [leva(o), falta_tempo(o)]))


func comandos() -> Array:
	if not pronto_para_carregar():
		return [["", "Falta a esteira da envasadora"], ["E", "Ver as encomendas"]]
	return [["E", "Escolher uma encomenda" if ativas.is_empty() else "Ver as encomendas"]]


func sugestao() -> Dictionary:
	for id: String in ["conteiner", "prensa2", "doca2"]:
		if not jogo.comprado(id):
			return Prototipo.compra(id)
	return {}


func _process(dt: float) -> void:
	if jogo.parado or not jogo.linhas.pecas.has("conteiner"):
		return
	var c: Node3D = jogo.linhas.pecas.conteiner
	var abre := 2.1 if ativas else 0.0
	c.get_node("porta_e").rotation.y = move_toward(c.get_node("porta_e").rotation.y, -abre, dt * 2.5)
	c.get_node("porta_d").rotation.y = move_toward(c.get_node("porta_d").rotation.y, abre, dt * 2.5)
	var cheio := 0.0
	for o in ativas:
		cheio = maxf(cheio, float(o.tem_ovo + o.tem_hiper) / (o.ovo + o.hiper))
	c.get_node("carga").visible = cheio > 0.0
	c.get_node("carga").scale.y = maxf(0.05, cheio)
