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
const VIAGEM_S := 12.0        # da doca à cidade e de volta, na conta da entrega
const ESTRADA := 1.0 / Etapa2.DEVAGAR      # o caminhão anda mais devagar que a conta: fica este tanto a mais na estrada, e carrega mais depressa para o ciclo dar o mesmo
const SOME_S := 0.6           # o tempo dele na cidade, fora da vista
const LONGE := 118.0          # metros da vaga até sumir
const CURVA_M := 10.0         # raio das esquinas
const RUA_Z := -36.5          # a rua da frente: entre a vaca do começo e a venda
const MANOBRA_M := 5.0        # raio da ré para entrar na vaga
const BALDE_S := 5.0          # o que passou no último minuto, de 5 em 5 segundos
const BALDES := 12
const CARGA_S := [2.0, 3.0, 4.0, 6.0, 8.0]      # potes por segundo do palete para o caminhão
const REFINO := 0.8           # 5 potes entram na refinadora e saem 4
const NOBRE := 2.0            # e cada um vale o dobro
const NA_CAIXA := 1.1         # o pote que vai em caixa fechada vale 10% a mais
const APERTA := 2.0           # e o caminhão leva o dobro deles
const SELECAO := 1.15         # o pote com ovo selecionado vale 15% a mais
const SOJA_POTES := 2.0       # potes de proteína vegetal por saca de soja
const VEGETAL := 120.0        # $ de cada um
const OMEGA := 200.0          # cada peixe vira um pote de ômega-3 e um de colágeno
const COLAGENO := 120.0
## Cada grão: quanto a lavoura rende, o que a extratora faz com ele e quanto vale.
const GRAOS := {
	"milho": {"rende": 1.0, "desenho": "hiper", "pote": "hipercalórico", "un": "hipercalóricos", "vale": HIPER},
	"soja": {"rende": 1.0, "desenho": "oleo", "pote": "óleo de soja", "un": "óleos de soja", "vale": 180.0},
	"amendoim": {"rende": 1.5, "desenho": "amendoim", "pote": "pasta de amendoim", "un": "pastas de amendoim", "vale": 150.0}}
## Quem dá para contratar em cada linha: id -> nome, o que faz, salário por minuto e em que tipos mexe.
const EQUIPE := {
	"tratador": {"nome": "Tratador", "diz": "+15% de leite e de ovos", "mais": 1.15, "paga": 200.0, "onde": ["curral", "granja"], "cara": 4},
	"agricultor": {"nome": "Agricultor", "diz": "+20% na lavoura e nos peixes", "mais": 1.2, "paga": 200.0, "onde": ["lavoura", "tanque"], "cara": 7},
	"operador": {"nome": "Operador", "diz": "+15% de capacidade nas máquinas", "mais": 1.15, "paga": 400.0, "onde": ["misturador", "extratora", "prensa", "envase", "moinho", "refinadora", "encaixotadora", "organizador"], "cara": 10},
	"motorista": {"nome": "Motorista", "diz": "A viagem do caminhão cai de 12 para 9 segundos", "mais": 0.75, "paga": 300.0, "onde": ["doca"], "cara": 13}}
const VACAS := [
	[[0, 0.35, 0]],
	[[-1.95, 0.15, 0], [-0.65, 0.15, 0], [0.65, 0.15, 0], [1.95, 0.15, 0]],
	[[-2.5, -2.4, 180], [0, -2.4, 180], [2.5, -2.4, 180], [-2.5, 2.4, 0], [0, 2.4, 0], [2.5, 2.4, 0]],
	[[-3.15, -2.4, 180], [-1.05, -2.4, 180], [1.05, -2.4, 180], [3.15, -2.4, 180], [-3.15, 2.4, 0], [-1.05, 2.4, 0], [1.05, 2.4, 0], [3.15, 2.4, 0]],
	[[-3.6, -2.4, 180], [-1.8, -2.4, 180], [0, -2.4, 180], [1.8, -2.4, 180], [3.6, -2.4, 180], [-3.6, 2.4, 0], [-1.8, 2.4, 0], [0, 2.4, 0], [1.8, 2.4, 0], [3.6, 2.4, 0]]]
const CURRAL_M := [3.0, 6.0, 8.0, 9.0, 10.0]

## taxa: por minuto, ou quanto guarda, em cada nível. certos: os níveis que já estão no jogo ou que o Pedro aprovou. Os outros são proposta.
const TIPOS := {
	"lavoura": {"nome": "Lavoura", "modelo": "fabrica/lavoura_%d", "taxa": [12, 18, 30, 48, 75], "un": "sacas", "certos": [1, 2]},
	"silo": {"nome": "Silo", "modelo": "fabrica/silo_%d", "taxa": [60, 120, 240, 480, 960], "un": "sacas", "guarda": "milho", "certos": [1]},
	"moinho": {"nome": "Moinho de ração", "modelo": "fabrica/moinho_%d", "taxa": [24, 36, 60, 100, 150], "un": "sacas", "certos": [1]},
	"tanque": {"nome": "Tanque de peixes", "modelo": "fabrica/tanque_%d", "taxa": [10, 16, 26, 40, 60], "un": "peixes", "certos": []},
	"prensa": {"nome": "Prensa de peixe", "modelo": "fabrica/prensa_%d", "taxa": [16, 26, 40, 60, 90], "un": "peixes", "certos": []},
	"organizador": {"nome": "Organizador de ovos", "modelo": "fabrica/organizador_%d", "taxa": [60, 100, 160, 260, 400], "un": "ovos", "certos": []},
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
	"silo": [["milho", ["lavoura"], "a esteira da lavoura"]], "moinho": [["milho", ["silo"], "a esteira do silo"]], "extratora": [["milho", ["silo_b", "lavoura"], "a esteira do silo ou da lavoura"]],
	"prensa": [["peixe", ["tanque"], "a esteira do tanque de peixes"]], "organizador": [["ovos", ["granja"], "a esteira do galinheiro"]],
	"receptor": [["leite", ["curral"], "o cano do curral"]], "deposito": [["ovos", ["granja", "organizador"], "a esteira do galinheiro"]],
	"misturador": [["leite", ["receptor", "moinho"], "o cano de leite, ou a esteira da farinha de soja"]], "envase": [["whey", ["misturador", "extratora", "refinadora", "prensa_b"], "o cano do misturador"]], "refinadora": [["whey", ["misturador"], "o cano do misturador"]], "encaixotadora": [["potes", ["envase"], "a esteira da envasadora"]], "doca": [["potes", ["envase", "encaixotadora"], "a esteira da envasadora"]]}
