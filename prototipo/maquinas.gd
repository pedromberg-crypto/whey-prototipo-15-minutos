class_name Maquinas
extends Node
## As construções numeradas: quantas cópias o jogador quiser, cada uma com o seu nível, o seu estoque e o seu limite.
## O nome de cada uma é tipo#número ("misturador#3"). Os canos e as esteiras são os de linhas.gd; aqui fica o que passa por eles.
## Cada máquina só recebe o que chega pelas linhas dela. Por isso dá para ter fábricas separadas lado a lado.

const NIVEIS := 5
const PASSO_S := 0.1
const LEITE_VACA := 120.0     # litros por minuto
const RACAO_VACA := 1.0       # sacas por minuto
const RACAO_GRANJA := 5.0
const RACAO := 1.5
const HIPER := 300.0
const VIAGEM_S := 12.0        # da doca à cidade e de volta
const BALDE_S := 5.0          # o que passou no último minuto, de 5 em 5 segundos
const BALDES := 12
const CARGA_S := [2.0, 3.0, 4.0, 6.0, 8.0]      # potes por segundo do palete para o caminhão
const REFINO := 0.8           # 5 potes entram na refinadora e saem 4
const NOBRE := 2.0            # e cada um vale o dobro
const NA_CAIXA := 1.1         # o pote que vai em caixa fechada vale 10% a mais
const APERTA := 2.0           # e o caminhão leva o dobro deles
const VACAS := [
	[[0, 0.35, 0]],
	[[-1.95, 0.15, 0], [-0.65, 0.15, 0], [0.65, 0.15, 0], [1.95, 0.15, 0]],
	[[-2.5, -2.4, 180], [0, -2.4, 180], [2.5, -2.4, 180], [-2.5, 2.4, 0], [0, 2.4, 0], [2.5, 2.4, 0]],
	[[-3.15, -2.4, 180], [-1.05, -2.4, 180], [1.05, -2.4, 180], [3.15, -2.4, 180], [-3.15, 2.4, 0], [-1.05, 2.4, 0], [1.05, 2.4, 0], [3.15, 2.4, 0]],
	[[-3.6, -2.4, 180], [-1.8, -2.4, 180], [0, -2.4, 180], [1.8, -2.4, 180], [3.6, -2.4, 180], [-3.6, 2.4, 0], [-1.8, 2.4, 0], [0, 2.4, 0], [1.8, 2.4, 0], [3.6, 2.4, 0]]]
const CURRAL_M := [3.0, 6.0, 8.0, 9.0, 10.0]

## taxa: por minuto, ou quanto guarda, em cada nível. certos: os níveis que já estão no jogo ou que o Pedro aprovou. Os outros são proposta.
const TIPOS := {
	"lavoura": {"nome": "Lavoura de milho", "modelo": "fabrica/lavoura_%d", "taxa": [12, 18, 30, 48, 75], "un": "sacas", "certos": [1, 2]},
	"silo": {"nome": "Silo", "modelo": "fabrica/silo_%d", "taxa": [60, 120, 240, 480, 960], "un": "sacas", "guarda": "milho", "certos": [1]},
	"moinho": {"nome": "Moinho de ração", "modelo": "fabrica/moinho_%d", "taxa": [24, 36, 60, 100, 150], "un": "sacas", "certos": [1]},
	"extratora": {"nome": "Extratora", "modelo": "fabrica/prensa_%d", "taxa": [24, 40, 60, 90, 130], "un": "hipercalóricos", "certos": [1, 2]},
	"curral": {"nome": "Curral", "modelo": "fabrica/curral_%d", "taxa": [1, 10, 30, 70, 150], "un": "L", "certos": [2]},
	"granja": {"nome": "Galinheiro", "modelo": "fabrica/galinheiro_%d", "taxa": [12, 24, 40, 63, 160], "un": "ovos", "certos": [1, 2, 3, 4]},
	"receptor": {"nome": "Receptor de leite", "modelo": "pecas/receptor_%d", "taxa": [240, 480, 960, 1900, 3800], "un": "L", "guarda": "leite", "certos": [1]},
	"deposito": {"nome": "Depósito de ovos", "modelo": "fabrica/deposito_ovos_%d", "taxa": [48, 96, 200, 400, 800], "un": "ovos", "guarda": "ovos", "certos": [1]},
	"misturador": {"nome": "Misturador", "modelo": "fabrica/misturador_%d", "taxa": [45, 75, 110, 160, 240], "un": "potes", "certos": [1, 2]},
	"refinadora": {"nome": "Refinadora", "modelo": "fabrica/refinadora_%d", "taxa": [40, 65, 100, 150, 230], "un": "potes", "certos": []},
	"encaixotadora": {"nome": "Encaixotadora", "modelo": "fabrica/encaixotadora_%d", "taxa": [60, 100, 150, 210, 300], "un": "potes", "certos": []},
	"envase": {"nome": "Envasadora", "modelo": "pecas/embaladora_%d", "taxa": [60, 90, 120, 180, 240], "un": "potes", "certos": [1, 2, 3, 4, 5]},
	"doca": {"nome": "Caminhão", "modelo": "fabrica/palete", "taxa": [24, 40, 64, 100, 150], "un": "potes", "certos": [1]}}
## O que cada tipo precisa receber para funcionar: [recurso, tipos que mandam, frase].
const PRECISA := {
	"silo": [["milho", ["lavoura"], "a esteira da lavoura"]], "moinho": [["milho", ["silo"], "a esteira do silo"]], "extratora": [["milho", ["silo_b"], "a esteira do silo"]],
	"receptor": [["leite", ["curral"], "o cano do curral"]], "deposito": [["ovos", ["granja"], "a esteira do galinheiro"]],
	"misturador": [["leite", ["receptor"], "o cano de leite"]], "envase": [["whey", ["misturador", "extratora", "refinadora"], "o cano do misturador"]], "refinadora": [["whey", ["misturador"], "o cano do misturador"]], "encaixotadora": [["potes", ["envase"], "a esteira da envasadora"]], "doca": [["potes", ["envase", "encaixotadora"], "a esteira da envasadora"]]}
