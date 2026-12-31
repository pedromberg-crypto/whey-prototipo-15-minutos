class_name Fluxo
extends RefCounted
## O que passa de verdade em cada linha, e como uma saída se divide entre os destinos.
## Para a tela: numeros(peça) traz o número de cada máquina, e juncoes() diz se cada junção soma ou divide.

const BALDE_S := 5.0          # as contas do último minuto, de 5 em 5 segundos
const BALDES := 12
const SAI := ["curral", "galinheiro", "granja", "lavoura", "misturador", "panela", "extratora", "vaca", "tanque"]      # destas interessa o que sai. Das outras, o que entra
const UNIDADE := {"vaca": "L", "curral": "L", "receptor": "L", "galinheiro": "ovos", "granja": "ovos", "deposito": "ovos", "lavoura": "sacas", "silo": "sacas", "moinho": "sacas",
	"extratora": "hipercalóricos", "misturador": "potes", "panela": "potes", "envasadora": "potes", "conteiner": "potes", "caminhonete": "potes", "envase": "potes", "doca": "potes", "refinadora": "potes", "tanque": "peixes", "prensa": "peixes", "organizador": "ovos", "encaixotadora": "potes"}
const DIVIDEM := ["receptor", "deposito", "moinho"]      # o silo escolhe nele mesmo

var li: Linhas
var prefere := {}             # origem -> destino que recebe primeiro. Sem nada: partes iguais
var _passou := {}             # "de>para" -> Array com o que passou em cada balde
var _sai := {}                # as mesmas Arrays do _passou, juntas por origem e por destino: a tela pergunta de todas as máquinas
var _chega := {}
var _atalho := {}             # origem -> {destino: a mesma Array}, para não montar o nome a cada conta
var _balde := 0
var _t := 0.0
var _medindo := 0.0


func conta(de: String, para: String, n: float) -> void:
	var daqui: Dictionary = _atalho.get_or_add(de, {})
	if daqui.has(para):
		daqui[para][_balde] += n
		return
	var k := "%s>%s" % [de.trim_suffix("_b"), para]
	if not _passou.has(k):
		var l := []
		l.resize(BALDES)
		l.fill(0.0)
		_passou[k] = l
		_sai.get_or_add(k.get_slice(">", 0), []).append(l)
		_chega.get_or_add(k.get_slice(">", 1), []).append(l)
	daqui[para] = _passou[k]
	_passou[k][_balde] += n


func passo(dt: float) -> void:
	_medindo = minf(_medindo + dt, BALDE_S * BALDES)
	_t += dt
	if _t >= BALDE_S:
		_t -= BALDE_S
		_balde = (_balde + 1) % BALDES
		for k: String in _passou:
			_passou[k][_balde] = 0.0


## Por minuto. de ou para vazio: a soma de todos.
func por_minuto(de: String, para: String) -> float:
	var s := 0.0
	var quais: Array = _sai.get(de, []) if para == "" else _chega.get(para, []) if de == "" else [_passou.get("%s>%s" % [de, para], [])]
	if de == "" and para == "":
		quais = _passou.values()
	for l: Array in quais:
		for n: float in l:
			s += n
	return s * 60.0 / maxf(minf(_medindo, BALDE_S * (BALDES - 1) + _t), 30.0)      # menos que isso, um lote só pareceria muito


## Por minuto, só entre estas duas.
func entre(de: String, para: String) -> float:
	var s := 0.0
	for n: float in _passou.get("%s>%s" % [de.trim_suffix("_b"), para], []):
		s += n
	return s * 60.0 / maxf(minf(_medindo, BALDE_S * (BALDES - 1) + _t), 30.0)


## O número desta máquina: {agora, unidade, falta}. falta: por que está parada, ou vazio.
## paradas: o que falta ligar, para quem pergunta de várias máquinas de uma vez.
func numeros(q: String, paradas: Variant = null) -> Dictionary:
	var tipo := Linhas.tipo_de(q)
	if not UNIDADE.has(tipo):
		return {}
	var falta := ""
	for p: Array in (li.paradas() if paradas == null else paradas):
		if p[0] == q:
			falta = p[1]
	return {"agora": por_minuto(q, "") if tipo in SAI else por_minuto("", q), "unidade": UNIDADE[tipo], "falta": falta}


# ------------------------------------------------------------------ dividir

func destinos(de: String) -> Array:
	var l := []
	for tipo: String in Linhas.LIGA:
		for par: Array in Linhas.LIGA[tipo]:
			if par[0] == de and li.ligada(par[0], par[1]):
				l.append(par[1])
	return l


## Passa para a próxima escolha: partes iguais, e depois cada destino.
func trocar(de: String) -> String:
	var l := [""] + destinos(de)
	prefere[de] = l[(l.find(prefere.get(de, "")) + 1) % l.size()]
	return diz(de)


func diz(de: String) -> String:
	var q := primeiro(de)
	return "Partes iguais" if q == "" else "Primeiro para " + o_nome(q)


## Quem recebe primeiro. A escolha some se a linha dele foi guardada.
func primeiro(de: String) -> String:
	var q: String = prefere.get(de, "")
	return q if q and li.ligada(de, q) else ""


## "do misturador" vira "o misturador"
static func o_nome(q: String) -> String:
	var n: String = Linhas.NOMES[q]
	return n.substr(1)


## Este destino está pronto e sem nada para fazer?
func _espera(q: String) -> bool:
	if q == "panela":
		return li.jogo.na_panela <= 0.0 and li.jogo.potes_balcao < li.jogo.cabe_balcao()
	return li.completo(q) and not li.lotes.has(q)


## É a vez deste misturador pegar leite?
func vez(q: String) -> bool:
	var p := primeiro("receptor")
	if p:
		return p == q or not _espera(p)
	for r: String in destinos("receptor"):
		if r != q and _espera(r) and por_minuto("receptor", r) + 30.0 < por_minuto("receptor", q):
			return false
	return true


## Quantos ovos este pode levar, deixando os de quem recebe primeiro.
func ovos_para(q: String) -> int:
	var p := primeiro("deposito")
	return maxi(0, li.ovos - roundi(Linhas.LOTE / Prototipo.LITROS_POTE)) if p and p != q and _espera(p) else li.ovos


# ------------------------------------------------------------------ junções

## Onde duas linhas prontas do mesmo tipo se encontram, no ponto em que a junção aparece: [{p, tipo, soma, q}].
func juncoes() -> Array:
	return li._juncoes