const MANDA := {"tanque": "a prensa", "prensa": "a envasadora", "organizador": "o depósito", "lavoura": "o silo", "silo": "o moinho ou a extratora", "moinho": "a criação", "extratora": "a envasadora", "curral": "o receptor", "granja": "o depósito", "receptor": "o misturador", "deposito": "o misturador", "misturador": "a envasadora", "envase": "o caminhão", "refinadora": "a envasadora", "encaixotadora": "o caminhão"}
const O_NOME := {"prensa": "a prensa", "organizador": "o organizador", "silo": "o silo", "moinho": "o moinho", "extratora": "a extratora", "curral": "a criação", "granja": "a criação", "receptor": "o receptor", "deposito": "o depósito", "misturador": "o misturador", "refinadora": "a refinadora", "envase": "a envasadora", "encaixotadora": "a encaixotadora", "doca": "o caminhão"}
const ORDEM := ["doca", "encaixotadora", "envase", "refinadora", "misturador", "extratora", "prensa", "receptor", "deposito", "organizador", "curral", "granja", "tanque", "moinho", "silo", "lavoura"]      # quem recebe anda antes de quem manda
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
var equipe := {}              # "faixa:função" -> o boneco
var quadro: Node3D            # o quadro de vagas
var casa: Node3D
var _de := {}                 # quem recebe de cada uma: nome -> [nomes]
var _vem := {}                # e de quem cada uma recebe
var _marca := -1
var _falta := {}              # o que falta ligar em cada uma, e quem está ligado com quem: só muda com as linhas
var _grupos := []
var _grupos_de := 0           # quantas máquinas havia quando eles foram feitos
var _estoque_t := 0.0
var _fila: Array[String] = []      # as máquinas na ordem em que trabalham
var _t := 0.0
var _numero := 0
var _placa_t := 0.0
var _balde := 0
var _balde_t := 0.0
var _medindo := 0.0
var _ocupado := false


# ------------------------------------------------------------------ peças

static func e_copia(q: String) -> bool:
	return "#" in q


func por(tipo: String, onde: Vector3, nivel := 1, giro := 0.0) -> String:
	_numero += 1
	var q := "%s#%d" % [tipo, _numero]
	fichas[q] = {"tipo": tipo, "nivel": nivel, "est": {}, "sai": {"n": 0.0, "v": 0.0}, "vacas": 0, "nutrida": 0.0, "lim": {}, "baldes": [], "caminhao": "parado", "carga": {"n": 0.0, "v": 0.0}, "s": 0.0, "fase": randf(), "grao": "milho", "faixa": -1, "sai_b": {"n": 0.0, "v": 0.0}}
	fichas[q].baldes.resize(BALDES)
	fichas[q].baldes.fill(0.0)
	_vestir(q, Transform3D(Basis(Vector3.UP, giro), onde))
	return q


## Com oito linhas são mais de mil pecinhas. As pequenas não fazem sombra própria e somem de longe, quando já têm poucos pontos na tela.
static func aliviar(n: Node3D) -> void:
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		if not m.mesh:
			continue
		var tam := (m.mesh.get_aabb().size * m.global_basis.get_scale()).length()
		if tam < 0.8:
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			m.visibility_range_end = maxf(18.0, tam * 75.0)


static func modelo(tipo: String, nivel: int) -> String:
	if nivel == 1 and tipo in ["granja", "envase"]:
		return "inicio/galinheiro" if tipo == "granja" else "fabrica/envasadora_1"
	var m: String = TIPOS[tipo].modelo
	return m % nivel if "%" in m else m


static func largura(tipo: String, nivel: int) -> float:
	return {"curral": CURRAL_M[nivel - 1] + 0.4, "lavoura": 5.6, "granja": 4.4, "tanque": 4.4}.get(tipo, 2.4)


## Quantas deste tipo estão na fazenda, com as que já vieram montadas.
func quantas(tipo: String) -> int:
	return fichas.values().filter(func(f: Dictionary) -> bool: return f.tipo == tipo).size()


## A de menor nível deste tipo. Vazio: nenhuma.
func a_menor(tipo: String, fora := []) -> String:
	var achou := ""
	for q: String in fichas:
		if fichas[q].tipo == tipo and q not in fora and (achou == "" or fichas[q].nivel < fichas[achou].nivel):
			achou = q
	return achou


## O que uma deste tipo faz neste nível, para a loja.
static func faz(tipo: String, nivel: int) -> String:
	var x: Dictionary = TIPOS[tipo]
	match tipo:
		"curral": return "cabem %d %s" % [x.taxa[nivel - 1], "vaca" if nivel == 1 else "vacas"]
		"doca": return "%d potes por viagem" % x.taxa[nivel - 1]
		"extratora": return "%d potes por minuto" % x.taxa[nivel - 1]
	return "guarda %s %s" % [_n(x.taxa[nivel - 1]), x.un] if x.has("guarda") else "%s %s por minuto" % [_n(x.taxa[nivel - 1]), x.un]


## Quanto o nível seguinte dá a mais, em %.
static func ganho(tipo: String, nivel: int) -> int:
	var t: Array = TIPOS[tipo].taxa
	return roundi(((doca_por_minuto(nivel + 1) / doca_por_minuto(nivel) if tipo == "doca" else float(t[nivel]) / t[nivel - 1]) - 1.0) * 100.0)


## Sobe a de menor nível deste tipo. Se ela não puder crescer onde está, tenta a seguinte. Devolve o que dizer.
func melhorar_a_menor(tipo: String) -> String:
	var fora := []
	while fora.size() < quantas(tipo):
		var q := a_menor(tipo, fora)
		var era: int = fichas[q].nivel
		await mudar_nivel(q, era + 1)
		if fichas[q].nivel > era:
			return "%s: a de menor nível subiu para o nível %d" % [TIPOS[tipo].nome, era + 1]
		fora.append(q)
	return "Nenhuma pode crescer onde está. Mude de lugar antes"


## Põe na fazenda o modelo do nível de agora, no lugar do antigo.
func _vestir(q: String, t: Transform3D) -> void:
	var f: Dictionary = fichas[q]
	var li := jogo.linhas
	var velho: Node3D = li.pecas.get(q)
	var n := Fazenda3D.por(li, modelo(f.tipo, f.nivel))
	n.transform = t
	aliviar(n)
	li.pecas[q] = n
	Linhas.largo[q] = largura(f.tipo, f.nivel)
	var l: float = Linhas.largo[q] - 0.4
	li.corpos[q] = Formas.parede(n, Vector3(l, 1.2 if f.tipo == "doca" else 2.6, l), Vector3(0, 0.6 if f.tipo == "doca" else 1.3, 0))
	if f.tipo == "granja":
		if velho:
			Galinha.mudar(velho, n)
		Galinha.soltar(n, 4 if not velho else 1)
		aliviar(n)
	if f.tipo == "lavoura":
		_semear(q)
	if f.tipo == "doca":
		f.carro = Fazenda3D.por(Formas.grupo(n), "pecas/caminhao_%d" % f.nivel)
		f.carro.rotation.y = PI / 2.0      # o modelo vem de lado
		var peca := {}
		for c: Node3D in f.carro.get_children():      # fora do modelo virado, a frente de tudo é -z
			var onde: Transform3D = f.carro.transform * c.transform
			f.carro.remove_child(c)
			f.carro.get_parent().add_child(c)
			c.transform = onde
			peca[str(c.name)] = c
		var casca: Node3D = f.carro
		f.carro = casca.get_parent()
		casca.queue_free()
		f.rodagem = Rodagem.por(f.carro, [peca.corpo, peca.letreiro], [peca.roda_fe, peca.roda_fd], [peca.roda_me, peca.roda_md, peca.roda_te, peca.roda_td],
			0.45, 5.1, Vector3(0.95, 0.62, 3.98))
		f.carro_corpo = Formas.parede(f.carro, Vector3(2.5, 2.8, 7.6), Vector3(0, 1.4, 0))
		var carro: Node3D = f.carro      # o motor soa só de quem está rodando e à vista; o Som deixa tocar os 2 mais próximos
		Som.fonte(carro, "motor", func() -> bool: return f.caminhao != "parado" and carro.visible and not jogo.parado)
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


