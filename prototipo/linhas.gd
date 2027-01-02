class_name Linhas
extends Node3D
## Terceira etapa: a fábrica roda sozinha. Receptor de leite, depósito de ovos, e os canos e esteiras que o jogador liga à mão.
## Cada entrada e saída tem o seu encaixe na máquina: amarelo sai, azul entra.
## Os comandos são os do jogo: segurar o botão esquerdo, arrastar e soltar. O direito cancela. R vira a esquina, e o scroll muda a altura.
## Na mesma altura, duas linhas se juntam. Em alturas diferentes, uma passa por cima da outra.
## Uma linha também pode sair do meio de outra, ou terminar nela: ini e fim guardam o número da outra linha.

const CRIAS := Milho.CRIACAO
const PRECO_METRO := 40.0
const CABE_LEITE := 240.0
const CABE_OVOS := 48
const VAZAO := 12.0           # litros por segundo da vaca para o receptor
const OVO_ANDA_S := 0.4       # segundos entre dois ovos que entram no depósito
const PACIENCIA_S := 5.0      # quanto a panela espera encher antes de aceitar menos leite
const IMA := 1.5              # a que distância a ponta gruda na entrada ou na saída
const LONGE := 14.0           # até onde dá para mirar no chão
const ALTO := {"cano": 0.46, "esteira": 0.62}      # do molde verde
const LADO_A_LADO := {"cano": 0.55, "esteira": 1.1, "os dois": 0.75}      # de centro a centro, duas linhas lado a lado na mesma altura
const CORRE := 1.6            # metros por segundo do leite e dos ovos, só no desenho
const LARGO := {"cano": 0.4, "esteira": 1.0}
const LIGA := {
	"cano": [["vaca", "receptor"], ["receptor", "panela"], ["curral", "receptor"], ["receptor", "misturador"], ["misturador", "envasadora"], ["curral2", "receptor"], ["receptor", "misturador3"], ["misturador3", "envasadora"], ["extratora", "envasadora"]],
	"esteira": [["galinheiro", "deposito"], ["deposito", "panela"], ["deposito", "misturador"], ["granja", "deposito"], ["deposito", "misturador3"],
		["lavoura", "silo"], ["lavoura2", "silo"], ["silo", "moinho"], ["silo_b", "extratora"], ["moinho", "curral"], ["moinho", "galinheiro"], ["moinho", "granja"], ["moinho", "curral2"], ["envasadora", "conteiner"]]}
## As construções numeradas (maquinas.gd) se ligam por tipo: qualquer uma com qualquer outra que sirva.
const LIGA_N := {
	"cano": [["curral", "receptor"], ["receptor", "misturador"], ["misturador", "envase"], ["misturador", "refinadora"], ["refinadora", "envase"], ["extratora", "envase_b"], ["prensa", "envase_b"], ["prensa_b", "envase"]],
	"esteira": [["granja", "deposito"], ["granja", "organizador"], ["organizador", "deposito"], ["tanque", "prensa"], ["lavoura", "extratora"], ["moinho", "misturador"], ["deposito", "misturador"], ["lavoura", "silo"], ["silo", "moinho"], ["silo_b", "extratora"], ["moinho", "curral"], ["moinho", "granja"], ["envase", "doca"], ["envase", "encaixotadora"], ["encaixotadora", "doca"]]}
const BASE := [["vaca", "receptor"], ["receptor", "panela"], ["galinheiro", "deposito"], ["deposito", "panela"]]      # com estas, a fábrica roda sozinha
const DE_GRACA := {"receptor": ["cano", 25], "deposito": ["esteira", 20], "curral": ["cano", 15], "misturador": ["cano", 15], "curral2": ["cano", 25], "granja": ["esteira", 15], "misturador3": ["cano", 15], "lavoura": ["esteira", 15], "silo": ["esteira", 10], "moinho": ["esteira", 25], "extratora": ["esteira", 20], "lavoura2": ["esteira", 20], "conteiner": ["esteira", 20]}      # metros que vêm com a peça
const NOMES := {"vaca": "da ordenhadeira", "receptor": "do receptor", "panela": "do misturador", "galinheiro": "do galinheiro", "deposito": "do depósito", "curral": "do curral", "misturador": "do segundo misturador", "envasadora": "da envasadora", "curral2": "do segundo curral", "granja": "do segundo galinheiro", "misturador3": "do terceiro misturador", "lavoura": "da lavoura", "lavoura2": "da segunda lavoura", "silo": "do silo", "moinho": "do moinho", "extratora": "da extratora", "silo_b": "do silo", "conteiner": "do contêiner", "envase": "da envasadora, para o whey", "envase_b": "da envasadora, segunda entrada", "tanque": "do tanque de peixes", "prensa": "da prensa, ômega-3", "prensa_b": "da prensa, colágeno", "organizador": "do organizador", "doca": "do caminhão", "refinadora": "da refinadora", "encaixotadora": "da encaixotadora"}
const DESTINO := {"silo": "do silo, para o moinho", "silo_b": "do silo, para a extratora"}      # o silo tem uma saída para cada um
const LUGARES := {
	"receptor": [Vector3(-3.5, 0, -36.5), Vector3(-1, 0, -34), Vector3(2, 0, -36), Vector3(-4, 0, -30), Vector3(4, 0, -26)],
	"deposito": [Vector3(-9, 0, -36.5), Vector3(-9.5, 0, -32), Vector3(-7, 0, -30), Vector3(-12, 0, -28), Vector3(-4, 0, -24)],
	"curral": [Vector3(3, 0, -22), Vector3(-4, 0, -20), Vector3(14, 0, -22), Vector3(-6, 0, -10), Vector3(20, 0, -10)],
	"misturador": [Vector3(-13.5, 0, -36), Vector3(-14, 0, -32), Vector3(1.5, 0, -37), Vector3(-2, 0, -29), Vector3(5, 0, -36.6), Vector3(-20, 0, -38), Vector3(6, 0, -22)],
	"curral2": [Vector3(14, 0, -22), Vector3(-6, 0, -10), Vector3(20, 0, -10), Vector3(6, 0, -4), Vector3(28, 0, -22), Vector3(-20, 0, 4)],
	"granja": [Vector3(-17, 0, -22), Vector3(-32, 0, -22), Vector3(-22, 0, -17), Vector3(-10, 0, -20), Vector3(-26, 0, -28), Vector3(-14, 0, -12), Vector3(-28, 0, 2)],
	"misturador3": [Vector3(-14, 0, -31), Vector3(-10, 0, -27), Vector3(1.5, 0, -32), Vector3(-2, 0, -29), Vector3(-6, 0, -22), Vector3(10, 0, -16)],
	"lavoura": [Vector3(26, 0, -19), Vector3(27, 0, -28), Vector3(36, 0, -22), Vector3(30, 0, 2), Vector3(18, 0, 4), Vector3(36, 0, 14)],
	"lavoura2": [Vector3(34, 0, -19), Vector3(36, 0, -28), Vector3(27, 0, -29), Vector3(38, 0, 2), Vector3(18, 0, 12), Vector3(28, 0, 14)],
	"silo": [Vector3(20.5, 0, -15), Vector3(21, 0, -25), Vector3(22, 0, -32), Vector3(9, 0, -14), Vector3(12, 0, 2), Vector3(24, 0, 8)],
	"moinho": [Vector3(8.5, 0, -14), Vector3(9, 0, -29), Vector3(-2, 0, -14), Vector3(20, 0, -29), Vector3(8, 0, 2), Vector3(2, 0, 8)],
	"extratora": [Vector3(8, 0, -31), Vector3(6, 0, -36), Vector3(14, 0, -30), Vector3(-6, 0, -22), Vector3(20, 0, -34), Vector3(2, 0, 2)],
	"conteiner": [Vector3(-22, 0, -36), Vector3(-24, 0, -29), Vector3(-28, 0, -29), Vector3(-40, 0, -36), Vector3(-40, 0, -26), Vector3(-26, 0, -18), Vector3(-41, 0, -10), Vector3(-6, 0, 2)]}
const MODELOS := {"receptor": "pecas/receptor_1", "deposito": "fabrica/deposito_ovos_1", "curral": "fabrica/curral_2", "misturador": "fabrica/misturador_1", "curral2": "fabrica/curral_2", "granja": "fabrica/galinheiro_4", "misturador3": "fabrica/misturador_1", "lavoura": "fabrica/lavoura_1", "lavoura2": "fabrica/lavoura_1", "silo": "fabrica/silo_1", "moinho": "fabrica/moinho_1", "extratora": "fabrica/prensa_1", "conteiner": "fabrica/conteiner"}
const IGUAL := {"curral2": "curral", "lavoura2": "lavoura", "misturador3": "misturador"}      # a segunda peça do mesmo tipo funciona como a primeira
# crescer
const META := 60.0            # potes por minuto que cada parte da fábrica precisa aguentar
const META_2 := 120.0         # a meta seguinte, para quem continua
const META_3 := 180.0         # na etapa do milho a meta é em dinheiro: aqui é só o tamanho das barras
const GRANJA_S := 0.95        # segundos para cada ovo do segundo galinheiro
const FIRME_S := 20.0         # e por quanto tempo, para fechar o teste
const VACAS_NO_CURRAL := 10
const VACA_PRECO := 700.0
const VACA_SOBE := 1.35       # cada vaca custa mais que a anterior
const LOTE := 60.0            # litros de cada vez no segundo misturador
const LOTE_S := 8.0
const LOTE_S_2 := 4.8         # com o motor forte
const LEITE_ENTRA := Vector3(-4.35, 0, -42.6)
const SAI_COR := Color("f2b632")
const PONTA_COR := Color("f08a24")
const ENTRA_COR := Color("3d9bd6")
const OVO_ENTRA := Vector3(-9.2, 0, -42.6)
const BOCA := 1.0             # da parede da máquina até a primeira quina que a esteira pode fazer
const MESA := 0.5             # metade do lado da mesa em que as esteiras se encontram
const ALTURAS := [0.0, 0.8, 2.0]      # quanto a linha sobe: no chão, por cima de outra, e alta para passar andando embaixo
const NOME_ALTURA := ["no chão", "por cima", "alta"]
const INCLINA := {"cano": 1.2, "esteira": 0.6}      # metros que a rampa sobe em cada metro
const FOLGA := 0.55           # metros retos antes e depois da rampa
const IMA_LINHA := 0.9        # a que distância a ponta gruda no meio de outra linha
const PONTE := Vector2(0.4, 0.37)      # do cano que passa por cima de outro: metade do trecho alto, e quanto sobe
const PONTE_JUNCAO := 0.5     # quanto sobe se ao lado há uma junção, que é mais alta que o cano
const PASSA := 0.68           # para cada lado do meio da esteira, o cano fica inteiro em cima ou inteiro embaixo
const COLADO := 0.45          # duas linhas da mesma boca mais perto que isto andam como uma só
const ENCHE := 3.5            # metros por segundo do leite que entra em um cano vazio
const WHEY := [Color("f0cf6e"), Color("dcae48")]      # o que sai do segundo misturador
const NOBRE := [Color("fff3cf"), Color("ead9a4")]     # o que sai da refinadora
const RAMPA := 0.62           # a largura da esteira que sobe até a panela

var jogo: Prototipo
var fluxo := Fluxo.new()
var _calado := false         # não desenha a cada tentativa
var _ensaio := false         # só faz a conta: nada aparece, toca nem é anotado
var _na_mao_chao := []       # o chão da peça que está na mão, na hora de calcular
var _poupa := false          # o ligador automático desvia das entradas livres, se der
var somar := false           # do meio de uma linha: trazer mais para ela, em vez de levar dela
var _juncoes := []
var _ultima_mistura := {"whey": 1.0}
var _base := {}              # o plano das linhas prontas, para conferir a que está na mão. Vazio: refazer
var _pares := {}             # as ligações prontas, "de>para". Vazio: refazer
var _sei := {}               # o caminho e o chão de cada linha pronta, enquanto se procura caminho
var _sei_bocas := {}         # e as entradas e saídas livres
var _livres := {}            # o que já se conferiu com estas linhas
static var largo := {}        # o lado de cada construção numerada
var mudancas := 0            # sobe a cada linha feita ou guardada
var pecas := {}               # receptor e deposito
var corpos := {}
var leite := 0.0
var ovos := 0
var linhas: Array[Dictionary] = []      # {tipo, de, sai, para, pontos, nos, pago, id, ini, fim}. para vazio: ainda solta. O y dos pontos é quanto a linha subiu
var gratis := {"cano": 0, "esteira": 0}
var vacas := {}               # quantas em cada curral
var do_curral := {}           # litros de cada um esperando o cano
var lotes := {}               # o que está em cada misturador novo: {l, ovos, capim, t}
var _vieram := {}              # em cada curral, quantas eram da ordenhadeira
var dobrou := false           # já passou também da META_2
var feitos: Array[float] = [] # quando saiu cada pote com ovo, no último minuto
var _firme := 0.0
var _total := {}
var _paciencias := {}
var _choca := 0.0
var lote_auto := false        # o leite que está na panela veio pelo cano
var metros := 0
var vira := false
var nivel := 0                # a altura escolhida no scroll
var _ultima := 0              # o número da última linha feita
var _plano := _plano_vazio()
var _juntos: Array[Vector3] = []      # onde já tem mesa ou junção
var _traco := {}              # o trecho na mão: {linha, novo}
var _espera := 0.0
var _anda := 0.0
var _pisca := 0.0
var _previa: Node3D           # a linha que o jogador está puxando, antes de construir
var _previa_de := ""
var _previa_em := 0.0
var _bocas := {}              # o encaixe em cada máquina, com o aviso que aparece com a ferramenta na mão
var _mesas: Array[Node3D] = []      # onde duas linhas se encontram
var _espera_de := {}          # o trecho da cozinha, enquanto ninguém ligou nele
var _na_mao := {}
var _bocas_t := 0.0
var _bocas_para := []         # como estava tudo quando os encaixes foram acertados pela última vez
var _portas := {}             # na fazenda completa: os encaixes de cada ferramenta, com o que só muda quando se mexe em algo
static var _tipos := {}
static var _maquinas := {}     # ponta -> a máquina numerada dela. Vazio: é da partida normal
var _a_simplificar: Array = []       # as linhas novas ganham a versão de longe uma de cada vez, em segundo plano
var _simplifica_em := 0.0
var _simplificando: Variant = null
var _bocas_de := -1
var _mostras := {}            # boca de saída -> [de quem, altura]: os potes em cima dela mudam mesmo sem ninguém mexer na fábrica
var _mostra_t := 0.0
var _vista: Array[Plane] = []
var _vista_de := Transform3D(Basis(), Vector3.INF)
var _vista_fov := 0.0


func _ready() -> void:
	fluxo.li = self
	for t: String in LIGA:
		var y: float = Linha3D.ALTO[t]
		var m := Linha3D.criar(t, [Vector3(0, y, 0.5), Vector3(0, y, -0.5)])
		m.scale = Vector3.ONE * 0.36
		m.position = Vector3(0.45, -0.55, -0.85)
		m.rotation_degrees = Vector3(12, 20, 0)
		jogo.camera.add_child(m)
		_na_mao[t] = m


# ------------------------------------------------------------------ peças

func comprar(id: String) -> void:
	var onde: Vector3 = LUGARES[id][-1]
	var achou := false
	for sobra: float in [1.4, 0.0]:      # primeiro com espaço até a cerca das galinhas, para as linhas chegarem. Se não houver, onde couber
		for p: Vector3 in LUGARES[id]:
			if not achou and jogo.vago(Transform3D(Basis(), p), Vector3(tam(id), 1.4, tam(id) + 1.6)) and not tapa(p, tam(id), "") and not _encosta(p, tam(id), sobra) and (id != "granja" or cerca_cabe(Transform3D(Basis(), p), "")):
				onde = p
				achou = true
	var n := Fazenda3D.por(self, MODELOS[id], onde)
	pecas[id] = n
	corpos[id] = Formas.parede(n, Vector3(tam(id) - 0.4, 2.6, tam(id) - 0.4), Vector3(0, 1.3, 0))
	if DE_GRACA.has(id):
		gratis[DE_GRACA[id][0]] += DE_GRACA[id][1]
		if not jogo.robo and not jogo.preparando and jogo.guardados.is_empty():
			jogo.pega_ja = DE_GRACA[id][0]      # a ferramenta de ligar já vem para a mão
	if jogo.milho.montou(id, n) or jogo.exporta.montou(id):
		return
	if tipo_de(id) == "curral":
		Som.fonte(n, "vaca")
		_total[id] = Malhas.texto(n, "", Vector3(0.7, 2.03, -2.95), 40, Color.WHITE, Vector3(0, 180, 0))
		_por_no_curral(id)
		if id == "curral":
			jogo.telas.anunciar("CURRAL", "As vacas da ordenhadeira cabem aqui: use a corda")
		else:
			jogo.telas.anunciar("SEGUNDO CURRAL", "Cabem mais 10, e aqui o preço da vaca recomeça do menor")
		return
	if id == "granja":
		Galinha.soltar(n, 7)
		jogo.telas.anunciar("SEGUNDO GALINHEIRO", "63 ovos por minuto. Ligue a esteira dele no depósito")
		return
	if tipo_de(id) == "misturador":
		jogo.telas.anunciar("SEGUNDO MISTURADOR" if id == "misturador" else "TERCEIRO MISTURADOR", "Ligue o leite, os ovos e a saída para a envasadora")
		return
	_mostrar()
	if id == "receptor":
		jogo.telas.anunciar("RECEPTOR DE LEITE", "Tecla 6: ligue a ordenhadeira nele, e ele no misturador")
	else:
		jogo.telas.anunciar("DEPÓSITO DE OVOS", "Tecla 7: ligue o galinheiro nele, e ele no misturador")


## As peças compradas nesta mesma hora ainda não contam para a física: aqui se confere pela distância.
func _encosta(p: Vector3, largo: float, sobra: float) -> bool:
	for c: Node3D in [jogo.e2.casa_das_galinhas(), pecas.get("granja")]:      # com espaço para as linhas chegarem entre a peça e a cerca
		if c:
			var m := c.global_transform.affine_inverse() * p
			if Galinha.CERCADO.grow(largo / 2.0 + 0.2 + sobra).has_point(Vector2(m.x, m.z)):
				return true
	var g: Node3D = jogo.e2.casa_das_galinhas()
	if g and maxf(absf(p.x - g.position.x), absf(p.z - g.position.z)) < (largo + 4.2) / 2.0 + 0.2 + sobra * 1.6:      # as saídas dele ficam dos lados
		return true
	return pecas.keys().any(func(q: String) -> bool: return maxf(absf(p.x - pecas[q].position.x), absf(p.z - pecas[q].position.z)) < (largo + tam(q)) / 2.0 + 0.6)


## A cerca das galinhas deste galinheiro cabe aqui, sem linha nem construção no meio?
func cerca_cabe(t: Transform3D, menos: String) -> bool:
	var m := t.translated_local(Galinha.meio())
	return jogo.vago(m, Vector3(Galinha.CERCADO.size.x, 1.4, Galinha.CERCADO.size.y)) and not tapa(m.origin, Galinha.CERCADO.size.y, menos)


