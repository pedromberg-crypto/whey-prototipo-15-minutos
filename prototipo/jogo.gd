class_name Prototipo
extends Node3D
## Protótipo do começo: do balde à primeira ordenhadeira. O que vem depois está em etapa2.gd.
## Não usa o dinheiro, o ranking nem a partida do jogo de verdade.

const VACA := Vector3(3, 0, -16)
const UBERE := Vector3(0.0, 0.52, 0.42)      # a partir da vaca, que pode mudar de lugar
const VENDA := Vector3(15.5, 0, -43)
const FOGAO := Vector3(-6.5, 0, -44)
const CASA_PORTA := Vector3(1.5, 0.1, -42)
const ALCANCE := 3.3

const LEITE_L := 1.0          # $ por litro de leite cru
const WHEY := 50.0            # $ por pote
const LITROS_POTE := 10.0
const META_LOJA := 20.0       # $ vendidos para a venda apresentar a loja
const PRESENTE := 10.0
const CLIQUE_MIN := 0.045     # segundos: apertar os dois botões juntos não conta como alternar
const REPETIU := 0.35         # repetir o mesmo botão rende só esta parte
const RITMO_DE := 2.5         # cliques por segundo em que o ritmo começa a subir
const RITMO_ATE := 9.0        # e em que chega ao máximo
const RITMO_BONUS := 0.5      # no ritmo máximo, cada clique rende 50% a mais
const MEXER := 20.0           # cliques de colher: panela pequena
const MEXER_GRANDE := 48.0
const ANDA := 5.0
const CORRE := 9.0
const PESO := 0.84            # parte da velocidade que sobra com carga na mão
const CABE_CAIXA := 6         # potes na caixa, e também no balcão da cozinha
const VACA_LONGE := 3.4       # a que distância a vaca vai na corda
const OCIOSO := 10.0          # segundos sem mexer em nada para contar como parado no relatório
const TERRENO := 46.0         # até onde a vaca pode ir, para cada lado do centro
## Na ordem das teclas. pede: a compra que libera.
const FERRAMENTAS := [
	{"id": "balde", "nome": "Balde", "pede": ""},
	{"id": "caixa", "nome": "Caixa de whey", "pede": "panela"},
	{"id": "carrinho", "nome": "Carrinho", "pede": "carrinho"},
	{"id": "corda", "nome": "Corda", "pede": ""},
	{"id": "cesta", "nome": "Cesta de ovos", "pede": "galinheiro"}]
const AUTO_LPS := 1.0         # ordenhadeira, por vaca
const TANQUE_L := 60.0

## Na ordem em que a loja mostra. alvo: o minuto que o desenho pede.
const COMPRAS := [
	{"id": "mao", "nome": "Mão firme", "preco": 15.0, "pede": [], "diz": "Cada clique tira o dobro de leite", "alvo": 1.5},
	{"id": "balde", "nome": "Balde de 10 L", "preco": 15.0, "pede": [], "diz": "Cabe o dobro em cada viagem", "alvo": 1.5},
	{"id": "carrinho", "nome": "Carrinho com latões", "preco": 60.0, "pede": ["balde"], "diz": "Leva 30 L de uma vez. Tecla 3", "alvo": 3.25},
	{"id": "banco", "nome": "Banquinho de ordenha", "preco": 50.0, "pede": ["mao"], "diz": "Sentado, cada clique tira o dobro de novo", "alvo": 4.25},
	{"id": "panela", "nome": "Panela da cozinha", "preco": 150.0, "pede": ["carrinho"], "diz": "Faz whey: 10 L viram um pote de $ 50", "alvo": 6.25},
	{"id": "panelao", "nome": "Panela grande", "preco": 150.0, "pede": ["panela"], "diz": "Faz 3 potes de uma vez", "alvo": 7.75},
	{"id": "ordenhadeira", "nome": "Ordenhadeira", "preco": 1200.0, "pede": ["banco", "panelao"], "diz": "A vaca produz sozinha, e você ainda ordenha na mão", "alvo": 10.0},
	{"id": "galinheiro", "nome": "Galinheiro", "preco": 1200.0, "pede": ["ordenhadeira"], "diz": "Pote com ovo vale 60% a mais", "alvo": 12.5},
	{"id": "mexedor", "nome": "Mexedor", "preco": 2000.0, "pede": ["galinheiro"], "diz": "A panela mexe sozinha", "alvo": 15.5},
	{"id": "vaca2", "nome": "Segunda vaca", "preco": 2500.0, "pede": ["mexedor"], "diz": "Vem com a ordenhadeira dupla: o dobro de leite", "alvo": 18.0},
	{"id": "caminhonete", "nome": "Caminhonete", "preco": 4500.0, "pede": ["vaca2"], "diz": "Leva 24 potes e vende na cidade sem você", "alvo": 22.0},
	{"id": "galinheiro2", "nome": "Galinheiro 2", "preco": 2500.0, "pede": ["caminhonete"], "diz": "Pote com ovo vale o dobro do comum", "alvo": 24.5},
	{"id": "envasadora", "nome": "Envasadora", "preco": 5000.0, "pede": ["galinheiro2"], "diz": "Os potes vão sozinhos para a caminhonete", "alvo": 28.0}]