## Os pés do grão desta lavoura, e a cor do grão colhido.
func _semear(q: String) -> void:
	var f: Dictionary = fichas[q]
	var n: Node3D = jogo.linhas.pecas[q]
	if is_instance_valid(f.get("plantas")) and f.plantas.get_parent() == n:
		f.plantas.queue_free()
	f.plantas = Fazenda3D.por(n, "fabrica/plantas_" + f.grao)
	var monte := n.get_node_or_null("grao") as MeshInstance3D
	if monte:
		monte.material_override = null if f.grao == "milho" else Malhas.material(Color("d9cf9a") if f.grao == "soja" else Color("b9783f"))


## Planta o próximo grão. O que vem depois dela muda de produto sozinho.
func trocar_grao(q: String, para := "") -> void:
	var f: Dictionary = fichas[q]
	f.grao = para if para else _outro_grao(q)
	f.sai = {"n": 0.0, "v": 0.0}
	_semear(q)
	_marca = -1
	_ver_linhas()
	jogo.linhas.redesenhar()
	jogo.telas.anunciar(nome(q), _diz_nivel(q, f.nivel))


func _outro_grao(q: String) -> String:
	var gs := GRAOS.keys()
	return gs[(gs.find(fichas[q].grao) + 1) % gs.size()]


## O grão que chega nesta máquina, seguindo as esteiras até a lavoura.
func _grao_de(q: String, passos := 0) -> String:
	if fichas[q].tipo == "lavoura":
		return fichas[q].grao
	if passos < 6:
		for d: String in recebe_de(q):
			var p := d.trim_suffix("_b")
			if fichas[p].tipo in ["lavoura", "silo", "moinho"]:
				return _grao_de(p, passos + 1)
	return "milho"


func nome(q: String) -> String:
	var f: Dictionary = fichas[q]
	match f.tipo:
		"lavoura": return "Lavoura de " + f.grao
		"moinho" when manda_para(q).any(func(d: String) -> bool: return Linhas.tipo_de(d) == "misturador"): return "Moinho de farinha de soja"
	return TIPOS[f.tipo].nome


func unidade(q: String) -> String:
	var f: Dictionary = fichas[q]
	return GRAOS[f.grao].un if f.tipo == "extratora" else TIPOS[f.tipo].un


## O que sai por esta ponta, para a tela.
func produto(q: String) -> String:
	var f: Dictionary = fichas[q.trim_suffix("_b")]
	match f.tipo:
		"extratora": return GRAOS[f.grao].pote
		"prensa": return "colágeno" if q.ends_with("_b") else "ômega-3"
		"misturador":
			var de := recebe_de(q).map(func(d: String) -> String: return Linhas.tipo_de(d))
			return "proteína de soja" if "moinho" in de and "receptor" not in de else "whey"
	return "whey"


## O que sai desta ponta: produto -> parte, somando 1. É o desenho do pote na esteira, na placa da saída e no palete. Vazio: não faz produto.
func mistura(q: String, passos := 0) -> Dictionary:
	var f: Dictionary = fichas[q.trim_suffix("_b")]
	match f.tipo:
		"extratora": return {GRAOS[f.grao].desenho: 1.0}
		"prensa": return {"colageno" if q.ends_with("_b") else "omega": 1.0}
		"refinadora": return {"nobre": 1.0}
		"misturador": return f.mix if f.get("mix") else {"soja" if produto(q) != "whey" else "whey": 1.0}
		"envase", "encaixotadora", "doca":
			var r := {}
			var lados := [["", 1.0]]
			if f.tipo == "envase" and recebe_de(q + "_b"):
				var b: float = f.get("lado_b", 0.5) if recebe_de(q) else 1.0
				lados = [["", 1.0 - b], ["_b", b]]
			for x: Array in lados:
				var de := recebe_de(q + x[0])
				var pesos := de.map(func(d: String) -> float: return jogo.linhas.fluxo.entre(d, q + x[0]) + 0.01)
				var soma: float = pesos.reduce(func(s: float, n: float) -> float: return s + n, 0.0)
				for i in de.size() if passos < 4 else 0:
					var m := mistura(de[i], passos + 1)
					for k: String in m:
						r[k] = r.get(k, 0.0) + m[k] * x[1] * pesos[i] / soma
			return r if r else {"whey": 1.0}
	return {}


# ------------------------------------------------------------------ equipe

func contratado(q: String, funcao: String) -> bool:
	return equipe.has("%d:%s" % [fichas[q].faixa, funcao])


func _ajuda(q: String) -> float:
	if equipe.is_empty():      # perguntam centenas de vezes a cada conta
		return 1.0
	for f: String in EQUIPE:
		if fichas[q].tipo in EQUIPE[f].onde:
			return EQUIPE[f].mais if contratado(q, f) else 1.0
	return 1.0


## Onde esta pessoa trabalha: a primeira máquina da linha que é da função dela. Vazio: não há serviço para ela aqui.
func posto(faixa: int, funcao: String) -> String:
	for tipo: String in EQUIPE[funcao].onde:
		for q: String in faixas[faixa].pecas:
			if fichas[q].tipo == tipo:
				return q
	return ""


## Contrata, ou dispensa quem já está.
func contratar(faixa: int, funcao: String) -> void:
	var k := "%d:%s" % [faixa, funcao]
	if equipe.has(k):
		equipe[k].queue_free()
		equipe.erase(k)
		return
	if posto(faixa, funcao) == "":
		return
	var b := Boneco.new()
	add_child(b)
	b.cara = EQUIPE[funcao].cara + faixa % 3
	b.scale = Vector3.ONE
	equipe[k] = b


func salarios(faixa := -1) -> float:
	var s := 0.0
	for k: String in equipe:
		if faixa < 0 or k.begins_with("%d:" % faixa):
			s += EQUIPE[k.get_slice(":", 1)].paga
	return s