func alvos() -> Array:
	var vagas := [["quadro", jogo.planta.quadro.to_global(Vector3(0, 1.3, 0))]] if jogo.planta.quadro else []
	return vagas + pecas.keys().map(func(q: String) -> Array:
		if tipo_de(q) not in ["curral", "lavoura", "conteiner", "tanque"]:
			return [q, pecas[q].to_global(Vector3(0, 1.1, 0))]
		var p: Vector3 = pecas[q].to_local(jogo.jogador.position)      # o curral é grande: vale o lado mais perto
		return [q, pecas[q].to_global(Vector3(clampf(p.x, 0.6 - tam(q) / 2.0, tam(q) / 2.0 - 0.6), 1.1, clampf(p.z, 0.6 - tam(q) / 2.0, tam(q) / 2.0 - 0.6)))])


func no_chao() -> Array:
	return pecas.keys().map(func(q: String) -> Rect2: return Rect2(pecas[q].position.x - tam(q) / 2.0 - 0.4, pecas[q].position.z - tam(q) / 2.0 - 0.4, tam(q) + 0.8, tam(q) + 0.8))


static func tipo_de(q: String) -> String:
	var t: Variant = _tipos.get(q)      # perguntam milhares de vezes por segundo, e a resposta nunca muda
	if t == null:
		t = q.get_slice("#", 0) + ("_b" if q.ends_with("_b") else "") if "#" in q else IGUAL.get(q, q)
		_tipos[q] = t
	return t


static func nome_de(q: String) -> String:
	if "#" in q and tipo_de(q) in ["granja", "misturador"]:
		return "do galinheiro" if tipo_de(q) == "granja" else "do misturador"
	return NOMES[tipo_de(q) if "#" in q else q]


## Estas duas peças podem se ligar com este tipo de linha?
static func par_serve(tipo: String, de: String, para: String) -> bool:
	if "#" in de or "#" in para:
		return "#" in de and "#" in para and [tipo_de(de), tipo_de(para)] in LIGA_N[tipo]
	return [de, para] in LIGA[tipo]


## Todas as peças que existem e que poderiam estar do outro lado de uma linha que sai daqui, ou que chega aqui.
func parceiros(tipo: String, q: String, sai: bool) -> Array:
	var l := []
	if "#" in q:
		for par: Array in LIGA_N[tipo]:
			if par[0 if sai else 1] == tipo_de(q):
				var outro: String = par[1 if sai else 0]
				for o: String in pecas:
					if "#" in o and tipo_de(o) == outro.trim_suffix("_b"):
						l.append(o + ("_b" if outro.ends_with("_b") else ""))
		return l
	for par: Array in LIGA[tipo]:
		if par[0 if sai else 1] == q and porta(tipo, par[1 if sai else 0], not sai):
			l.append(par[1 if sai else 0])
	return l


## O lado do quadrado que a peça ocupa, com folga.
static func tam(q: String) -> float:
	if largo.has(q):
		return largo[q]
	return 6.4 if tipo_de(q) in ["curral", "conteiner"] else 5.6 if tipo_de(q) == "lavoura" else 4.4 if q == "granja" else 2.4


## No tamanho exato, para o gramado abrir a terra em volta.
func construido() -> Array:
	var cs := pecas.keys().map(func(q: String) -> Array:
		var n: Node3D = pecas[q]
		return [Transform2D(-n.global_rotation.y, Vector2(n.global_position.x, n.global_position.z)), Vector2.ONE * (tam(q) - 0.4)])
	for q: String in pecas:
		if tipo_de(q) == "granja":
			cs.append(Etapa2.chao_do_cercado(pecas[q]))
	if jogo and jogo.planta.casa:
		cs.append([Transform2D(0.0, Vector2(jogo.planta.casa.position.x, jogo.planta.casa.position.z)), Vector2(5.4, 4.6)])
	for l in linhas:      # uma faixa estreita embaixo de cada trecho
		for i in l.pontos.size() - 1:
			var a := Vector2(l.pontos[i].x, l.pontos[i].z)
			var b := Vector2(l.pontos[i + 1].x, l.pontos[i + 1].z)
			if maxf(l.pontos[i].y, l.pontos[i + 1].y) > 0.3:      # no alto, só os pilares abrem a terra
				continue
			cs.append([Transform2D((b - a).angle(), (a + b) / 2.0), Vector2(a.distance_to(b), 0.28 if l.tipo == "cano" else 0.6)])
		for p: Linha3D in l.partes:
			for q in p.pes:
				cs.append([Transform2D(0.0, q), Vector2.ONE * (0.3 if l.tipo == "cano" else 0.8)])
	return cs


## Guarda ali o que o jogador trouxe na mão. Serve enquanto falta ligar um lado.
func usar(q: String) -> void:
	if "#" in q:
		jogo.planta.usar(q)
		return
	if q == "conteiner":
		jogo.telas.encomendas()
		return
	if jogo.milho.usar(q):
		return
	if tipo_de(q) == "curral":
		jogo.telas.avisar("São %d de %d vacas" % [vacas[q], VACAS_NO_CURRAL])
		return
	if q == "granja":
		jogo.telas.avisar("Os ovos daqui só saem pela esteira. São 63 por minuto")
		return
	if tipo_de(q) == "misturador":
		jogo.telas.avisar("Faz 6 potes a cada %d segundos, com o leite e os ovos que chegam pelas ligações" % roundi(lote_s()))
		return
	if q == "receptor":
		var l := cabe_da_mao()
		if l < 0.1:
			jogo.telas.avisar("O receptor tem %d de %d L" % [int(leite), int(CABE_LEITE)])
			return
		jogo._misturar("receptor", leite, l, jogo.capim.get("leite", 0.0))
		leite += l
		jogo.cargas.leite -= l
		Som.aqui("despejar", pecas[q].global_position)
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
	return minf(jogo.cargas.leite, CABE_LEITE - leite)


# ------------------------------------------------------------------ entradas e saídas

## As pontas onde este tipo de linha encosta. Só o que já existe.
func portas(tipo: String) -> Array[Dictionary]:
	var l: Array[Dictionary] = []
	for par: Array in LIGA[tipo]:
		for i in 2:
			var p := porta(tipo, par[i], i == 0)
			if p and l.all(func(x: Dictionary) -> bool: return x.q != p.q or x.sai != p.sai):
				l.append(p)
	for q: String in pecas:
		if "#" in q:
			for lado: String in [q, q + "_b"]:
				for sai: bool in [true, false]:
					if LIGA_N[tipo].any(func(par: Array) -> bool: return par[0 if sai else 1] == tipo_de(lado)):
						l.append(porta(tipo, lado, sai))
	return l


func porta(tipo: String, q: String, sai: bool) -> Dictionary:
	var pos := Vector3.ZERO
	match tipo_de(q):
		"vaca":
			if jogo.sem_vaca:
				return {}
			pos = jogo.vaca_em(Vector3(1.7, 0, 2.3))
		"galinheiro":
			if not jogo.e2.casa_das_galinhas():
				return {}
			pos = jogo.e2.casa_das_galinhas().to_global(Vector3(2.6 if sai else -2.6, 0, -0.2))
		"panela": pos = LEITE_ENTRA if tipo == "cano" else OVO_ENTRA
		"envasadora":
			if not jogo.e2.envase():
				return {}
			pos = jogo.e2.envase().to_global(Vector3(-1.6, 0, 0) if sai else Vector3(-0.5, 0, 1.7))
		"silo_b":
			if not pecas.has(q.trim_suffix("_b")):
				return {}
			pos = pecas[q.trim_suffix("_b")].to_global(Vector3(-1.6, 0, 0))
		"prensa_b":
			if not pecas.has(q.trim_suffix("_b")):
				return {}
			pos = pecas[q.trim_suffix("_b")].to_global(Vector3(0.5, 0, -1.6))
		"tanque":
			if not pecas.has(q):
				return {}
			pos = pecas[q].to_global(Vector3(-1.5, 0, -2.55))
		"envase", "envase_b":
			if not pecas.has(q.trim_suffix("_b")):
				return {}
			pos = pecas[q.trim_suffix("_b")].to_global(Vector3(-0.5 if sai or q.ends_with("_b") else 0.5, 0, -1.6 if sai else 1.6))
		"conteiner":
			if not pecas.has(q):
				return {}
			pos = pecas[q].to_global(Vector3(0, 0, 3.65))
		"curral":
			if not pecas.has(q):
				return {}
			pos = pecas[q].to_global(Vector3(-0.5, 0, (tam(q) / 2.0 + 0.4) * (-1.0 if sai else 1.0)))
		"lavoura":
			if not pecas.has(q):
				return {}
			pos = pecas[q].to_global(Vector3(-0.5, 0, -3.2))
		"granja":
			if not pecas.has(q):
				return {}
			pos = pecas[q].to_global(Vector3(2.6 if sai else -2.6, 0, -0.2))
		_:
			if not pecas.has(q):
				return {}
			pos = pecas[q].to_global(Vector3(0.5 if tipo_de(q) == "misturador" and tipo == "esteira" else -0.5, 0, -1.6 if sai else 1.6))
	if tipo == "esteira":      # um metro reto na frente da boca: é o que a curva precisa para abrir
		var b := _boca(tipo, q, sai)
		pos = b.origin + b.basis.z.normalized() * BOCA
	pos.y = 0.0
	return {"q": q, "sai": sai, "pos": pos}


## Esta ponta já tem todas as ligações que podia? Uma saída pode ir para mais de um lugar.
func _ocupada(tipo: String, p: Dictionary) -> bool:
	var feitas := linhas.filter(func(l: Dictionary) -> bool: return l.tipo == tipo and (l.de == p.q and l.sai == p.sai or l.para == p.q and l.sai != p.sai)).size()
	return feitas >= (1 if "#" in p.q else parceiros(tipo, p.q, p.sai).size())      # nas numeradas há sempre mais alguém para ligar: a boca com linha já conta


func _tem_par(tipo: String, p: Dictionary) -> bool:
	return not parceiros(tipo, p.q, p.sai).is_empty()


## Dá para ligar a linha que começou ali com esta outra ponta?
func _combina(l: Dictionary, p: Dictionary) -> bool:
	return _opcoes(l).any(func(o: Array) -> bool: return p.sai != o[1] and _pode(l.tipo, o, p.q))


## O que esta linha pode ser: [de, sai]. A que nasce no meio de outra só se decide quando chega em algum lugar.
static func _opcoes(l: Dictionary) -> Array:
	return l.get("opcoes", [[l.de, l.sai]])


func _pode(tipo: String, o: Array, q: String) -> bool:
	var par: Array = [o[0], q] if o[1] else [q, o[0]]
	return par_serve(tipo, par[0], par[1]) and not ligada(par[0], par[1])


func ligada(de: String, para: String) -> bool:
	if _pares.is_empty():
		_pares[""] = true
		for l in linhas:
			if l.para != "":
				_pares[l.de + ">" + l.para if l.sai else l.para + ">" + l.de] = true
	return _pares.has(de + ">" + para)


## Quantas das quatro ligações já estão feitas.
func ligadas() -> int:
	return linhas.filter(func(l: Dictionary) -> bool: return l.para != "").size()


# ------------------------------------------------------------------ desenhar

func tipo_na_mao() -> String:
	return jogo.ferramenta if jogo.ferramenta in LIGA else ""


## Onde o jogador mira no chão, ou no plano desta altura.
func mira(y := 0.0) -> Vector3:
	var de := jogo.camera.global_position
	var d := -jogo.camera.global_basis.z
	var plano := Vector2(d.x, d.z)
	var t := (y - de.y) / d.y if absf(d.y) > 0.02 and (y - de.y) / d.y > 0.0 else INF
	t = minf(t, LONGE / maxf(plano.length(), 0.01))
	return Vector3(de.x + d.x * t, 0, de.z + d.z * t)


static func _chao(p: Vector3) -> Vector3:
	return Vector3(p.x, 0, p.z)


## A que distância da mira está este ponto da linha. No alto, vale mirar na peça ou no chão embaixo dela.
func _longe(p: Vector3, tipo: String) -> float:
	var d := _chao(p).distance_to(mira())
	return minf(d, _chao(p).distance_to(_chao(mira(p.y + Linha3D.ALTO[tipo])))) if p.y > 0.1 else d


## A que distância da quina uma linha pode emendar em outra: a mesa e a curva inteira precisam caber. No trecho curto, o meio dele.
static func _longe_da_quina(tipo: String, metros_: float) -> float:
	return 0.7 if tipo == "cano" else clampf(metros_ / 2.0 - 0.05, 0.7, MESA + Linha3D.CURVA)


## O ponto desta linha mais perto da mira: {p, d}. emenda: só onde cabe uma mesa ou uma junção.
func _ponto_em(l: Dictionary, emenda := false) -> Dictionary:
	var achou := {"p": Vector3.ZERO, "d": INF, "lado": Vector3.ZERO}
	for i in l.pontos.size() - 1:
		var a: Vector3 = l.pontos[i]
		var b: Vector3 = l.pontos[i + 1]
		if emenda:
			if absf(a.y - b.y) > 0.01 or a.distance_to(b) < 1.5:
				continue
			var d := (b - a).normalized() * _longe_da_quina(l.tipo, a.distance_to(b))
			a += d
			b -= d
		for y: float in [0.0, maxf(a.y, b.y) + Linha3D.ALTO[l.tipo]]:
			var m := _chao(mira(y))
			var q := Geometry3D.get_closest_point_to_segment(m, _chao(a), _chao(b))
			if q.distance_to(m) < achou.d:
				achou = {"p": Vector3(q.x, lerpf(a.y, b.y, _chao(a).distance_to(q) / maxf(_chao(a).distance_to(_chao(b)), 0.01)), q.z), "d": q.distance_to(m), "lado": (b - a).normalized()}
				if emenda:
					for j in _juntos:      # já tem uma mesa quase aqui: usa a mesma
						if j.distance_to(achou.p) < 1.1 and Geometry3D.get_closest_point_to_segment(j, l.pontos[i], l.pontos[i + 1]).distance_to(j) < 0.05:
							achou.p = j
			if maxf(a.y, b.y) < 0.1:
				break
	return achou


func _da(id: int) -> Dictionary:
	for l in linhas:
		if l.id == id:
			return l
	return {}


## O fim do trecho: gruda na entrada ou na saída que serve, ou no meio de uma linha que vai para o mesmo lugar.
func _fim(l: Dictionary) -> Dictionary:
	var m := mira()
	var a := _chao(l.pontos[-1])      # a ponta solta anda de quadro em quadro, contando de onde a linha saiu
	var melhor := {"pos": a + Esquadro.encaixar(m - a) + Vector3(0, ALTURAS[nivel], 0), "q": ""}
	var perto := IMA
	for p in portas(l.tipo):
		if _combina(l, p) and p.pos.distance_to(m) < perto:
			perto = p.pos.distance_to(m)
			melhor = p
	if melhor.q:
		return melhor
	perto = IMA_LINHA
	for o in linhas:
		if o.tipo != l.tipo or o.para == "" or is_same(o, l) or o.id == l.get("ini", 0):
			continue
		for op: Array in _opcoes(l):
			var q := _destino(o) if op[1] else _origem(o)
			if _pode(l.tipo, op, q):
				var e := _ponto_em(o, true)
				if e.d < perto:
					perto = e.d
					melhor = {"pos": e.p, "q": q, "sai": not op[1], "em": o.id}
	return melhor


## Uma ponta solta, uma entrada ou saída livre, ou o meio de uma linha pronta, perto da mira.
func _comeco(tipo: String) -> Dictionary:
	var m := mira()
	var perto := IMA
	var achou := {}
	for l in linhas:
		if l.tipo == tipo and l.para == "" and _longe(l.pontos[-1], tipo) < perto:
			perto = _longe(l.pontos[-1], tipo)
			achou = l
	for p in portas(tipo):
		if not _ocupada(tipo, p) and p.pos.distance_to(m) < perto:
			perto = p.pos.distance_to(m)
			achou = {"tipo": tipo, "de": p.q, "sai": p.sai, "para": "", "pontos": [p.pos], "nos": [], "pago": 0.0, "livres": 0}
	if achou:
		return achou
	perto = IMA_LINHA
	for l in linhas:
		if l.tipo == tipo and l.para:
			var e := _ponto_em(l, true)
			if e.d >= perto:
				continue
			var ops := _escolhe_ramo(_ramos(l))
			if ops:
				perto = e.d
				achou = {"tipo": tipo, "de": ops[0][0], "sai": ops[0][1], "opcoes": ops, "ini": l.id, "para": "", "pontos": [e.p], "nos": [], "pago": 0.0, "livres": 0}
	return achou


## Quando dá para somar e para dividir, vale o que o jogador escolheu.
func _escolhe_ramo(ops: Array) -> Array:
	return [ops[1 if somar else 0]] if ops.size() == 2 else ops


## A junção pronta na mira. Vazio: nenhuma.
func _juncao_na_mira() -> Dictionary:
	var perto := 0.9
	var achou := {}
	for x: Dictionary in _juncoes:
		if x.tipo == tipo_na_mao() and _longe(x.p, x.tipo) < perto:
			perto = _longe(x.p, x.tipo)
			achou = x
	return achou


## F, com o cano ou a esteira na mão: na junção que divide, troca quem recebe primeiro. No meio de uma linha, troca entre somar e dividir.
func trocar() -> void:
	if _traco:
		return
	var x := _juncao_na_mira()
	if x:
		if not x.soma and x.q in Fluxo.DIVIDEM:
			jogo.telas.avisar(fluxo.trocar(x.q))
			_desenhar_todas()      # a luz da junção muda
			jogo.anotar("dividiu", "Junção %s: %s" % [nome_de(x.q), fluxo.diz(x.q).to_lower()])
		return
	var l := mirada()
	if l and l.para and _ramos(l).size() == 2:
		somar = not somar


## O que dizer da junção ou da linha na mira, antes de puxar.
func _diz_mirada() -> Array:
	var x := _juncao_na_mira()
	if x:
		var un: String = Fluxo.UNIDADE[tipo_de(x.q.trim_suffix("_b"))]
		if x.soma:
			return [["", "Soma: %d %s por minuto" % [roundi(fluxo.por_minuto("", x.q)), un]]]
		var cs := [["", "Divide: %d %s por minuto" % [roundi(fluxo.por_minuto(x.q, "")), un]]]
		return cs + [["F", "Trocar. Agora: " + fluxo.diz(x.q).to_lower()]] if x.q in Fluxo.DIVIDEM else cs
	var l := mirada()
	if not l or l.para == "" or _ponto_em(l, true).d > IMA_LINHA:
		return []
	var ops := _ramos(l)
	if ops.is_empty():
		return []
	var cs := [["Segure o esquerdo", "Dividir: levar daqui para outro lugar" if _escolhe_ramo(ops)[0][1] else "Somar: trazer mais para esta linha"]]
	return cs + [["F", "Trocar para " + ("dividir" if somar else "somar")]] if ops.size() == 2 else cs


## O que dá para tirar do meio desta linha: levar o que ela leva para outro lugar, ou trazer mais para onde ela vai.
func _ramos(l: Dictionary) -> Array:
	return [[_origem(l), true], [_destino(l), false]].filter(func(o: Array) -> bool:
		return parceiros(l.tipo, o[0], o[1]).any(func(q: String) -> bool:
			return not (ligada(o[0], q) if o[1] else ligada(q, o[0]))))