const PRIMEIRAS := 7          # quantas compras são da primeira etapa
const FUTURO := ["Tanque de peixes", "Lavoura", "Galpão e extratora", "Quadro de vagas", "Refinadora", "Encaixotadora"]
const INGREDIENTES := [
	["ovo", "Ovo", "Vale mais por pote. Bom quando falta caminhão"],
	["milho", "Milho", "Vira produto ou ração para a vaca render mais"],
	["soja", "Soja", "Proteína sem animal. Cadeia mais longa"],
	["amendoim", "Amendoim", "O mais rápido e barato de montar"],
	["peixe", "Peixe", "Um peixe, dois produtos: ômega-3 e colágeno"]]

var dinheiro := 0.0
var vendido := 0.0
var cargas := {"balde": 0.0, "carrinho": 0.0}      # cada um guarda o seu leite
var leite: float:                                  # o que está na ferramenta da mão
	get: return cargas.get(ferramenta, 0.0)
	set(v):
		if cargas.has(ferramenta):
			cargas[ferramenta] = v
var na_caixa: Array[Dictionary] = []      # cada pote: ovo (verdadeiro ou falso) e valor
var no_balcao: Array[Dictionary] = []     # prontos, esperando a caixa
var potes: int:
	get: return na_caixa.size()
var potes_balcao: int:
	get: return no_balcao.size()
var capim := {}               # quanto o leite de cada lugar (balde, carrinho, panela) tem de capim
var e2 := Etapa2.new()
var ferramenta := "balde"
var na_panela := 0.0
var mexido := 0.0
var tanque := 0.0
var tem := {}
var loja_aberta := false      # a venda já apresentou a loja
var tempo := 0.0
var diamantes := 0
var ingrediente := ""
var fim := false
var parado := false           # alguma tela na frente

# para o relatório
var diario: Array[Dictionary] = []
var apertadas := 0
var viagens := 0
var metros := 0.0
var potes_feitos := 0
var ocioso := 0.0             # segundos longe do jogo, com o relógio correndo
var _sem_mexer := 0.0
var renda: Array = []         # [segundo, valor] de cada venda

var jogador := CharacterBody3D.new()
var camera := Camera3D.new()
var paisagem := Paisagem.new()
var telas: TelasProto
var ceu := Ceu.new()
var alvo := ""                # vaca, venda, fogao ou nada
var robo := false
var _ultimo_botao := -1
var ritmo := 0.0              # 0 a 1: quão rápido os botões estão se alternando
var movendo := false          # a vaca está na corda, procurando lugar
var cabe_aqui := false
var _desde_clique := 9.0
var _colher := 0.0
var _curral: Node3D           # a vaca e tudo que muda de lugar com ela
var _curral_corpo: StaticBody3D
var _curral_marca: MeshInstance3D
var _volta := Transform3D()
var _giro_vaca := 0.0
var _curral_meio := Vector3.ZERO
var _curral_largo := 2.6
var _somando := 0.0           # leite ainda não mostrado no número que sobe
var _soma_t := 0.0
var _vaca: Node3D
var _anima: AnimationPlayer
var _mao: Node3D
var _balde: Node3D
var _balde_chao: Node3D
var _carrinho: Node3D
var _caixa: Node3D
var _laco: Node3D
var _fogao: Node3D
var _panela: Node3D
var _maquina: Node3D
var _jatos: Array[MeshInstance3D] = []
var _jato_t := 0.0
var _aperto := 0.0
var _potes_mao: Array[Node3D] = []
var _potes_balcao: Array[Node3D] = []
var _seta: Node3D
var _balanco := 0.0
var _fardo := 0.0


func _ready() -> void:
	Rede.relogio = func() -> float: return (8.5 + tempo / 60.0 * 0.45) * 60.0      # o dia passa devagar: o teste termina antes da noite
	Partida.jogando = false
	add_child(ceu)
	paisagem.ocupado = func() -> Array:      # a vaca na praça: o que está embaixo dela sai
		if not _curral:
			return []
		var m := _curral.to_global(_curral_meio)
		var l := _curral_largo + 1.0
		return [Rect2(m.x - l / 2.0, m.z - l / 2.0, l, l)]
	paisagem.quem = func() -> Node3D: return jogador
	add_child(paisagem)
	var piso := StaticBody3D.new()
	Malhas.colisao(piso, Vector3(400, 2, 400), Vector3(0, -1, 0))
	add_child(piso)
	for g in [1, 2, 3]:      # a do norte fica com a paisagem: a casa está no meio dela
		Formas.parede(self, Vector3(104, 44, 2) if g % 2 == 0 else Vector3(2, 44, 104), Vector3(0, 20, -51).rotated(Vector3.UP, g * PI / 2.0))
	_montar_vaca()
	Formas.venda(self, VENDA)
	var vendedor := Boneco.new()
	vendedor.position = VENDA + Vector3(0.3, 0.6, -0.55)
	add_child(vendedor)
	vendedor.cara = 2
	_fogao = Formas.fogao(self, FOGAO)
	_montar_jogador()
	_seta = Formas.grupo(self)
	Malhas.cilindro(_seta, 0.0, 0.5, Vector3.ZERO, Color("ffc93c"), Vector3.ZERO, 0.26).material_override = Malhas.material(Color("ffc93c"), 0.8)
	telas = TelasProto.new()
	telas.jogo = self
	add_child(telas)
	e2.jogo = self
	add_child(e2)
	_mostrar_carga()