## Cada um anda de um lado para o outro ao lado da máquina dele, e para um pouco em cada ponta.
func _passear() -> void:
	for k: String in equipe:
		var q := posto(k.get_slice(":", 0).to_int(), k.get_slice(":", 1))
		var b: Boneco = equipe[k]
		var n: Node3D = jogo.linhas.pecas[q]
		var lado := Linhas.tam(q) / 2.0 + 0.45
		var t := fposmod(jogo.tempo + hash(k) % 10, 10.0)
		var anda := t < 2.0 or t >= 5.0 and t < 7.0
		var z := lerpf(-1.0, 1.0, clampf(t / 2.0, 0.0, 1.0) if t < 5.0 else 1.0 - clampf((t - 5.0) / 2.0, 0.0, 1.0))
		b.global_position = n.to_global(Vector3(lado, 0, z))
		b.global_rotation.y = n.global_rotation.y + ((0.0 if t < 5.0 else PI) if anda else -PI / 2.0)
		b._mexer(1.0 if anda else 0.0, 0.0)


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
	jogo.telas.anunciar("%s nível %d" % [nome(q), nivel], _diz_nivel(q, nivel))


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
		"doca": return "%d potes por viagem, até %d por minuto" % [x.taxa[nivel - 1], roundi(doca_por_minuto(nivel, viagem_s(q)))]
	return "%s %s por minuto" % [_n(limite(q, nivel)), unidade(q)]


# ------------------------------------------------------------------ limites

func _leite_mult() -> float:
	return (1.2 if skill.has("pasto") else 1.0) * (1.2 if skill.has("rebanho") else 1.0)


func _maquina_mult() -> float:
	return (1.25 if skill.has("reguladas") else 1.0) * (1.25 if skill.has("maxima") else 1.0)


func litros_pote() -> float:
	return Prototipo.LITROS_POTE * (0.8 if skill.has("concentrado") else 1.0)


static func doca_por_minuto(nivel: int, viagem := VIAGEM_S) -> float:
	var c: float = TIPOS.doca.taxa[nivel - 1]
	return 60.0 * c / (c / CARGA_S[nivel - 1] + viagem)


func viagem_s(q: String) -> float:
	return VIAGEM_S * _ajuda(q)


## O tempo que ele passa de verdade fora da doca.
func estrada_s(q: String) -> float:
	return viagem_s(q) * ESTRADA


## Potes por segundo do palete para o caminhão: mais que CARGA_S, para pagar o tempo a mais na estrada.
func carga_s(q: String) -> float:
	var n: int = fichas[q].nivel
	var enche: float = TIPOS.doca.taxa[n - 1] / CARGA_S[n - 1]
	return TIPOS.doca.taxa[n - 1] / maxf(1.0, enche - (estrada_s(q) - viagem_s(q)))


## Quanto esta máquina consegue por minuto, sem contar o que chega nela.
func limite(q: String, nivel := 0) -> float:
	var f: Dictionary = fichas[q]
	var t: float = TIPOS[f.tipo].taxa[(nivel if nivel else f.nivel) - 1]
	match f.tipo:
		"curral": return f.vacas * LEITE_VACA * _leite_mult() * _ajuda(q) * (1.0 + (RACAO - 1.0) * f.nutrida)
		"granja": return t * _ajuda(q) * (1.0 + (RACAO - 1.0) * f.nutrida)
		"misturador", "envase", "moinho", "extratora", "refinadora", "encaixotadora", "prensa", "organizador": return t * _maquina_mult() * _ajuda(q)
		"lavoura": return t * GRAOS[f.grao].rende * _ajuda(q)
		"tanque": return t * _ajuda(q)
		"doca": return doca_por_minuto(nivel if nivel else f.nivel, viagem_s(q)) * (APERTA if so_caixas(q) else 1.0)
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
		_acender(0.4)
		_escrever()