## O scroll com um trecho na mão muda a altura. Sem trecho, quem usa o scroll é o jogo.
func rodar(passo: int) -> bool:
	if not _traco or not tipo_na_mao():
		return false
	nivel = clampi(nivel + passo, 0, ALTURAS.size() - 1)
	return true


func apertou() -> void:
	if _traco:
		return
	var l := _comeco(tipo_na_mao())
	if l:
		_traco = {"linha": l, "novo": true}
		nivel = 0
		for i in ALTURAS.size():
			if absf(ALTURAS[i] - l.pontos[-1].y) < absf(ALTURAS[nivel] - l.pontos[-1].y):
				nivel = i
	else:
		jogo.telas.avisar("Comece em uma SAÍDA amarela, em uma ENTRADA azul ou no meio de uma linha que possa se dividir")


## Soltou no mesmo lugar: só marcou o começo. Soltou longe: constrói o trecho.
func soltou() -> void:
	if not _traco:
		return
	var l: Dictionary = _traco.linha
	var f := _fim(l)
	if _chao(f.pos).distance_to(_chao(l.pontos[-1])) < 0.8:
		_traco.novo = false
		return
	_traco.novo = false
	var erro := construir(l, f, vira, ALTURAS[nivel])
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
	var l := mirada()
	if l:
		var antes := linhas.size()
		var volta := _guardar(l)
		jogo.telas.avisar("%s de volta%s: %s" % ["Cano" if l.tipo == "cano" else "Esteira", " com o que saía do meio" if linhas.size() < antes - 1 else "", Dados.dinheiro(volta)])


## A linha mais perto da mira, do tipo que está na mão. É esta que o botão direito guarda.
func mirada() -> Dictionary:
	var perto := 0.8
	var achou := {}
	for l in linhas:
		if l.tipo == tipo_na_mao() and _ponto_em(l).d < perto:
			perto = _ponto_em(l).d
			achou = l
	return achou


## "do receptor à entrada do misturador"
static func trajeto(de: String, para: String) -> String:
	return "%s à entrada %s" % [nome_de(de), nome_de(para)]


## O que falta em cada máquina parada, para escrever em cima dela: [peça, frase].
func paradas() -> Array:
	var l := []
	for p: Array in faltam():
		var q: String = p[0].trim_suffix("_b")
		if not pecas.has(q):
			q = p[1]
		if pecas.has(q) and l.all(func(x: Array) -> bool: return x[0] != q):
			var ate: String = nome_de(p[1]) if q == p[0].trim_suffix("_b") else nome_de(p[0])
			l.append([q, "%s %s %s" % ["Falta o cano" if p in LIGA.cano else "Falta a esteira", "até" if q == p[0].trim_suffix("_b") else "que vem", ate.replace("do ", "o ").replace("da ", "a ") if q == p[0].trim_suffix("_b") else ate]])
	return l


## O quadriculado em volta de onde a linha vai. Com um trecho na mão, passa por onde ele começou.
func pedir_esquadro() -> void:
	var m := mira()
	var p := jogo.jogador.position
	jogo.esquadro.em(p + (m - p).limit_length(12.0), _chao(_traco.linha.pontos[-1]) if _traco else Vector3.ZERO)


func largar() -> void:
	_traco = {}


## O caminho reto, ou com uma esquina. Começa pelo lado mais comprido, ou pelo outro se o jogador virou.
func caminho(a: Vector3, b: Vector3, virado: bool) -> Array[Vector3]:
	var d := (b - a).abs()
	if minf(d.x, d.z) < 0.35:
		return [a, b]
	return [a, Vector3(b.x, 0, a.z) if (d.x > d.z) != virado else Vector3(a.x, 0, b.z), b]


## O caminho com as rampas: sai da altura de a, anda em h e chega na altura de b. Vazio quando não há espaço para subir ou descer.
func rota(tipo: String, a: Vector3, b: Vector3, virado: bool, h: float) -> Array[Vector3]:
	var c := caminho(_chao(a), _chao(b), virado)
	var quinas: Array[float] = [0.0]
	for i in c.size() - 1:
		quinas.append(quinas[-1] + c[i].distance_to(c[i + 1]))
	var marcas_ := []      # [metro, altura]
	var livre := 0.0
	var r: float = absf(h - a.y) / INCLINA[tipo]
	if r > 0.01:
		var s := INF
		for i in c.size() - 1:
			if quinas[i + 1] - quinas[i] >= r + FOLGA * 2.0:
				s = quinas[i] + FOLGA
				break
		if s == INF:
			return []
		marcas_.append_array([[s, a.y], [s + r, h]])
		livre = s + r
	r = absf(h - b.y) / INCLINA[tipo]
	if r > 0.01:
		var s := INF
		for i in range(c.size() - 2, -1, -1):
			if quinas[i + 1] - quinas[i] >= r + FOLGA * 2.0:
				s = quinas[i + 1] - FOLGA
				break
		if s == INF or s - r < livre + 0.1:
			return []
		marcas_.append_array([[s - r, h], [s, b.y]])
	var l: Array[Vector3] = []
	var tudo := marcas_.duplicate()
	for i in c.size():
		var y := a.y
		for m: Array in marcas_:
			if m[0] <= quinas[i]:
				y = m[1]
		tudo.append([quinas[i], y])
	tudo.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
	for m: Array in tudo:
		l.append(_no_trilho(c, m[0]) + Vector3(0, m[1], 0))
	return l


## O trecho até f. Nas emendas, e para não voltar por cima do trecho anterior, a esquina vira sozinha para o lado que serve.
func _rota_ate(l: Dictionary, f: Dictionary, virado: bool, h: float) -> Array[Vector3]:
	var c := rota(l.tipo, l.pontos[-1], f.pos, virado, h)
	var volta: bool = l.pontos.size() > 1 and c.size() > 1 and _chao(c[1] - c[0]).normalized().dot(_chao(l.pontos[-1] - l.pontos[-2]).normalized()) < -0.9
	if volta or (f.get("em", 0) or l.get("ini", 0) and l.pontos.size() == 1) and _problema(l, f, c):
		var outra := rota(l.tipo, l.pontos[-1], f.pos, not virado, h)
		if not _problema(l, f, outra):
			return outra
	return c


## Por que este trecho não dá. Vazio quando dá.
func _problema(l: Dictionary, f: Dictionary, c: Array[Vector3]) -> String:
	if c.is_empty():
		return "Falta espaço para a rampa. Puxe mais longe ou baixe no scroll"
	for p: Array in [[l.get("ini", 0) if l.pontos.size() == 1 else 0, c[0], c[1]], [f.get("em", 0), c[-1], c[-2]]]:
		var o := _da(p[0]) if p[0] else {}
		if o:
			for i in o.pontos.size() - 1:
				if Geometry3D.get_closest_point_to_segment(p[1], o.pontos[i], o.pontos[i + 1]).distance_to(p[1]) < 0.05 and absf((o.pontos[i + 1] - o.pontos[i]).normalized().dot((p[2] - p[1]).normalized())) > 0.5:
					return "Na emenda, a linha entra ou sai de lado"
	if not cabe(l.tipo, c):
		return "Tem alguma coisa no caminho. R vira a esquina, ou faça em pedaços"
	var nova := _nova(l, f, c)
	var t := _trilho(nova, false)
	var area := _area(t)
	for o in linhas:
		if is_same(o, l):
			continue
		var x_o := _conhece(o)
		if not area.intersects(x_o[1]):      # longe: nem encosta nem cruza
			continue
		var to: Array[Vector3] = x_o[0]
		if _colada(t, nova, o, to):
			return "Fica colada na outra linha. Afaste um passo, ou emende nela"
		for x: Dictionary in _cruzes(t, to):
			if o.tipo == l.tipo:
				var d := absf(x.a - x.b)
				if d < (0.5 if l.tipo == "esteira" else 0.36) and not (d < 0.05 and x.plano):
					return "Bate na outra linha. Mude a altura no scroll, ou cruze mais longe dela"
	if _poupa and _fecha_boca(t, nova):
		return "Fecha uma entrada livre"
	if not _canos_livres(l, nova, t):
		return "O cano bate na esteira. Mude a altura no scroll, ou suba e desça mais longe dela"
	return ""


## O caminho desta linha pronta e o chão que ele cobre, com folga. Procurando caminho, são as mesmas linhas milhares de vezes: guarda.
func _conhece(o: Dictionary) -> Array:
	if not _calado:
		var t := _trilho(o)
		return [t, _area(t)]
	if not _sei.has(o.id):
		var t := _trilho(o)
		_sei[o.id] = [t, _area(t)]
	return _sei[o.id]


static func _area(t: Array[Vector3]) -> Rect2:
	var r := Rect2(t[0].x, t[0].z, 0, 0)
	for p in t:
		r = r.expand(Vector2(p.x, p.z))
	return r.grow(0.6)      # as duas com folga dão mais que a maior distância que importa


## Com este trecho feito, os canos continuam livres das esteiras? Confere o desenho pronto: é ele que empurra as rampas e junta os canos.
func _canos_livres(l: Dictionary, nova: Dictionary, t: Array[Vector3]) -> bool:
	var outro := "esteira" if nova.tipo == "cano" else "cano"
	var area := _area(t).grow(PASSA + 1.5)
	var perto := func(o: Dictionary) -> bool:
		var x_o := _conhece(o)
		if not area.intersects(x_o[1]):
			return false
		var to: Array[Vector3] = x_o[0]
		for i in t.size() - 1:
			for k in to.size() - 1:
				var q := Geometry2D.get_closest_points_between_segments(Vector2(t[i].x, t[i].z), Vector2(t[i + 1].x, t[i + 1].z), Vector2(to[k].x, to[k].z), Vector2(to[k + 1].x, to[k + 1].z))
				if q[0].distance_to(q[1]) < PASSA + 1.5:      # a rampa pode ser empurrada para perto
					return true
		return false
	var outras := linhas.filter(func(o: Dictionary) -> bool: return o.tipo == outro and perto.call(o))
	if outras.is_empty():
		return true
	var chave := str([l.get("id", 0), nova.tipo, nova.de, nova.para, nova.ini, nova.fim, nova.sai, l.pontos, nova.pontos])
	if not _livres.has(chave):
		if _livres.size() > 300:
			_livres.clear()
		_livres[chave] = _confere_canos(l, nova, outras)
	return _livres[chave]


func _confere_canos(l: Dictionary, nova: Dictionary, outras: Array) -> bool:
	var todas: Array = linhas.filter(func(o: Dictionary) -> bool: return not is_same(o, l))
	var inteira := nova.duplicate()
	if l.pontos.size() > 1:      # continua uma ponta solta: a rampa do trecho anterior também conta
		inteira.pontos = l.pontos + nova.pontos.slice(1)
		inteira.de = l.de
		inteira.sai = l.sai
		inteira.ini = l.get("ini", 0)
	todas.append(inteira)
	var pl := _plano_vazio()
	if l.has("id"):      # a ponta solta já está no plano pronto: refaz sem ela
		for i in todas.size():
			_planejar(pl, todas, i)
	else:
		if _base.is_empty():
			_base = _plano_vazio()
			for i in linhas.size():
				_planejar(_base, linhas, i)
		pl = _base.duplicate(true)
		_planejar(pl, todas, todas.size() - 1)
	var ultima := todas.size() - 1
	if nova.tipo == "cano":
		var cano := _pronto(pl, todas, ultima)
		for i in ultima:
			if outras.any(func(o: Dictionary) -> bool: return is_same(o, todas[i])) and not _passa_livre(cano, pl.trilhos[i]):
				return false
		return true
	for i in ultima:
		if outras.any(func(o: Dictionary) -> bool: return is_same(o, todas[i])) and not _passa_livre(_pronto(pl, todas, i), pl.trilhos[ultima]):
			return false
	return true


## Perto da esteira, o cano fica inteiro por cima ou inteiro por baixo dela, com as guardas?
func _passa_livre(cano: Array[Vector3], correia: Array[Vector3]) -> bool:
	for i in cano.size() - 1:
		var de := Vector2(cano[i].x, cano[i].z)
		var ate := Vector2(cano[i + 1].x, cano[i + 1].z)
		for k in correia.size() - 1:
			var a := Vector2(correia[k].x, correia[k].z)
			var b := Vector2(correia[k + 1].x, correia[k + 1].z)
			var c := Geometry2D.get_closest_points_between_segments(de, ate, a, b)
			if c[0].distance_to(c[1]) >= PASSA - 0.03:
				continue
			var partes := int(cano[i].distance_to(cano[i + 1]) / 0.1) + 1
			for n in partes + 1:
				var p := cano[i].lerp(cano[i + 1], float(n) / partes)
				var q := Geometry2D.get_closest_point_to_segment(Vector2(p.x, p.z), a, b)
				if q.distance_to(Vector2(p.x, p.z)) < PASSA - 0.03:
					var y := lerpf(correia[k].y, correia[k + 1].y, a.distance_to(q) / maxf(a.distance_to(b), 0.001))
					if p.y - y < 0.44 and y - p.y < 0.24:
						return false
	return true


## Corre lado a lado com esta outra, perto demais e na mesma altura? Perto de onde as duas se juntam, pode.
func _colada(t: Array[Vector3], nova: Dictionary, o: Dictionary, to: Array[Vector3]) -> bool:
	var juntas: Array[Vector3] = []
	var viu := false
	var perto: float = LADO_A_LADO[nova.tipo if nova.tipo == o.tipo else "os dois"]
	for i in t.size() - 1:
		var d := _chao(t[i + 1] - t[i])
		if d.length() < 0.3:
			continue
		for k in to.size() - 1:
			var e := _chao(to[k + 1] - to[k])
			if e.length() < 0.3 or absf(d.normalized().dot(e.normalized())) < 0.95:
				continue
			var longe := Geometry2D.get_closest_points_between_segments(Vector2(t[i].x, t[i].z), Vector2(t[i + 1].x, t[i + 1].z), Vector2(to[k].x, to[k].z), Vector2(to[k + 1].x, to[k + 1].z))
			if longe[0].distance_to(longe[1]) >= perto:
				continue
			if not viu:
				juntas = _bocas_juntas(nova, o)
				viu = true
			var bate := 0
			for s in int(d.length() / 0.25) + 1:
				var p := t[i].lerp(t[i + 1], s * 0.25 / d.length())
				var q := Geometry3D.get_closest_point_to_segment(_chao(p), _chao(to[k]), _chao(to[k + 1]))
				if q.distance_to(_chao(p)) >= perto or juntas.any(func(x: Vector3) -> bool: return _chao(x).distance_to(_chao(p)) < 0.8):
					continue
				var y := lerpf(to[k].y, to[k + 1].y, _chao(to[k]).distance_to(q) / e.length())
				var cano := p.y if nova.tipo == "cano" else y
				var correia := y if nova.tipo == "cano" else p.y
				if absf(p.y - y) < (0.5 if o.tipo == "esteira" else 0.36) if o.tipo == nova.tipo else correia - cano < 0.35 and cano - correia < 0.45:      # lado a lado, meio debaixo da esteira também não
					bate += 1
			if bate > 1:
				return true
	return false


## Como a linha fica só com este trecho, para a prévia e para as contas.
func _nova(l: Dictionary, f: Dictionary, c: Array[Vector3]) -> Dictionary:
	var solta: bool = l.pontos.size() > 1      # continua uma ponta solta: o começo já está feito
	return {"id": -1, "tipo": l.tipo, "de": "" if solta else l.de, "sai": not f.sai if f.q else l.sai, "para": f.q, "pontos": c, "ini": 0 if solta else l.get("ini", 0), "fim": f.get("em", 0)}


static func _comprido(c: Array) -> float:
	var s := 0.0
	for i in c.size() - 1:
		s += c[i].distance_to(c[i + 1])
	return s


func preco(tipo: String, c: Array) -> float:
	return maxf(0.0, ceilf(_comprido(c) - 0.01) - gratis[tipo]) * PRECO_METRO


func cabe(tipo: String, c: Array[Vector3]) -> bool:
	for i in c.size() - 1:
		var d := c[i + 1] - c[i]
		if _na_mao_chao:
			var faixa := _retangulo(Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)), (c[i] + c[i + 1]) / 2.0), LARGO[tipo] * 0.9, _chao(d).length())
			if _na_mao_chao.any(func(p: PackedVector2Array) -> bool: return not Geometry2D.intersect_polygons(p, faixa).is_empty()):
				return false
		if jogo.tem.has("caminhonete"):      # a vaga é dela, mesmo enquanto ela viaja
			var faixa := _retangulo(Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)), (c[i] + c[i + 1]) / 2.0), LARGO[tipo] * 0.9, _chao(d).length())
			if not Geometry2D.intersect_polygons(jogo.e2.vaga(), faixa).is_empty():
				return false
		var alto := maxf(c[i].y, c[i + 1].y)      # no alto, o chão embaixo também tem de estar livre, por causa dos pilares
		if absf(c[i + 1].x) > 47.0 or absf(c[i + 1].z) > 47.0:
			return false
		if not jogo.vago(Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)), _chao((c[i] + c[i + 1]) / 2.0) + Vector3(0, alto / 2.0, 0)), Vector3(LARGO[tipo] * 0.9, 1.2 + alto, _chao(d).length())):
			return false
	return true


## Vazio quando deu certo. Senão, o motivo.
func construir(l: Dictionary, f: Dictionary, virado: bool, h := 0.0) -> String:
	var c := _rota_ate(l, f, virado, h)
	var erro := _problema(l, f, c)
	if erro:
		return erro
	var custa := preco(l.tipo, c)
	var andou := int(ceilf(_comprido(c) - 0.01))
	if jogo.dinheiro < custa:
		return "Faltam %s para este trecho" % Dados.dinheiro(ceilf(custa - jogo.dinheiro))
	jogo.dinheiro -= custa
	l.pago += custa
	metros += andou
	l.livres += mini(andou, gratis[l.tipo])
	gratis[l.tipo] -= mini(andou, gratis[l.tipo])
	c.remove_at(0)
	l.pontos.append_array(c)
	if f.q:
		if l.has("opcoes"):      # só agora se sabe se ela leva ou traz
			for o: Array in l.opcoes:
				if o[1] != f.sai and _pode(l.tipo, o, f.q):
					l.de = o[0]
					l.sai = o[1]
			l.erase("opcoes")
		l.para = f.q
		l.fim = f.get("em", 0)
	if not l.has("id"):
		_ultima += 1
		l.merge({"id": _ultima, "ini": 0, "fim": 0})
		linhas.append(l)
	_base = {}
	_pares.clear()
	_livres.clear()
	_sei_bocas.clear()
	_sei.erase(l.id)      # uma linha nova, a última, não muda o caminho das outras
	if not jogo.preparando and not _ensaio:
		Som.aqui("por", l.pontos[-1])
	if not jogo.preparando and not _calado:      # o ponto de partida desenha tudo de uma vez, no fim
		_desenhar_todas()
		_assentar(l)
	mudancas += 1
	if l.para and not _ensaio:
		jogo.anotar("ligou_%s_%s" % [l.de, l.para], "Ligou %s %s à entrada %s" % ["o cano" if l.tipo == "cano" else "a esteira", nome_de(l.de if l.sai else l.para), nome_de(l.para if l.sai else l.de)])
		if faltam().is_empty() and not jogo.tem.has("fabrica") and base():
			jogo.telas.anunciar("TUDO LIGADO!", "Solte as ferramentas: agora a fábrica trabalha")
		else:
			jogo.telas.avisar("Ligado!" + (" Falta mais %d" % faltam().size() if faltam() else ""))
		if faltam() and not jogo.robo and faltam().all(func(p: Array) -> bool: return p not in LIGA[l.tipo]):
			jogo.pega_ja = "esteira" if l.tipo == "cano" else "cano"      # o que falta é com a outra ferramenta
		jogo.relatorio()
	return ""