const MANDA := {"lavoura": "o silo", "silo": "o moinho ou a extratora", "moinho": "a criação", "extratora": "a envasadora", "curral": "o receptor", "granja": "o depósito", "receptor": "o misturador", "deposito": "o misturador", "misturador": "a envasadora", "envase": "o caminhão", "refinadora": "a envasadora", "encaixotadora": "o caminhão"}
const O_NOME := {"silo": "o silo", "moinho": "o moinho", "extratora": "a extratora", "curral": "a criação", "granja": "a criação", "receptor": "o receptor", "deposito": "o depósito", "misturador": "o misturador", "refinadora": "a refinadora", "envase": "a envasadora", "encaixotadora": "a encaixotadora", "doca": "o caminhão"}
const ORDEM := ["doca", "encaixotadora", "envase", "refinadora", "misturador", "extratora", "receptor", "deposito", "curral", "granja", "moinho", "silo", "lavoura"]      # quem recebe anda antes de quem manda
const GIRA := ["roda", "tambor", "pas", "pedra", "rolo", "ventilador", "rosca", "mesa", "escova", "ventoinha"]
const SOBE := ["prensa", "pistao", "garra", "ponte", "ventosas", "filme", "batente"]

## As 12 do jogo original. efeito vazio: o porquê de ainda não mudar nada aqui.
const SKILLS := [
	["Fazenda", [["pasto", "Pasto melhor", "+20% de leite", ""], ["vacas", "Bom negociador", "Vacas custam 25% menos", "preco"], ["obra", "Obra barata", "Currais custam 40% menos", "preco"], ["rebanho", "Rebanho forte", "+20% de leite", ""]]],
	["Fábrica", [["reguladas", "Máquinas reguladas", "+25% de capacidade nas máquinas", ""], ["lote", "Compra em lote", "Máquinas custam 30% menos", "preco"], ["transporte", "Transporte barato", "Canos, esteiras e caminhão pela metade", "preco"], ["maxima", "Produção máxima", "+25% de capacidade nas máquinas", ""]]],
	["Operação", [["coleta", "Coleta automática", "A ordenha custa $ 1, e não $ 5", "falta"], ["firme", "Esteira firme", "Potes não caem nas curvas", "falta"], ["manutencao", "Manutenção", "Metade das quebras", "falta"], ["concentrado", "Whey concentrado", "Cada pote usa 20% menos leite", ""]]]]

var jogo: Prototipo
var fichas := {}              # nome -> {tipo, nivel, est, sai, vacas, nutrida, lim, baldes, ...}
var skill := {}
var ligada := false           # a fazenda completa está montada
var faixas: Array[Dictionary] = []      # {nome, diz, pecas}
var _de := {}                 # quem recebe de cada uma: nome -> [nomes]
var _vem := {}                # e de quem cada uma recebe
var _marca := -1
var _t := 0.0
var _numero := 0
var _placa_t := 0.0
var _balde := 0
var _balde_t := 0.0
var _medindo := 0.0
var _ocupado := false
static var _luz := {}


# ------------------------------------------------------------------ peças

static func e_copia(q: String) -> bool:
	return "#" in q


func por(tipo: String, onde: Vector3, nivel := 1, giro := 0.0) -> String:
	_numero += 1
	var q := "%s#%d" % [tipo, _numero]
	fichas[q] = {"tipo": tipo, "nivel": nivel, "est": {}, "sai": {"n": 0.0, "v": 0.0}, "vacas": 0, "nutrida": 0.0, "lim": {}, "baldes": [], "caminhao": "parado", "carga": {"n": 0.0, "v": 0.0}, "s": 0.0, "fase": randf()}
	fichas[q].baldes.resize(BALDES)
	fichas[q].baldes.fill(0.0)
	_vestir(q, Transform3D(Basis(Vector3.UP, giro), onde))
	return q


## Põe na fazenda o modelo do nível de agora, no lugar do antigo.
func _vestir(q: String, t: Transform3D) -> void:
	var f: Dictionary = fichas[q]
	var li := jogo.linhas
	var velho: Node3D = li.pecas.get(q)
	var nome: String = "inicio/galinheiro" if f.tipo == "granja" and f.nivel == 1 else "fabrica/envasadora_1" if f.tipo == "envase" and f.nivel == 1 else (TIPOS[f.tipo].modelo % f.nivel if "%" in TIPOS[f.tipo].modelo else TIPOS[f.tipo].modelo)
	var n := Fazenda3D.por(li, nome)
	n.transform = t
	li.pecas[q] = n
	Linhas.largo[q] = {"curral": CURRAL_M[f.nivel - 1] + 0.4, "lavoura": 5.6, "granja": 4.4}.get(f.tipo, 2.4)
	var l: float = Linhas.largo[q] - 0.4
	li.corpos[q] = Formas.parede(n, Vector3(l, 1.2 if f.tipo == "doca" else 2.6, l), Vector3(0, 0.6 if f.tipo == "doca" else 1.3, 0))
	if f.tipo == "granja":
		if velho:
			Galinha.mudar(velho, n)
		Galinha.soltar(n, 4 if not velho else 1)
	if f.tipo == "lavoura":
		f.plantas = Fazenda3D.por(n, "fabrica/plantas_milho")
	if f.tipo == "doca":
		f.carro = Fazenda3D.por(Formas.grupo(n), "pecas/caminhao_%d" % f.nivel)
		f.carro.rotation.y = PI / 2.0      # o modelo vem de lado
		f.carro = f.carro.get_parent()
		f.carro_corpo = Formas.parede(f.carro, Vector3(2.5, 2.8, 7.6), Vector3(0, 1.4, 0))
		_no_lugar(q)
	if f.tipo == "curral":
		_por_vacas(q)
	f.move = []
	for c in n.get_children():
		var base := str(c.name).get_slice("_", 0)
		if c is MeshInstance3D and (base in GIRA or base in SOBE):
			f.move.append([c, _eixo(c.mesh.get_aabb().size) if base in GIRA else Vector3.ZERO, c.position.y])
	f.placa = _por_placa(n, 4.2 if f.tipo != "curral" else 5.2)
	if velho:
		velho.queue_free()