## Quem está ligado em quem. Só refaz quando alguma linha muda.
func _ver_linhas() -> void:
	var li := jogo.linhas
	if li.mudancas == _marca:
		return
	_marca = li.mudancas
	_de.clear()
	_vem.clear()
	_falta.clear()
	_grupos = []
	for l in li.linhas:
		if l.para == "":
			continue
		var de: String = Linhas._origem(l)
		var para: String = Linhas._destino(l)
		if e_copia(de) and e_copia(para):
			_de.get_or_add(de, []).append(para)
			_vem.get_or_add(para, []).append(de)
	for q: String in fichas:      # grão novo: o que restava do outro se perde
		if fichas[q].tipo in ["silo", "moinho", "extratora"]:
			var g := _grao_de(q)
			if g != fichas[q].grao:
				fichas[q].grao = g
				fichas[q].est.clear()
				fichas[q].sai = {"n": 0.0, "v": 0.0}
	_falta.clear()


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
	if _fila.size() != fichas.size():
		_fila.clear()
		for tipo: String in ORDEM:
			for q: String in fichas:
				if fichas[q].tipo == tipo:
					_fila.append(q)
	for q in _fila:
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
			if r == "racao" and fichas[p].tipo == "misturador":
				if fichas[q].grao != "soja":      # só a soja vira proteína
					faltam -= 1
					continue
				onde = "farinha"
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
func _escoar(q: String, r: String, destinos: Array, qual := "sai") -> void:
	var s: Dictionary = fichas[q][qual]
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
			var tem: float = e.get(r, 0.0)
			if tem > 0.0:
				fez = _mandar(q, _de.get(q, []), r, tem, e.get(r + "$", 0.0))      # nos ovos, o $ conta quantos são selecionados
				e[r + "$"] = e.get(r + "$", 0.0) * (1.0 - fez / tem)
			e[r] = tem - fez
			_limitou(q, "vazio" if e[r] < 0.5 else "cheio" if e[r] > _cabe(q, r) * 0.98 else "bem", dt)
		"silo":
			var tem: float = e.get("milho", 0.0)
			if tem > 0.0:
				fez = _mandar(q, _de.get(q, []), "milho", tem)      # a ração primeiro: é ela que faz o leite render
				if tem - fez > 0.0:
					fez += _mandar(q, _de.get(q + "_b", []), "milho", tem - fez)
				e.milho = tem - fez
			_limitou(q, "vazio" if e.get("milho", 0.0) < 0.5 else "cheio" if e.milho > _cabe(q, "milho") * 0.98 else "bem", dt)
		"lavoura", "curral", "granja", "tanque":
			if f.tipo in ["curral", "granja"]:
				var quer := _come(q) / 60.0 * dt
				var come := minf(quer, e.get("racao", 0.0))
				e.racao = e.get("racao", 0.0) - come
				f.nutrida = lerpf(f.nutrida, come / quer, minf(1.0, dt / 4.0))
			var vaga: float = maxf(0.0, limite(q) / 60.0 * 4.0 - f.sai.n)
			fez = minf(pode, vaga)
			f.sai.n += fez
			_limitou(q, "limite" if fez >= pode * 0.98 else "saida", dt)
			_escoar(q, {"lavoura": "milho", "curral": "leite", "granja": "ovos", "tanque": "peixe"}[f.tipo], _de.get(q, []))
		"moinho", "extratora":
			var vaga: float = maxf(0.0, maxf(4.0, limite(q) / 60.0 * 4.0) - f.sai.n)
			var tem: float = e.get("milho", 0.0)
			fez = minf(minf(pode, tem), vaga)
			e.milho = tem - fez
			f.sai.n += fez
			if f.tipo == "extratora":
				f.sai.v += fez * GRAOS[f.grao].vale
			_limitou(q, "limite" if fez >= pode * 0.98 else "saida" if vaga < tem else "milho", dt)
			_escoar(q, "racao" if f.tipo == "moinho" else "whey", _de.get(q, []))
		"prensa":
			var vaga: float = maxf(0.0, maxf(4.0, limite(q) / 60.0 * 4.0) - maxf(f.sai.n, f.sai_b.n))
			var tem: float = e.get("peixe", 0.0)
			fez = minf(minf(pode, tem), vaga)
			e.peixe = tem - fez
			f.sai.n += fez
			f.sai.v += fez * OMEGA
			f.sai_b.n += fez
			f.sai_b.v += fez * COLAGENO
			_limitou(q, "limite" if fez >= pode * 0.98 else "saida" if vaga < tem else "peixe", dt)
			_escoar(q, "whey", _de.get(q, []))
			_escoar(q, "whey", _de.get(q + "_b", []), "sai_b")
		"misturador":
			var vaga: float = maxf(0.0, limite(q) / 60.0 * 4.0 - f.sai.n)
			var a: float = e.get("leite", 0.0) / litros_pote()
			var b: float = e.get("farinha", 0.0) * SOJA_POTES
			var tem := a + b
			fez = minf(minf(pode, tem), vaga)
			var soja := minf(b, maxf(fez / 2.0, fez - a))      # com os dois, metade de cada
			var whey := fez - soja
			var ovos: float = e.get("ovos", 0.0)
			var com := minf(whey, ovos)
			var bons: float = e.get("ovos$", 0.0) * com / ovos if ovos > 0.0 else 0.0
			e.leite = maxf(0.0, e.get("leite", 0.0) - whey * litros_pote())
			e.farinha = maxf(0.0, e.get("farinha", 0.0) - soja / SOJA_POTES)
			e.ovos = ovos - com
			e["ovos$"] = maxf(0.0, e.get("ovos$", 0.0) - bons)
			f.sai.n += fez
			f.sai.v += (whey - com + (com + bons * (SELECAO - 1.0)) * Etapa2.OVO_2) * Prototipo.WHEY + soja * VEGETAL
			f.com_ovo = lerpf(f.get("com_ovo", 0.0), com / fez if fez > 0.0 else 0.0, dt / 4.0)
			if fez > 0.0:
				var mix: Dictionary = f.get_or_add("mix", {})
				for x: Array in [["ovo", com], ["whey", whey - com], ["soja", soja]]:
					mix[x[0]] = lerpf(mix.get(x[0], x[1] / fez), x[1] / fez, minf(1.0, dt / 4.0))
			_limitou(q, "limite" if fez >= pode * 0.98 else "saida" if vaga < tem else "farinha de soja" if produto(q) != "whey" else "leite", dt)
			_escoar(q, "whey", _de.get(q, []))
		"refinadora", "encaixotadora", "organizador":
			var entra: String = {"refinadora": "whey", "encaixotadora": "potes", "organizador": "ovos"}[f.tipo]
			var rende := REFINO if f.tipo == "refinadora" else 1.0
			var vaga: float = maxf(0.0, limite(q) / 60.0 * 4.0 - f.sai.n) / rende
			var tem: float = e.get(entra, 0.0)
			fez = minf(minf(pode, tem), vaga)
			if fez > 0.0:
				var v: float = e.get(entra + "$", 0.0) * fez / tem
				e[entra] = tem - fez
				e[entra + "$"] = e.get(entra + "$", 0.0) - v
				f.sai.n += fez * rende
				f.sai.v += fez if f.tipo == "organizador" else v * (REFINO * NOBRE if f.tipo == "refinadora" else NA_CAIXA)
			_limitou(q, "limite" if fez >= pode * 0.98 else "saida" if vaga < tem else entra, dt)
			_escoar(q, {"refinadora": "whey", "encaixotadora": "caixas", "organizador": "ovos"}[f.tipo], _de.get(q, []))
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
			if fez > 0.0:
				f.lado_b = lerpf(f.get("lado_b", de_b / fez), de_b / fez, minf(1.0, dt / 4.0))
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
			var braco: float = carga_s(q) * dt      # em lugares: o pote em caixa ocupa metade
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
			if f.s >= estrada_s(q):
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
	if not _falta.has(q):
		_falta[q] = _ver_falta(q)
	return _falta[q]


func _ver_falta(q: String) -> String:
	var tipo: String = fichas[q].tipo
	for p: Array in PRECISA.get(tipo, []):
		if not recebe_de(q).any(func(d: String) -> bool: return Linhas.tipo_de(d) in p[1]) and not (tipo == "envase" and recebe_de(q + "_b")):
			return "Falta ligar " + p[2]
	if tipo == "misturador" and not recebe_de(q).any(func(d: String) -> bool: return Linhas.tipo_de(d) == "receptor" or fichas[d].grao == "soja"):
		return "Esta farinha não é de soja. Plante soja na lavoura"
	if tipo == "prensa" and (not _de.has(q) or not _de.has(q + "_b")):
		return "Falta ligar a saída do %s até a envasadora" % ("ômega-3" if not _de.has(q) else "colágeno")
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
		"limite": return "No limite dela" if tipo in ["lavoura", "extratora", "prensa", "envase", "refinadora", "encaixotadora"] else "No limite dele"
		"saida": return "Sobra: %s já tem o bastante" % (O_NOME.get(Linhas.tipo_de(manda_para(q)[0]).trim_suffix("_b"), "") if manda_para(q) else MANDA.get(tipo, ""))
		"vazio": return "Vazio: gasta tudo o que chega"
		"cheio": return "Cheio: chega mais do que sai"
		"bem": return "Tem estoque"
		"": return "Começando"
	if m == "whey" and tipo == "envase":
		var de := recebe_de(q) + recebe_de(q + "_b")
		m = produto(de[0]) if de else "whey"
	return "Espera " + (fichas[q].grao if m == "milho" else m)


## Todas as máquinas ligadas entre si formam uma linha de produção.
func grupos() -> Array:
	_ver_linhas()
	if _grupos and _grupos_de == fichas.size():
		return _grupos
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
	_grupos = gs
	_grupos_de = fichas.size()
	return gs