## Tira a linha e as que nascem ou terminam no meio dela. Devolve quanto foi pago.
func _guardar(l: Dictionary) -> float:
	var volta := 0.0
	var fila: Array[Dictionary] = [l]
	while fila:
		var x: Dictionary = fila.pop_back()
		for o in linhas:
			if x.id in [o.ini, o.fim] and not fila.any(func(y: Dictionary) -> bool: return y.id == o.id):
				fila.append(o)
		volta += x.pago
		gratis[x.tipo] += x.livres
		if not _ensaio:
			for n: Node in x.nos:
				n.queue_free()
		linhas = linhas.filter(func(o: Dictionary) -> bool: return o.id != x.id)
	mudancas += 1
	jogo.dinheiro += volta
	_base = {}
	_pares.clear()
	_esquecer()
	if not jogo.preparando and not _calado:
		_desenhar_todas()
	return volta


## A peça mudou de lugar: as linhas dela voltam para a mão, com o dinheiro.
func mudou(q: String, avisa := true) -> void:
	var volta := 0.0
	for l in linhas.duplicate():
		if (l.de in [q, q + "_b"] or l.para in [q, q + "_b"]) and _da(l.id):
			volta += _guardar(l) + 0.01      # avisa mesmo quando foi tudo de graça
	if volta > 0.0 and avisa:
		jogo.telas.avisar("As ligações foram guardadas: %s de volta. É só ligar de novo" % Dados.dinheiro(volta))


## As linhas desta peça, e as que nascem ou terminam no meio delas: todas se refazem quando ela muda de lugar.
func presas(q: String) -> Dictionary:
	var sai := {}
	for l in linhas:
		if l.de.trim_suffix("_b") == q or l.para.trim_suffix("_b") == q:
			sai[l.id] = true
	var cresceu := not sai.is_empty()
	while cresceu:
		cresceu = false
		for l in linhas:
			if not sai.has(l.id) and (sai.has(l.ini) or sai.has(l.fim)):
				sai[l.id] = true
				cresceu = true
	return sai


## Como ficam as linhas com a peça onde ela está agora, sem mudar nada: para a prévia, e para aplicar() depois.
## na_mao: os corpos que ainda não estão valendo, porque a peça está na mão. Nenhuma linha pode passar por dentro deles.
## linhas: o que PreviaMudar.mostrar pede. custo: só a diferença. erro: vazio quando todas têm caminho. fim: acabou a conta.
func refazer(q: String, na_mao: Array[StaticBody3D] = []) -> Dictionary:
	var r := comecar(q, na_mao)
	avancar(r)
	return r


## O começo da conta. avancar() faz o resto, de uma vez ou um pouco por imagem.
func comecar(q: String, na_mao: Array[StaticBody3D] = []) -> Dictionary:
	var sai := presas(q)
	var r := {"linhas": [], "custo": 0.0, "erro": "", "sai": sai, "fim": sai.is_empty(), "fila": [], "busca": {}}
	if r.fim:
		return r
	var chao: Array = na_mao.map(_no_chao_de).reduce(func(s: Array, x: Array) -> Array: return s + x, [])
	r.la = {"linhas": linhas.duplicate(), "gratis": gratis.duplicate(), "metros": metros, "mudancas": mudancas, "_ultima": _ultima, "_base": {}, "_pares": {}, "_livres": {}, "_sei": {}, "_sei_bocas": {}, "_na_mao_chao": chao, "_calado": true, "_ensaio": true}
	for l in linhas:
		if sai.has(l.id):
			if l.para:
				r.fila.append(l)
			elif not jogo.livre:      # um trecho solto, sem outro lado, volta para a mão
				r.custo -= l.pago
	var tinha := jogo.dinheiro
	_trocar_de_lado(r)
	for l in linhas.duplicate():
		if sai.has(l.id) and _da(l.id):
			_guardar(l)
	_trocar_de_lado(r)
	jogo.dinheiro = tinha      # guardar devolve o que a linha custou, e aqui é só conta
	return r


## O jogo de verdade e o da conta trocam de lugar: enquanto a conta anda, as linhas de verdade ficam guardadas aqui.
func _trocar_de_lado(r: Dictionary) -> void:
	for k: String in r.la:
		var x: Variant = get(k)
		if k == "linhas":
			x = linhas
			linhas = r.la[k]
		else:
			set(k, r.la[k])
		r.la[k] = x


## Continua a conta até acabar, ou até esta hora. Verdadeiro: acabou.
func avancar(r: Dictionary, ate := 0) -> bool:
	if r.fim:
		return true
	var tinha := jogo.dinheiro
	_trocar_de_lado(r)
	jogo.dinheiro = 1e12      # quem confere o dinheiro é quem chamou, com a conta inteira
	while r.fila:
		var l: Dictionary = r.fila[0]
		if r.busca.is_empty():
			r.busca = _busca(l.tipo, _origem(l), _destino(l))
		if not _procurar(r.busca, ate):
			break
		_achou(r, l, r.busca)
		r.fila.pop_front()
		r.busca = {}
		if ate and Time.get_ticks_usec() > ate:
			break
	r.fim = r.fila.is_empty()
	_trocar_de_lado(r)
	jogo.dinheiro = tinha
	return r.fim


## Esta linha terminou de ser procurada: como ela fica, ou por que não passa.
func _achou(r: Dictionary, l: Dictionary, b: Dictionary) -> void:
	var de := _origem(l)
	var para := _destino(l)
	var x := {"nome": _leva(de), "tipo": l.tipo, "motivo": "", "metros": 0.0, "preco": 0.0, "pontos": [] as Array[Vector3]}
	if b.erro:
		var fecha := _ate_onde(l.tipo, b.a.pos, b.b.pos)
		x.motivo = fecha[1]
		x.pontos = fecha[0]
		if not r.erro:
			r.erro = "%s %s até %s não tem caminho daqui" % ["O cano" if l.tipo == "cano" else "A esteira", nome_de(de).get_slice(",", 0), nome_de(para).get_slice(",", 0).trim_prefix("d")]
	else:
		var nova: Dictionary = linhas[-1]
		x.pontos = _trilho(nova, false)
		x.metros = _comprido(nova.pontos) - _comprido(l.pontos)
		x.preco = 0.0 if jogo.livre else nova.pago - l.pago
	r.custo += x.preco
	r.linhas.append(x)


## O que refazer() calculou passa a valer.
func aplicar(r: Dictionary) -> void:
	custo_da_mudanca = r.custo
	if r.has("la"):
		for l in linhas:
			if r.sai.has(l.id):
				for n: Node in l.nos:
					n.queue_free()
		linhas = r.la.linhas
		gratis = r.la.gratis
		_ultima = r.la._ultima
		metros = r.la.metros
		jogo.dinheiro -= r.custo
		mudancas += 1
	redesenhar()


## A peça mudou de lugar ou de tamanho: as linhas dela se refazem até onde ela está agora. Paga ou recebe só a diferença.
## Vazio quando deu certo. Senão, o motivo, e as linhas continuam como eram: quem chamou põe a peça de volta.
func acompanhar(q: String) -> String:
	for i in 2:      # a física só vê o lugar novo no quadro seguinte
		await get_tree().physics_frame
	var r := refazer(q)
	if r.erro:
		redesenhar()
		return r.erro
	if r.custo > jogo.dinheiro:
		redesenhar()
		return "Faltam %s para as ligações" % Dados.dinheiro(ceilf(r.custo - jogo.dinheiro))
	aplicar(r)
	return ""


var custo_da_mudanca := 0.0
var _escondidas := {}


## Com a peça na mão, as linhas dela somem: no lugar delas aparece a prévia.
func esconder(q: String) -> void:
	_escondidas = presas(q)
	if _escondidas.is_empty():
		return
	var todas := linhas.duplicate()
	for l in linhas:
		if _escondidas.has(l.id):
			for n: Node3D in l.nos:
				n.visible = false
	linhas.assign(todas.filter(func(l: Dictionary) -> bool: return not _escondidas.has(l.id)))
	_desenhar_todas()      # sem as mesas e as junções delas
	linhas.assign(todas)


func devolver() -> void:
	if _escondidas.is_empty():
		return
	for l in linhas:
		for n: Node3D in l.nos:
			n.visible = true
	_escondidas = {}
	redesenhar()


## O que corre nesta linha, para a etiqueta da prévia.
func _leva(de: String) -> String:
	match tipo_de(de):
		"vaca", "curral", "receptor": return "Leite"
		"galinheiro", "granja", "deposito", "organizador": return "Ovos"
		"lavoura", "silo", "silo_b": return jogo.planta.fichas[de.trim_suffix("_b")].grao.capitalize() if "#" in de else "Milho"
		"moinho": return "Farinha" if "#" in de and jogo.planta.fichas[de].grao == "soja" else "Ração"
		"tanque": return "Peixe"
		"envasadora", "envase", "encaixotadora": return "Potes"
		"misturador", "refinadora": return "Whey"
	return jogo.planta.produto(de).capitalize() if "#" in de else "Hipercalórico"


## Sem caminho: até onde a linha chega pelo jeito mais simples, e o que a fecha.
func _ate_onde(tipo: String, a: Vector3, b: Vector3) -> Array:
	var melhor: Array[Vector3] = [a]
	var fecha := b
	for virado: bool in [false, true]:
		var c := caminho(a, b, virado)
		var foi: Array[Vector3] = [a]
		var parou := b
		for i in c.size() - 1:
			var n := maxi(1, roundi(c[i].distance_to(c[i + 1]) / 0.5))
			var livre := 0
			for k in n:
				var p := c[i].lerp(c[i + 1], float(k) / n)
				var q := c[i].lerp(c[i + 1], (k + 1.0) / n)
				if not cabe(tipo, [p, q] as Array[Vector3]):
					parou = q
					break
				livre += 1
			if livre:
				foi.append(c[i].lerp(c[i + 1], float(livre) / n))
			if livre < n:
				break
		if _comprido(foi) >= _comprido(melhor):
			melhor = foi
			fecha = parou
	if melhor.size() < 2:
		melhor.append(a + (b - a).normalized() * 0.4)
	for i in melhor.size():
		melhor[i].y = Linha3D.ALTO[tipo]
	if absf(fecha.x) > 46.5 or absf(fecha.z) > 46.5:
		return [melhor, "A cerca da fazenda fecha o caminho"]
	var perto := 1.2
	var quem := ""
	for q: String in pecas:
		var d: Vector3 = pecas[q].to_local(fecha)
		var longe := maxf(absf(d.x), absf(d.z)) - tam(q) / 2.0
		if longe < perto:
			perto = longe
			quem = nome_de(q).get_slice(",", 0).trim_prefix("d")
	return [melhor, (quem.left(1).to_upper() + quem.substr(1) + " fecha o caminho") if quem else "Tem alguma coisa no caminho" if fecha != b else "Outra linha fecha o caminho"]


## O chão que estes corpos ocupam, visto de cima.
static func _no_chao_de(c: StaticBody3D) -> Array:
	var l := []
	for f in c.get_children():
		if f is CollisionShape3D and f.shape is BoxShape3D:
			l.append(_retangulo(f.global_transform, f.shape.size.x, f.shape.size.z))
	return l


static func _retangulo(t: Transform3D, x: float, z: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var v := t * Vector3(q.x * x / 2.0, 0, q.y * z / 2.0)
		p.append(Vector2(v.x, v.z))
	return p


func _esquecer() -> void:
	_livres.clear()
	_sei.clear()
	_sei_bocas.clear()


func redesenhar() -> void:
	_base = {}
	_pares.clear()
	_esquecer()
	_desenhar_todas()


## Tem linha passando por aqui? As da própria peça não contam.
func tapa(meio: Vector3, largo: float, menos: String) -> bool:
	var dela := presas(menos) if menos else {}
	for l in linhas:
		if not dela.has(l.id):
			for i in l.pontos.size() - 1:
				if Geometry3D.get_closest_point_to_segment(Vector3(meio.x, 0, meio.z), _chao(l.pontos[i]), _chao(l.pontos[i + 1])).distance_to(Vector3(meio.x, 0, meio.z)) < largo / 2.0 + 0.4:
					return true
	return false


# ------------------------------------------------------------------ aparência

## Onde a boca encosta na máquina, no chão, com o z para fora.
func _boca(tipo: String, q: String, sai: bool) -> Transform3D:
	match tipo_de(q):
		"vaca": return jogo._curral.global_transform * Transform3D(Basis(), Vector3(1.7, 0, 1.3))
		"galinheiro": return jogo.e2.casa_das_galinhas().global_transform * Transform3D(Basis(Vector3.UP, PI / 2.0 if sai else -PI / 2.0), Vector3(1.99 if sai else -1.99, 0, -0.2))
		"panela": return Transform3D(Basis(), (LEITE_ENTRA if tipo == "cano" else OVO_ENTRA) + Vector3(0, 0, -0.62))
		"silo_b": return pecas[q.trim_suffix("_b")].global_transform * Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3(-0.97, 0, 0))
		"envase", "envase_b": return pecas[q.trim_suffix("_b")].global_transform * Transform3D(Basis(Vector3.UP, PI if sai else 0.0), Vector3(-0.5 if sai or q.ends_with("_b") else 0.5, 0, -0.97 if sai else 0.97))
		"prensa_b": return pecas[q.trim_suffix("_b")].global_transform * Transform3D(Basis(Vector3.UP, PI), Vector3(0.5, 0, -0.97))
		"tanque": return pecas[q].global_transform * Transform3D(Basis(Vector3.UP, PI), Vector3(-1.5, 0, -1.9))
		"conteiner": return pecas[q].global_transform * Transform3D(Basis(), Vector3(0, 0, 3.03))
		"envasadora" when sai: return jogo.e2.envase().global_transform * Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3(-0.97, 0, 0))
		"envasadora": return jogo.e2.envase().global_transform * Transform3D(Basis(), Vector3(-0.5, 0, 0.97))
		"granja": return pecas[q].global_transform * Transform3D(Basis(Vector3.UP, PI / 2.0 if sai else -PI / 2.0), Vector3(1.99 if sai else -1.99, 0, -0.2))
		"curral": return pecas[q].global_transform * Transform3D(Basis(Vector3.UP, PI if sai else 0.0), Vector3(-0.5, 0, (tam(q) / 2.0 - 0.22) * (-1.0 if sai else 1.0)))
		"lavoura": return pecas[q].global_transform * Transform3D(Basis(Vector3.UP, PI), Vector3(-0.5, 0, -2.5))
	var x := 0.5 if tipo_de(q) == "misturador" and tipo == "esteira" else -0.5
	return pecas[q].global_transform * Transform3D(Basis(Vector3.UP, PI if sai else 0.0), Vector3(x, 0, -0.97 if sai else 0.97))


func _toca(l: Dictionary, tipo: String, q: String, sai: bool) -> bool:
	return l.tipo == tipo and (l.de == q and l.sai == sai and not l.get("ini", 0) or l.para == q and l.sai != sai and not l.get("fim", 0))


## Uma linha mais antiga já usa esta boca? Então esta sai do meio dela, em uma derivação.
func _deriva(l: Dictionary, q: String, sai: bool) -> bool:
	for o in linhas:
		if is_same(o, l):
			return false
		if _toca(o, l.tipo, q, sai):
			return true
	return false


## Da boca da cozinha até a panela. Fica pronto antes de alguém ligar nele.
func _ate_a_panela(tipo: String) -> Array[Vector3]:
	var de := _boca(tipo, "panela", false).origin
	var y: float = Linha3D.ALTO[tipo]
	var boca := Prototipo.FOGAO + Formas.PANELA
	if tipo == "cano":
		return [Vector3(de.x, y, de.z), Vector3(de.x, y, boca.z + 0.2), Vector3(de.x, 1.9, boca.z + 0.2), Vector3(boca.x + 0.3, 1.9, boca.z + 0.2), Vector3(boca.x + 0.3, 1.35, boca.z + 0.2)]
	return [Vector3(de.x, y, de.z), Vector3(de.x, y, boca.z + 0.1), Vector3(boca.x - 0.35, 1.5, boca.z + 0.1)]      # entra pelo lado, entre os esteios


## O caminho da linha, de boca a boca e no sentido certo.
func _trilho(l: Dictionary, sobe := true) -> Array[Vector3]:
	var c: Array[Vector3] = []
	c.append_array(l.pontos)
	if l.de and not l.get("ini", 0) and not _deriva(l, l.de, l.sai):
		c.push_front(_boca(l.tipo, l.de, l.sai).origin)
	if l.para and not l.get("fim", 0) and not _deriva(l, l.para, not l.sai):
		c.append(_boca(l.tipo, l.para, not l.sai).origin)
	for i in c.size():
		c[i].y += Linha3D.ALTO[l.tipo]
	if not l.sai:
		c.reverse()
	if sobe and _na_panela(l):
		c.append_array(_ate_a_panela(l.tipo))
	return c


## Esta linha entra na boca da cozinha?
static func _na_panela(l: Dictionary) -> bool:
	return l.de == "panela" and not l.get("ini", 0) or l.para == "panela" and not l.get("fim", 0)


## Uma linha nova ou guardada muda as que se juntam, se dividem ou se cruzam com ela.
func _desenhar_todas() -> void:
	for n in _mesas:
		n.queue_free()
	_mesas.clear()
	_plano = _plano_vazio()
	for i in linhas.size():
		_planejar(_plano, linhas, i)
	var prontos := []
	for vez in 2:      # na primeira, cada cruzamento decide quem sobe
		prontos.clear()
		for i in linhas.size():
			prontos.append(_pronto(_plano, linhas, i))
	for i in linhas.size():
		_desenhar(linhas[i], prontos[i], _plano.mesas[i], _vaos(prontos[i], linhas[i], prontos))
	_juntos.clear()
	for p: Array in _plano.encontros:
		if _juntos.all(func(o: Vector3) -> bool: return o.distance_to(p[1]) > 0.3):
			_juntos.append(p[1])
	_juncoes = _plano.juncoes
	for n in _por_encontros(self, _plano, prontos):
		_mesas.append(n)


## O que se sabe de todas as linhas juntas. trilhos: o caminho visível de cada uma. mesas, pontes: em cada linha, os pontos dela.
static func _plano_vazio() -> Dictionary:
	return {"cheios": [], "trilhos": [], "mesas": [], "pontes": [], "encontros": [], "juncoes": []}