## O eixo de uma roda ou de um tambor: a medida que mais destoa das outras duas.
static func _eixo(s: Vector3) -> Vector3:
	var x := absf(s.y - s.z)
	var y := absf(s.x - s.z)
	var z := absf(s.x - s.y)
	return Vector3.RIGHT if x <= y and x <= z else Vector3.UP if y <= z else Vector3.BACK


func _por_placa(n: Node3D, alto: float) -> Label3D:
	var l := Malhas.texto(n, "", Vector3(0, alto, 0), 44, Color("fffdf2"))
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.shaded = false
	l.no_depth_test = true
	l.outline_size = 14
	l.outline_modulate = Campo.BREU
	l.font = Campo.fonte(700)
	l.visible = false
	return l


func _por_vacas(q: String) -> void:
	var f: Dictionary = fichas[q]
	var n: Node3D = jogo.linhas.pecas[q]
	if f.has("gado") and is_instance_valid(f.gado):
		f.gado.queue_free()
	f.gado = Formas.grupo(n)
	var ps: Array = VACAS[f.nivel - 1]
	for i in mini(f.vacas, ps.size()):      # as outras ficam lá dentro: a placa diz quantas são
		Malhas.vaca(Formas.grupo(f.gado, Vector3(ps[i][0], 0.05, ps[i][1]), ps[i][2]), ["holandesa", "jersey", "girolando", "pardo"][i % 4])


func cabem_vacas(q: String) -> int:
	return TIPOS.curral.taxa[fichas[q].nivel - 1]


func mudar_vacas(q: String, n: int) -> void:
	var f: Dictionary = fichas[q]
	f.vacas = clampi(n, 1, cabem_vacas(q))
	_por_vacas(q)
	jogo.telas.avisar("%d de %d vacas" % [f.vacas, cabem_vacas(q)])


## Troca o nível na hora. No curral muda também o tamanho: as linhas dele se refazem sozinhas.
func mudar_nivel(q: String, nivel: int) -> void:
	var f: Dictionary = fichas[q]
	var era: int = f.nivel
	nivel = clampi(nivel, 1, NIVEIS)
	if nivel == era or _ocupado:
		return
	var li := jogo.linhas
	var t: Transform3D = li.pecas[q].transform
	f.nivel = nivel
	if f.tipo == "curral":
		f.vacas = mini(f.vacas, cabem_vacas(q))
		if not _cabe_curral(q, t):
			f.nivel = era
			jogo.telas.avisar("O curral nível %d é maior e não cabe aqui. Mude ele de lugar antes" % nivel)
			return
	_vestir(q, t)
	if f.tipo == "curral":
		_ocupado = true
		var erro: String = await li.acompanhar(q)
		_ocupado = false
		if erro:
			f.nivel = era
			f.vacas = mini(f.vacas, cabem_vacas(q))
			_vestir(q, t)
			li.redesenhar()
			jogo.telas.avisar("Neste nível as ligações não têm caminho. " + erro)
			return
	jogo.telas.anunciar("%s nível %d" % [TIPOS[f.tipo].nome, nivel], _diz_nivel(q, nivel))


func _cabe_curral(q: String, t: Transform3D) -> bool:
	var meio: float = CURRAL_M[fichas[q].nivel - 1] / 2.0
	for o: String in jogo.linhas.pecas:
		if o != q:
			var p: Vector3 = jogo.linhas.pecas[o].position - t.origin
			if maxf(absf(p.x), absf(p.z)) < meio + Linhas.tam(o) / 2.0 - 0.2:
				return false
	return true


static func _n(v: float) -> String:
	return Dados.milhar(roundf(v))


func _diz_nivel(q: String, nivel: int) -> String:
	var tipo: String = fichas[q].tipo
	var x: Dictionary = TIPOS[tipo]
	match tipo:
		"curral": return "cabem %d vacas" % x.taxa[nivel - 1]
		"receptor", "deposito", "silo": return "guarda %s %s" % [_n(x.taxa[nivel - 1]), x.un]
		"doca": return "%d potes por viagem, até %d por minuto" % [x.taxa[nivel - 1], roundi(doca_por_minuto(nivel))]
	return "%s %s por minuto" % [_n(limite(q, nivel)), x.un]


# ------------------------------------------------------------------ limites

func _leite_mult() -> float:
	return (1.2 if skill.has("pasto") else 1.0) * (1.2 if skill.has("rebanho") else 1.0)


func _maquina_mult() -> float:
	return (1.25 if skill.has("reguladas") else 1.0) * (1.25 if skill.has("maxima") else 1.0)


func litros_pote() -> float:
	return Prototipo.LITROS_POTE * (0.8 if skill.has("concentrado") else 1.0)


static func doca_por_minuto(nivel: int) -> float:
	var c: float = TIPOS.doca.taxa[nivel - 1]
	return 60.0 * c / (c / CARGA_S[nivel - 1] + VIAGEM_S)