## O que este grupo deve dar por minuto com tudo rodando cheio: {potes, valor, segura, salario}. O valor é antes dos salários.
func previsto(g: Array) -> Dictionary:
	var s := {"curral": 0.0, "granja": 0.0, "misturador": 0.0, "envase": 0.0, "doca": 0.0, "refinadora": 0.0, "encaixotadora": 0.0, "organizador": 0.0, "tanque": 0.0, "prensa": 0.0}
	var campo := {}           # de cada grão: o que a lavoura dá, o que o moinho e a extratora aguentam
	for x: String in GRAOS:
		campo[x] = {"lavoura": 0.0, "moinho": 0.0, "extratora": 0.0, "cria": false, "mistura": false}
	var direto := false       # há misturador ligado direto na envasadora, sem passar pela refinadora
	var solto := false        # e envasadora ligada direto no caminhão
	var sem_selecao := false  # e galinheiro ligado direto no depósito
	var quer := 0.0
	var paga := {}
	var vao := func(q: String, tipo: String) -> bool: return manda_para(q).any(func(d: String) -> bool: return Linhas.tipo_de(d) == tipo)
	for q: String in g:
		var tipo: String = fichas[q].tipo
		paga[fichas[q].faixa] = true
		if TIPOS[tipo].has("guarda") or falta(q):
			continue
		direto = direto or tipo == "misturador" and vao.call(q, "envase")
		solto = solto or tipo == "envase" and vao.call(q, "doca")
		sem_selecao = sem_selecao or tipo == "granja" and vao.call(q, "deposito")
		if tipo in ["curral", "granja"] and recebe_de(q):
			quer += _come(q)
		if tipo in ["lavoura", "moinho", "extratora"]:
			var c: Dictionary = campo[fichas[q].grao]
			c[tipo] += limite(q)
			if tipo == "moinho":
				c.cria = c.cria or vao.call(q, "curral") or vao.call(q, "granja")
				c.mistura = c.mistura or vao.call(q, "misturador")
		else:
			s[tipo] += limite(q)
	# a ração conta pelo que o grão consegue dar, e não pelo que já foi comido
	var comido := 0.0
	for x: String in campo:
		var c: Dictionary = campo[x]
		var vai := minf(quer - comido, minf(c.lavoura, c.moinho)) if c.cria else 0.0
		comido += vai
		c.lavoura -= vai
		c.moinho -= vai
	var racao := comido / quer if quer > 0.0 else 0.0
	var leite := 0.0
	var ovos := 0.0
	for q: String in g:
		var f: Dictionary = fichas[q]
		if f.tipo in ["curral", "granja"] and not falta(q):
			var tudo: float = limite(q) / (1.0 + (RACAO - 1.0) * f.nutrida) * (1.0 + (RACAO - 1.0) * (racao if recebe_de(q) else 0.0))
			if f.tipo == "curral":
				leite += tudo / litros_pote()
			else:
				ovos += tudo
	var bons := minf(s.organizador, ovos)
	if s.organizador > 0.0 and not sem_selecao:
		ovos = bons
	# o misturador: whey, proteína de soja ou os dois
	var sacas: float = minf(campo.soja.lavoura, campo.soja.moinho) if campo.soja.mistura else 0.0
	var po := minf(leite + sacas * SOJA_POTES, s.misturador)
	var soja := minf(sacas * SOJA_POTES, maxf(po / 2.0, po - leite))
	campo.soja.lavoura -= soja / SOJA_POTES
	var com := minf(ovos, po - soja)
	var valor_po := (po - soja - com + com * Etapa2.OVO_2 * (1.0 + (SELECAO - 1.0) * bons / maxf(ovos, 0.001))) * Prototipo.WHEY + soja * VEGETAL
	var segura := "o misturador"
	if s.misturador > leite + sacas * SOJA_POTES:
		segura = "o leite" if leite > 0.0 else "a lavoura" if campo.soja.lavoura <= 0.001 else "o moinho"
	if s.refinadora > 0.0:
		var entra := minf(po, s.refinadora)
		var resto := po - entra if direto else 0.0
		if not direto and po > s.refinadora + 0.5:
			segura = "a refinadora"
		valor_po *= (entra * REFINO * NOBRE + resto) / maxf(po, 0.001)
		po = entra * REFINO + resto
	# a outra entrada: o que sai das extratoras. O peixe manda um pote para cada entrada
	var extra := 0.0
	var valor_extra := 0.0
	for x: String in campo:
		var n := minf(campo[x].lavoura, campo[x].extratora)
		extra += n
		valor_extra += n * GRAOS[x].vale
		if po == 0.0 and n > 0.0:
			segura = "a lavoura" if campo[x].lavoura <= campo[x].extratora else "a extratora"
	var peixe := minf(s.tanque, s.prensa)
	if po + extra == 0.0 and peixe > 0.0:
		segura = "o tanque de peixes" if s.tanque <= s.prensa else "a prensa"
	po += peixe
	valor_po += peixe * COLAGENO
	extra += peixe
	valor_extra += peixe * OMEGA
	var tudo := po + extra
	for x: Array in [[s.envase, "a envasadora"], [s.encaixotadora if s.encaixotadora > 0.0 and not solto else INF, "a encaixotadora"], [s.doca, "o caminhão"]]:
		if tudo > x[0] - 0.5:
			tudo = minf(tudo, x[0])
			segura = x[1]
	var h := minf(extra, maxf(tudo / 2.0, tudo - po))
	var na_caixa := minf(tudo, s.encaixotadora) / maxf(tudo, 0.001)
	var salario := 0.0
	for x: int in paga:
		salario += salarios(x) if x >= 0 else 0.0
	return {"potes": tudo, "valor": (h * valor_extra / maxf(extra, 0.001) + (tudo - h) * valor_po / maxf(po, 0.001)) * (1.0 + (NA_CAIXA - 1.0) * na_caixa), "segura": segura, "salario": salario}