## Põe a linha i no plano, com as anteriores já lá.
func _planejar(pl: Dictionary, ls: Array, i: int) -> void:
	var nova: Dictionary = ls[i]
	var t := _trilho(nova, nova.get("id", -1) != -1)
	pl.cheios.append(t.duplicate())
	var juntas := []
	for fim: bool in [false, true]:      # quem divide a boca com outra linha anda por cima dela até se separar: ali só se vê uma
		if _comprido(t) < 1.0:      # as duas pontas já são de outra linha: não sobra o que cortar
			break
		var melhor := {"s": -1.0}
		for k in i:
			if ls[k].tipo == nova.tipo and _mesma_boca(nova, ls[k], fim):
				var a: Array[Vector3] = t.duplicate()
				var b: Array[Vector3] = pl.cheios[k].duplicate()
				if fim:
					a.reverse()
					b.reverse()
				var s := _juntas_ate(a, b)
				if s.s > melhor.s:
					melhor = s
					melhor.k = k
		if melhor.s >= 0.0:
			if fim:
				t.reverse()
			if melhor.s > 0.02 or t[0].distance_to(melhor.p) > 0.02:
				t = _entre(t, melhor.s, _comprido(t))
				t[0] = melhor.p
			if fim:
				t.reverse()
			juntas.append(_no_plano(melhor.p, nova.tipo))
			_marcar_juncao(pl, nova, ls[melhor.k], juntas[-1])
	for k in i:
		for p: Array in [[nova.get("ini", 0), ls[k].get("id", -1), nova.pontos[0]], [nova.get("fim", 0), ls[k].get("id", -1), nova.pontos[-1]], [ls[k].get("ini", 0), nova.get("id", -1), ls[k].pontos[0]], [ls[k].get("fim", 0), nova.get("id", -1), ls[k].pontos[-1]]]:
			if p[0] and p[0] == p[1]:
				juntas.append(p[2])
				_marcar_juncao(pl, nova, ls[k], p[2])
	pl.trilhos.append(t)
	pl.mesas.append([])
	pl.pontes.append([])
	for p: Vector3 in juntas:
		pl.encontros.append(["cano_juncao" if nova.tipo == "cano" else "esteira_mesa", p])
	for k in i:
		if ls[k].tipo != nova.tipo:
			continue
		for p in _cruzam(nova.tipo, t, pl.trilhos[k]):
			if juntas.all(func(o: Vector3) -> bool: return o.distance_to(p) > 0.4):
				if nova.tipo == "cano":
					pl.pontes[i].append([p, k])
				else:
					pl.encontros.append(["esteira_mesa", p])


## Onde duas linhas prontas se encontram: {p, tipo, soma, q}. soma: chegam juntas em q. Senão, dividem o que sai de q.
static func _marcar_juncao(pl: Dictionary, a: Dictionary, b: Dictionary, p: Vector3) -> void:
	if a.para == "" or b.para == "":
		return
	var soma := _destino(a) == _destino(b)
	if pl.juncoes.all(func(x: Dictionary) -> bool: return x.tipo != a.tipo or x.p.distance_to(p) > 0.3):
		pl.juncoes.append({"p": p, "tipo": a.tipo, "soma": soma, "q": _destino(a) if soma else _origem(a)})


## O sinal deste encontro. Vale a regra do jogo; onde ela não diz nada, vale a contagem das linhas.
static func _no_plano(p: Vector3, tipo: String) -> Vector3:
	return p - Vector3(0, Linha3D.ALTO[tipo], 0)


## As duas começam na mesma saída, ou acabam na mesma entrada?
static func _mesma_boca(a: Dictionary, b: Dictionary, fim: bool) -> bool:
	for l: Dictionary in [a, b]:
		var ponta_de: bool = l.sai != fim      # a ponta "de" da linha é a que está deste lado?
		if (l.get("ini", 0) if ponta_de else l.get("fim", 0)) or (l.de if ponta_de else l.para) == "":
			return false
	return _destino(a) == _destino(b) if fim else _origem(a) == _origem(b)


## Até que metro de a as duas andam juntas, e em que ponto de b elas se separam.
func _juntas_ate(a: Array[Vector3], b: Array[Vector3]) -> Dictionary:
	var total := _comprido(a)
	var igual := 0.0
	var perto := 0.0
	var s := 0.0
	while s <= total:
		var d := _ate(_no_trilho(a, s), b).d as float
		if d > COLADO:
			break
		if d < 0.03:
			igual = s
		perto = s
		s += 0.05
	if perto - igual < COLADO * 1.6:      # só estava saindo de lado
		perto = igual
	return {"s": minf(perto, total - 0.3), "p": _ate(_no_trilho(a, perto), b).p}


static func _ate(p: Vector3, c: Array) -> Dictionary:
	var r := {"d": INF, "p": p, "s": 0.0}
	var s := 0.0
	for i in c.size() - 1:
		var q := Geometry3D.get_closest_point_to_segment(p, c[i], c[i + 1])
		if q.distance_to(p) < r.d - 0.001:
			r = {"d": q.distance_to(p), "p": q, "s": s + c[i].distance_to(q)}
		s += c[i].distance_to(c[i + 1])
	return r


## O caminho final da linha i: com as pontes, as rampas longe das esteiras e as mesas dela.
func _pronto(pl: Dictionary, ls: Array, i: int) -> Array[Vector3]:
	var c: Array[Vector3] = pl.trilhos[i]
	if ls[i].tipo == "esteira":
		pl.mesas[i] = _mesas_de(c, pl.encontros)
		return c
	c = _rampas_livres(c, ls, pl)
	var presos := _presos(c, ls, pl, i)
	var altos := []
	for x: Array in pl.pontes[i]:
		altos.append([x[0], x[1]])
	for x: Array in altos.duplicate():      # não coube nesta: quem sobe é a outra. Nem nela: as duas se juntam
		if not _subir(c, [x[0]], presos):
			altos.erase(x)
			pl.pontes[i].erase(x)
			var o: Array[Vector3] = _rampas_livres(pl.trilhos[x[1]], ls, pl)
			if x[1] < i and not _subir(o, [x[0]], _presos(o, ls, pl, x[1])):
				pl.encontros.append(["cano_juncao", x[0]])
			elif x[1] < i:
				pl.pontes[x[1]].append([x[0], i])
	if altos.is_empty():
		return c
	var r := _subir(c, altos.map(func(x: Array) -> Vector3: return x[0]), presos)
	return r if r else c


## Os trechos do cano que têm de ficar embaixo: perto das bocas, das junções dele e das esteiras por onde passa.
func _presos(c: Array[Vector3], ls: Array, pl: Dictionary, i: int) -> Array:
	var total := _comprido(c)
	var l := [[-1.0, 0.42], [total - 0.42, total + 1.0]]
	for e: Array in pl.encontros:
		if e[0] == "cano_juncao":
			var q := _ate(e[1] + Vector3(0, Linha3D.ALTO.cano, 0), c)
			if q.d < 0.05:
				l.append([q.s - 0.26, q.s + 0.26])
	for k in ls.size():
		if ls[k].tipo == "esteira" and k != i:
			for x: Dictionary in _cruzes(c, pl.trilhos[k]):
				if x.b > x.a and x.b - x.a < 0.9:
					var s := _ate(Vector3(x.p.x, x.a, x.p.y), c).s as float
					l.append([s - PASSA, s + PASSA])
	return l


## O cano sobe para passar por cima dos pontos. Só sobe e desce em trecho reto e livre: a parte alta continua pelas curvas. Vazio quando não cabe.
func _subir(c: Array[Vector3], pontos: Array, presos: Array) -> Array[Vector3]:
	var vazio: Array[Vector3] = []
	var quinas: Array[float] = [0.0]
	for i in c.size() - 1:
		quinas.append(quinas[-1] + c[i].distance_to(c[i + 1]))
	var total: float = quinas[-1]
	var h := PONTE.y
	for e: Vector3 in _juntos_perto(c):      # a tampa da junção é mais alta que o cano
		if pontos.any(func(p: Vector3) -> bool: return p.distance_to(e) < 0.9):
			h = PONTE_JUNCAO
	for meio: float in [PONTE.x, 0.17]:
		var faixas := []
		var deu := true
		for p: Vector3 in pontos:
			var s := _ate(p + Vector3(0, Linha3D.ALTO.cano, 0), c).s as float
			var f := [s, s]
			for lado in 2:
				var dir := -1.0 if lado == 0 else 1.0
				var alto := s + dir * meio
				var volta := 0
				while volta < 8:
					volta += 1
					var bateu := false
					for i in range(1, quinas.size() - 1):      # a rampa não pode cair em cima de uma curva
						var q0 := minf(alto, alto + dir * h)
						if q0 < quinas[i] + 0.3 and q0 + h > quinas[i] - 0.3 and not _reta_em(c, i):
							alto = quinas[i] + dir * 0.3
							bateu = true
					if not bateu:
						break
				f[lado] = alto
				var de := minf(s, alto + dir * h)
				var ate := maxf(s, alto + dir * h)
				if de < 0.0 or ate > total or presos.any(func(x: Array) -> bool: return x[0] < ate and x[1] > de) or _inclinado(c, quinas, de, ate):
					deu = false
			faixas.append(f)
		if not deu:
			continue
		faixas.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		var juntas := []
		for f: Array in faixas:
			if juntas and f[0] - juntas[-1][1] < h * 2.0 + 0.3:
				juntas[-1][1] = maxf(juntas[-1][1], f[1])
			else:
				juntas.append(f.duplicate())
		var tudo := []      # [metro, quanto sobe]
		for i in quinas.size():
			tudo.append([quinas[i], h if juntas.any(func(f: Array) -> bool: return quinas[i] > f[0] and quinas[i] < f[1]) else 0.0])
		for f: Array in juntas:
			tudo.append_array([[f[0] - h, 0.0], [f[0], h], [f[1], h], [f[1] + h, 0.0]])
		tudo.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		var r: Array[Vector3] = []
		for x: Array in tudo:
			r.append(_no_trilho(c, x[0]) + Vector3(0, x[1], 0))
		return r
	return vazio


static func _reta_em(c: Array[Vector3], i: int) -> bool:
	return (c[i] - c[i - 1]).normalized().dot((c[i + 1] - c[i]).normalized()) > 0.999


static func _inclinado(c: Array[Vector3], quinas: Array[float], de: float, ate: float) -> bool:
	for i in c.size() - 1:
		if absf(c[i].y - c[i + 1].y) > 0.02 and quinas[i] < ate and quinas[i + 1] > de:
			return true
	return false


func _juntos_perto(c: Array[Vector3]) -> Array:
	var l := []
	for e: Array in _plano.encontros:
		if e[0] == "cano_juncao":
			var q := _ate(e[1] + Vector3(0, Linha3D.ALTO.cano, 0), c)
			if q.d > 0.05 and q.d < 0.9:
				l.append(e[1])
	return l


## A rampa que o jogador fez não pode subir nem descer em cima da guarda de uma esteira: ela anda para o lado, ou fica mais em pé.
func _rampas_livres(c: Array[Vector3], ls: Array, pl: Dictionary) -> Array[Vector3]:
	var r: Array[Vector3] = c.duplicate()
	for i in range(1, r.size() - 2):
		if absf(r[i].y - r[i + 1].y) < 0.1:
			continue
		var d := _chao(r[i + 1] - r[i]).normalized()
		if d.length() < 0.5:
			continue
		var sobe := r[i + 1].y > r[i].y
		for k in ls.size():
			if ls[k].tipo != "esteira":
				continue
			for x: Dictionary in _cruzes([r[i - 1], r[i], r[i + 1], r[i + 2]] as Array[Vector3], pl.trilhos[k]):
				var s := (Vector3(x.p.x, 0, x.p.y) - _chao(r[i])).dot(d)      # onde a esteira passa, a partir do começo da rampa
				var longo := _chao(r[i + 1] - r[i]).length()
				if s < -PASSA or s > longo + PASSA or absf((Vector3(x.p.x, 0, x.p.y) - _chao(r[i])).cross(d).y) > 0.05:
					continue
				var por_cima: bool = x.a > x.b
				var antes := por_cima == sobe      # a rampa inteira tem de ficar antes da esteira?
				var menor := absf(r[i + 1].y - r[i].y) / 3.0
				if antes:
					var ate := s - PASSA
					var livre := -_chao(r[i] - r[i - 1]).length() + 0.3
					if ate - menor >= livre and ate < longo:
						var a := _chao(r[i])
						var ya := r[i].y
						r[i + 1] = a + d * ate + Vector3(0, r[i + 1].y, 0)
						r[i] = a + d * maxf(livre, ate - longo) + Vector3(0, ya, 0)
				else:
					var de := s + PASSA
					var livre := longo + _chao(r[i + 2] - r[i + 1]).length() - 0.3
					if de + menor <= livre and de > 0.0:
						var a := _chao(r[i])
						r[i + 1] = a + d * minf(livre, de + longo) + Vector3(0, r[i + 1].y, 0)
						r[i] = a + d * de + Vector3(0, r[i].y, 0)
	return r


## Os pontos em que esta esteira vira mesa: os encontros dela, as curvas que caem dentro de um encontro e os vãos curtos entre duas mesas.
## Curva sozinha nunca vira mesa: quem faz caber é linha_3d.gd.
func _mesas_de(c: Array[Vector3], encontros: Array) -> Array:
	var y: float = Linha3D.ALTO.esteira
	var ms: Array[float] = []
	for e: Array in encontros:
		if e[0] == "esteira_mesa":
			var q := _ate(e[1] + Vector3(0, y, 0), c)
			if q.d < 0.05 and ms.all(func(m: float) -> bool: return absf(m - q.s) > 0.3):
				ms.append(q.s)
	var juntas := ms.filter(func(m: float) -> bool: return encontros.any(func(e: Array) -> bool: return e.size() == 2 and e[0] == "esteira_mesa" and e[1].distance_to(_no_trilho(c, m) - Vector3(0, y, 0)) < 0.3))
	var s := 0.0
	for i in range(1, c.size() - 1):
		s += c[i].distance_to(c[i - 1])
		var a := (c[i] - c[i - 1]).normalized()
		var b := (c[i + 1] - c[i]).normalized()
		if absf(a.y) < 0.01 and absf(b.y) < 0.01 and a.angle_to(b) > 0.7 and juntas.any(func(m: float) -> bool: return absf(m - s) < MESA + 0.15) and ms.all(func(m: float) -> bool: return absf(m - s) > 0.05):
			ms.append(s)
	ms.sort()
	for i in range(ms.size() - 1, 0, -1):
		if ms[i] - ms[i - 1] > 1.0 and ms[i] - ms[i - 1] < 1.5:      # um toco de esteira entre duas mesas não se lê: vira mesa
			ms.insert(i, (ms[i] + ms[i - 1]) / 2.0)
	var l := []
	for m in ms:
		var p := _no_trilho(c, m) - Vector3(0, y, 0)
		l.append(p)
		if encontros.all(func(e: Array) -> bool: return e[1].distance_to(p) > 0.05):
			encontros.append(["esteira_mesa", p, "vizinha"])
	return l


## As mesas e as junções. Mesas coladas viram uma só. Em cada uma, um risco de luz mostra por onde se entra e se sai.
func _por_encontros(pai: Node3D, pl: Dictionary, prontos: Array) -> Array[Node3D]:
	var l: Array[Node3D] = []
	var canos := []
	var esteiras := []
	for e: Array in pl.encontros:
		var lista: Array = canos if e[0] == "cano_juncao" else esteiras
		if lista.all(func(o: Vector3) -> bool: return o.distance_to(e[1]) > 0.3):
			lista.append(e[1])
	for p: Vector3 in canos:
		var n := Formas.grupo(pai, p)
		_por_peca(n, "cano_juncao", Vector3.ZERO) if p.y < 0.05 else n.add_child(Linha3D.no_alto("cano_juncao", p.y))
		_por_luz(n, p, p, "cano", prontos, [p])
		l.append(n)
	for g: Array in MesaEsteira.grupos(esteiras):
		var n := Formas.grupo(pai, g[0])
		var de_lado := _bracos(g[0], Linha3D.ALTO.esteira, prontos).any(func(b: Array) -> bool: return not b[1] and absf(b[0].x) > 0.7)      # os roletes ficam atravessados para quem chega
		if g.size() > 1:
			n.add_child(MesaEsteira.criar(g, de_lado))
		else:
			var m := Linha3D.no_alto("esteira_mesa", g[0].y)
			m.rotation.y = PI / 2.0 if de_lado else 0.0
			n.add_child(m)
		for p: Vector3 in g:
			_por_luz(n, p, g[0], "esteira", prontos, g)
		l.append(n)
	return l


## Os riscos de luz de uma junção, do meio para cada lado por onde algo passa. Quem recebe primeiro fica aceso com uma ponta de seta, e os outros destinos apagam.
func _por_luz(pai: Node3D, p: Vector3, zero: Vector3, tipo: String, prontos: Array, grupo: Array) -> void:
	var alto: float = Linha3D.ALTO[tipo]
	var ate := 0.5 if tipo == "esteira" else 0.22
	var y := 0.628 if tipo == "esteira" else 0.606
	var acha := {}      # direção -> 0 normal, 1 recebe primeiro, -1 recebe depois
	for i in prontos.size():
		for b: Array in _bracos(p, alto, [prontos[i]]):
			var vale := 0
			if b[1]:
				var primeiro := fluxo.primeiro(_origem(linhas[i]))
				if primeiro:
					vale = 1 if primeiro == _destino(linhas[i]) else -1
			var k := Vector2i(roundi(b[0].x), roundi(b[0].z))
			acha[k] = maxi(vale, acha.get(k, -1))
	for k: Vector2i in acha:
		var d := Vector3(k.x, 0, k.y)
		var cor := Color("5b6b6d") if acha[k] < 0 else Color("ffb81f") if acha[k] > 0 else Color("ffe9a8")
		var vai := ate
		for o: Vector3 in grupo:      # deste lado é a mesma mesa: o risco vai até o meio da outra
			var longe := o.distance_to(p)
			if o != p and o.distance_to(p + d * longe) < 0.3:
				vai = maxf(vai, longe)
		var r := Formas.grupo(pai, p - zero + Vector3(0, y, 0))
		r.rotation.y = atan2(d.x, d.z)
		var x := Malhas.caixa(r, Vector3(0.055, 0.012, vai), Vector3(0, 0, vai / 2.0), cor)
		x.material_override = _luz_de(cor)
		if acha[k] > 0:
			for lado: float in [-1.0, 1.0]:
				var s := Malhas.caixa(r, Vector3(0.055, 0.012, ate * 0.42), Vector3(lado * ate * 0.13, 0.001, ate * 0.78), cor)
				s.rotation.y = -lado * PI / 4.0
				s.material_override = x.material_override


static var _luzes := {}


static func _luz_de(cor: Color) -> StandardMaterial3D:
	if not _luzes.has(cor):
		var m := StandardMaterial3D.new()
		m.albedo_color = cor
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_luzes[cor] = m
	return _luzes[cor]