## Quanto esta máquina consegue por minuto, sem contar o que chega nela.
func limite(q: String, nivel := 0) -> float:
	var f: Dictionary = fichas[q]
	var t: float = TIPOS[f.tipo].taxa[(nivel if nivel else f.nivel) - 1]
	match f.tipo:
		"curral": return f.vacas * LEITE_VACA * _leite_mult() * (1.0 + (RACAO - 1.0) * f.nutrida)
		"granja": return t * (1.0 + (RACAO - 1.0) * f.nutrida)
		"misturador", "envase", "moinho", "extratora", "refinadora", "encaixotadora": return t * _maquina_mult()
		"doca": return doca_por_minuto(nivel if nivel else f.nivel) * (APERTA if so_caixas(q) else 1.0)
	return t


## Este caminhão só recebe potes em caixa?
func so_caixas(q: String) -> bool:
	var l := recebe_de(q)
	return not l.is_empty() and l.all(func(d: String) -> bool: return Linhas.tipo_de(d) == "encaixotadora")


func _come(q: String) -> float:
	var f: Dictionary = fichas[q]
	return f.vacas * RACAO_VACA if f.tipo == "curral" else RACAO_GRANJA


## Quanto cabe de cada coisa na entrada.
func _cabe(q: String, r: String) -> float:
	var f: Dictionary = fichas[q]
	if TIPOS[f.tipo].has("guarda"):
		return TIPOS[f.tipo].taxa[f.nivel - 1]
	match r:
		"racao": return maxf(3.0, _come(q) / 2.0)
		"leite": return limite(q) / 60.0 * 8.0 * litros_pote()
		"potes", "caixas" when f.tipo == "doca": return 2.0 * TIPOS.doca.taxa[f.nivel - 1] * (APERTA if r == "caixas" else 1.0)
	return maxf(4.0, limite(q) / 60.0 * 8.0)


# ------------------------------------------------------------------ passo

func passo(dt: float) -> void:
	if not ligada:
		return
	_t += dt
	while _t >= PASSO_S:
		_t -= PASSO_S
		_andar(PASSO_S)
	_placa_t -= dt
	if _placa_t <= 0.0:
		_placa_t = 0.4
		_escrever()


## Quem está ligado em quem. Só refaz quando alguma linha muda.
func _ver_linhas() -> void:
	var li := jogo.linhas
	if li.mudancas == _marca:
		return
	_marca = li.mudancas
	_de.clear()
	_vem.clear()
	for l in li.linhas:
		if l.para == "":
			continue
		var de: String = Linhas._origem(l)
		var para: String = Linhas._destino(l)
		if e_copia(de) and e_copia(para):
			_de.get_or_add(de, []).append(para)
			_vem.get_or_add(para, []).append(de)


func recebe_de(q: String) -> Array:
	return _vem.get(q, [])


func manda_para(q: String) -> Array:
	return _de.get(q, []) + _de.get(q + "_b", [])


func _andar(dt: float) -> void:
	_ver_linhas()
	_medindo = minf(_medindo + dt, BALDE_S * BALDES)
	_balde_t += dt
	if _balde_t >= BALDE_S:
		_balde_t -= BALDE_S
		_balde = (_balde + 1) % BALDES
		for q: String in fichas:
			fichas[q].baldes[_balde] = 0.0
	for tipo: String in ORDEM:
		for q: String in fichas:
			if fichas[q].tipo == tipo:
				_trabalhar(q, dt)


func _limitou(q: String, por_que: String, dt: float) -> void:
	var l: Dictionary = fichas[q].lim
	for k: String in l:
		l[k] *= 1.0 - dt / 6.0
	l[por_que] = l.get(por_que, 0.0) + dt


## Faz passar n desta coisa para os que estão ligados, em partes iguais, até onde cabe. v é o valor de tudo. Devolve quanto foi.
func _mandar(q: String, destinos: Array, r: String, n: float, v := 0.0) -> float:
	var foi := 0.0
	var faltam := destinos.size()
	for vez in 2:
		faltam = destinos.size()
		for d: String in destinos:
			var p := d.trim_suffix("_b")
			var onde := "hiper" if d.ends_with("_b") else r
			var e: Dictionary = fichas[p].est
			var vai := minf((n - foi) / faltam, maxf(0.0, _cabe(p, onde) - e.get(onde, 0.0)))
			faltam -= 1
			if vai > 0.0:
				e[onde] = e.get(onde, 0.0) + vai
				if v > 0.0:
					e[onde + "$"] = e.get(onde + "$", 0.0) + v * vai / n
				foi += vai
				jogo.linhas.fluxo.conta(q, d, vai)
		if foi >= n - 0.0001:
			break
	return foi


## Tira da saída o que foi embora.
func _escoar(q: String, r: String, destinos: Array) -> void:
	var s: Dictionary = fichas[q].sai
	if s.n <= 0.0 or destinos.is_empty():
		return
	var foi := _mandar(q, destinos, r, s.n, s.v)
	s.v *= 1.0 - foi / s.n
	s.n -= foi