func total_previsto() -> Dictionary:
	var t := {"potes": 0.0, "valor": 0.0, "salario": 0.0}
	for g: Array in grupos():
		var p := previsto(g)
		t.potes += p.potes
		t.valor += p.valor
		t.salario += p.salario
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
	var cs := [["", erro if erro else "%s de %s %s. %s" % [_n(f.est.get(x.guarda, 0.0)), _n(x.taxa[f.nivel - 1]), x.un, _diz_motivo(q)] if x.has("guarda") else "%s de %s %s por minuto. %s" % [_n(agora(q)), _n(limite(q)), unidade(q), _diz_motivo(q)]]]
	if f.nivel > 1:
		cs.append(["G", "Voltar ao nível %d" % (f.nivel - 1)])
	if f.tipo == "curral":
		cs.append(["F", "Mais vacas. São %d de %d" % [f.vacas, cabem_vacas(q)]])
		cs.append(["Q", "Menos vacas"])
	if f.tipo == "lavoura":
		cs.append(["F", "Plantar " + _outro_grao(q)])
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
		p.visible = longe < 15.0
		if not p.visible:
			continue
		p.scale = Vector3.ONE * clampf(longe / 11.0, 0.5, 1.4)
		var x: Dictionary = TIPOS[f.tipo]
		var linhas := ["%s, nível %d" % [nome(q), f.nivel]]
		if x.has("guarda"):
			linhas.append("%s de %s %s" % [_n(f.est.get(x.guarda, 0.0)), _n(x.taxa[f.nivel - 1]), x.un])
			linhas.append("passam %s por minuto" % _n(agora(q)))
		elif f.tipo == "doca":
			linhas.append("%s de %s potes por minuto" % [_n(agora(q)), _n(limite(q))])
			linhas.append("Na carga: %d de %d" % [int(f.carga.n), roundi(x.taxa[f.nivel - 1] * (APERTA if so_caixas(q) else 1.0))] if f.caminhao == "parado" else "Foi entregar %s" % Dados.dinheiro(f.carga.v))
		else:
			linhas.append("%s de %s %s por minuto" % [_n(agora(q)), _n(limite(q)), unidade(q)])
		p.modulate = Color("ff9d7a") if erro else Color("ffd766") if motivo(q) == "limite" else Color("fffdf2")
		if q != inteira:
			p.text = nome(q) + "\n" + (erro if erro else linhas[1].get_slice(" por minuto", 0))
			continue
		if f.tipo == "curral":
			linhas.append("%d de %d vacas" % [f.vacas, cabem_vacas(q)])
		if f.tipo == "envase":
			for lado: Array in [["", "whey"], ["_b", "hiper"]]:
				var de := recebe_de(q + lado[0])
				if de:
					linhas.append("Fila de %s: %d" % [produto(de[0]) if Linhas.tipo_de(de[0]) != "refinadora" else "whey refinado", int(f.est.get(lado[1], 0.0))])
		if f.tipo in ["curral", "granja"] and recebe_de(q):
			linhas.append("Com ração: +%d%%" % roundi((RACAO - 1.0) * f.nutrida * 100.0))
		if f.tipo == "refinadora":
			linhas.append("5 potes viram 4, que valem o dobro")
		if f.tipo == "organizador":
			linhas.append("Ovo selecionado: o pote com ele vale 15% a mais")
		if f.tipo == "prensa":
			linhas.append("Cada peixe vira 1 ômega-3 e 1 colágeno")
		if f.tipo == "extratora":
			linhas.append("Cada saca vira 1 pote de " + GRAOS[f.grao].pote)
		if f.tipo == "encaixotadora":
			linhas.append("Caixas de 4: o caminhão leva o dobro, e valem 10% a mais")
		if f.tipo == "misturador":
			linhas.append("Cada saca vira 2 potes de proteína de soja" if produto(q) != "whey" else "%d%% saem com ovo" % roundi(f.get("com_ovo", 0.0) * 100.0))
		linhas.append(erro if erro else _diz_motivo(q))
		if f.nivel not in x.certos or f.grao != "milho":
			linhas.append("(número proposto)")
		p.text = "\n".join(linhas)


## Quanto ela faz do que poderia, de 0 a 1. Quem só guarda é medido pelo que entrega do que as seguintes pedem.
func parte(q: String) -> float:
	if fichas[q].has("media"):
		return fichas[q].media
	if not TIPOS[fichas[q].tipo].has("guarda"):
		return Lampadas._de(agora(q), limite(q))
	return Lampadas._de(agora(q), _pedem(q))


## O que as máquinas seguintes levariam deste depósito por minuto. A que não está esperando por ele já leva tudo o que pede.
func _pedem(q: String) -> float:
	var fx := jogo.linhas.fluxo
	var s := 0.0
	for d: String in manda_para(q):
		var leva := fx.entre(q, d)
		var quer := 0.0
		var meu: String = fichas[q].tipo
		match Linhas.tipo_de(d):
			"misturador" when meu == "deposito": quer = agora(d) if motivo(q) == "vazio" else 0.0      # um ovo para cada pote
			"misturador": quer = limite(d) * litros_pote() if motivo(d) == "leite" else 0.0
			"moinho", "extratora": quer = limite(d) if motivo(d) == "milho" else 0.0
		for o: String in recebe_de(d):      # o que outro igual a este já entrega, este não precisa entregar
			if o.trim_suffix("_b") != q and Linhas.tipo_de(o.trim_suffix("_b")) == meu:
				quer -= fx.entre(o, d)
		s += maxf(leva, quer)
	return s


func _acender(dt: float) -> void:
	for q: String in fichas:
		if fichas[q].tipo == "doca":      # carrega de uma vez e viaja: em um minuto cabem poucas viagens, e a conta balança
			var p := Lampadas._de(agora(q), limite(q))
			fichas[q].media = lerpf(fichas[q].get("media", p), p, minf(1.0, dt / 60.0))
		jogo.lampadas.ver(q, jogo.linhas.pecas[q], parte(q), falta(q) != "", dt)


func _process(dt: float) -> void:
	if not ligada or jogo.parado:
		return
	_passear()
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
			"tanque":      # os três peixes dão a volta na água
				for i in 3:
					var x: Node3D = jogo.linhas.pecas[q].get_node("peixe_%d" % (i + 1))
					var g := dt * (0.35 + i * 0.12)
					x.position = Vector3(0.2, x.position.y, 0.2) + Vector3(x.position.x - 0.2, 0, x.position.z - 0.2).rotated(Vector3.UP, g)
					x.rotation.y += g
			"doca": _dirigir(q, dt)
	_estoque_t -= dt
	if _estoque_t <= 0.0:
		_estoque_t = PASSO_S      # o estoque só muda a cada conta
		_mostrar_estoque()


func _mostrar_estoque() -> void:
	for q: String in fichas:
		var f: Dictionary = fichas[q]
		match f.tipo:
			"silo": jogo.linhas.pecas[q].get_node("nivel").scale.y = maxf(0.02, f.est.get("milho", 0.0) / _cabe(q, "milho"))
			"receptor", "deposito":
				var r: String = TIPOS[f.tipo].guarda
				var cheio: float = f.est.get(r, 0.0) / _cabe(q, r)
				var n := 0
				while n < 4 and cheio > n / 4.0 + 0.01:
					n += 1
				_mostrar_ate(q, "nivel_%d" if r == "leite" else "ovos_%d", 4, n)
			"granja":
				_mostrar_ate(q, "ovo_%d", 6, 4)
			"doca":
				_mostrar_ate(q, "caixa_%d", 8, clampi(ceili((f.est.get("potes", 0.0) / _cabe(q, "potes") + f.est.get("caixas", 0.0) / _cabe(q, "caixas")) * 8.0), 0, 8))


## Mostra as n primeiras de tantas partes desta máquina. Só mexe nelas quando a conta muda, ou quando a máquina troca de modelo.
func _mostrar_ate(q: String, parte_n: String, tantas: int, n: int) -> void:
	var f: Dictionary = fichas[q]
	var no: Node3D = jogo.linhas.pecas[q]
	if f.get("mostra_n", -1) == n and f.get("mostra_de") == no.get_instance_id():
		return
	f.mostra_n = n
	f.mostra_de = no.get_instance_id()
	for i in tantas:
		(no.get_node(parte_n % (i + 1)) as Node3D).visible = i < n