## Por onde as linhas chegam e saem deste ponto: [direção, sai].
static func _bracos(p: Vector3, alto: float, prontos: Array) -> Array:
	var l := []
	for c: Array in prontos:
		var q := _ate(p + Vector3(0, alto, 0), c)
		if q.d > 0.06:
			continue
		var total := _comprido(c)
		for lado: float in [-0.62, 0.62]:
			if q.s + lado < -0.3 or q.s + lado > total + 0.3:
				continue
			var d := _chao(_no_trilho(c, clampf(q.s + lado, 0.0, total)) - p)
			if d.length() < 0.2:
				continue
			d = Vector3(signf(d.x), 0, 0) if absf(d.x) > absf(d.z) else Vector3(0, 0, signf(d.z))
			if l.all(func(b: Array) -> bool: return b[0].dot(d) < 0.7 or b[1] != (lado > 0.0)):
				l.append([d, lado > 0.0])
	return l


## Uma peça da linha. No alto, os pés dela descem até o chão.
static func _por_peca(pai: Node3D, nome: String, p: Vector3) -> Node3D:
	if p.y < 0.05:
		return Fazenda3D.por(pai, "linhas/" + nome, p)
	var n := Formas.grupo(pai, p)
	var m := Linha3D.no_alto(nome, p.y)
	m.name = "corpo"
	n.add_child(m)
	return n


## O que passa embaixo da parte alta desta linha: ali não vai pilar.
func _vaos(t: Array[Vector3], l: Dictionary, trilhos: Array) -> Array:
	var r := []
	for i in t.size() - 1:
		if l.tipo == "cano" and maxf(t[i].y, t[i + 1].y) < Linha3D.ALTO[l.tipo] + 0.3:
			continue
		var a := Vector2(t[i].x, t[i].z)
		var b := Vector2(t[i + 1].x, t[i + 1].z)
		for k in linhas.size():
			if is_same(linhas[k], l):
				continue
			var o: Array = trilhos[k]
			for j in o.size() - 1:
				if minf(o[j].y, o[j + 1].y) > maxf(t[i].y, t[i + 1].y) - 0.2:
					continue
				var v := [Vector2(o[j].x, o[j].z), Vector2(o[j + 1].x, o[j + 1].z), LARGO[linhas[k].tipo] / 2.0]
				var q := Geometry2D.get_closest_points_between_segments(a, b, v[0], v[1])
				if q[0].distance_to(q[1]) < 1.1 and v not in r:
					r.append(v)
	return r


## As bocas que as duas linhas dividem, no ponto em que uma sai da outra.
func _bocas_juntas(a: Dictionary, b: Dictionary) -> Array[Vector3]:
	var l: Array[Vector3] = []
	for p: Array in [[a.de, a.sai, a.pontos[0], a.ini], [a.para, not a.sai, a.pontos[-1], a.fim]]:
		if p[3]:
			if p[3] == b.id:
				l.append(p[2])
		elif p[0] and _toca(b, a.tipo, p[0], p[1]):
			l.append(p[2])
	for p: Array in [[b.ini, b.pontos[0]], [b.fim, b.pontos[-1]]]:
		if p[0] and p[0] == a.id:
			l.append(p[1])
	return l


## Onde dois caminhos se cruzam, vistos de cima: {p, a, b, plano}. a e b são as alturas de cada um ali.
static func _cruzes(a: Array[Vector3], b: Array[Vector3]) -> Array:
	var l := []
	for i in a.size() - 1:
		for k in b.size() - 1:
			var a0 := Vector2(a[i].x, a[i].z)
			var a1 := Vector2(a[i + 1].x, a[i + 1].z)
			var b0 := Vector2(b[k].x, b[k].z)
			var b1 := Vector2(b[k + 1].x, b[k + 1].z)
			var p: Variant = Geometry2D.segment_intersects_segment(a0, a1, b0, b1)
			if p != null:
				l.append({"p": p, "a": lerpf(a[i].y, a[i + 1].y, a0.distance_to(p) / maxf(a0.distance_to(a1), 0.001)), "b": lerpf(b[k].y, b[k + 1].y, b0.distance_to(p) / maxf(b0.distance_to(b1), 0.001)),
					"plano": absf(a[i].y - a[i + 1].y) < 0.01 and absf(b[k].y - b[k + 1].y) < 0.01})
	return l


## Os cruzamentos na mesma altura. O y é quanto as linhas subiram.
static func _cruzam(tipo: String, a: Array[Vector3], b: Array[Vector3]) -> Array[Vector3]:
	var l: Array[Vector3] = []
	for x: Dictionary in _cruzes(a, b):
		if x.plano and absf(x.a - x.b) < 0.05:
			l.append(Vector3(x.p.x, x.a - Linha3D.ALTO[tipo], x.p.y))
	return l


## Os pedaços da esteira entre uma mesa e outra.
static func _pedacos(c: Array[Vector3], mesas: Array) -> Array:
	var cortes: Array[float] = []
	for p: Vector3 in mesas:
		var s := 0.0
		var melhor := INF
		var onde := 0.0
		for i in c.size() - 1:
			var q := Geometry3D.get_closest_point_to_segment(Vector3(p.x, c[i].y, p.z), c[i], c[i + 1])
			if q.distance_to(Vector3(p.x, c[i].y, p.z)) < melhor - 0.01:
				melhor = q.distance_to(Vector3(p.x, c[i].y, p.z))
				onde = s + c[i].distance_to(q)
			s += c[i].distance_to(c[i + 1])
		cortes.append(onde)
	cortes.sort()
	var l := []
	var de := 0.0
	for s: float in cortes + [_comprido(c) + MESA]:
		if s - MESA - de > 0.2:      # menos que isso fica escondido na boca ou na mesa
			l.append(_entre(c, de, s - MESA))
		de = maxf(de, s + MESA)
	return l


static func _entre(c: Array[Vector3], de: float, ate: float) -> Array[Vector3]:
	var l: Array[Vector3] = [_no_trilho(c, de)]
	var s := 0.0
	for i in range(1, c.size() - 1):
		s += c[i - 1].distance_to(c[i])
		if s > de + 0.01 and s < ate - 0.01:
			l.append(c[i])
	l.append(_no_trilho(c, ate))
	return l


func _desenhar(l: Dictionary, c: Array[Vector3], mesas: Array, vaos: Array) -> void:
	var pontas := [not l.ini and not _deriva(l, l.de, l.sai), l.para != "" and not l.fim and not _deriva(l, l.para, not l.sai)]
	if not l.sai:
		pontas.reverse()
	var de := _origem(l)
	var grao: String = jogo.planta.fichas[de.trim_suffix("_b")].grao if "#" in de else "milho"
	var chave := str([c, mesas, pontas, l.para, vaos, grao])
	if l.get("chave", "") == chave:      # esta não mudou
		return
	l.chave = chave
	for n: Node in l.nos:
		n.queue_free()
	var n := Formas.grupo(self)
	l.nos = [n]
	l.partes = []
	l.trilho = c
	l.comprido = _comprido(c)
	if l.tipo == "cano":
		l.partes.append(Linha3D.criar("cano", c, pontas, 1.0, l.para != "", vaos, _comprido(c) - _comprido(_ate_a_panela("cano")) if _na_panela(l) else INF))
		if tipo_de(_origem(l)) == "misturador":
			l.partes[0].pintar(WHEY[0], WHEY[1])
		elif tipo_de(_origem(l)) == "refinadora":
			l.partes[0].pintar(NOBRE[0], NOBRE[1])
		elif tipo_de(_origem(l)) == "extratora":
			var po: Array = {"milho": Milho.PO, "soja": [Color("e3dca0"), Color("c4bb74")], "amendoim": [Color("d29a5c"), Color("a8713a")]}[grao]
			l.partes[0].pintar(po[0], po[1])
		elif tipo_de(_origem(l)) in ["prensa", "prensa_b"]:
			var po := [Color("ffc23d"), Color("e09a1c")] if tipo_de(_origem(l)) == "prensa" else [Color("f7ece2"), Color("e2cdbd")]
			l.partes[0].pintar(po[0], po[1])
		l.partes[0].encher_ate(l.get("frente", 0.0))
	else:
		var ps := _pedacos(c, mesas)
		for p: Array[Vector3] in ps:
			var sobe: bool = _na_panela(l) and is_same(p, ps[-1])
			l.partes.append(Linha3D.criar("esteira", p, [false, false], RAMPA if sobe else 1.0, false, vaos, _comprido(p) - _comprido(_ate_a_panela("esteira")) if sobe else INF))
		if l.partes:
			var t: Array[Vector3] = [c[0]]
			for p: Linha3D in l.partes:
				t.append_array(p.caminho)
			t.append(c[-1])
			l.trilho = t
	for p: Linha3D in l.partes:
		n.add_child(p)
		_a_simplificar.append(p)
	_simplifica_em = _pisca + 1.0
	if l.para == "":
		var alto: float = l.pontos[-1].y
		var p := Formas.grupo(n, _chao(l.pontos[-1]))
		p.name = "ponta"
		_por_peca(p, "ponta_" + l.tipo, Vector3(0, alto, 0))
		var d: Vector3 = l.pontos[-1] - l.pontos[-2]
		p.rotation.y = atan2(d.x, d.z)
		_por_setas(p, PONTA_COR, l.sai)
		p.get_node("setas").position.y = 0.2      # fora do canteiro das máquinas o chão ondula
		_nome(p, "CONTINUE DAQUI", PONTA_COR, 1.55 + alto)
	elif l.tipo == "esteira":      # os ovos. O leite aparece nas janelas do cano
		var vai := Formas.grupo(n)
		vai.name = "vai"
		for k in maxi(2, roundi(_comprido(l.trilho) / 1.6)):
			if tipo_de(_origem(l)) in ["lavoura", "silo", "silo_b", "moinho"]:
				Fazenda3D.por(Formas.grupo(vai), "fabrica/saca_" + grao, Vector3(0, -0.1, 0), false).scale = Vector3.ONE * 0.75
			elif tipo_de(_origem(l)) == "tanque":
				Fazenda3D.por(Formas.grupo(vai), "fabrica/caixa_peixe", Vector3(0, -0.1, 0), false).scale = Vector3.ONE * 0.75
			elif tipo_de(_origem(l)) == "organizador":      # os ovos já na cartela
				var b := Formas.grupo(vai)
				Malhas.caixa(b, Vector3(0.5, 0.06, 0.34), Vector3(0, -0.07, 0), Color("9a9184"))
				for i in 6:
					Malhas.esfera(b, 0.07, Vector3(i % 3 * 0.15 - 0.15, 0.0, i / 3 * 0.15 - 0.075), Color("f1d9b5")).scale = Vector3(1, 1.25, 1)
			elif tipo_de(_origem(l)) == "encaixotadora":
				Fazenda3D.por(Formas.grupo(vai), "fabrica/caixa_4", Vector3(0, -0.1, 0), false).scale = Vector3.ONE * 0.72
			elif tipo_de(_origem(l)) in ["envasadora", "envase"]:
				Formas.grupo(vai)      # os potes entram em _levar(), um desenho por produto
			else:
				Malhas.esfera(vai, 0.11, Vector3.ZERO, Color("f1d9b5")).scale = Vector3(1, 1.25, 1)
		_num_desenho_so(l, vai)


## O que anda na esteira é tudo igual: em vez de um desenho para cada ovo, um só para a linha inteira.
## Na saída da envasadora é um desenho para cada produto, feito na primeira vez que ele passa.
func _num_desenho_so(l: Dictionary, vai: Node3D) -> void:
	l.marcos = [0.0]           # a quantos metros do começo fica cada ponto do trilho
	for i in l.trilho.size() - 1:
		l.marcos.append(l.marcos[-1] + l.trilho[i].distance_to(l.trilho[i + 1]))
	l.quantos = vai.get_child_count()
	l.leva = []
	l.posto = -1.0
	l.potes = tipo_de(_origem(l)) in ["envasadora", "envase"]
	l.ovos = tipo_de(_origem(l)) in ["galinheiro", "granja"]
	l.vai = vai
	l.caixa = AABB(l.trilho[0], Vector3.ZERO)
	for p: Vector3 in l.trilho:
		l.caixa = l.caixa.expand(p)
	l.giros = -1
	l.voltas = {}
	l.produtos = {}
	if not l.potes:
		_desenhar_todos(l, vai, vai.get_child(0), "")
	for c in vai.get_children():
		if c is not MultiMeshInstance3D:
			vai.remove_child(c)
			c.queue_free()


## Todas as cópias de um modelo, que já está dentro de "vai". produto: só os lugares em que ele passa aparecem.
func _desenhar_todos(l: Dictionary, vai: Node3D, um: Node3D, produto: String) -> void:
	for m: MeshInstance3D in ([um] if um is MeshInstance3D else []) + um.find_children("*", "MeshInstance3D", true, false):
		var t := Transform3D.IDENTITY
		var a: Node = m
		while a != vai:
			t = a.transform * t
			a = a.get_parent()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = m.mesh
		mm.instance_count = l.quantos
		var fica := PackedFloat32Array()      # só o lugar muda a cada imagem: o giro e o tamanho ficam prontos
		for i: int in l.quantos:
			fica.append_array([t.basis.x.x, t.basis.y.x, t.basis.z.x, t.origin.x, t.basis.x.y, t.basis.y.y, t.basis.z.y, t.origin.y, t.basis.x.z, t.basis.y.z, t.basis.z.z, t.origin.z])
		var n := MultiMeshInstance3D.new()
		n.multimesh = mm
		n.material_override = m.material_override
		n.cast_shadow = m.cast_shadow
		n.custom_aabb = l.caixa.grow(1.0)
		l.leva.append([mm, t.origin, n, fica, produto])
		vai.add_child(n)


## Os lados do que a câmera vê agora: a frente, e os quatro em volta.
func _da_vista() -> Array[Plane]:
	var c := jogo.camera.get_camera_transform()
	if c != _vista_de or jogo.camera.fov != _vista_fov:
		_vista_de = c
		_vista_fov = jogo.camera.fov
		_vista = jogo.camera.get_frustum()
		_vista.remove_at(1)      # o fundo
	return _vista


func _levar(l: Dictionary) -> void:
	var andou: float = l.get("andou", 0.0)
	if l.posto == andou:      # parada: já está tudo no lugar
		return
	for lado: Plane in _da_vista():      # fora da vista ninguém vê
		if lado.distance_to(l.caixa.get_support(-lado.normal)) > 3.0:      # com folga, pela sombra
			return
	l.posto = andou
	var marcos: Array = l.marcos
	var trilho: Array = l.trilho
	var quantos: int = l.quantos
	var total: float = marcos[-1]
	var vao := total / quantos
	var giros := floori(andou / vao)      # quantos já passaram pela boca
	var entrou := mini(quantos, giros + 1)
	if l.potes and l.giros != giros:      # o produto de um lugar só muda quando ele recomeça a volta
		l.giros = giros
		for j in entrou:
			_ter_produto(l, _por_produto(l, j, (giros - j) / quantos))
	var onde := PackedVector3Array()
	onde.resize(quantos)
	onde.fill(Vector3(0, -50, 0))      # cada um só aparece depois de entrar pela boca
	# os de um mesmo trecho reto têm sempre o mesmo espaço entre eles: a conta é feita uma vez por trecho
	var i := 0
	var s := fposmod(andou, total)
	var k := marcos.size() - 2
	while i < entrou:
		while k > 0 and s < marcos[k]:
			k -= 1
		var de: Vector3 = trilho[k]
		var aqui: float = marcos[k]
		var rumo: Vector3 = (trilho[k + 1] - de) / maxf(marcos[k + 1] - aqui, 0.001)
		var v := de + rumo * (s - aqui) + Vector3(0, 0.137, 0)
		var passo_ := rumo * vao
		while i < entrou and s >= aqui:
			onde[i] = v
			v -= passo_
			s -= vao
			i += 1
		if s < 0.0:      # deu a volta
			s += total
			k = marcos.size() - 2
	for x: Array in l.leva:
		var p: PackedFloat32Array = x[3]
		var o: Vector3 = x[1]
		var c := 3
		if x[4] == "":
			for v in onde:
				p[c] = v.x + o.x
				p[c + 4] = v.y + o.y
				p[c + 8] = v.z + o.z
				c += 12
		else:
			var produtos: Dictionary = l.produtos
			for j in entrou:
				if produtos.get(j, "") == x[4]:
					var v := onde[j]
					p[c] = v.x + o.x
					p[c + 4] = v.y + o.y
					p[c + 8] = v.z + o.z
					c += 12
		x[3] = p
		x[0].buffer = p
		x[0].visible_instance_count = (c - 3) / 12


## O desenho deste produto, feito na primeira vez que ele passa.
func _ter_produto(l: Dictionary, q: String) -> void:
	for x: Array in l.leva:
		if x[4] == q:
			return
	var um := Formas.grupo(l.vai)
	Fazenda3D.por(um, "mao/pote_" + q, Vector3(0, -0.13, 0)).scale = Vector3.ONE * 0.95
	_desenhar_todos(l, l.vai, um, q)
	um.free()


static func _no_trilho(c: Array, s: float) -> Vector3:
	for i in c.size() - 1:
		var t: float = c[i].distance_to(c[i + 1])
		if s <= t:
			return c[i].lerp(c[i + 1], s / maxf(t, 0.001))
		s -= t
	return c[-1]


## Cada volta na esteira é um pote novo: o produto dele segue a proporção do que a máquina está fazendo.
func _por_produto(l: Dictionary, lugar: int, volta: int) -> String:
	if l.voltas.get(lugar, -9) == volta:
		return l.produtos[lugar]
	l.voltas[lugar] = volta
	var mix := mistura(_origem(l))
	var deve: Dictionary = l.get_or_add("deve", {})      # quanto falta sair de cada um
	var vez := ""
	for q: String in mix:
		deve[q] = deve.get(q, 0.0) + mix[q]
		if vez == "" or deve[q] > deve[vez]:
			vez = q
	deve[vez] -= 1.0
	l.produtos[lugar] = vez
	return vez


static func qual_pote(p: Dictionary) -> String:
	return "hiper" if p.get("hiper", false) else "ovo" if p.ovo else "whey"


## O que sai desta ponta: produto -> parte, somando 1. Vazio: ela não faz produto.
func mistura(q: String) -> Dictionary:
	if "#" in q:
		return jogo.planta.mistura(q)
	match tipo_de(q):
		"extratora": return {"hiper": 1.0}
		"misturador", "panela": return {"ovo": 1.0} if ovos > 0 else {"whey": 1.0}
		"envasadora":
			var n := {}
			for p in jogo.e2.no_palete.slice(-24):      # os últimos que ela fez
				n[qual_pote(p)] = n.get(qual_pote(p), 0.0) + 1.0
			for k: String in n:
				n[k] /= minf(24.0, jogo.e2.no_palete.size())
			if n:
				_ultima_mistura = n
			return _ultima_mistura
	return {}


## Os potes parados em cima da placa da saída: o que esta máquina faz. No máximo dois.
func _por_mostra(b: Node3D, q: String, alto: float) -> void:
	var mix := mistura(q)
	var quais := mix.keys().filter(func(k: String) -> bool: return mix[k] > 0.12)
	quais.sort_custom(func(x: String, y: String) -> bool: return mix[x] > mix[y])
	quais = quais.slice(0, 2)
	quais.sort()      # a ordem não troca quando as partes balançam
	if b.get_meta("mostra", []) == quais:
		return
	b.set_meta("mostra", quais)
	if b.has_node("mostra"):
		b.get_node("mostra").free()
	var n := Formas.grupo(b, Vector3(0, alto, 0.12))
	n.name = "mostra"
	for i in quais.size():
		Fazenda3D.por(n, "mao/pote_" + quais[i], Vector3((i - (quais.size() - 1) / 2.0) * 0.46, 0, 0)).scale = Vector3.ONE * 1.15
	if "#" in q:      # sem sombra, mas sem sumir de longe: é por ele que se sabe o que a máquina faz
		for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static func _origem(l: Dictionary) -> String:
	return l.de if l.sai else l.para