func _trabalhar(q: String, dt: float) -> void:
	var f: Dictionary = fichas[q]
	var e: Dictionary = f.est
	var pode := limite(q) / 60.0 * dt
	var fez := 0.0
	match f.tipo:
		"receptor", "deposito":
			var r: String = TIPOS[f.tipo].guarda
			fez = _mandar(q, _de.get(q, []), r, e.get(r, 0.0)) if e.get(r, 0.0) > 0.0 else 0.0
			e[r] = e.get(r, 0.0) - fez
			_limitou(q, "vazio" if e[r] < 0.5 else "cheio" if e[r] > _cabe(q, r) * 0.98 else "bem", dt)
		"silo":
			var tem: float = e.get("milho", 0.0)
			if tem > 0.0:
				fez = _mandar(q, _de.get(q, []), "milho", tem)      # a ração primeiro: é ela que faz o leite render
				if tem - fez > 0.0:
					fez += _mandar(q, _de.get(q + "_b", []), "milho", tem - fez)
				e.milho = tem - fez
			_limitou(q, "vazio" if e.get("milho", 0.0) < 0.5 else "cheio" if e.milho > _cabe(q, "milho") * 0.98 else "bem", dt)
		"lavoura", "curral", "granja":
			if f.tipo != "lavoura":
				var quer := _come(q) / 60.0 * dt
				var come := minf(quer, e.get("racao", 0.0))
				e.racao = e.get("racao", 0.0) - come
				f.nutrida = lerpf(f.nutrida, come / quer, minf(1.0, dt / 4.0))
			var vaga: float = maxf(0.0, limite(q) / 60.0 * 4.0 - f.sai.n)
			fez = minf(pode, vaga)
			f.sai.n += fez
			_limitou(q, "limite" if fez >= pode * 0.98 else "saida", dt)
			_escoar(q, {"lavoura": "milho", "curral": "leite", "granja": "ovos"}[f.tipo], _de.get(q, []))
		"moinho", "extratora":
			var vaga: float = maxf(0.0, maxf(4.0, limite(q) / 60.0 * 4.0) - f.sai.n)
			var tem: float = e.get("milho", 0.0)
			fez = minf(minf(pode, tem), vaga)
			e.milho = tem - fez
			f.sai.n += fez
			if f.tipo == "extratora":
				f.sai.v += fez * HIPER
			_limitou(q, "limite" if fez >= pode * 0.98 else "saida" if vaga < tem else "milho", dt)
			_escoar(q, "racao" if f.tipo == "moinho" else "whey", _de.get(q, []))
		"misturador":
			var vaga: float = maxf(0.0, limite(q) / 60.0 * 4.0 - f.sai.n)
			var tem: float = e.get("leite", 0.0) / litros_pote()
			fez = minf(minf(pode, tem), vaga)
			var com := minf(fez, e.get("ovos", 0.0))
			e.leite = maxf(0.0, e.get("leite", 0.0) - fez * litros_pote())
			e.ovos = e.get("ovos", 0.0) - com
			f.sai.n += fez
			f.sai.v += (fez - com + com * Etapa2.OVO_2) * Prototipo.WHEY
			f.com_ovo = lerpf(f.get("com_ovo", 0.0), com / fez if fez > 0.0 else 0.0, dt / 4.0)
			_limitou(q, "limite" if fez >= pode * 0.98 else "saida" if vaga < tem else "leite", dt)
			_escoar(q, "whey", _de.get(q, []))
		"refinadora", "encaixotadora":
			var entra := "whey" if f.tipo == "refinadora" else "potes"
			var rende := REFINO if f.tipo == "refinadora" else 1.0
			var vaga: float = maxf(0.0, limite(q) / 60.0 * 4.0 - f.sai.n) / rende
			var tem: float = e.get(entra, 0.0)
			fez = minf(minf(pode, tem), vaga)
			if fez > 0.0:
				var v: float = e.get(entra + "$", 0.0) * fez / tem
				e[entra] = tem - fez
				e[entra + "$"] = e.get(entra + "$", 0.0) - v
				f.sai.n += fez * rende
				f.sai.v += v * (REFINO * NOBRE if f.tipo == "refinadora" else NA_CAIXA)
			_limitou(q, "limite" if fez >= pode * 0.98 else "saida" if vaga < tem else entra, dt)
			_escoar(q, "whey" if f.tipo == "refinadora" else "caixas", _de.get(q, []))
		"envase":
			var vaga: float = maxf(0.0, limite(q) / 60.0 * 4.0 - f.sai.n)
			var a: float = e.get("whey", 0.0)
			var b: float = e.get("hiper", 0.0)
			fez = minf(minf(pode, a + b), vaga)
			var de_b := minf(b, maxf(fez / 2.0, fez - a))      # metade de cada entrada. Se uma não tem, a outra usa a vez dela
			for x: Array in [["whey", a, fez - de_b], ["hiper", b, de_b]]:
				if x[2] > 0.0:
					var v: float = e.get(x[0] + "$", 0.0) * x[2] / x[1]
					e[x[0]] = x[1] - x[2]
					e[x[0] + "$"] = e.get(x[0] + "$", 0.0) - v
					f.sai.v += v
			f.sai.n += fez
			_limitou(q, "limite" if fez >= pode * 0.98 else "saida" if vaga < a + b else "whey", dt)
			_escoar(q, "potes", _de.get(q, []))
		"doca": fez = _carregar(q, dt)
	f.baldes[_balde] += fez
	f.anda = fez > pode * 0.02 if f.tipo not in ["receptor", "deposito", "silo"] else fez > 0.0


func _carregar(q: String, dt: float) -> float:
	var f: Dictionary = fichas[q]
	var e: Dictionary = f.est
	var tem: float = e.get("potes", 0.0) + e.get("caixas", 0.0) / APERTA
	var foi := 0.0
	match f.caminhao:
		"parado":
			var cabe: float = TIPOS.doca.taxa[f.nivel - 1]
			var braco: float = CARGA_S[f.nivel - 1] * dt      # em lugares: o pote em caixa ocupa metade
			for x: Array in [["caixas", APERTA], ["potes", 1.0]]:
				var ha: float = e.get(x[0], 0.0)
				var vai := minf(ha, minf(braco, maxf(0.0, cabe - f.carga.get("lugar", 0.0))) * x[1])
				if vai <= 0.0:
					continue
				var v: float = e.get(x[0] + "$", 0.0) * vai / ha
				e[x[0]] = ha - vai
				e[x[0] + "$"] = e.get(x[0] + "$", 0.0) - v
				braco -= vai / x[1]
				f.carga.n += vai
				f.carga.v += v
				f.carga.lugar = f.carga.get("lugar", 0.0) + vai / x[1]
				foi += vai
			_limitou(q, "limite" if tem > cabe * 0.5 else "potes", dt)
			if f.carga.get("lugar", 0.0) >= cabe - 0.001:
				f.caminhao = "viajando"
				f.s = 0.0
		"viajando":
			_limitou(q, "limite" if tem > 0.5 * TIPOS.doca.taxa[f.nivel - 1] else "potes", dt)
			f.s += dt
			if f.s >= VIAGEM_S:
				f.caminhao = "parado"
				f.vendeu = f.get("vendeu", 0.0) + f.carga.v
				f.vales = f.get("vales", [])
				f.vales.append([jogo.tempo, f.carga.v, f.carga.n])
				jogo.potes_feitos += roundi(f.carga.n)
				jogo.receber(f.carga.v, jogo.linhas.pecas[q].to_global(Vector3(0, 3.0, -4.0)))
				f.carga = {"n": 0.0, "v": 0.0}
	return foi