func _montar_vaca() -> void:
	_curral = Formas.grupo(self, VACA)
	var r := RandomNumberGenerator.new()
	r.seed = 3
	Malhas.cilindro(_curral, 4.6, 0.03, Vector3(0.6, 0.012, 0.4), Color("93a552"))
	for i in 34:
		var a := r.randf() * TAU
		var d := r.randf_range(2.2, 4.8)
		var m := MeshInstance3D.new()
		m.mesh = Malhas.modelo("natureza/" + ["Grass", "Grass_2"][i % 2], {"Green": Color("8a9a48")})
		m.position = Vector3(0.6 + cos(a) * d, 0, 0.4 + sin(a) * d)
		m.rotation.y = r.randf() * TAU
		m.scale = Vector3.ONE * r.randf_range(0.28, 0.45)
		_curral.add_child(m)
	_vaca = Formas.grupo(_curral)
	_anima = Malhas.vaca(_vaca, "gir")
	_curral_corpo = Formas.parede(_curral, Vector3(0.7, 1.5, 2.0), Vector3(0, 0.75, -0.05))
	var e := Vector3(1.5, 0, -2.9)
	Formas.estaca(_curral, e)
	Formas.corda(_curral, e + Vector3(0.05, 0.72, 0), Vector3(0.05, 0.98, -0.78), 0.55)
	for i in 2:
		var j := Formas.vara(_curral, UBERE + Vector3(-0.05 + i * 0.1, 0, 0), UBERE + Vector3(-0.05 + i * 0.1, -0.32, 0), 0.012, Formas.LEITE)
		j.visible = false
		_jatos.append(j)
	_balde_chao = Formas.grupo(_curral, Vector3(UBERE.x, 0.02, UBERE.z))
	_balde_chao.visible = false
	_curral_marca = Malhas.cilindro(_curral, 2.1, 0.02, Vector3(0, 0.05, 0), Color.WHITE)
	_curral_marca.visible = false


func _montar_jogador() -> void:
	jogador.collision_layer = 2
	jogador.collision_mask = 1 | 16 | Praca.CAMADA      # 16: a cerca do norte e a casa
	var c := CollisionShape3D.new()
	var s := CapsuleShape3D.new()
	s.radius = 0.32
	s.height = 1.75
	c.shape = s
	c.position.y = 0.88
	jogador.add_child(c)
	camera.position.y = 1.62
	camera.fov = 75
	camera.far = 2200
	camera.near = 0.06
	jogador.add_child(camera)
	jogador.position = CASA_PORTA
	jogador.rotation.y = PI
	add_child(jogador)
	camera.make_current()
	_mao = Formas.grupo(camera, Vector3(0.42, -0.62, -0.85))
	_carrinho = Formas.carrinho(jogador)
	_carrinho.position = Vector3(0, 0, -1.65)
	_carrinho.visible = false
	_caixa = Formas.caixote(camera)
	_caixa.position = Vector3(0, -0.55, -1.1)
	_laco = Formas.laco(camera)
	_laco.position = Vector3(0.42, -0.42, -0.85)
	for i in CABE_CAIXA:
		_potes_mao.append(_dois_potes(_caixa, Vector3(-0.21 + 0.21 * (i % 3), 0.2, -0.1 + 0.21 * floorf(i / 3.0)), 0.75))
		_potes_balcao.append(_dois_potes(_fogao, Vector3(-1.66 + 0.21 * (i % 3), 1.01, 0.14 - 0.24 * floorf(i / 3.0)), 0.6))


## O pote comum e o de ovo no mesmo lugar: aparece um ou nenhum.
func _dois_potes(pai: Node3D, pos: Vector3, esc: float) -> Node3D:
	var n := Formas.grupo(pai, pos)
	n.scale = Vector3.ONE * esc
	Formas.pote(n, Vector3.ZERO).name = "comum"
	Fazenda3D.por(n, "inicio/pote_ovo").name = "com_ovo"
	n.visible = false
	return n


func _mostrar_potes(nos: Array[Node3D], quais: Array[Dictionary]) -> void:
	for i in nos.size():
		nos[i].visible = i < quais.size()
		if nos[i].visible:
			nos[i].get_node("comum").visible = not quais[i].ovo
			nos[i].get_node("com_ovo").visible = quais[i].ovo


# ------------------------------------------------------------------ regras

func cabe_em(f: String) -> float:
	return 30.0 if f == "carrinho" else 0.0 if f != "balde" else 10.0 if tem.has("balde") else 5.0


func cabe() -> float:
	return cabe_em(ferramenta)


func cheio() -> bool:
	return cabe() > 0.0 and leite >= cabe()


func tem_ferramenta(f: Dictionary) -> bool:
	return f.pede == "" or tem.has(f.pede)


## Troca o que está na mão. Cada ferramenta guarda a sua própria carga.
func pegar(id: String) -> bool:
	var f: Dictionary = FERRAMENTAS.filter(func(x: Dictionary) -> bool: return x.id == id)[0]
	if parado or id == ferramenta:
		return false
	if not tem_ferramenta(f):
		telas.avisar("%s: ainda não tem. Vem com a compra \"%s\"" % [f.nome, COMPRAS.filter(func(c: Dictionary) -> bool: return c.id == f.pede)[0].nome])
		return false
	if movendo:
		devolver_vaca()
	ferramenta = id
	ritmo = 0.0
	_ultimo_botao = -1
	_mostrar_carga()
	return true


## A roda do mouse passa para a ferramenta do lado, pulando as que faltam.
func _rodar(passo: int) -> void:
	var tenho := FERRAMENTAS.filter(tem_ferramenta).map(func(f: Dictionary) -> String: return f.id)
	pegar(tenho[posmod(tenho.find(ferramenta) + passo, tenho.size())])


## Litros de um clique alternado, fora o bônus do ritmo.
func por_aperto() -> float:
	return 0.6 if tem.has("banco") else 0.3 if tem.has("mao") else 0.15