static func _destino(l: Dictionary) -> String:
	return l.para if l.sai else l.de


## Está passando alguma coisa por esta linha agora?
func _passa(l: Dictionary) -> bool:
	var de := _origem(l)
	if not _maquinas.has(de):      # perguntam de todas as linhas a cada imagem, e a resposta nunca muda
		_maquinas[de] = de.trim_suffix("_b") if "#" in de else ""
	if _maquinas[de]:
		return jogo.planta.fichas[_maquinas[de]].get("anda", false)
	match tipo_de(_origem(l)):
		"vaca": return leite < CABE_LEITE
		"receptor": return leite >= 1.0
		"curral": return leite < CABE_LEITE
		"misturador": return lotes.has(_origem(l))
		"galinheiro", "granja": return ovos < CABE_OVOS
		"lavoura": return jogo.milho.graos < Milho.CABE_SILO - 0.5
		"silo": return jogo.milho.moendo
		"silo_b": return jogo.milho.prensando
		"envasadora": return jogo.exporta.carregando
		"moinho": return jogo.milho.moendo
		"extratora": return jogo.milho.prensando
	return ovos > 0


func _mostrar() -> void:
	for q: String in ["receptor", "deposito"]:
		if not pecas.has(q):
			continue
		var parte := leite / CABE_LEITE if q == "receptor" else float(ovos) / CABE_OVOS
		for i in 4:
			(pecas[q].get_node(("nivel_%d" if q == "receptor" else "ovos_%d") % (i + 1)) as Node3D).visible = parte > i / 4.0 + 0.01


func _process(dt: float) -> void:
	if jogo.pula():
		return
	if jogo.cego:
		dt *= Prototipo.CEGO_PULA
	var tipo := tipo_na_mao()
	for t: String in _na_mao:
		_na_mao[t].visible = t == tipo
	_pisca += dt
	_bocas_t -= dt
	if _bocas_t <= 0.0 or tipo and not jogo.planta.ligada or _bocas_de != mudancas:      # com muitas máquinas não precisa ser a cada quadro: sem ferramenta na mão, três vezes por segundo bastam
		_bocas_de = mudancas
		_bocas_t = 0.05 if tipo else 0.3
		_mostrar_bocas(tipo)
	_mostra_t -= dt
	if _mostra_t <= 0.0:
		_mostra_t = 0.5
		for b: Variant in _mostras.keys():
			if is_instance_valid(b) and not b.is_queued_for_deletion():
				_por_mostra(b, _mostras[b][0], _mostras[b][1])
			else:
				_mostras.erase(b)
	_mostrar_previa(tipo)
	if _simplificando and (not is_instance_valid(_simplificando) or _simplificando.simplificou()):
		_simplificando = null
		Linha3D.recolher()
	if _a_simplificar and not _simplificando and _pisca > _simplifica_em:
		var p: Variant = _a_simplificar.pop_back()
		if is_instance_valid(p) and not p.is_queued_for_deletion():
			_simplificando = p
			p.simplificar()
	if jogo.parado:
		return
	for l in linhas:
		var passa: bool = l.para and _passa(l)
		if passa:      # sem nada para levar, a correia e o leite param
			for p: Linha3D in l.partes:
				p.andar(dt * CORRE)
			l.andou = l.get("andou", 0.0) + dt * CORRE
			if l.tipo == "cano" and l.get("frente", 0.0) < l.comprido + 2.0:      # a primeira vez: o leite avança e enche as janelas
				l.frente = l.get("frente", 0.0) + dt * maxf(ENCHE, l.comprido / 4.0)
				l.partes[0].encher_ate(l.frente)
		if l.para and l.tipo == "esteira":
			var vai: Node3D = l.vai
			vai.visible = passa or l.ovos      # com o depósito cheio, os ovos esperam na esteira
			if vai.visible:
				_levar(l)
	_mostrar()


func _fazer_boca(tipo: String, p: Dictionary) -> Node3D:
	var pai: Node3D = self
	match p.q:
		"vaca": pai = jogo._curral
		"galinheiro": pai = jogo.e2.casa_das_galinhas()
		"envasadora": pai = jogo.e2.envase()
		"panela": pass
		_: pai = pecas[p.q.trim_suffix("_b")]
	var cor := SAI_COR if p.sai else ENTRA_COR
	var b := Fazenda3D.por(pai, "linhas/boca_%s_%s" % [tipo, "saida" if p.sai else "entrada"])
	b.global_transform = _boca(tipo, p.q, p.sai)
	if p.q == "vaca":
		Fazenda3D.por(b, "linhas/boca_mangueira")
	(b.get_node("brilho") as MeshInstance3D).material_override = _aceso(cor)
	_por_setas(b, cor, p.sai)
	_nome(b, "%s%s\n%s" % ["SAÍDA" if p.sai else "ENTRADA", " DE WHEY" if tipo == "cano" and tipo_de(p.q) in ["misturador", "envasadora"] and (p.sai or p.q == "envasadora") else "", DESTINO.get(p.q, nome_de(p.q)) if p.sai else nome_de(p.q)], cor, 1.85)
	if "#" in p.q:
		Maquinas.aliviar(b)
	return b


## No chão, correndo para o lado em que a coisa anda.
static func _por_setas(pai: Node3D, cor: Color, sai: bool) -> void:
	var setas := Formas.grupo(pai)
	setas.name = "setas"
	for i in 3:
		var s := Fazenda3D.por(setas, "linhas/seta", Vector3.ZERO, false)
		s.rotation.y = PI if sai else 0.0
		(s.get_node("corpo") as MeshInstance3D).material_override = _aceso(cor)


func _correr_setas(setas: Node3D, sai: bool) -> void:
	for i in 3:
		var anda := fposmod(_pisca * 0.7 + i / 3.0, 1.0)
		var s: Node3D = setas.get_child(i)
		s.position = Vector3(0, 0.07, 0.75 + (anda if sai else 1.0 - anda) * 1.2)
		s.scale = Vector3.ONE * maxf(0.05, sin(anda * PI))


static func _nome(pai: Node3D, texto: String, cor: Color, alto: float) -> void:
	var t := Malhas.texto(pai, texto, Vector3(0, alto, 0.2), 64, Color("fff6df"))
	t.name = "nome"
	t.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	t.no_depth_test = true
	t.shaded = false
	t.outline_size = 22
	t.outline_modulate = cor.darkened(0.45)