## Quanto passou por minuto, no último minuto.
func agora(q: String) -> float:
	var s := 0.0
	for n: float in fichas[q].baldes:
		s += n
	return s * 60.0 / maxf(minf(_medindo, BALDE_S * (BALDES - 1) + _balde_t), 10.0)


# ------------------------------------------------------------------ o que segura

func falta(q: String) -> String:
	_ver_linhas()
	var tipo: String = fichas[q].tipo
	for p: Array in PRECISA.get(tipo, []):
		if not recebe_de(q).any(func(d: String) -> bool: return Linhas.tipo_de(d) in p[1]) and not (tipo == "envase" and recebe_de(q + "_b")):
			return "Falta ligar " + p[2]
	return "Falta ligar até " + MANDA[tipo] if tipo in MANDA and manda_para(q).is_empty() else ""


## O motivo que mais pesou nos últimos segundos.
func motivo(q: String) -> String:
	var l: Dictionary = fichas[q].lim
	var qual := ""
	for k: String in l:
		if qual == "" or l[k] > l[qual]:
			qual = k
	return qual


func _diz_motivo(q: String) -> String:
	var tipo: String = fichas[q].tipo
	var m := motivo(q)
	match m:
		"limite": return "No limite dela" if tipo in ["lavoura", "extratora", "envase", "refinadora", "encaixotadora"] else "No limite dele"
		"saida": return "Sobra: %s já tem o bastante" % (O_NOME.get(Linhas.tipo_de(manda_para(q)[0]).trim_suffix("_b"), "") if manda_para(q) else MANDA.get(tipo, ""))
		"vazio": return "Vazio: gasta tudo o que chega"
		"cheio": return "Cheio: chega mais do que sai"
		"bem": return "Tem estoque"
		"": return "Começando"
	return "Espera %s" % {"whey": "whey"}.get(m, m)


## Todas as máquinas ligadas entre si formam uma linha de produção.
func grupos() -> Array:
	_ver_linhas()
	var visto := {}
	var gs := []
	for q: String in fichas:
		if visto.has(q):
			continue
		var g: Array[String] = []
		var fila := [q]
		visto[q] = true
		while fila:
			var x: String = fila.pop_back()
			g.append(x)
			for o: String in manda_para(x) + recebe_de(x) + recebe_de(x + "_b"):
				o = o.trim_suffix("_b")
				if not visto.has(o):
					visto[o] = true
					fila.append(o)
		gs.append(g)
	return gs


## O que este grupo deve dar por minuto com tudo rodando cheio: {potes, valor, segura}.
func previsto(g: Array) -> Dictionary:
	var s := {"leite": 0.0, "misturador": 0.0, "ovos": 0.0, "envase": 0.0, "doca": 0.0, "milho": 0.0, "extratora": 0.0, "moinho": 0.0, "refinadora": 0.0, "encaixotadora": 0.0}
	var direto := false       # há misturador ligado direto na envasadora, sem passar pela refinadora
	var solto := false        # e envasadora ligada direto no caminhão
	var quer := 0.0
	for q: String in g:
		if TIPOS[fichas[q].tipo].has("guarda") or falta(q):
			continue
		direto = direto or fichas[q].tipo == "misturador" and manda_para(q).any(func(d: String) -> bool: return Linhas.tipo_de(d) == "envase")
		solto = solto or fichas[q].tipo == "envase" and manda_para(q).any(func(d: String) -> bool: return Linhas.tipo_de(d) == "doca")
		if fichas[q].tipo in ["curral", "granja"] and recebe_de(q):
			quer += _come(q)
		s[{"curral": "leite", "granja": "ovos", "lavoura": "milho"}.get(fichas[q].tipo, fichas[q].tipo)] += limite(q)
	# a ração conta pelo que o milho consegue dar, e não pelo que já foi comido
	var racao := minf(1.0, minf(s.milho, s.moinho) / quer) if quer > 0.0 else 0.0
	s.leite = 0.0
	s.ovos = 0.0
	for q: String in g:
		var f: Dictionary = fichas[q]
		var mais := 1.0 + (RACAO - 1.0) * (racao if recebe_de(q) else 0.0)
		if f.tipo == "curral" and not falta(q):
			s.leite += f.vacas * LEITE_VACA * _leite_mult() * mais / litros_pote()
		elif f.tipo == "granja" and not falta(q):
			s.ovos += TIPOS.granja.taxa[f.nivel - 1] * mais
	var hiper := minf(s.extratora, maxf(0.0, s.milho - minf(quer, minf(s.milho, s.moinho))))
	var whey := minf(s.leite, s.misturador)
	var com_ovo := minf(s.ovos, whey) / maxf(whey, 0.001)
	var vale := Prototipo.WHEY * (1.0 + (Etapa2.OVO_2 - 1.0) * com_ovo)      # de cada pote de whey
	var segura := "o misturador" if s.misturador <= s.leite else "o leite"
	if s.refinadora > 0.0:
		var entra := minf(whey, s.refinadora)
		var resto := whey - entra if direto else 0.0
		if not direto and whey > s.refinadora + 0.5:
			segura = "a refinadora"
		whey = entra * REFINO + resto
		vale *= (entra * REFINO * NOBRE + resto) / maxf(whey, 0.001)
	var tudo := whey + hiper
	for x: Array in [[s.envase, "a envasadora"], [s.encaixotadora if s.encaixotadora > 0.0 and not solto else INF, "a encaixotadora"], [s.doca, "o caminhão"]]:
		if tudo > x[0] - 0.5:
			tudo = minf(tudo, x[0])
			segura = x[1]
	var h := minf(hiper, maxf(tudo / 2.0, tudo - whey))
	var na_caixa := minf(tudo, s.encaixotadora) / maxf(tudo, 0.001)
	return {"potes": tudo, "valor": (h * HIPER + (tudo - h) * vale) * (1.0 + (NA_CAIXA - 1.0) * na_caixa), "segura": segura}