func curral() -> Node3D:
	return _curral


func fogao() -> Node3D:
	return _fogao


## A segunda vaca aumenta o espaço que o curral ocupa.
func crescer_curral(lado: Vector3) -> void:
	Malhas.colisao(_curral_corpo, Vector3(0.7, 1.5, 2.0), lado + Vector3(0, 0.75, -0.05))
	_curral_meio = lado / 2.0
	_curral_largo = 2.6 + absf(lado.x)


## Soma leite em um lugar, misturando o capim dele com o que já tinha.
func _misturar(onde: String, tinha: float, mais: float, novo: float) -> void:
	capim[onde] = (capim.get(onde, 0.0) * tinha + novo * mais) / maxf(tinha + mais, 0.001)


func vaca_em(local := Vector3.ZERO) -> Vector3:
	return _curral.to_global(local)


func cabe_panela() -> float:
	return 30.0 if tem.has("panelao") else 10.0 if tem.has("panela") else 0.0


func carregado() -> bool:
	return leite > 0.0 or (ferramenta == "caixa" and potes > 0)


func velocidade() -> float:
	return (CORRE if correndo() else ANDA) * (PESO if carregado() or movendo else 1.0)


func correndo() -> bool:
	return quer_correr if robo else Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and Input.is_physical_key_pressed(KEY_SHIFT)


## Quanto vale este clique. Alternar rápido enche o ritmo, e o ritmo faz cada clique render mais.
func _clique(botao: int) -> float:
	if _desde_clique < CLIQUE_MIN:
		return 0.0
	var trocou := botao != _ultimo_botao
	ritmo = lerpf(ritmo, clampf(inverse_lerp(RITMO_DE, RITMO_ATE, 1.0 / _desde_clique), 0.0, 1.0) if trocou else 0.0, 0.3)
	_desde_clique = 0.0
	_ultimo_botao = botao
	apertadas += 1
	return (1.0 + RITMO_BONUS * ritmo) * (1.0 if trocou else REPETIU)


## Um clique do mouse: ordenha na vaca, mexe a colher na cozinha.
func apertar(botao: int) -> bool:
	if parado or movendo:
		return false
	match alvo:
		"vaca": return _ordenhar(botao)
		"fogao": return _colherada(botao)
	return false


func _ordenhar(botao: int) -> bool:
	if cabe() <= 0.0:
		telas.avisar("Para ordenhar, pegue o balde: tecla 1")
		return false
	if cheio():
		telas.avisar("Está cheio. É só andar: o leite vai com você")
		return false
	var forca := _clique(botao)
	if forca <= 0.0:
		return false
	var l := minf(por_aperto() * forca, cabe() - leite)
	_misturar(ferramenta, leite, l, e2.capim_em(_curral.position))
	leite += l
	if leite > cabe() - 0.001:
		leite = cabe()
	_somando += l
	_aperto = 1.0
	_jato_t = 0.12
	_jatos[botao % 2].visible = true
	_jatos[1 - botao % 2].visible = false
	_mostrar_carga()
	return true


func _colherada(botao: int) -> bool:
	if na_panela <= 0.0:
		return false
	var forca := _clique(botao)
	if forca <= 0.0:
		return false
	_colher += 0.9
	mexer(forca / cliques_da_panela())
	return true


func cliques_da_panela() -> float:
	return MEXER_GRANDE if tem.has("panelao") else MEXER


func usar() -> void:
	if parado:
		return
	match alvo:
		"venda": _na_venda()
		"fogao": _no_fogao()
		"porta": paisagem.passar_porta(jogador, Rede.nome)
		"vaca":
			if ferramenta == "corda":
				soltar_vaca()
			else:
				_na_maquina()
		"galinheiro", "caminhonete": e2.usar(alvo)


## A venda compra só o que está na mão.
func valor_na_mao() -> float:
	if ferramenta != "caixa":
		return leite * LEITE_L
	var v := 0.0
	for p in na_caixa:
		v += p.valor
	return v


func tirar_da_caixa(n: int) -> Array[Dictionary]:
	var saem: Array[Dictionary] = na_caixa.slice(0, n)
	na_caixa = na_caixa.slice(n)
	_mostrar_carga()
	return saem


## O dinheiro da caminhonete chega sem o jogador ir até a venda.
func receber(v: float, onde: Vector3) -> void:
	dinheiro += v
	vendido += v
	renda.append([tempo, v])
	telas.flutuar("+" + Dados.dinheiro(v), onde, Color("ffd84d"), 1.8)
	telas.festa_dinheiro()


func _na_venda() -> void:
	if not carregado():
		if loja_aberta:
			telas.abrir_loja()
		else:
			telas.avisar("Traga leite: a venda paga $ 1 por litro")
		return
	var v := valor_na_mao()
	dinheiro += v
	vendido += v
	viagens += 1
	renda.append([tempo, v])
	telas.flutuar("+" + Dados.dinheiro(v), VENDA + Vector3(0, 1.75, 1.0), Color("ffd84d"), 1.5)
	telas.festa_dinheiro()
	if ferramenta == "caixa":
		na_caixa.clear()
	else:
		leite = 0.0
	_mostrar_carga()
	if not loja_aberta and vendido >= META_LOJA:
		loja_aberta = true
		dinheiro += PRESENTE
		anotar("loja", "A venda apresentou a loja")
		telas.apresentar_loja()
	elif loja_aberta and proxima() and dinheiro >= proxima().preco:
		telas.avisar("Já dá para comprar: %s. Aperte E" % proxima().nome)