func _no_lugar(q: String) -> void:
	var c: Node3D = fichas[q].carro
	c.position = Vector3(0, 0, -5.4)
	c.rotation = Vector3.ZERO
	c.visible = true
	fichas[q].carro_corpo.collision_layer = 1
	var p := c.to_local(jogo.jogador.position)      # quem estiver na vaga sai para o lado
	if absf(p.x) < 1.6 and absf(p.z) < 4.2:
		jogo.jogador.position = c.to_global(Vector3(2.2 if p.x > 0.0 else -2.2, 0.1, p.z))


## Sai pela rua da frente, vai até o portão e some. Na volta faz o mesmo caminho, passa da vaga e entra de ré.
func _dirigir(q: String, dt: float) -> void:
	var f: Dictionary = fichas[q]
	var c: Node3D = f.carro
	var cheio: float = clampf(f.carga.get("lugar", 0.0) / TIPOS.doca.taxa[f.nivel - 1], 0.0, 1.0)
	if f.caminhao == "parado":
		if f.get("andou", false):
			f.andou = false
			_no_lugar(q)
		f.rodagem.parar(dt, cheio)
		return
	f.andou = true
	f.carro_corpo.collision_layer = 0
	var n: Node3D = jogo.linhas.pecas[q]
	var dura := (estrada_s(q) - SOME_S) * 0.46      # a volta tem a ré: fica com o resto
	var volta_s := estrada_s(q) - SOME_S - dura
	var para := [n.global_transform, f.get("beira"), dura]
	if f.get("para") != para:      # mudou de lugar ou ganhou motorista
		f.para = para
		f.ida = _rota(n, f.get("beira"), false, dura)
		f.volta = _rota(n, f.get("beira"), true, volta_s)
	var s: float = f.s + _t + Engine.get_physics_interpolation_fraction() / Engine.physics_ticks_per_second      # a conta anda de 0,1 em 0,1 s: aqui entra o que já passou desde a última
	var volta: bool = s >= dura + SOME_S
	c.visible = volta or s < dura
	if not c.visible:
		return
	var e: Dictionary = f.volta.em((s - dura - SOME_S) / volta_s) if volta else f.ida.em(s / dura)
	c.global_position = e.pos
	c.global_rotation.y = e.giro
	f.rodagem.andar(dt, e, 0.0 if volta else cheio)


static func _rota(n: Node3D, beira: Variant, volta: bool, dura: float) -> Trajeto:
	var a := n.to_global(Vector3(0, 0, -5.4))
	var sai := n.to_global(Vector3(0, 0, -13.0))
	var rua := sai.z
	var ps: Array[Vector3] = [a]
	if beira != null:      # as do canto sudoeste saem pela beira oeste
		rua = -23.5
		ps.append_array([Vector3(beira, 0, a.z), Vector3(beira, 0, rua), Vector3(-4.5, 0, rua), Vector3(5.5, 0, RUA_Z)])
	elif sai.z < a.z - 7.0:      # de frente para a rua
		if a.x >= -10.0:
			rua = minf(rua, RUA_Z)
		ps.append(Vector3(a.x, 0, rua))
		if rua > -33.0:      # passa na frente dos caminhões que param mais adiante
			ps.append_array([Vector3(-4.5, 0, rua), Vector3(5.5, 0, RUA_Z)])
	else:      # o jogador virou a vaga: sai para onde ela aponta e desce até a rua
		ps.append(sai)
		if sai.z > a.z + 1.0:
			ps.append(sai + Vector3(8, 0, 0))
		ps.append(Vector3(ps[-1].x, 0, RUA_Z))
	ps.append_array([Vector3(46, 0, minf(ps[-1].z, RUA_Z)), Vector3(46, 0, -9), Vector3(75, 0, -9)])
	var l: Array[Vector3] = [a]
	var falta := LONGE      # quem vem de longe some antes do portão
	for i in range(1, ps.size()):
		var d := l[-1].distance_to(ps[i])
		if d < 1.0:
			continue
		l.append(l[-1].lerp(ps[i], minf(1.0, falta / d)))
		falta -= d
		if falta <= 0.0:
			break
	var giro := atan2(a.x - sai.x, a.z - sai.z)
	var t := _pela_volta(l, giro) if volta else _pela_ida(l, giro)
	var forca := 1.0
	while true:      # ganha tempo na arrancada, na freada e na curva antes de correr mais na reta
		t.marcar(22.0 * pow(forca, 0.25), 4.0 * forca, 6.0 * forca, 8.0 * forca, 6.0 * sqrt(forca), volta, not volta)
		if t.tempo <= dura or forca > 4.0:
			return t.durar(dura)
		forca *= 1.15
	return t


static func _rumo(a: Vector3, b: Vector3) -> float:
	return atan2(a.x - b.x, a.z - b.z)


## Anda pelos pontos, com as esquinas arredondadas. sobra: metros a mais depois do último.
static func _pelos_pontos(t: Trajeto, l: Array[Vector3], sobra: float) -> void:
	var come := 0.0
	for i in range(1, l.size()):
		var g := _rumo(l[i - 1], l[i])
		var d := l[i - 1].distance_to(l[i])
		var vira := 0.0
		var tira := 0.0
		if i < l.size() - 1:
			vira = angle_difference(g, _rumo(l[i], l[i + 1]))
			var meia := tan(minf(absf(vira), 2.9) / 2.0)
			tira = minf(CURVA_M * meia, minf(d, l[i].distance_to(l[i + 1])) / 2.0)
			if meia < 0.01:
				tira = 0.0
		var anda := d - come - tira + (sobra if i == l.size() - 1 else 0.0)
		if anda > 0.01:
			t.reto(anda)
		if tira > 0.0:
			t.curva(rad_to_deg(vira), tira / tan(minf(absf(vira), 2.9) / 2.0))
		come = tira


static func _pela_ida(l: Array[Vector3], giro: float) -> Trajeto:
	var t := Trajeto.new().comecar(l[0], giro)
	_pelos_pontos(t, l, 0.0)
	return t


static func _pela_volta(l: Array[Vector3], giro: float) -> Trajeto:
	var vem := l.duplicate()
	vem.reverse()
	var vaga: Vector3 = vem.pop_back()
	var chega := _rumo(vem[-2], vem[-1])
	var t := Trajeto.new().comecar(vem[0], _rumo(vem[0], vem[1]))
	var vira := angle_difference(chega, giro)
	var passa := minf(MANOBRA_M * tan(minf(absf(vira), 2.9) / 2.0), vem[-1].distance_to(vaga) - 0.5)
	_pelos_pontos(t, vem, passa)
	t.curva(rad_to_deg(vira), passa / tan(minf(absf(vira), 2.9) / 2.0), -1)
	t.reto(vem[-1].distance_to(vaga) - passa, -1)
	return t