func total_previsto() -> Dictionary:
	var t := {"potes": 0.0, "valor": 0.0}
	for g: Array in grupos():
		var p := previsto(g)
		t.potes += p.potes
		t.valor += p.valor
	return t


## O que já saiu de verdade no último minuto, em todas as docas.
func total_agora() -> float:
	var s := 0.0
	for q: String in fichas:
		if fichas[q].tipo == "envase":
			s += agora(q)
	return s


func grupo_de(q: String) -> Array:
	for g: Array in grupos():
		if q in g:
			return g
	return []


func nome_do_grupo(g: Array) -> String:
	for x in faixas:
		if x.pecas.any(func(q: String) -> bool: return q in g):
			return x.nome
	return "Esta linha"


# ------------------------------------------------------------------ usar

func melhoria(q: String) -> Dictionary:
	var f: Dictionary = fichas[q]
	if f.nivel >= NIVEIS:
		return {}
	var t: Array = TIPOS[f.tipo].taxa
	var mais: float = (doca_por_minuto(f.nivel + 1) / doca_por_minuto(f.nivel) if f.tipo == "doca" else float(t[f.nivel]) / t[f.nivel - 1]) - 1.0
	return {"id": "nivel", "onde": q, "nome": "Nível %d, %s (+%d%%)" % [f.nivel + 1, _diz_nivel(q, f.nivel + 1), roundi(mais * 100.0)], "preco": 0.0, "pede": []}


func comandos(q: String) -> Array:
	var f: Dictionary = fichas[q]
	var erro := falta(q)
	var x: Dictionary = TIPOS[f.tipo]
	var cs := [["", erro if erro else "%s de %s %s. %s" % [_n(f.est.get(x.guarda, 0.0)), _n(x.taxa[f.nivel - 1]), x.un, _diz_motivo(q)] if x.has("guarda") else "%s de %s %s por minuto. %s" % [_n(agora(q)), _n(limite(q)), x.un, _diz_motivo(q)]]]
	if f.nivel > 1:
		cs.append(["G", "Voltar ao nível %d" % (f.nivel - 1)])
	if f.tipo == "curral":
		cs.append(["F", "Mais vacas. São %d de %d" % [f.vacas, cabem_vacas(q)]])
		cs.append(["Q", "Menos vacas"])
	return cs


func usar(q: String) -> void:
	jogo.telas.avisar(_diz_nivel(q, fichas[q].nivel))


## Liga e desliga uma habilidade.
func trocar_skill(id: String) -> void:
	if not skill.erase(id):
		skill[id] = true


# ------------------------------------------------------------------ aparência

## Está passando alguma coisa por esta linha?
func passa(l: Dictionary) -> bool:
	return fichas[Linhas._origem(l).trim_suffix("_b")].get("anda", false)


## A máquina na mira, ou a mais perto, mostra tudo. As outras em volta, só o nome e o número.
func _escrever() -> void:
	var olho := jogo.camera.global_position
	var inteira := jogo.alvo if e_copia(jogo.alvo) else ""
	if inteira == "":
		var perto := 6.5
		for q: String in fichas:
			var d := Vector2(jogo.linhas.pecas[q].position.x - olho.x, jogo.linhas.pecas[q].position.z - olho.z).length() - Linhas.tam(q) / 2.0
			if d < perto and not jogo.camera.is_position_behind(jogo.linhas.pecas[q].position):
				perto = d
				inteira = q
	for q: String in fichas:
		var f: Dictionary = fichas[q]
		var p: Label3D = f.placa
		var longe := olho.distance_to(p.global_position)
		var erro := falta(q)
		_acender(q, "d2452f" if erro else "57c04a" if motivo(q) in ["limite", "bem", "vazio", "cheio"] else "ffc93c")
		p.visible = longe < 15.0
		if not p.visible:
			continue
		p.scale = Vector3.ONE * clampf(longe / 11.0, 0.5, 1.4)
		var x: Dictionary = TIPOS[f.tipo]
		var linhas := ["%s, nível %d" % [x.nome, f.nivel]]
		if x.has("guarda"):
			linhas.append("%s de %s %s" % [_n(f.est.get(x.guarda, 0.0)), _n(x.taxa[f.nivel - 1]), x.un])
			linhas.append("passam %s por minuto" % _n(agora(q)))
		elif f.tipo == "doca":
			linhas.append("%s de %s potes por minuto" % [_n(agora(q)), _n(limite(q))])
			linhas.append("Na carga: %d de %d" % [int(f.carga.n), roundi(x.taxa[f.nivel - 1] * (APERTA if so_caixas(q) else 1.0))] if f.caminhao == "parado" else "Foi entregar %s" % Dados.dinheiro(f.carga.v))
		else:
			linhas.append("%s de %s %s por minuto" % [_n(agora(q)), _n(limite(q)), x.un])
		p.modulate = Color("ff9d7a") if erro else Color("ffd766") if motivo(q) == "limite" else Color("fffdf2")
		if q != inteira:
			p.text = x.nome + "\n" + (erro if erro else linhas[1].get_slice(" por minuto", 0))
			continue
		if f.tipo == "curral":
			linhas.append("%d de %d vacas" % [f.vacas, cabem_vacas(q)])
		if f.tipo == "envase":
			linhas.append("Fila: %d de whey, %d de hipercalórico" % [int(f.est.get("whey", 0.0)), int(f.est.get("hiper", 0.0))])
		if f.tipo in ["curral", "granja"] and recebe_de(q):
			linhas.append("Com ração: +%d%%" % roundi((RACAO - 1.0) * f.nutrida * 100.0))
		if f.tipo == "refinadora":
			linhas.append("5 potes viram 4, que valem o dobro")
		if f.tipo == "encaixotadora":
			linhas.append("Caixas de 4: o caminhão leva o dobro, e valem 10% a mais")
		if f.tipo == "misturador":
			linhas.append("%d%% saem com ovo" % roundi(f.get("com_ovo", 0.0) * 100.0))
		linhas.append(erro if erro else _diz_motivo(q))
		if f.nivel not in x.certos:
			linhas.append("(número proposto)")
		p.text = "\n".join(linhas)


