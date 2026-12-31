class_name Lampadas
extends RefCounted
## A lâmpada de cada máquina, em 5 passos, pela produção do último minuto sobre o máximo dela. A mesma cor vale no card e no mapa.
## Depósito, receptor e silo não produzem: neles conta quanto entregam do que as máquinas seguintes pedem.
## Falta de ligação não é cor: é um sinal próprio, em cima da lâmpada.

const CORES := {"parada": Color("14181a"), "vermelho": Color("d8261c"), "laranja": Color("ff7a1a"), "amarelo": Color("ffd21f"), "verde": Color("3ecb4c")}
const DURA_S := 5.0           # a faixa nova só vale depois de durar isto

static var _luz := {}

var jogo: Prototipo
var _faixa := {}              # máquina -> a cor que está valendo
var _quer := {}               # máquina -> [cor nova, há quantos segundos]
var _sinais := {}             # máquina -> o sinal de falta de ligação
var trocas := {}              # máquina -> quantas vezes a cor mudou


static func faixa(parte: float) -> String:
	var p := roundi(parte * 100.0)
	return "parada" if p < 1 else "vermelho" if p < 20 else "laranja" if p < 50 else "amarelo" if p < 90 else "verde"


func qual(q: String) -> String:
	return _faixa.get(q, "parada")


func cor(q: String) -> Color:
	return CORES[qual(q)]


## Confere uma máquina. parte: de 0 a 1. solta: falta ligar alguma coisa nela.
func ver(q: String, n: Node3D, parte: float, solta: bool, dt: float) -> void:
	var nova := faixa(parte)
	var era: String = _faixa.get(q, "")
	if nova == era:
		_quer.erase(q)
	elif era:
		var x: Array = _quer.get(q, [nova, 0.0])
		_quer[q] = [nova, x[1] + dt if x[0] == nova else 0.0]
	if era == "" or _quer.has(q) and _quer[q][1] >= DURA_S:
		_faixa[q] = nova
		_quer.erase(q)
		trocas[q] = trocas.get(q, -1) + 1
	var l := n.get_node_or_null("lampada") as MeshInstance3D
	_sinal(q, l if l else n, solta)
	if not l:      # o galinheiro e o caminhão não têm poste: a cor deles serve ao card e ao mapa
		return
	var c := qual(q)
	if not _luz.has(c):
		_luz[c] = Malhas.material(CORES[c], 0.0 if c == "parada" else 1.2)
	if l.material_override != _luz[c]:
		l.material_override = _luz[c]


## O elo aberto. Fica preso na lâmpada, ou na máquina que não tem uma: anda e some com a máquina.
func _sinal(q: String, l: Node3D, solta: bool) -> void:
	var s: Sprite3D = _sinais.get(q) if is_instance_valid(_sinais.get(q)) else null
	if not s or s.get_parent() != l:
		if not solta:
			return
		s = Sprite3D.new()
		s.texture = Campo.icone("elo_aberto")
		s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		s.pixel_size = 0.75 / s.texture.get_width()
		s.position.y = 0.72 if l.name == "lampada" else 3.6
		l.add_child(s)
		_sinais[q] = s
	s.visible = solta


## As máquinas da partida normal. As numeradas são de maquinas.gd.
func passo(dt: float) -> void:
	var li := jogo.linhas
	var soltas := {}
	for p: Array in li.paradas():
		soltas[p[0]] = true
	for q: String in li.pecas:
		if "#" not in q:
			ver(q, li.pecas[q], parte_de(q), soltas.has(q), dt)
	if jogo.e2.envase():
		ver("envasadora", jogo.e2.envase(), parte_de("envasadora"), false, dt)


## Quanto uma máquina da partida normal faz do que poderia, de 0 a 1.
func parte_de(q: String) -> float:
	var li := jogo.linhas
	var fx := li.fluxo
	var mi := jogo.milho
	var mexe := 60.0 * Prototipo.CABE_CAIXA * Etapa2.MEXE_CPS / Prototipo.MEXER_GRANDE      # potes por minuto da panela
	var lote := 60.0 * Linhas.LOTE / Prototipo.LITROS_POTE / li.lote_s()                    # e de cada misturador novo
	var espreme := Milho.PRENSA_2 if jogo.tem.has("prensa2") else Milho.MOI
	match Linhas.tipo_de(q):
		"curral": return _de(fx.por_minuto(q, ""), li.vacas.get(q, 0) * Prototipo.AUTO_LPS * 60.0 * mi.rende(q))
		"granja": return _de(fx.por_minuto(q, ""), 60.0 / Linhas.GRANJA_S * mi.rende(q))
		"lavoura": return _de(fx.por_minuto(q, ""), mi.por_lavoura())
		"misturador": return _de(fx.por_minuto(q, ""), lote)
		"moinho": return _de(fx.por_minuto("", q), Milho.MOI)
		"extratora": return _de(fx.por_minuto("", q), espreme)
		"receptor", "deposito", "silo":
			var foi := fx.por_minuto(q, "")
			if (li.leite if q == "receptor" else float(li.ovos) if q == "deposito" else mi.graos * 6.0) >= (Linhas.LOTE if q == "receptor" else 6.0):
				return ceilf(minf(foi, 1.0))      # sobra: quem vem depois leva tudo o que pede
			var pedem := 0.0
			for d: String in fx.destinos(q) + (fx.destinos("silo_b") if q == "silo" else []):
				match q:
					"receptor": pedem += (mexe if d == "panela" else lote) * Prototipo.LITROS_POTE
					"deposito": pedem += fx.por_minuto(d, "")
					"silo": pedem += espreme if d == "extratora" else mi.come_tudo()
			return _de(foi, pedem)
		"envasadora":      # não tem limite na partida normal: conta o que chega do que poderia chegar
			var pode := mexe
			for p: String in li.pecas:
				pode += lote if Linhas.tipo_de(p) == "misturador" and li.ligada(p, "envasadora") else espreme if p == "extratora" and li.ligada(p, "envasadora") else 0.0
			return _de(fx.por_minuto("panela", "") + fx.por_minuto("", "envasadora"), pode)
		"conteiner": return 1.0 if jogo.exporta.carregando else 0.0
	return 0.0


static func _de(foi: float, pode: float) -> float:
	return clampf(foi / pode, 0.0, 1.0) if pode > 0.01 else 0.0