func _no_fogao() -> void:
	if not tem.has("panela"):
		telas.avisar("Falta uma panela. A venda tem" if loja_aberta else "O fogão está sem panela")
	elif ferramenta == "cesta":
		e2.por_ovos()
	elif ferramenta == "caixa":
		var n := mini(potes_balcao, CABE_CAIXA - potes)
		if n <= 0:
			n = 0
			telas.avisar("A caixa está cheia. Leve até a venda" if potes_balcao else "Nenhum pote pronto no balcão")
		na_caixa.append_array(no_balcao.slice(0, n))
		no_balcao = no_balcao.slice(n)
		_mostrar_carga()
	elif mexido > 0.0:
		telas.avisar("Alterne os botões do mouse para mexer")
	elif leite < LITROS_POTE:
		telas.avisar("Precisa de 10 L de leite na mão para um pote")
	elif por_na_panela() <= 0.0:
		telas.avisar("A panela está cheia: mexa" if na_panela > 0.0 else "Balcão cheio. Leve os potes na caixa: tecla 2")
	else:
		var l := por_na_panela()
		_misturar("panela", na_panela, l, capim.get(ferramenta, 0.0))
		na_panela += l
		leite -= l
		ritmo = 0.0
		_mostrar_carga()


## Litros que vão da mão para a panela: só potes inteiros, e só o que o balcão ainda aguenta.
func por_na_panela() -> float:
	var espaco := minf(cabe_panela(), (CABE_CAIXA - potes_balcao) * LITROS_POTE) - na_panela
	return maxf(0.0, floorf(minf(leite, espaco) / LITROS_POTE) * LITROS_POTE)


func _na_maquina() -> void:
	if not tem.has("ordenhadeira"):
		return
	if cabe() <= 0.0:
		telas.avisar("Pegue o balde ou o carrinho para levar o leite")
		return
	if tanque < 1.0:
		return
	var l := minf(floorf(tanque), cabe() - leite)
	tanque -= l
	_misturar(ferramenta, leite, l, e2.capim_em(_curral.position))
	leite += l
	_mostrar_carga()


## parte: quanto da mexida foi feita, de 0 a 1.
func mexer(parte: float) -> void:
	if na_panela <= 0.0:
		return
	mexido += parte
	if mexido >= 1.0:
		var n := roundi(na_panela / LITROS_POTE)
		var feitos := e2.fazer_potes(n, capim.get("panela", 0.0))
		no_balcao.append_array(e2.envasar(feitos) if tem.has("envasadora") else feitos)
		potes_feitos += n
		na_panela = 0.0
		mexido = 0.0
		ritmo = 0.0
		telas.flutuar("+%d %s de %s" % [n, "pote" if n == 1 else "potes", Dados.dinheiro(feitos[0].valor)], FOGAO + Vector3(0, 1.7, 0.6), Color("fffdf2"), 1.4)
		if potes_feitos == n:
			anotar("whey", "Primeiro whey")
			telas.anunciar("PRIMEIRO WHEY!", "O pote vale $ 50. Pegue com a caixa: tecla 2")
		_mostrar_carga()


# ------------------------------------------------------------------ mudar a vaca de lugar

## Tira a vaca do lugar. Ela anda na frente do jogador até ele escolher onde pôr. Nunca é vendida.
func soltar_vaca() -> void:
	if movendo:
		return
	movendo = true
	_volta = _curral.transform
	_giro_vaca = angle_difference(jogador.rotation.y, _curral.rotation.y)
	_curral_corpo.collision_layer = 0
	_curral_marca.visible = true
	_anima.play("Armature|Walk")
	_levar_vaca()


func por_vaca() -> bool:
	if not movendo:
		return false
	_levar_vaca()
	if not _lugar_livre():
		telas.avisar("Aqui não cabe. Procure um lugar livre")
		return false
	_parar_vaca()
	var c := e2.capim_em(_curral.position)
	telas.avisar("Pronto: a vaca agora fica aqui" + (". Com este capim, o pote vale %d%% a mais" % roundi(c * 100.0) if c > 0.005 else ""))
	return true


func devolver_vaca() -> void:
	if movendo:
		_curral.transform = _volta
		_parar_vaca()


func _parar_vaca() -> void:
	movendo = false
	_curral_corpo.collision_layer = 1
	_curral_marca.visible = false
	_anima.play("Armature|Idle")
	# se o jogador ficou dentro dela, sai para o lado
	var p := _curral.to_local(jogador.position)
	if absf(p.x) < 0.8 and absf(p.z) < 1.5:
		jogador.position = vaca_em(Vector3(1.4, 0.1, 0.6))


func _levar_vaca() -> void:
	var p := jogador.position - jogador.global_basis.z * VACA_LONGE
	_curral.position = Vector3(p.x, 0, p.z)
	_curral.rotation.y = jogador.rotation.y + _giro_vaca


## Dentro da cerca, sem encostar em nada e sem tapar a frente da venda e do fogão.
func _lugar_livre() -> bool:
	var p := _curral.position
	if absf(p.x) > TERRENO or absf(p.z) > TERRENO:
		return false
	var meio := _curral.to_global(_curral_meio)
	for q: Vector3 in [VENDA + Vector3(0, 0, 2.4), FOGAO + Vector3(-0.3, 0, 1.9)] + e2.frentes():
		if Vector2(meio.x - q.x, meio.z - q.z).length() < 2.3 + _curral_largo / 2.0:
			return false
	return vago(_curral.global_transform.translated_local(_curral_meio), Vector3(_curral_largo, 1.4, 3.4))