func _acender(q: String, cor: String) -> void:
	var l := jogo.linhas.pecas[q].get_node_or_null("lampada") as MeshInstance3D
	if not l:
		return
	if not _luz.has(cor):
		_luz[cor] = Malhas.material(Color(cor), 1.2)
	l.material_override = _luz[cor]


func _process(dt: float) -> void:
	if not ligada or jogo.parado:
		return
	for q: String in fichas:
		var f: Dictionary = fichas[q]
		if f.get("anda", false):
			for m: Array in f.move:
				if m[1] == Vector3.ZERO:
					m[0].position.y = m[2] + absf(sin(jogo.tempo * 3.0)) * 0.08
				else:
					m[0].rotate_object_local(m[1], dt * 3.0)
		match f.tipo:
			"lavoura":
				f.fase = fposmod(f.fase + dt / 18.0, 1.0)      # cresce, é colhida e brota de novo
				f.plantas.scale = Vector3(1, lerpf(0.3, 1.0, minf(1.0, f.fase * 1.25)), 1)
			"silo": jogo.linhas.pecas[q].get_node("nivel").scale.y = maxf(0.02, f.est.get("milho", 0.0) / _cabe(q, "milho"))
			"receptor", "deposito":
				var r: String = TIPOS[f.tipo].guarda
				for i in 4:
					(jogo.linhas.pecas[q].get_node(("nivel_%d" if r == "leite" else "ovos_%d") % (i + 1)) as Node3D).visible = f.est.get(r, 0.0) / _cabe(q, r) > i / 4.0 + 0.01
			"granja":
				for i in 6:
					(jogo.linhas.pecas[q].get_node("ovo_%d" % (i + 1)) as Node3D).visible = i < 4
			"doca":
				for i in 8:
					(jogo.linhas.pecas[q].get_node("caixa_%d" % (i + 1)) as Node3D).visible = i < (f.est.get("potes", 0.0) / _cabe(q, "potes") + f.est.get("caixas", 0.0) / _cabe(q, "caixas")) * 8.0
				_dirigir(q, dt)


func _no_lugar(q: String) -> void:
	var c: Node3D = fichas[q].carro
	c.position = Vector3(0, 0, -5.4)
	c.rotation = Vector3.ZERO
	c.visible = true
	fichas[q].carro_corpo.collision_layer = 1
	var p := c.to_local(jogo.jogador.position)      # quem estiver na vaga sai para o lado
	if absf(p.x) < 1.6 and absf(p.z) < 4.2:
		jogo.jogador.position = c.to_global(Vector3(2.2 if p.x > 0.0 else -2.2, 0.1, p.z))


## Sai pela rua da frente, vai até o portão e some. Na volta, faz o mesmo caminho.
func _dirigir(q: String, dt: float) -> void:
	var f: Dictionary = fichas[q]
	var c: Node3D = f.carro
	if f.caminhao == "parado":
		if f.get("andou", false):
			f.andou = false
			_no_lugar(q)
		return
	f.andou = true
	f.carro_corpo.collision_layer = 0
	var n: Node3D = jogo.linhas.pecas[q]
	var a := n.to_global(Vector3(0, 0, -5.4))
	var rua := n.to_global(Vector3(0, 0, -13.0)).z
	var ps := [a, Vector3(a.x, 0, rua), Vector3(46, 0, rua), Vector3(46, 0, -9), Vector3(75, 0, -9)]
	var total := 0.0
	for i in 4:
		total += ps[i].distance_to(ps[i + 1])
	var volta: bool = f.s > VIAGEM_S / 2.0
	var k: float = (VIAGEM_S - f.s if volta else f.s) / (VIAGEM_S / 2.0 - 1.0)
	c.visible = k < 1.0
	var onde := Linhas._no_trilho(ps, clampf(k, 0.0, 1.0) * total)
	var frente := Linhas._no_trilho(ps, minf(clampf(k, 0.0, 1.0) * total + 1.5, total)) - Linhas._no_trilho(ps, maxf(clampf(k, 0.0, 1.0) * total - 1.5, 0.0))
	c.global_position = onde
	if frente.length() > 0.1:
		c.global_rotation.y = lerp_angle(c.global_rotation.y, atan2(-frente.x, -frente.z) + (PI if volta and k > 0.12 else 0.0), minf(1.0, dt * 8.0))