## O trecho novo cai no lugar. Quando liga, a tampa de cada boca salta, o volante gira e um aro abre.
func _assentar(l: Dictionary) -> void:
	var n: Node3D = l.nos[0]
	n.scale.y = 0.8
	n.create_tween().tween_property(n, "scale:y", 1.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if l.para == "":
		return
	for p: Array in [[l.de, l.sai, l.ini], [l.para, not l.sai, l.fim]]:
		if p[2]:      # no meio de outra linha não tem boca
			continue
		var b: Node3D = _bocas.get("%s %s %s" % [l.tipo, p[0], p[1]]) if is_instance_valid(_bocas.get("%s %s %s" % [l.tipo, p[0], p[1]])) else null
		if not b:
			continue
		if (b.get_node("tampa") as Node3D).visible:
			var s := (b.get_node("tampa") as MeshInstance3D).duplicate() as MeshInstance3D
			b.add_child(s)
			var t := s.create_tween().set_parallel()
			t.tween_property(s, "position", Vector3(0.7, 0, 1.0), 0.6)
			t.tween_property(s, "position:y", 0.75, 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
			t.tween_property(s, "position:y", 0.0, 0.35).set_delay(0.25).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
			t.tween_property(s, "scale", Vector3.ONE * 0.01, 0.2).set_delay(0.45)
			t.chain().tween_callback(s.queue_free)
		if b.has_node("volante"):
			var v: Node3D = b.get_node("volante")
			v.rotation.y = 0.0
			v.create_tween().tween_property(v, "rotation:y", TAU * 1.5, 1.1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		var aro := (b.get_node("brilho") as MeshInstance3D).duplicate() as MeshInstance3D
		var m := _aceso(Color("8be06a"))
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		aro.material_override = m
		aro.visible = true
		var meio := Vector3(0, 0.35 if l.tipo == "cano" else 0.75, 0.27)
		b.add_child(aro)
		var t2 := aro.create_tween().set_parallel()
		t2.tween_method(func(k: float) -> void:
			aro.scale = Vector3.ONE * k
			aro.position = meio * (1.0 - k), 1.0, 2.0 if l.tipo == "cano" else 1.35, 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		t2.tween_property(m, "albedo_color:a", 0.0, 0.5)
		t2.chain().tween_callback(aro.queue_free)


static func _aceso(cor: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = cor.lightened(0.15)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m


## A boca livre fica com a tampa. Com o cano ou a esteira na mão, as que servem piscam e mostram o nome.
func _mostrar_bocas(tipo: String) -> void:
	var nomes: Array[Label3D] = []
	var so_copias: bool = jogo.planta.ligada and not pecas.has("receptor") and not pecas.has("deposito")
	if so_copias:
		var agora := [mudancas]
		for q: String in pecas:
			agora.append(pecas[q].get_instance_id())
			agora.append(pecas[q].global_transform)
		if agora != _bocas_para:
			_bocas_para = agora
			_portas.clear()
		elif tipo == "" and _portas.get("limpo", false):      # nada mudou e nenhuma ferramenta na mão: está tudo como deve
			return
		_portas.limpo = tipo == ""
	for t: String in LIGA:
		var antiga := pecas.has("receptor" if t == "cano" else "deposito")
		if not antiga and not jogo.planta.ligada:
			continue
		if antiga and not _espera_de.has(t):
			_espera_de[t] = Linha3D.criar(t, _ate_a_panela(t), [false, true], RAMPA)
			add_child(_espera_de[t])
		if so_copias and not _portas.has(t):
			_portas[t] = portas(t).filter(func(p: Dictionary) -> bool: return "#" in p.q)
			for p: Dictionary in _portas[t]:
				p.toca = linhas.any(func(l: Dictionary) -> bool: return _toca(l, t, p.q, p.sai))
				p.par = _tem_par(t, p)
				p.cheia = _ocupada(t, p)
		for p: Dictionary in _portas[t] if so_copias else portas(t):
			if not antiga and "#" not in p.q:
				continue
			var k := "%s %s %s" % [t, p.q, p.sai]
			if tipo and "#" in p.q and is_instance_valid(_bocas.get(k)) and p.pos.distance_squared_to(jogo.jogador.position) > 900.0:      # longe demais para ligar: só some o aviso
				_bocas[k].get_node("brilho").visible = false
				_bocas[k].get_node("setas").visible = false
				_bocas[k].get_node("nome").visible = false
				continue
			if not is_instance_valid(_bocas.get(k)) or _bocas[k].is_queued_for_deletion():      # nova, ou a máquina foi trocada pela de nível maior
				_bocas[k] = _fazer_boca(t, p)
				if p.sai:
					_mostras[_bocas[k]] = [p.q, 1.43 if t == "esteira" else 1.17]
					_mostra_t = 0.0
			var b: Node3D = _bocas[k]
			var toca: bool = p.toca if so_copias else linhas.any(func(l: Dictionary) -> bool: return _toca(l, t, p.q, p.sai))
			var serve: bool = t == tipo and not jogo.parado and (_combina(_traco.linha, p) if _traco else not (p.cheia if so_copias else _ocupada(t, p)))
			var da_linha: bool = not _traco.is_empty() and t == tipo and _traco.linha.de == p.q and _traco.linha.sai == p.sai and not _traco.linha.get("ini", 0)
			b.visible = toca or (p.par if so_copias else _tem_par(t, p))      # sem ninguém do outro lado, ainda não serve para nada
			b.get_node("tampa").visible = not toca
			if p.q == "panela":
				_espera_de[t].visible = not toca
			b.get_node("brilho").visible = serve and fmod(_pisca, 0.9) < 0.6 or da_linha
			b.get_node("setas").visible = serve
			if serve:
				_correr_setas(b.get_node("setas"), p.sai)
			b.get_node("nome").visible = serve
			if serve:
				nomes.append(b.get_node("nome"))
	for l in linhas:      # a ponta solta também chama, com a ferramenta dela na mão
		if l.para == "":
			var p: Node3D = l.nos[0].get_node("ponta")
			var serve: bool = l.tipo == tipo and not jogo.parado and not _traco
			p.get_node("setas").visible = serve
			_correr_setas(p.get_node("setas"), l.sai)
			p.get_node("nome").visible = serve
			if serve:
				nomes.append(p.get_node("nome"))
	_separar_nomes(nomes)


## De longe os nomes caem um em cima do outro: fica o mais perto, e os outros esperam.
func _separar_nomes(nomes: Array[Label3D]) -> void:
	var cam := get_viewport().get_camera_3d()
	if not cam:
		return
	var longe := func(n: Label3D) -> float: return cam.global_position.distance_to(n.global_position)
	nomes.sort_custom(func(a: Label3D, b: Label3D) -> bool: return longe.call(a) < longe.call(b))
	var postos: Array[Rect2] = []
	for n in nomes:
		var d: float = longe.call(n)
		n.scale = Vector3.ONE * clampf(d / 13.0, 0.35, 3.0)
		n.visible = not cam.is_position_behind(n.global_position)
		if not n.visible:
			continue
		var meio := cam.unproject_position(n.global_position)
		var lado := cam.unproject_position(n.global_position + cam.global_basis.x * n.get_aabb().size.x * n.scale.x) - meio
		var r := Rect2(meio - Vector2(lado.length(), lado.length() * 0.45) / 2.0, Vector2(lado.length(), lado.length() * 0.45))
		n.visible = not postos.any(func(o: Rect2) -> bool: return o.intersects(r))
		if n.visible:
			postos.append(r)


## A linha que o jogador está puxando, como ela vai ficar: com curva, mesa e ponte. Vermelha quando não dá.
func _mostrar_previa(tipo: String) -> void:
	var c: Array[Vector3] = []
	if tipo != "" and _traco and not jogo.parado:
		c = _trecho()
	if c.is_empty() or _chao(c[0]).distance_to(_chao(c[-1])) < 0.8:
		if _previa:
			_previa.queue_free()
			_previa = null
		_previa_de = ""
		return
	var f := _fim(_traco.linha)
	var ok: bool = not _traco.erro and jogo.dinheiro >= preco(tipo, c)
	var chave := "%s %s %s %s %s" % [tipo, ok, f.q, f.get("em", 0), c.map(func(p: Vector3) -> Vector3: return p.snappedf(0.1))]
	if chave == _previa_de or _pisca - _previa_em < 0.06:      # a mira treme: refaz só quando muda, e no máximo 16 vezes por segundo
		return
	_previa_de = chave
	_previa_em = _pisca
	if _previa:
		_previa.queue_free()
	_previa = Formas.grupo(self)
	var l: Dictionary = _traco.linha
	var nova := _nova(l, f, c)
	var todas: Array = linhas.duplicate()
	var pl := _plano.duplicate(true)
	if l.get("id", -1) != -1:      # continua uma ponta solta: ela já está no plano, e só o trecho novo aparece aqui
		pl.encontros = []
	var antes: int = _plano.encontros.size() if pl.encontros else 0
	todas.append(nova)
	_planejar(pl, todas, todas.size() - 1)
	var t := _pronto(pl, todas, todas.size() - 1)
	var mesas: Array = pl.mesas[-1]
	var encontros: Array = pl.encontros.slice(antes)
	var vaos := _vaos(t, l, pl.trilhos.slice(0, linhas.size()))
	var cor := Color(0.5, 1.0, 0.5) if ok else Color(1.0, 0.3, 0.22)
	for i in c.size() - 1:      # a faixa no chão, que aparece de longe
		var d := _chao(c[i + 1] - c[i])
		if d.length() > 0.05:
			var faixa := Malhas.caixa(_previa, Vector3(1.1, 0.02, d.length() + 1.1), _chao((c[i] + c[i + 1]) / 2.0) + Vector3(0, 0.12 + i * 0.01, 0), Color.WHITE)
			faixa.rotation.y = atan2(d.x, d.z)
			faixa.material_override = Malhas.material(Color(cor, 0.32), 0.0, true)
			faixa.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for p: Array in encontros:
		Linha3D.previa(_por_peca(_previa, p[0], p[1]).get_node("corpo"), cor)
	for p: Array[Vector3] in ([t] if tipo == "cano" else _pedacos(t, mesas)):
		var n := Linha3D.criar(tipo, p, [false, false], 1.0, false, vaos)
		_previa.add_child(n)
		n.virar_previa(cor)


## O trecho na mão, do jeito que ficaria. O motivo, quando não dá, fica em _traco.erro.
func _trecho() -> Array[Vector3]:
	var l: Dictionary = _traco.linha
	var f := _fim(l)
	var c := _rota_ate(l, f, vira, ALTURAS[nivel])
	_traco.erro = _problema(l, f, c)
	return c if c else caminho(_chao(l.pontos[-1]), _chao(f.pos), vira)      # sem espaço para a rampa: mostra no chão, em vermelho


func _guarda_qual() -> Array:
	var l := mirada()
	if not l:
		return [["Botão direito", "Guardar linha"]]
	return [["Botão direito", "Guardar a " + ("ponta solta" if l.para == "" else "linha " + (trajeto(l.de, l.para) if l.sai else trajeto(l.para, l.de)))]]


func comandos() -> Array:
	var tipo := tipo_na_mao()
	if not _traco:
		var diz := _diz_mirada()
		if faltam().all(func(p: Array) -> bool: return p not in LIGA[tipo]):
			return (diz if diz else [["", "Tudo ligado"]]) + _guarda_qual()
		if diz:
			return diz + _guarda_qual()
		return [["Segure o esquerdo", "Puxar de uma SAÍDA até uma ENTRADA"]] + _guarda_qual()
	var c := _trecho()
	if _chao(c[0]).distance_to(_chao(c[-1])) < 0.8:
		return [["", "Ande e mire até onde quer levar"], ["Botão direito", "Largar"]]
	var chega: bool = _fim(_traco.linha).q != ""
	var cs := [["Solte" if _traco.novo else "Clique", "%s: %s" % ["Ligar" if chega else "Pôr até aqui", Dados.dinheiro(preco(tipo, c)) if preco(tipo, c) > 0.0 else "de graça"]]]
	if _traco.erro:
		cs = [["", _traco.erro.get_slice(". ", 0)]]      # na barra só cabe o motivo
	elif jogo.dinheiro < preco(tipo, c):
		cs = [["", "Custa %s: faltam %s" % [Dados.dinheiro(preco(tipo, c)), Dados.dinheiro(ceilf(preco(tipo, c) - jogo.dinheiro))]]]
	if c.size() > 2:
		cs.append(["R", "Virar a esquina"])
	return cs + [["Scroll", "Altura: %s" % NOME_ALTURA[nivel]], ["Botão direito", "Largar"]]


# ------------------------------------------------------------------ passo

func passo(dt: float) -> void:
	if jogo.planta.ligada and not pecas.keys().any(func(q: String) -> bool: return "#" not in q):      # na fazenda completa quem trabalha é a planta
		fluxo.passo(dt)
		return
	if ligada("vaca", "receptor"):
		var l := minf(minf(jogo.tanque, VAZAO * dt), CABE_LEITE - leite)
		if l > 0.0:
			jogo._misturar("receptor", leite, l, jogo.e2.capim_em(jogo.vaca_em()))
			jogo.tanque -= l
			leite += l
			fluxo.conta("vaca", "receptor", l)
	for q: String in vacas:
		do_curral[q] = minf(120.0, do_curral.get(q, 0.0) + vacas[q] * Prototipo.AUTO_LPS * jogo.milho.rende(q) * dt)
		if ligada(q, "receptor"):
			var l := minf(minf(do_curral[q], VAZAO * 2.0 * dt), CABE_LEITE - leite)
			if l > 0.0:
				jogo._misturar("receptor", leite, l, jogo.e2.capim_em(pecas[q].position))
				do_curral[q] -= l
				leite += l
				fluxo.conta(q, "receptor", l)
	if pecas.has("granja") and ligada("granja", "deposito") and ovos < CABE_OVOS:
		_choca += dt * jogo.milho.rende("granja")
		if _choca >= GRANJA_S:
			_choca -= GRANJA_S
			ovos += 1
			fluxo.conta("granja", "deposito", 1)
	_anda += dt
	if _anda >= OVO_ANDA_S and ligada("galinheiro", "deposito") and jogo.e2.ovos_ninho > 0 and ovos < CABE_OVOS:
		_anda = 0.0
		jogo.e2.ovos_ninho -= 1
		ovos += 1
		fluxo.conta("galinheiro", "deposito", 1)
	if jogo.na_panela <= 0.0 and ligada("receptor", "panela"):
		var cabem := minf(jogo.cabe_panela(), (jogo.cabe_balcao() - jogo.potes_balcao) * Prototipo.LITROS_POTE)
		var l := floorf((minf(leite, cabem) + 0.001) / Prototipo.LITROS_POTE) * Prototipo.LITROS_POTE
		_espera = _espera + dt if l > 0.0 else 0.0
		if l > 0.0 and (l >= jogo.cabe_panela() or _espera >= PACIENCIA_S) and fluxo.vez("panela"):
			_espera = 0.0
			jogo._misturar("panela", 0.0, l, jogo.capim.get("receptor", 0.0))
			leite -= l
			fluxo.conta("receptor", "panela", l)
			jogo.na_panela = l
			jogo.mexido = 0.0
			lote_auto = true
	if jogo.na_panela > 0.0 and ovos > 0 and ligada("deposito", "panela"):
		var n := clampi(roundi(jogo.na_panela / Prototipo.LITROS_POTE) - jogo.e2.ovos_panela, 0, fluxo.ovos_para("panela"))
		ovos -= n
		fluxo.conta("deposito", "panela", n)
		jogo.e2.ovos_panela += n


	for q: String in pecas:
		if tipo_de(q) == "misturador" and "#" not in q:
			_lote(q, dt)
	jogo.milho.passo(dt)
	fluxo.passo(dt)
	while feitos and feitos[0] < jogo.tempo - 60.0:
		feitos.pop_front()
	if jogo.tem.has("fabrica") and not dobrou:
		_firme = _firme + dt if taxas().values().min() >= meta() - 0.5 else 0.0
		if _firme >= FIRME_S:
			_firme = 0.0
			if jogo.fim:
				dobrou = true
				jogo.tem["cento"] = true
				jogo.anotar("dobro", "120 potes por minuto")
				jogo.telas.anunciar("120 POTES POR MINUTO!", "Tem novidade na venda: a lavoura de milho")
				jogo.relatorio()
			else:
				jogo.anotar("sessenta", "60 potes por minuto")
				jogo.terminar()


func lote_s() -> float:
	return LOTE_S_2 if jogo.tem.has("turbo") else LOTE_S


## Os misturadores novos pegam leite e ovos dos mesmos depósitos e mandam os potes para a envasadora.
func _lote(q: String, dt: float) -> void:
	if lotes.has(q):
		var lote: Dictionary = lotes[q]
		lote.t += dt
		var n := roundi(lote.l / Prototipo.LITROS_POTE)
		if lote.t >= lote_s() and jogo.e2.vaga_no_palete() >= n:
			jogo.e2.envasar(jogo.e2.potes_de(n, lote.ovos, lote.capim, base()))
			jogo.potes_feitos += n
			fluxo.conta(q, "envasadora", n)
			jogo.telas.flutuar("+%d potes" % n, pecas[q].to_global(Vector3(0, 3.2, 0)), Color("fffdf2"), 1.4)
			lotes.erase(q)
		return
	if not completo(q):
		return
	var l := floorf((minf(leite, LOTE) + 0.001) / Prototipo.LITROS_POTE) * Prototipo.LITROS_POTE
	_paciencias[q] = _paciencias.get(q, 0.0) + dt if l > 0.0 else 0.0
	if l >= LOTE or l > 0.0 and _paciencias[q] >= PACIENCIA_S:
		if not fluxo.vez(q):
			return
		_paciencias[q] = 0.0
		leite -= l
		var com := mini(fluxo.ovos_para(q), roundi(l / Prototipo.LITROS_POTE))
		ovos -= com
		fluxo.conta("receptor", q, l)
		fluxo.conta("deposito", q, com)
		lotes[q] = {"l": l, "ovos": com, "capim": jogo.capim.get("receptor", 0.0), "t": 0.0}


# ------------------------------------------------------------------ crescer

## As ligações que já dariam para fazer, com as peças que existem.
func faltam() -> Array:
	var l := []
	for tipo: String in LIGA:
		for par: Array in LIGA[tipo]:
			if not ligada(par[0], par[1]) and porta(tipo, par[0], true) and porta(tipo, par[1], false):
				if par[0] != "moinho" or not CRIAS.any(func(q: String) -> bool: return ligada("moinho", q)) and par[1] == "curral":      # basta uma criação com ração. As outras, liga quem quiser
					l.append(par)
	return l


func base() -> bool:
	return BASE.all(func(p: Array) -> bool: return ligada(p[0], p[1]) or p[0] == "vaca" and vacas.keys().any(func(q: String) -> bool: return ligada(q, "receptor")))


func meta() -> float:
	return META_3 if dobrou else META_2 if jogo.fim else META


## Todas as ligações desta peça estão feitas?
func completo(q: String) -> bool:
	return faltam().all(func(p: Array) -> bool: return q not in p)


## Quantos potes por minuto cada parte da fábrica aguenta. A menor é o gargalo.
func taxas() -> Dictionary:
	var l := 0.0
	if ligada("vaca", "receptor"):
		l += Prototipo.AUTO_LPS * Etapa2.VACAS_2
	for q: String in vacas:
		if ligada(q, "receptor"):
			l += Prototipo.AUTO_LPS * vacas[q] * jogo.milho.rende(q)
	var m := 0.0
	if ligada("receptor", "panela"):
		m += 60.0 * Prototipo.CABE_CAIXA * Etapa2.MEXE_CPS / Prototipo.MEXER_GRANDE
	for q: String in pecas:
		if tipo_de(q) == "misturador" and "#" not in q and completo(q):
			m += 60.0 * LOTE / Prototipo.LITROS_POTE / lote_s()
	var o := 60.0 / jogo.e2.ovo_s() * jogo.milho.rende("galinheiro") if ligada("galinheiro", "deposito") else 0.0
	if ligada("granja", "deposito"):
		o += 60.0 / GRANJA_S * jogo.milho.rende("granja")
	return {"Leite": l * 60.0 / Prototipo.LITROS_POTE, "Ovos": o, "Misturador": m, "Caminhonete": jogo.e2.potes_por_minuto()}


func gargalo() -> String:
	var ts := taxas()
	var pior := ""
	for q: String in ts:
		if ts[q] < meta() - 0.5 and (pior == "" or ts[q] < ts[pior]):
			pior = q
	return pior


## O que comprar para o gargalo andar.
func sugestao() -> Dictionary:
	if jogo.milho.aberto():
		var s := jogo.milho.sugestao()
		return s if s or not jogo.exporta.aberto() else jogo.exporta.sugestao()
	var g := gargalo()
	if g == "Leite" and pecas.has("curral"):
		for q: String in vacas:
			if mais_uma(q):
				return mais_uma(q)
	var ids: Array = {"": [], "Leite": ["curral", "curral2"], "Ovos": ["galinheiro3", "galinheiro4", "granja"], "Misturador": ["misturador", "misturador3"], "Caminhonete": ["motor", "cliente", "caminhonete2", "caminhonete3"]}[g]
	for id: String in ids:
		if not jogo.comprado(id):
			return Prototipo.COMPRAS.filter(func(c: Dictionary) -> bool: return c.id == id)[0]
	return {}


## A próxima vaca deste curral. O preço sobe com as que já estão nele por compra: as que vieram da ordenhadeira não contam.
func mais_uma(q: String) -> Dictionary:
	if vacas.get(q, 0) >= VACAS_NO_CURRAL or not vacas.has(q):
		return {}
	return {"id": "mais_vaca", "nome": "Mais uma vaca", "onde": q, "preco": snappedf(VACA_PRECO * pow(VACA_SOBE, vacas[q] - 1 - _vieram.get(q, 0)), 50.0), "pede": []}


func comprar_vaca(q: String) -> bool:
	var c := mais_uma(q)
	if not c or jogo.dinheiro < c.preco:
		return false
	jogo.dinheiro -= c.preco
	if not jogo.preparando:
		Som.tela("comprar")
	_por_no_curral(q)
	jogo.anotar("mais_vaca", "Vaca %d no %s" % [vacas[q], "curral" if q == "curral" else "segundo curral"])
	jogo.telas.anunciar("MAIS UMA VACA", "+12 potes por minuto de leite")
	jogo.relatorio()
	return true


func _por_no_curral(q: String) -> void:
	vacas[q] = vacas.get(q, 0) + 1
	_total[q].text = "%d de %d" % [vacas[q], VACAS_NO_CURRAL]
	if vacas[q] <= 4:      # as outras ficam lá dentro: a placa diz quantas são
		Malhas.vaca(Formas.grupo(pecas[q], Vector3([-0.65, 0.65, -1.95, 1.95][vacas[q] - 1], 0.05, 0.15)), ["holandesa", "jersey", "girolando", "pardo"][vacas[q] - 1])


## O curral encostado neste ponto, com lugar para as vacas da ordenhadeira. Vazio: nenhum.
func curral_perto(p: Vector3, n: int) -> String:
	for q: String in vacas:
		if Vector2(p.x - pecas[q].position.x, p.z - pecas[q].position.z).length() < 5.6 and vacas[q] + n <= VACAS_NO_CURRAL:
			return q
	return ""


## As vacas da ordenhadeira passam a morar no curral. O cano delas volta para a mão.
func recolher(q: String, n: int, litros: float) -> void:
	for i in n:
		_por_no_curral(q)
	_vieram[q] = _vieram.get(q, 0) + n
	do_curral[q] = do_curral.get(q, 0.0) + litros
	mudou("vaca", false)
	jogo.anotar("recolheu", "%d vacas da ordenhadeira foram para o %s" % [n, "curral" if q == "curral" else "segundo curral"])
	jogo.telas.anunciar("%d VACAS NO CURRAL" % n, "Dão o mesmo leite, em um cano só" if ligada(q, "receptor") else "Falta ligar o curral no receptor")
	jogo.relatorio()


## O pote que sai agora foi feito sem ninguém pôr a mão?
func sem_mao() -> bool:
	return lote_auto and base()


## Liga do jeito mais simples que couber, por baixo ou por cima do que já existe. Para os testes, para as partidas prontas e para a peça que muda de lugar.
func ligar(tipo: String, de: String, para: String) -> String:
	var era := _calado
	_calado = true      # tenta muitos caminhos: desenha só o que ficar
	_esquecer()
	var b := _busca(tipo, de, para)
	_procurar(b)
	_calado = era
	if not jogo.preparando and not era:
		_desenhar_todas()
	return b.erro


## Um caminho sendo procurado: as tentativas vão em quatro fases. Nas duas primeiras, desviando das entradas livres.
func _busca(tipo: String, de: String, para: String) -> Dictionary:
	return {"tipo": tipo, "a": porta(tipo, de, true), "b": porta(tipo, para, false), "fase": -1, "k": 0, "cs": [], "erro": "sem caminho", "fim": false}


## Tenta até achar, até acabar ou até esta hora. Verdadeiro: terminou. erro vazio: ligou.
func _procurar(b: Dictionary, ate := 0) -> bool:
	if not b.a or not b.b:
		b.erro = "falta peça"
		b.fim = true
	while not b.fim:
		if b.k >= b.cs.size():
			b.fase += 1
			b.k = 0
			if b.fase > 3:
				b.fim = true
				break
			b.cs = _jeitos(b.a, b.b) if b.fase % 2 == 0 else _jeitos_no_meio(b.tipo, b.a, b.b)
			continue
		_poupa = b.fase < 2
		var c: Array = b.cs[b.k]
		b.k += 1
		if _tenta_no_meio(b, c) if b.fase % 2 else _tenta(b, c):
			b.erro = ""
			b.fim = true
		elif b.erro.begins_with("Faltam"):
			b.fim = true
		if ate and Time.get_ticks_usec() > ate:
			break
	_poupa = false
	return b.fim


## Esta linha passa rente a uma entrada ou saída livre, e fecha o caminho de quem ainda vai ligar ali?
func _fecha_boca(t: Array[Vector3], nova: Dictionary) -> bool:
	if _sei_bocas.is_empty():
		for tipo: String in LIGA:
			_sei_bocas[tipo] = portas(tipo).filter(func(p: Dictionary) -> bool: return not _ocupada(tipo, p) or not linhas.any(func(l: Dictionary) -> bool: return _toca(l, tipo, p.q, p.sai)))      # a que ainda não tem com quem ligar também: a peça dela vem depois
	var area := _area(t)
	for tipo: String in LIGA:
		for p in _sei_bocas[tipo]:
			if not area.grow(1.0).has_point(Vector2(p.pos.x, p.pos.z)):
				continue
			var dela: bool = p.q.trim_suffix("_b") in [nova.de.trim_suffix("_b"), nova.para.trim_suffix("_b")]
			if dela and tipo == nova.tipo:
				continue
			var perto: float = (0.8 if tipo == "esteira" else 0.6) if dela else LADO_A_LADO[tipo] + 0.2      # as entradas de uma máquina ficam a 1 metro uma da outra
			for i in t.size() - 1:
				if Geometry3D.get_closest_point_to_segment(_chao(p.pos), _chao(t[i]), _chao(t[i + 1])).distance_to(_chao(p.pos)) < perto:
					return true
	return false


## Direto, [altura, virado], ou com uma parada no caminho, [altura, virado, parada].
func _jeitos(a: Dictionary, b: Dictionary) -> Array:
	var l := []
	for h: float in ALTURAS:
		for virado: bool in [false, true]:
			l.append([h, virado])
	for h: float in ALTURAS:
		for x: float in [2.0, -2.0, 4.0, -4.0, 7.0, -7.0, 11.0, -11.0]:
			for p: Vector3 in [a.pos + Vector3(x, 0, 0), a.pos + Vector3(0, 0, x), b.pos + Vector3(x, 0, 0), b.pos + Vector3(0, 0, x), b.pos + Vector3(x, 0, 2), b.pos + Vector3(x, 0, -2), a.pos + Vector3(x, 0, 2), a.pos + Vector3(x, 0, -2)]:
				for virado: bool in [false, true]:
					l.append([h, virado, p])
	return l


func _tenta(b: Dictionary, c: Array) -> bool:
	var l := _solta(b.tipo, b.a)
	if c.size() == 2:
		b.erro = construir(l, b.b, c[1], c[0])
		return b.erro == ""
	if construir(l, {"pos": c[2] + Vector3(0, c[0], 0), "q": ""}, c[1], c[0]):
		return false
	for outro: bool in [false, true]:
		var erro := construir(l, b.b, outro, c[0])
		if erro == "":
			return true
		b.erro = "sem caminho" if erro.begins_with("Faltam") else erro
	_guardar(l)
	return false


## Sem caminho livre de ponta a ponta: emenda no meio de uma linha que já vai para lá, ou que já sai daqui. Primeiro direto, depois com uma parada antes.
## [parada, lado, [ponto, linha, chega], perto do fim, altura]
func _jeitos_no_meio(tipo: String, a: Dictionary, b: Dictionary) -> Array:
	var emendas := []
	var perto := []      # colado em uma quina: só se não houver outro lugar
	for o in linhas:
		if o.tipo != tipo or o.para == "":
			continue
		var chega: bool = _destino(o) == b.q
		if not chega and _origem(o) != a.q:
			continue
		for i in o.pontos.size() - 1:
			var de: Vector3 = o.pontos[i]
			var ate: Vector3 = o.pontos[i + 1]
			if absf(de.y - ate.y) < 0.01 and de.distance_to(ate) >= 1.5:
				var metros_ := de.distance_to(ate)
				var folga := _longe_da_quina(tipo, metros_)
				for k in int(metros_ - folga * 2.0) + 1:
					emendas.append([de + (ate - de).normalized() * (folga + k), o.id, chega])
				if folga > 0.7:
					for m: float in [0.7, metros_ - 0.7]:
						perto.append([de + (ate - de).normalized() * m, o.id, chega])
	emendas.append_array(perto)
	var l := []
	for parada: float in [0.0, 2.0, -2.0, 4.0, -4.0, 7.0, -7.0]:
		for lado: Vector3 in ([Vector3.ZERO] if parada == 0.0 else [Vector3.RIGHT, Vector3.BACK]):
			for m: Array in emendas:
				for perto_do_fim: bool in ([false] if parada == 0.0 else [false, true]):
					for h: float in ALTURAS:
						l.append([parada, lado, m, perto_do_fim, h])
	return l


func _tenta_no_meio(b: Dictionary, c: Array) -> bool:
	var parada: float = c[0]
	var m: Array = c[2]
	var h: float = c[4]
	var f: Dictionary = {"pos": m[0], "q": b.b.q, "sai": false, "em": m[1]} if m[2] else b.b
	var l := _solta(b.tipo, b.a)
	if not m[2]:
		l.pontos = [m[0]]
		l.ini = m[1]
	if parada != 0.0:
		var p: Vector3 = (f.pos if c[3] else l.pontos[0]) + c[1] * parada
		if construir(l, {"pos": _chao(p) + Vector3(0, h, 0), "q": ""}, false, h) and construir(l, {"pos": _chao(p) + Vector3(0, h, 0), "q": ""}, true, h):
			return false
	for virado: bool in [false, true]:
		if construir(l, f, virado, h) == "":
			return true
	if parada != 0.0:
		_guardar(l)
	return false


func _solta(tipo: String, a: Dictionary) -> Dictionary:
	return {"tipo": tipo, "de": a.q, "sai": true, "para": "", "pontos": [a.pos], "nos": [], "pago": 0.0, "livres": 0}