## Uma caixa deste tamanho cabe aqui, sem encostar em construção nem na vaca parada?
func vago(onde: Transform3D, tam: Vector3) -> bool:
	var f := BoxShape3D.new()
	f.size = tam
	var c := PhysicsShapeQueryParameters3D.new()
	c.shape = f
	c.transform = Transform3D(onde.basis.orthonormalized(), onde.origin + Vector3(0, 0.9, 0))
	c.collision_mask = 1 | 16
	if movendo:
		c.exclude = [_curral_corpo.get_rid()]
	return get_world_3d().direct_space_state.intersect_shape(c, 1).is_empty()


func liberado(c: Dictionary) -> bool:
	return c.pede.all(func(p: String) -> bool: return tem.has(p))


## A primeira que falta, para a tela dizer o que buscar.
func proxima() -> Dictionary:
	for c: Dictionary in COMPRAS:
		if not tem.has(c.id) and liberado(c):
			return c
	return {}


func comprar(id: String) -> bool:
	var c: Dictionary = COMPRAS.filter(func(x: Dictionary) -> bool: return x.id == id)[0]
	if not loja_aberta or tem.has(id) or not liberado(c) or dinheiro < c.preco:
		return false
	dinheiro -= c.preco
	tem[id] = true
	anotar(id, c.nome)
	match id:
		"mao": telas.anunciar("MÃO FIRME", "Cada clique agora tira o dobro")
		"balde": telas.anunciar("BALDE DE 10 L", "O dobro em cada viagem")
		"carrinho": telas.anunciar("CARRINHO", "30 L de uma vez. Aperte 3 para pegar")
		"banco":
			Formas.banquinho(_curral, UBERE * Vector3(1, 0, 1) + Vector3(0.85, 0, 0.25))
			telas.anunciar("BANQUINHO", "Sentado, cada clique tira o dobro de novo")
		"panela", "panelao":
			if _panela:
				_panela.queue_free()
			_panela = Formas.panela(_fogao, id == "panelao")
			telas.anunciar("PANELA NOVA" if id == "panela" else "PANELA GRANDE", "Leve o leite até a cozinha. A caixa de whey é a tecla 2" if id == "panela" else "3 potes de uma vez")
		"ordenhadeira":
			_ligar_maquina()
			e2.comprar(id)
		_: e2.comprar(id)
	_mostrar_carga()
	relatorio()
	return true


func _ligar_maquina() -> void:
	_maquina = Formas.ordenhadeira(_curral, Vector3(1.7, 0, 0.9))
	_maquina.scale = Vector3.ONE * 0.01
	create_tween().tween_property(_maquina, "scale", Vector3.ONE, 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	diamantes = 5
	telas.escolha()


## A ordenhadeira dupla entra no lugar da primeira, com a segunda vaca.
func trocar_maquina() -> void:
	_maquina.queue_free()
	_maquina = Fazenda3D.por(_curral, "fabrica/ordenhadeira_2", Vector3(1.7, 0, 0.9))
	(_maquina.get_node("mangueira_2") as Node3D).visible = false      # a da segunda vaca é mais comprida


func escolher(id: String) -> void:
	ingrediente = id
	diamantes -= 5
	anotar("ingrediente", id)
	relatorio()


## A primeira carga que enche e vende sozinha fecha o teste. Dá para continuar jogando.
func terminar() -> void:
	fim = true
	relatorio()
	telas.final()


func anotar(id: String, nome: String) -> void:
	diario.append({"id": id, "nome": nome, "t": tempo})


# ------------------------------------------------------------------ passo

func _physics_process(dt: float) -> void:
	if not parado:
		if not fim:
			tempo += dt
			if not robo:
				_contar_parado(dt)
		_mirar()
		if tem.has("ordenhadeira"):
			tanque = minf(TANQUE_L, tanque + AUTO_LPS * (Etapa2.VACAS_2 if tem.has("vaca2") else 1.0) * dt)
		e2.passo(dt)
		if movendo:
			cabe_aqui = _lugar_livre()
		_desde_clique += dt
		if _desde_clique > 0.4:
			ritmo = move_toward(ritmo, 0.0, dt * 1.5)


## O relógio não para, mas o relatório separa quem saiu de perto do computador.
func _contar_parado(dt: float) -> void:
	if Vector2(jogador.velocity.x, jogador.velocity.z).length() > 0.1:
		_sem_mexer = 0.0
	var antes := _sem_mexer
	_sem_mexer += dt
	if _sem_mexer >= OCIOSO:
		ocioso += dt if antes >= OCIOSO else _sem_mexer


var quer_andar := Vector2.ZERO      # o robô de teste usa isto no lugar do teclado
var quer_correr := false


func _tecla(a: Key, b: Key) -> bool:
	return Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b)


var sensibilidade := 1.0
var _giros := 0
var _vigia_t := 0.0
var _vigia: Array[String] = []


## O mouse chega aqui antes de qualquer tela, para nada na frente segurar o olhar.
func _input(e: InputEvent) -> void:
	_sem_mexer = 0.0
	if e is InputEventMouseMotion:
		_giros += 1
		if not parado and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			jogador.rotate_y(-e.relative.x * 0.0022 * sensibilidade)
			camera.rotation.x = clampf(camera.rotation.x - e.relative.y * 0.0022 * sensibilidade, -1.5, 1.5)
	elif e is InputEventMouseButton and e.pressed and not parado and not robo and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED      # o mouse tinha se soltado: um clique prende de novo
		get_viewport().set_input_as_handled()


func _notification(o: int) -> void:
	if o == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and not robo and not parado:
		telas.pausa()


## Anota a cada 2 segundos o estado do mouse, para descobrir um travamento que só acontece com quem joga.
func _vigiar(dt: float) -> void:
	_vigia_t += dt
	if robo or _vigia_t < 2.0:
		return
	_vigia_t = 0.0
	_vigia.append("%s foco %s modo %d parado %s giros %d olha %d fps %d em %s" % [relogio(tempo), get_window().has_focus(), Input.mouse_mode, parado, _giros, roundi(rad_to_deg(jogador.rotation.y)), Engine.get_frames_per_second(), jogador.position.snappedf(0.1)])
	_giros = 0
	var f := FileAccess.open("user://mouse.txt", FileAccess.WRITE)
	if f:
		f.store_string("\n".join(_vigia))


func _andar(dt: float) -> void:
	var i := quer_andar
	if not robo and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		i.x = float(_tecla(KEY_D, KEY_RIGHT)) - float(_tecla(KEY_A, KEY_LEFT))
		i.y = float(_tecla(KEY_S, KEY_DOWN)) - float(_tecla(KEY_W, KEY_UP))
	var d := (jogador.global_basis * Vector3(i.x, 0, i.y)).normalized() * velocidade()
	jogador.velocity.x = move_toward(jogador.velocity.x, d.x, 50.0 * dt)
	jogador.velocity.z = move_toward(jogador.velocity.z, d.z, 50.0 * dt)
	jogador.velocity.y = jogador.velocity.y - 18.0 * dt if not jogador.is_on_floor() else 0.0
	if jogador.is_on_floor() and not robo and Input.is_physical_key_pressed(KEY_SPACE) and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		jogador.velocity.y = 6.0
	var antes := jogador.position
	jogador.move_and_slide()
	metros += Vector2(jogador.position.x - antes.x, jogador.position.z - antes.z).length()


## O que está perto e na frente do jogador.
func _mirar() -> void:
	alvo = ""
	if movendo:
		return
	if paisagem.dentro:
		alvo = "porta" if paisagem.na_porta(jogador) else ""
		return
	var melhor := 0.35
	var frente := -camera.global_basis.z
	for o: Array in [["vaca", vaca_em(Vector3(0, 0.7, 0.2))], ["venda", VENDA + Vector3(0, 1.1, 0.6)], ["fogao", FOGAO + Vector3(-0.3, 0.9, 0)]] + e2.alvos():
		var p: Vector3 = o[1]
		var v := p - camera.global_position
		if Vector2(v.x, v.z).length() > (ALCANCE + 1.0 if o[0] in ["venda", "galinheiro", "caminhonete"] else ALCANCE):
			continue
		var reto := frente.dot(v.normalized())
		if reto > melhor:
			melhor = reto
			alvo = o[0]
	if alvo == "" and paisagem.na_porta(jogador):
		alvo = "porta"


func _process(dt: float) -> void:
	if not parado:
		if movendo:
			_levar_vaca()
			_curral_marca.material_override = Malhas.material(Color(0.25, 0.8, 0.3, 0.55) if cabe_aqui else Color(0.9, 0.2, 0.15, 0.55), 0.0, true)
		_andar(dt)      # a cada imagem, e não 60 vezes por segundo: em tela de 120 Hz o passo tremia
	_vigiar(dt)
	ceu.atualizar(Partida.hora())
	_jato_t -= dt
	if _jato_t <= 0.0:
		for j in _jatos:
			j.visible = false
	_soma_t -= dt
	if _somando >= 0.05 and _soma_t <= 0.0:      # clique rápido: um número a cada quarto de segundo, e não um por clique
		telas.flutuar("+" + litros(_somando), vaca_em(UBERE + Vector3(0, 0.75, 0)), Color("fffdf2"), 1.0 + ritmo * 0.5)
		_somando = 0.0
		_soma_t = 0.25
	_aperto = move_toward(_aperto, 0.0, dt * 4.0)
	_vaca.scale = Vector3(1.0 + _aperto * 0.012, 1.0 - _aperto * 0.02, 1.0)
	# na ordenha o balde vai para o chão, debaixo da vaca
	_balde_chao.visible = alvo == "vaca" and cabe() > 0.0
	_mao.visible = ferramenta == "balde" and not _balde_chao.visible
	_caixa.visible = ferramenta == "caixa"
	_laco.visible = ferramenta == "corda"
	_carrinho.visible = ferramenta == "carrinho"
	var andando := Vector2(jogador.velocity.x, jogador.velocity.z).length()
	_balanco += andando * dt * 1.6
	_mao.position.y = -0.62 + sin(_balanco) * 0.018 * minf(andando, 1.0)
	_mao.rotation.z = sin(_balanco * 0.5) * 0.05
	_caixa.position.y = -0.55 + sin(_balanco) * 0.012 * minf(andando, 1.0)
	camera.fov = lerpf(camera.fov, 82.0 if andando > ANDA + 0.5 else 75.0, minf(1.0, dt * 8.0))
	if _carrinho.visible:
		_carrinho.get_node("roda").rotation.x -= andando * dt / 0.23
		_carrinho.position.z = lerpf(_carrinho.position.z, -1.65 if alvo == "" or andando > 1.0 else -0.95, dt * 6.0)
		_carrinho.position.x = lerpf(_carrinho.position.x, 0.0 if alvo == "" or andando > 1.0 else 0.85, dt * 6.0)
	if _panela:
		(_panela.get_node("leite") as Node3D).visible = na_panela > 0.0
		_fogao.get_node("fogo").visible = na_panela > 0.0
		var colher: Node3D = _panela.get_node("colher")
		colher.visible = not tem.has("mexedor")
		colher.rotation.y = lerpf(colher.rotation.y, _colher, minf(1.0, dt * 14.0))
	if _maquina:
		_maquina.get_node("roda").rotation.z -= dt * 9.0 * float(tanque < TANQUE_L)
	var ir := destino()
	_seta.visible = ir != Vector3.ZERO and not parado and not movendo
	_seta.scale = Vector3.ONE * clampf(camera.global_position.distance_to(ir) / 7.0, 1.0, 5.0)
	_seta.position = ir + Vector3(0, sin(Time.get_ticks_msec() * 0.004) * 0.12, 0)


## Para onde ir agora: a seta amarela só ajuda até a primeira venda e no primeiro whey.
func destino() -> Vector3:
	var na_venda := VENDA + Vector3(0, 4.7, 1.1)
	if vendido < 5.0:
		return na_venda if cargas.balde >= cabe_em("balde") else vaca_em(Vector3(0, 2.2, 0))
	if tem.has("panela") and potes_feitos == 0 and maxf(cargas.balde, cargas.carrinho) + na_panela >= LITROS_POTE:
		return FOGAO + Vector3(0, 3.4, 0.4)
	return Vector3.ZERO


func _mostrar_carga() -> void:
	var qual := 1.25 if tem.has("balde") else 0.85
	if not _balde or not is_equal_approx(_fardo, qual):
		_fardo = qual
		for pai: Node3D in [_mao, _balde_chao]:
			for f in pai.get_children():
				f.free()
		_balde = Formas.balde(_mao, qual)
		Formas.balde(_balde_chao, qual)
	Formas.encher(_balde, cargas.balde / cabe_em("balde"))
	Formas.encher(_balde_chao.get_child(0), fmod(leite, 10.0) / 10.0 if ferramenta == "carrinho" else cargas.balde / cabe_em("balde"))
	for i in 3:
		(_carrinho.get_node("tampa_%d" % i) as MeshInstance3D).material_override = Malhas.material(Formas.LEITE if cargas.carrinho >= (i + 1) * 10.0 - 0.01 else Formas.ESCURO)
	_mostrar_potes(_potes_mao, na_caixa)
	_mostrar_potes(_potes_balcao, no_balcao)


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		if e.physical_keycode == KEY_ESCAPE:
			telas.esc()
			return
		if parado or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			return
		if e.physical_keycode >= KEY_1 and e.physical_keycode < KEY_1 + FERRAMENTAS.size():
			pegar(FERRAMENTAS[e.physical_keycode - KEY_1].id)
		elif e.physical_keycode == KEY_R and movendo:
			_giro_vaca += PI / 4.0
		elif e.physical_keycode == KEY_E and movendo:
			por_vaca()
		elif e.physical_keycode == KEY_E:
			usar()
		elif e.physical_keycode == KEY_B:
			if alvo == "venda" and loja_aberta:
				telas.abrir_loja()
			else:
				telas.avisar("A loja fica na venda" if loja_aberta else "A venda ainda não abriu a loja para você")
	if parado or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	if e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_rodar(1)
		elif e.button_index == MOUSE_BUTTON_WHEEL_UP:
			_rodar(-1)
		elif movendo and e.button_index == MOUSE_BUTTON_LEFT:
			por_vaca()
		elif movendo and e.button_index == MOUSE_BUTTON_RIGHT:
			devolver_vaca()
		elif e.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
			apertar(e.button_index)


# ------------------------------------------------------------------ contas

static func litros(l: float) -> String:
	return ("%.1f L" % l).replace(".", ",") if l != floorf(l) else "%d L" % int(l)


static func relogio(s: float) -> String:
	return "%02d:%02d" % [int(s) / 60, int(s) % 60]


## Quanto entrou por minuto nos últimos 2 minutos.
func por_minuto() -> float:
	var desde := maxf(0.0, tempo - 120.0)
	var soma := 0.0
	for r: Array in renda:
		if r[0] >= desde:
			soma += r[1]
	return soma / maxf(30.0, tempo - desde) * 60.0


func relatorio() -> String:
	var t := "PROTOTIPO DOS 15 MINUTOS\n%s\n\n" % Time.get_datetime_string_from_system(false, true)
	for d in diario:
		var a: Array = COMPRAS.filter(func(c: Dictionary) -> bool: return c.id == d.id)
		t += "%s  %s%s\n" % [relogio(d.t), d.nome, "   (alvo %s)" % relogio(a[0].alvo * 60.0) if a else ""]
	t += "\nTempo: %s\nParado: %s\nJogando: %s\nVendido: %s\nCliques: %d\nViagens: %d\nAndou: %d m\nPotes: %d\nCom ovo: %d\nEntregas: %d\nVaca em: %d, %d (capim +%d%%)\n" % [relogio(tempo), relogio(ocioso), relogio(tempo - ocioso), Dados.dinheiro(vendido), apertadas, viagens, metros, potes_feitos, e2.ovos_usados, e2.entregas, roundi(vaca_em().x), roundi(vaca_em().z), roundi(e2.capim_em(vaca_em()) * 100.0)]
	if not robo:
		DirAccess.make_dir_recursive_absolute("user://testes")
		if not has_meta("arquivo"):
			set_meta("arquivo", "user://testes/teste_%s.txt" % Time.get_datetime_string_from_system().replace(":", "-"))
		var f := FileAccess.open(get_meta("arquivo"), FileAccess.WRITE)
		if f:
			f.store_string(t)
	return t
