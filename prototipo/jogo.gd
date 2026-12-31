class_name Prototipo
extends Node3D
## Protótipo do começo: do balde à primeira ordenhadeira. O que vem depois está em etapa2.gd.
## Não usa o dinheiro, o ranking nem a partida do jogo de verdade.

const VACA := Vector3(3, 0, -16)
const UBERE := Vector3(0.0, 0.52, 0.42)      # a partir da vaca, que pode mudar de lugar
const VENDA := Vector3(11.6, 0, -42.4)
const FOGAO := Vector3(-6.5, 0, -43.4)
const PATIO := Rect2(-9, -41.4, 31, 3.0)      # o caminho de terra da vila, na frente da casa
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
const CABE_CAIXA := 6         # potes no balcão da cozinha. A melhoria dobra
const CONTA_US := 9000       # quanto de cada imagem a conta das linhas pode usar, em milionésimos de segundo
const SEGURAR_S := 0.6        # segurar a tecla T para melhorar uma máquina: ninguém gasta sem querer
const GALINHEIRO_LONGE := 5.2
const VACA_LONGE := 3.4       # a que distância a vaca vai na corda
const OCIOSO := 10.0          # segundos sem mexer em nada para contar como parado no relatório
const TERRENO := 46.0         # até onde a vaca pode ir, para cada lado do centro
## Na ordem das teclas. pede: a compra que libera.
const FERRAMENTAS := [
	{"id": "mao_livre", "nome": "Mão livre", "pede": ""},
	{"id": "leite", "nome": "Leite", "pede": ""},
	{"id": "potes", "nome": "Potes", "pede": "panela"},
	{"id": "ovos", "nome": "Ovos", "pede": "galinheiro"},
	{"id": "corda", "nome": "Corda", "pede": ""},
	{"id": "cano", "nome": "Cano", "pede": "receptor"},
	{"id": "esteira", "nome": "Esteira", "pede": "deposito"},
	{"id": "martelo", "nome": "Martelo", "pede": "ordenhadeira"}]
## O que se leva na mão, do menor para o maior. Só a evolução mais alta aparece. Cada uma: [nome, quanto leva, ícone, compra].
const FAMILIAS := {
	"leite": {"nome": "Leite", "un": "L", "v": [["Balde de 5 L", 5, "balde", ""], ["Balde de 10 L", 10, "balde", "balde"], ["Carrinho com latões", 30, "carrinho", "carrinho"], ["Pipa de 60 L", 60, "leite_60", "carrinho2"]]},
	"potes": {"nome": "Potes", "un": "potes", "v": [["Caixa de 6", 6, "potes_1", ""], ["Caixa de 12", 12, "potes_2", "caixa2"], ["Caixa alta de 24", 24, "potes_3", "caixa3"], ["Carrinho de 48", 48, "potes_4", "caixa4"]]},
	"ovos": {"nome": "Ovos", "un": "ovos", "v": [["Cartela de 6", 6, "ovos_1", ""], ["Cartela com alça de 12", 12, "ovos_2", "cesta2"], ["Armário de 24", 24, "ovos_3", "cesta3"], ["Estante de 48", 48, "ovos_4", "cesta4"]]}}
## O que se compra e depois se põe no lugar, com o martelo. O resto já nasce onde é usado.
const CONSTRUIR := ["galinheiro", "envasadora", "receptor", "deposito", "curral", "misturador", "curral2", "granja", "misturador3", "lavoura", "lavoura2", "silo", "moinho", "extratora", "conteiner"]
const AUTO_LPS := 2.0         # ordenhadeira, por vaca
const TANQUE_L := 60.0

## Na ordem em que a tela sugere. alvo: o minuto que o desenho pede.
## opcional: dá para comprar, mas a tela não sugere e os robôs não compram.
## onde: "itens" é a aba do que se leva na mão. "fogao" e "galinheiro" se compram na própria máquina. Sem isso, é a aba Novidades.
const COMPRAS := [
	{"id": "mao", "onde": "itens", "nome": "Mão firme", "preco": 15.0, "pede": [], "diz": "Cada clique tira o dobro de leite", "alvo": 1.5},
	{"id": "balde", "onde": "itens", "nome": "Balde de 10 L", "preco": 15.0, "pede": [], "diz": "Cabe o dobro em cada viagem", "alvo": 1.5},
	{"id": "carrinho", "onde": "itens", "nome": "Carrinho com latões", "preco": 60.0, "pede": ["balde"], "diz": "Leva 30 L de uma vez", "alvo": 3.25},
	{"id": "banco", "onde": "itens", "nome": "Banquinho de ordenha", "preco": 50.0, "pede": ["mao"], "diz": "Sentado, cada clique tira o dobro de novo", "alvo": 4.25},
	{"id": "panela", "nome": "Panela da cozinha", "preco": 150.0, "pede": ["carrinho"], "diz": "Faz whey: 10 L viram um pote de $ 50", "alvo": 6.25},
	{"id": "panelao", "onde": "fogao", "nome": "Panela grande", "preco": 150.0, "pede": ["panela"], "diz": "Faz 3 potes de uma vez", "alvo": 7.75},
	{"id": "ordenhadeira", "nome": "Ordenhadeira", "preco": 1200.0, "pede": ["banco", "panelao"], "diz": "A vaca produz sozinha, e você ainda ordenha na mão", "alvo": 10.0},
	{"id": "galinheiro", "nome": "Galinheiro", "preco": 1200.0, "pede": ["ordenhadeira"], "diz": "Pote com ovo vale 60% a mais", "alvo": 12.0},
	{"id": "mexedor", "onde": "fogao", "nome": "Mexedor", "preco": 2000.0, "pede": ["galinheiro"], "diz": "A panela mexe sozinha", "alvo": 14.5},
	{"id": "misturador2", "onde": "fogao", "nome": "Misturador nível 2", "preco": 2000.0, "pede": ["mexedor"], "diz": "Faz 6 potes de uma vez", "alvo": 16.5},
	{"id": "carrinho2", "onde": "itens", "nome": "Pipa de 60 L", "preco": 800.0, "pede": ["misturador2"], "diz": "Uma panela cheia em cada viagem", "alvo": 17.0},
	{"id": "cesta2", "onde": "itens", "nome": "Cartela de 12 ovos", "preco": 500.0, "pede": ["misturador2"], "diz": "Ovos para duas panelas", "alvo": 17.5},
	{"id": "caixa2", "onde": "itens", "nome": "Caixa de 12 potes", "preco": 500.0, "pede": ["misturador2"], "diz": "O dobro de whey em cada venda", "alvo": 18.0},
	{"id": "caixa3", "onde": "itens", "nome": "Caixa de 24 potes", "preco": 2500.0, "pede": ["caixa2"], "diz": "Leva 24 potes de uma vez", "alvo": 0.0, "opcional": true},
	{"id": "caixa4", "onde": "itens", "nome": "Carrinho de 48 potes", "preco": 8000.0, "pede": ["caixa3"], "diz": "Leva 48 potes de uma vez", "alvo": 0.0, "opcional": true},
	{"id": "cesta3", "onde": "itens", "nome": "Armário de 24 ovos", "preco": 2000.0, "pede": ["cesta2"], "diz": "Leva 24 ovos de uma vez", "alvo": 0.0, "opcional": true},
	{"id": "cesta4", "onde": "itens", "nome": "Estante de 48 ovos", "preco": 6000.0, "pede": ["cesta3"], "diz": "Leva 48 ovos de uma vez", "alvo": 0.0, "opcional": true},
	{"id": "vaca2", "nome": "Segunda vaca", "preco": 2000.0, "pede": ["misturador2"], "diz": "Vem com a ordenhadeira dupla: o dobro de leite", "alvo": 19.5},
	{"id": "galinheiro2", "onde": "galinheiro", "nome": "Galinheiro nível 2", "preco": 2000.0, "pede": ["vaca2"], "diz": "O dobro de ovos, e o pote com ovo vale o dobro", "alvo": 20.5},
	{"id": "caminhonete", "nome": "Caminhonete", "preco": 3000.0, "pede": ["vaca2"], "diz": "Leva 24 potes e vende na cidade sem você", "alvo": 22.0},
	{"id": "envasadora", "nome": "Envasadora", "preco": 4000.0, "pede": ["caminhonete", "galinheiro2"], "diz": "Os potes vão sozinhos para a caminhonete", "alvo": 23.5},
	{"id": "receptor", "nome": "Receptor de leite", "preco": 1500.0, "pede": ["envasadora"], "diz": "Guarda 240 L. Com canos, o leite vai sozinho até o misturador", "alvo": 25.5},
	{"id": "deposito", "nome": "Depósito de ovos", "preco": 1500.0, "pede": ["envasadora"], "diz": "Guarda 48 ovos. Com esteiras, eles vão sozinhos até o misturador", "alvo": 27.0},
	{"id": "curral", "nome": "Curral", "preco": 2000.0, "pede": ["fabrica"], "diz": "Vem com uma vaca e cabem 10. As da ordenhadeira também", "alvo": 30.5},
	{"id": "galinheiro3", "onde": "galinheiro", "nome": "Galinheiro nível 3", "preco": 3500.0, "pede": ["fabrica"], "diz": "40 ovos por minuto", "alvo": 34.0},
	{"id": "motor", "onde": "caminhonete", "nome": "Motor novo", "preco": 600.0, "pede": ["fabrica"], "diz": "A viagem fica bem mais curta", "alvo": 31.0},
	{"id": "cliente", "onde": "caminhonete", "nome": "Cliente fixo", "preco": 1200.0, "pede": ["motor"], "diz": "Descarrega e volta na hora", "alvo": 32.0},
	{"id": "caminhonete2", "onde": "caminhonete", "nome": "Caminhonete reforçada", "preco": 3500.0, "pede": ["cliente"], "diz": "48 potes por viagem", "alvo": 35.5},
	{"id": "misturador", "nome": "Segundo misturador", "preco": 6000.0, "pede": ["fabrica"], "diz": "Mais 45 potes por minuto. Ligue leite, ovos e a envasadora", "alvo": 37.0},
	{"id": "galinheiro4", "onde": "galinheiro", "nome": "Galinheiro nível 4", "preco": 5500.0, "pede": ["galinheiro3"], "diz": "63 ovos por minuto", "alvo": 38.5},
	{"id": "curral2", "depois": true, "nome": "Segundo curral", "preco": 6000.0, "pede": ["curral"], "diz": "Mais 10 lugares, e o preço da vaca recomeça do menor", "alvo": 42.0},
	{"id": "granja", "depois": true, "nome": "Segundo galinheiro", "preco": 9000.0, "pede": ["fabrica"], "diz": "Mais 63 ovos por minuto, direto na esteira", "alvo": 43.0},
	{"id": "misturador3", "depois": true, "nome": "Terceiro misturador", "preco": 12000.0, "pede": ["misturador"], "diz": "Mais 45 potes por minuto", "alvo": 45.0},
	{"id": "caminhonete3", "depois": true, "onde": "caminhonete", "nome": "Carroceria alta", "preco": 10000.0, "pede": ["caminhonete2"], "diz": "96 potes por viagem", "alvo": 46.0},
	{"id": "lavoura", "etapa": 4, "nome": "Lavoura de milho", "preco": 8000.0, "pede": ["cento"], "diz": "12 sacas por minuto", "alvo": 47.0},
	{"id": "silo", "etapa": 4, "nome": "Silo", "preco": 5000.0, "pede": ["lavoura"], "diz": "Guarda 60 sacas e divide entre ração e hipercalórico", "alvo": 48.0},
	{"id": "moinho", "etapa": 4, "nome": "Moinho de ração", "preco": 8000.0, "pede": ["silo"], "diz": "Vacas e galinhas dão 50% mais leite e ovos", "alvo": 50.0},
	{"id": "extratora", "etapa": 4, "nome": "Extratora", "preco": 15000.0, "pede": ["silo"], "diz": "Cada saca vira um hipercalórico de $ 300", "alvo": 50.0},
	{"id": "lavoura2", "etapa": 4, "nome": "Segunda lavoura", "preco": 15000.0, "pede": ["silo"], "diz": "O dobro de milho", "alvo": 52.0},
	{"id": "irrigacao", "etapa": 4, "onde": "lavoura", "nome": "Irrigação", "preco": 12000.0, "pede": ["silo"], "diz": "Metade a mais de milho em todas as lavouras", "alvo": 53.0},
	{"id": "turbo", "etapa": 4, "onde": "misturador", "nome": "Motor forte nos misturadores", "preco": 12000.0, "pede": ["cento"], "diz": "Cada misturador novo faz 75 potes por minuto", "alvo": 52.0},
	{"id": "conteiner", "etapa": 5, "nome": "Contêiner", "preco": 80000.0, "pede": ["porto"], "diz": "Leva encomendas grandes, com prazo, que pagam até o dobro", "alvo": 59.0},
	{"id": "prensa2", "etapa": 5, "onde": "extratora", "nome": "Extratora dupla", "preco": 90000.0, "pede": ["porto", "extratora"], "diz": "Até 40 hipercalóricos por minuto, se tiver milho", "alvo": 64.0},
	{"id": "doca2", "etapa": 5, "onde": "conteiner", "nome": "Segundo contêiner", "preco": 150000.0, "pede": ["conteiner"], "diz": "Duas encomendas ao mesmo tempo", "alvo": 67.0}]
const SEGUNDO_CAMINHO := 3.0      # moinho ou extratora: o que ficar para depois custa tantas vezes mais
const ALVO_60 := 38.5         # o minuto em que o desenho pede 60 potes por minuto
## De onde dá para começar, para não repetir o que já está validado. Os números são os de uma partida de verdade que chegou ali.
const PARTIDAS := {
	"ordenhadeira": {"nome": "Da ordenhadeira", "tempo": 312.0, "vendido": 1650.0, "potes": 30},
	"envasadora": {"nome": "Da venda automática", "tempo": 1340.0, "vendido": 20000.0, "potes": 250},
	"fabrica": {"nome": "Da fábrica sozinha", "ate": "deposito", "tempo": 1785.0, "vendido": 30000.0, "potes": 380, "dinheiro": 2400.0},
	"cento": {"nome": "Dos 120 por minuto", "ate": "caminhonete3", "tempo": 2474.0, "vendido": 118000.0, "potes": 1200, "dinheiro": 9000.0},
	"exporta": {"nome": "Dos $ 21.000 por minuto", "ate": "turbo", "tempo": 3455.0, "vendido": 427000.0, "potes": 4100, "dinheiro": 120000.0}}      # quem joga desde antes chega aqui com uma carga recém-vendida
const VACA_PRONTA := Vector3(8, 0, -33)      # perto da venda, onde ela costuma estar nessa altura
const PRIMEIRAS := 7          # quantas compras são da primeira etapa
const FUTURO := ["Tanque de peixes", "Galpão", "Quadro de vagas", "Refinadora", "Encaixotadora"]
const INGREDIENTES := [
	["ovo", "Ovo", "Vale mais por pote. Bom quando falta caminhão"],
	["milho", "Milho", "Vira produto ou ração para a vaca render mais"],
	["soja", "Soja", "Proteína sem animal. Cadeia mais longa"],
	["amendoim", "Amendoim", "O mais rápido e barato de montar"],
	["peixe", "Peixe", "Um peixe, dois produtos: ômega-3 e colágeno"]]

var dinheiro := 0.0
var vendido := 0.0
var cargas := {"leite": 0.0}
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
var capim := {}               # quanto o leite de cada lugar (o da mão, panela, receptor) tem de capim
var e2 := Etapa2.new()
var linhas := Linhas.new()
var milho := Milho.new()
var exporta := Exporta.new()
var planta := Maquinas.new()
var lampadas := Lampadas.new()
var _lampadas_t := 0.0
var livre := false            # a fazenda completa: o dinheiro não acaba
var _ligar_depois := []       # ligações do ponto de partida que não couberam na hora
var _ligar_em := 0
var pega_ja := ""             # a ferramenta que vai para a mão assim que a tela fechar
var ferramenta := "leite"
var na_panela := 0.0
var mexido := 0.0
var tanque := 0.0
var tem := {}
var loja_aberta := false      # a venda já apresentou a loja
var tempo := 0.0
var diamantes := 0
var ingrediente := ""
var fim := false
var partiu := ""             # vazio: do começo
var preparando := false      # comprando em silêncio o que vem antes do ponto de partida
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
var ceu := CeuMelhorado.new()
var alvo := ""                # vaca, venda, fogao ou nada
var robo := false
var cego := false             # o robô sem janela: ninguém vê, e o que é só desenho roda uma vez a cada CEGO_PULA imagens
const CEGO_PULA := 30
var _ultimo_botao := -1
var ritmo := 0.0              # 0 a 1: quão rápido os botões estão se alternando
var movendo := false          # a vaca ou o galinheiro está sendo levado, procurando lugar
var levando := "vaca"
var segurando := 0.0          # 0 a SEGURAR_S: quanto a tecla de melhorar já foi segurada
var cabe_aqui := false
var guardados: Array[String] = []      # comprado, esperando o jogador escolher o lugar
var direto := false           # os testes põem a compra no lugar de sempre, sem o martelo
var pondo := ""               # a compra que está na mão, ainda sem lugar
var esquadro := Esquadro.new()
var _fantasma: Node3D
var _martelo: Node3D
var _batida := 0.0
var _desde_clique := 9.0
var _colher := 0.0
var _curral: Node3D           # a vaca e tudo que muda de lugar com ela
var _curral_corpo: StaticBody3D
var _volta := Transform3D()
var _giro := 0.0             # para onde a peça na mão olha, em relação ao mundo
var _curral_meio := Vector3.ZERO
var _curral_largo := 2.6
var sem_vaca := false         # as da ordenhadeira foram morar no curral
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
var _ovos_mao: Array[Node3D] = []
var _estante: Node3D         # os ovos na mão
var _onde_caixa := Vector3.ZERO
var _potes_balcao: Array[Node3D] = []
var _seta: Node3D
var _balanco := 0.0
var _fardo := 0.0
var _lugares_mao := {}
var _mudanca := {}            # o que linhas.refazer disse deste lugar
var _conta_em := -1          # a imagem em que a conta andou pela última vez
var _quer_por := false        # mandou soltar com a conta ainda andando
var _mudanca_de := ""


## A hora em que o dia começa. Para testar outra, `-- hora=17`.
static func _hora_inicial() -> float:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("hora="):
			return a.get_slice("=", 1).to_float()
	return 8.5


func _ready() -> void:
	cego = robo and DisplayServer.get_name() == "headless"
	var inicio := _hora_inicial()
	Rede.relogio = func() -> float: return (inicio + tempo / 60.0 * 0.45) * 60.0      # o dia passa devagar: o teste termina antes da noite
	Partida.jogando = false
	add_child(ceu)
	paisagem.ocupado = func() -> Array:      # a vaca na praça: o que está embaixo dela sai
		if not _curral:
			return []
		if sem_vaca:
			return e2.no_chao() + linhas.no_chao()
		var m := _curral.to_global(_curral_meio)
		var l := _curral_largo + 1.0
		return [Rect2(m.x - l / 2.0, m.z - l / 2.0, l, l)] + e2.no_chao() + linhas.no_chao()
	paisagem.construido = func() -> Array:      # o tamanho exato de cada uma, sem a folga do "ocupado"
		return [Paisagem.no_gramado(Rect2(VENDA.x - 2.6, VENDA.z - 2.0, 5.2, 3.4)), Paisagem.no_gramado(Rect2(FOGAO.x - 1.8, FOGAO.z - 1.15, 3.5, 2.3))] + _caminhos() + _pisado() + e2.construido() + linhas.construido()
	paisagem.quem = func() -> Node3D: return jogador
	add_child(paisagem)
	if cego:
		paisagem.gramado.set_process(false)
	var piso := StaticBody3D.new()
	Malhas.colisao(piso, Vector3(400, 2, 400), Vector3(0, -1, 0))
	add_child(piso)
	for g in [1, 2, 3]:      # a do norte fica com a paisagem: a casa está no meio dela
		Formas.parede(self, Vector3(104, 44, 2) if g % 2 == 0 else Vector3(2, 44, 104), Vector3(0, 20, -51).rotated(Vector3.UP, g * PI / 2.0))
	_montar_vaca()
	Som.fonte(_vaca, "vaca")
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
	linhas.jogo = self
	milho.jogo = self
	add_child(milho)
	exporta.jogo = self
	add_child(exporta)
	planta.jogo = self
	lampadas.jogo = self
	add_child(planta)
	add_child(linhas)
	_mostrar_carga()


## O pátio da vila e o caminho até a porta da casa, seja qual for o tamanho dela.
func _caminhos() -> Array:
	var casa := Paisagem.casa_em(paisagem.patente)
	var x: float = casa.position.x - Paisagem.CASAS[paisagem.patente].position.x + Interior.PORTA[paisagem.patente]
	return [Paisagem.no_gramado(PATIO), Paisagem.no_gramado(Rect2(x - 1.2, casa.end.y, 2.4, PATIO.position.y - casa.end.y))]


## Onde as vacas pisam. Vazio até o curral ficar pronto.
func _pisado() -> Array:
	if not _curral or sem_vaca:
		return []
	var m := _curral.to_global(_curral_meio)
	return [[Transform2D(-_curral.global_rotation.y, Vector2(m.x, m.z)), Vector2(_curral_largo - 0.8, 2.4)]]


func _montar_vaca() -> void:
	_curral = Formas.grupo(self, VACA)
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
	_laco = Formas.laco(camera)
	_laco.position = Vector3(0.42, -0.42, -0.85)
	_martelo = Fazenda3D.por(camera, "inicio/martelo", Vector3(0.36, -0.36, -0.78), false)
	_martelo.rotation_degrees = Vector3(-14, 16, -12)
	add_child(esquadro)
	_montar_familia("potes")
	_montar_familia("ovos")
	for i in CABE_CAIXA * 2:      # os 6 de cima aparecem com a melhoria
		var fila := float(i / 3 % 2)
		var alto := float(i / 6)
		_potes_balcao.append(_dois_potes(_fogao, Vector3(-1.66 + 0.21 * (i % 3), 1.01 + 0.25 * alto, 0.14 - 0.24 * fila), 0.6))


## O modelo da evolução mais alta de potes ou de ovos, com o lugar de cada um. Quem tem roda vai no chão, na frente do jogador.
func _montar_familia(id: String) -> void:
	if not _lugares_mao:
		_lugares_mao = JSON.parse_string(FileAccess.get_file_as_string("res://modelos/fazenda/inicio/lugares_mao.json"))
	var modelo: String = "%s_%d" % [id, nivel_de(id) + 1]
	var l: Dictionary = _lugares_mao[modelo]
	var velho: Node3D = _caixa if id == "potes" else _estante
	if velho:
		velho.queue_free()
	var n := Fazenda3D.por(jogador if l.preso == "chao" else camera, "inicio/" + modelo, Vector3(l.onde[0], l.onde[1], l.onde[2]))
	n.rotation_degrees = Vector3(l.giro[0], l.giro[1], l.giro[2])
	n.visible = false
	var nos: Array[Node3D] = []
	for i in l.lugares.size():
		var p := Vector3(l.lugares[i][0], l.lugares[i][1], l.lugares[i][2])
		if id == "potes":
			nos.append(_dois_potes(n, p, l.escala))
		else:
			var o := Fazenda3D.por(n, "inicio/ovo_caipira" if i % 5 in [1, 3] else "inicio/ovo_em_pe", p)
			o.scale = Vector3.ONE * float(l.escala)
			nos.append(o)
	if id == "potes":
		_caixa = n
		_onde_caixa = n.position
		_potes_mao = nos
	else:
		_estante = n
		_ovos_mao = nos


## Os três potes no mesmo lugar: aparece um ou nenhum.
func _dois_potes(pai: Node3D, pos: Vector3, esc: float) -> Node3D:
	var n := Formas.grupo(pai, pos)
	n.scale = Vector3.ONE * esc
	for q: String in ["whey", "ovo", "hiper"]:
		Formas.pote(n, Vector3.ZERO, q).name = q
	n.visible = false
	return n


func _mostrar_potes(nos: Array[Node3D], quais: Array[Dictionary]) -> void:
	for i in nos.size():
		nos[i].visible = i < quais.size()
		if nos[i].visible:
			for q: Node3D in nos[i].get_children():
				q.visible = q.name == Linhas.qual_pote(quais[i])


# ------------------------------------------------------------------ regras

func cabe_em(f: String) -> float:
	return float(FAMILIAS.leite.v[nivel_de("leite")][1]) if f == "leite" else 0.0


## Qual evolução desta família o jogador tem, de 0 a 3.
func nivel_de(familia: String) -> int:
	var n := 0
	for i in FAMILIAS[familia].v.size():
		if tem.has(FAMILIAS[familia].v[i][3]):
			n = i
	return n


## O nome do que está nesta tecla, com a evolução de agora.
func nome_de(f: String) -> String:
	if FAMILIAS.has(f):
		return FAMILIAS[f].v[nivel_de(f)][0]
	return FERRAMENTAS.filter(func(x: Dictionary) -> bool: return x.id == f)[0].nome


func cabe_caixa() -> int:
	return FAMILIAS.potes.v[nivel_de("potes")][1]


func cabe_balcao() -> int:
	return CABE_CAIXA * (2 if tem.has("misturador2") else 1)


func cabe_tanque() -> float:
	return TANQUE_L * (2.0 if tem.has("vaca2") else 1.0)


func cabe() -> float:
	return cabe_em(ferramenta)


func cheio() -> bool:
	return cabe() > 0.0 and leite >= cabe()


func tem_ferramenta(f: Dictionary) -> bool:
	return f.pede == "" or tem.has(f.pede) or livre


## Troca o que está na mão. Cada ferramenta guarda a sua própria carga.
func pegar(id: String) -> bool:
	var f: Dictionary = FERRAMENTAS.filter(func(x: Dictionary) -> bool: return x.id == id)[0]
	if not parado:
		telas.mostrar_nomes()
	if parado or id == ferramenta:
		return false
	if not tem_ferramenta(f):
		telas.avisar("%s: ainda não tem. Vem com a compra \"%s\"" % [f.nome, COMPRAS.filter(func(c: Dictionary) -> bool: return c.id == f.pede)[0].nome])
		return false
	if movendo:
		devolver_vaca()
	linhas.largar()
	ferramenta = id
	Som.tela("trocar")
	pega_ja = ""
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


func linhas_rende() -> float:
	return milho.rende("galinheiro")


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
	return 60.0 if tem.has("misturador2") else 30.0 if tem.has("panelao") else 10.0 if tem.has("panela") else 0.0


func carregado() -> bool:
	return leite > 0.0 or (ferramenta == "potes" and potes > 0)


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
		"vaca", "curral", "curral2": return _ordenhar(botao)
		"fogao": return _colherada(botao)
	return false


func _ordenhar(botao: int) -> bool:
	if cabe() <= 0.0:
		telas.avisar("Para ordenhar, pegue o leite: tecla 2")
		return false
	if cheio():
		telas.avisar("Está cheio. É só andar: o leite vai com você")
		return false
	var forca := _clique(botao)
	if forca <= 0.0:
		return false
	var l := minf(por_aperto() * forca, cabe() - leite)
	_misturar(ferramenta, leite, l, e2.capim_em(_ordenha_em()))
	leite += l
	if leite > cabe() - 0.001:
		leite = cabe()
	_somando += l
	_aperto = 1.0
	Som.aqui("jato", vaca_em(UBERE))
	_jato_t = 0.12
	_jatos[botao % 2].visible = true
	_jatos[1 - botao % 2].visible = false
	_mostrar_carga()
	return true


## O pé da vaca que está sendo ordenhada: a da ordenhadeira ou uma do curral.
func _ordenha_em() -> Vector3:
	return linhas.pecas[alvo].position if linhas.pecas.has(alvo) else _curral.position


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
		"quadro": telas.equipe()
		"fogao": _no_fogao()
		"porta": paisagem.passar_porta(jogador, Rede.nome)
		"vaca":
			if ferramenta in ["corda", "martelo"]:
				soltar("vaca")
			else:
				_na_maquina()
		"galinheiro":
			if ferramenta in ["corda", "martelo"]:
				soltar("galinheiro")
			else:
				e2.usar(alvo)
		"palete":
			if ferramenta in ["corda", "martelo"]:
				soltar("envasadora")
			else:
				e2.usar(alvo)
		"caminhonete": e2.usar(alvo)
		"": pass
		_:
			if ferramenta in ["corda", "martelo"]:
				soltar(alvo)
			else:
				linhas.usar(alvo)


## A venda compra só o que está na mão.
func valor_na_mao() -> float:
	if ferramenta != "potes":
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
	Som.aqui("moeda", onde)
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
	Som.aqui("moeda", VENDA + Vector3(0, 1.1, 0.6))
	if ferramenta == "potes":
		na_caixa.clear()
	else:
		leite = 0.0
	_mostrar_carga()
	if not loja_aberta and vendido >= META_LOJA:
		loja_aberta = true
		dinheiro += PRESENTE
		anotar("loja", "A venda apresentou a loja")
		telas.apresentar_loja()
	elif loja_aberta and not livre and proxima() and dinheiro >= preco(proxima()):
		telas.avisar("Já dá para melhorar: %s, %s" % [proxima().nome, lugar_de(proxima())] if lugar_de(proxima()) else "Já dá para comprar: %s. Aperte E" % proxima().nome)


## E na cozinha: com a caixa na mão, pega os potes. Senão, põe o leite e os ovos que você trouxe, estejam onde estiverem.
func _no_fogao() -> void:
	if not tem.has("panela"):
		telas.avisar("Falta uma panela. A venda tem" if loja_aberta else "O fogão está sem panela")
	elif ferramenta == "potes" and _pegar_potes():
		pass
	elif not por_na_mistura(true, true) and not _pegar_potes():
		if na_panela > 0.0:
			telas.avisar("O misturador está trabalhando" if tem.has("mexedor") else "Alterne os botões do mouse para mexer")
		elif potes_balcao >= cabe_balcao():
			telas.avisar("Balcão e caixa cheios. Leve os potes para vender")
		else:
			telas.avisar("Precisa de 10 L de leite para cada pote")


func _pegar_potes() -> bool:
	var n := mini(potes_balcao, cabe_caixa() - potes)
	if n <= 0:
		return false
	na_caixa.append_array(no_balcao.slice(0, n))
	no_balcao = no_balcao.slice(n)
	if ferramenta != "potes":
		pegar("potes")
	Som.aqui("tirar", FOGAO + Vector3(0, 0.9, 0))
	_mostrar_carga()
	return true


## Põe na panela só o leite, só os ovos ou os dois. Com os dois, vai um ovo para cada pote de leite.
func por_na_mistura(com_leite: bool, com_ovos: bool) -> bool:
	if not tem.has("panela"):
		return false
	var l := por_na_panela() if com_leite else 0.0
	var ovos := (e2.ovos_para(na_panela + l) if com_leite else e2.ovos_que_cabem()) if com_ovos else 0
	if com_leite and com_ovos and l <= 0.0 and na_panela <= 0.0:
		ovos = e2.ovos_que_cabem()      # sem leite nenhum: os ovos esperam na panela
	if l <= 0.0 and ovos <= 0:
		return false
	if l > 0.0:
		linhas.lote_auto = false
		mexido *= na_panela / (na_panela + l)      # leite novo no meio: falta mexer a parte dele
		_misturar("panela", na_panela, l, capim.get("leite", 0.0))
		na_panela += l
		cargas.leite -= l
		na_panela = roundf(na_panela)
		Som.aqui("despejar", FOGAO + Vector3(0, 0.9, 0))
		ritmo = 0.0
	if ovos > 0:
		e2.por_ovos(ovos)
	_mostrar_carga()
	return true


## Litros que iriam agora para a panela: só potes inteiros, e só o que o balcão ainda aguenta.
func por_na_panela() -> float:
	var espaco := minf(cabe_panela(), (cabe_balcao() - potes_balcao) * LITROS_POTE) - na_panela
	return maxf(0.0, floorf((minf(cargas.leite, espaco) + 0.001) / LITROS_POTE) * LITROS_POTE)


func _na_maquina() -> void:
	if not tem.has("ordenhadeira"):
		return
	if cabe() <= 0.0:
		pegar("leite")
	if tanque < 1.0:
		return
	var l := minf(floorf(tanque), cabe() - leite)
	tanque -= l
	_misturar(ferramenta, leite, l, e2.capim_em(_curral.position))
	leite += l
	Som.aqui("despejar", vaca_em(UBERE))
	_mostrar_carga()


## parte: quanto da mexida foi feita, de 0 a 1.
func mexer(parte: float) -> void:
	if na_panela <= 0.0:
		return
	mexido += parte
	if mexido >= 1.0:
		var n := roundi(na_panela / LITROS_POTE)
		var feitos := e2.fazer_potes(n, capim.get("panela", 0.0))
		linhas.fluxo.conta("panela", "envasadora", n)
		no_balcao.append_array(e2.envasar(feitos) if tem.has("envasadora") else feitos)
		potes_feitos += n
		Som.aqui("por", FOGAO + Vector3(0, 0.9, 0))
		na_panela = 0.0
		mexido = 0.0
		ritmo = 0.0
		telas.flutuar("+%d %s" % [n, "pote" if n == 1 else "potes"] + ("" if tem.has("fabrica") else " de %s" % Dados.dinheiro(feitos[0].valor)), FOGAO + Vector3(0, 1.7, 0.6), Color("fffdf2"), 1.4)
		if potes_feitos == n:
			anotar("whey", "Primeiro whey")
			telas.anunciar("PRIMEIRO WHEY!", "O pote vale $ 50. Aperte E para pegar e leve à venda")
		_mostrar_carga()


# ------------------------------------------------------------------ mudar a vaca e o galinheiro de lugar

func soltar_vaca() -> void:
	soltar("vaca")


static func compra(id: String) -> Dictionary:
	for c: Dictionary in COMPRAS:
		if c.id == id:
			return c
	return {}


## Já foi paga: está na fazenda ou esperando lugar.
func comprado(id: String) -> bool:
	return tem.has(id) or id in guardados


## A compra que o martelo constrói agora. A tecla R passa para a próxima.
func escolhido() -> String:
	return pondo if pondo else guardados[0] if guardados else ""


func da_para_mudar(qual: String) -> bool:
	return qual in ["vaca", "galinheiro", "palete"] or linhas.pecas.has(qual)


## Tira do canto da tela o que foi comprado e põe na frente do jogador, para escolher o lugar.
func puxar() -> void:
	if movendo or guardados.is_empty():
		return
	pondo = guardados[0]
	telas.limpar()
	_fantasma = Formas.grupo(self)
	Vitrine.montar(_fantasma, pondo)
	if pondo == "envasadora":
		for c: Node3D in Fazenda3D.por(_fantasma, "fabrica/palete", Etapa2.PALETE_EM).find_children("caixa_*", "", true, false):
			c.visible = false
	movendo = true
	levando = pondo
	_giro = snappedf(jogador.rotation.y, PI / 2.0) + PI      # começa de frente para quem compra, e só muda com o R
	_levar_vaca()


func _largar_fantasma() -> void:
	_fantasma.queue_free()
	_fantasma = null
	pondo = ""
	movendo = false
	esquadro.sem_base()


func _construir() -> bool:
	var id := pondo
	var onde := _fantasma.transform
	Som.aqui("por", onde.origin)
	_largar_fantasma()
	guardados.erase(id)
	if Maquinas.e_copia(id):
		var q := planta.por(id.trim_suffix("#"), onde.origin, 1, onde.basis.get_euler().y)
		_sair_de_dentro(onde, id)
		var falta := planta.falta(q)
		telas.avisar("%s no lugar. %s" % [planta.nome(q), falta])
		if guardados.is_empty():
			pega_ja = "cano" if "cano" in falta else "esteira"
		return true
	_montar(id)
	if id == "galinheiro":
		e2.casa_das_galinhas().transform = onde
		e2.galinhas_em_casa(false)
	elif id == "envasadora":
		e2.por_envase(onde)
	else:
		linhas.pecas[id].transform = onde
	_sair_de_dentro(onde, id)
	return true


## Tira a vaca ou uma construção do lugar. Vai na frente do jogador até ele escolher onde pôr. Nunca é vendido.
func soltar(qual: String) -> void:
	if movendo:
		return
	movendo = true
	levando = qual
	_volta = _levado().transform
	_giro = snappedf(_levado().rotation.y, PI / 2.0)      # fica como está, só alinhado com o esquadro
	for c in _corpos_levados():
		c.collision_layer = 0
	_mudanca_de = ""
	linhas.esconder(qual)
	if qual == "vaca":
		_anima.play("Armature|Walk")
	_levar_vaca()


func _levado() -> Node3D:
	if pondo:
		return _fantasma
	match levando:
		"vaca": return _curral
		"galinheiro": return e2.casa_das_galinhas()
		"envasadora": return e2.envase()
	return linhas.pecas[levando]


func _corpos_levados() -> Array[StaticBody3D]:
	if pondo:
		return []
	match levando:
		"vaca": return [_curral_corpo]
		"galinheiro": return [e2.corpo_do_galinheiro(), Galinha.chao(e2.casa_das_galinhas())]
		"envasadora": return e2.corpos_do_envase()
	if Linhas.tipo_de(levando) == "doca":
		return [linhas.corpos[levando], planta.fichas[levando].carro_corpo]
	if Linhas.tipo_de(levando) == "granja":
		return [linhas.corpos[levando], Galinha.chao(linhas.pecas[levando])]
	return [linhas.corpos[levando]]


func por_vaca() -> bool:
	if not movendo:
		return false
	_levar_vaca()
	if curral_na_frente():
		_recolher_vacas(curral_na_frente())
		return true
	if not _lugar_livre():
		telas.avisar("Aqui não cabe. Procure um lugar livre")
		Som.tela("erro")
		return false
	if not pode_mudar():
		telas.avisar(_mudanca.erro if _mudanca.erro else "Faltam %s para levar as ligações junto" % Dados.dinheiro(ceilf(_mudanca.custo - dinheiro)))
		Som.tela("erro")
		return false
	_batida = 1.0
	if pondo:
		return _construir()
	var r := _mudanca
	_parar_vaca()
	Som.aqui("por", _levado().global_position)
	linhas.aplicar(r)
	var diz := "Pronto: agora fica aqui"
	if levando == "vaca":
		var c := e2.capim_em(_curral.position)
		diz = "Pronto: a vaca agora fica aqui" + (". Com este capim, o pote vale %d%% a mais" % roundi(c * 100.0) if c > 0.005 else "")
	if r.linhas:
		diz += ", com as ligações junto" + ("" if absf(r.custo) < 1.0 else ". Custou %s" % Dados.dinheiro(r.custo) if r.custo > 0.0 else ". Voltaram %s" % Dados.dinheiro(-r.custo))
	telas.avisar(diz)
	return true


## As linhas da construção na mão, como ficariam se ela fosse posta aqui. Só refaz a conta quando ela sai do lugar.
## aos_poucos: só um pedaço da conta por imagem. As linhas aparecem conforme ficam prontas, e o jogo não trava.
func mudanca(aos_poucos := false) -> Dictionary:
	var chave := str([levando, _levado().transform])
	if chave != _mudanca_de:
		_mudanca = linhas.comecar(levando, _corpos_levados())
		_mudanca_de = chave
		_quer_por = false
	if not aos_poucos or _conta_em != Engine.get_process_frames():      # um pedaço só por imagem, por mais que perguntem
		_conta_em = Engine.get_process_frames()
		linhas.avancar(_mudanca, Time.get_ticks_usec() + CONTA_US if aos_poucos else 0)
	return _mudanca


## Dá para pôr aqui, com todas as ligações e o dinheiro que tem?
func pode_mudar(aos_poucos := false) -> bool:
	if pondo:
		return true
	var r := mudanca(aos_poucos)
	return r.fim and PreviaMudar.pode(r.linhas, dinheiro)


## O jogador mandou soltar. Se a conta das linhas ainda não acabou, solta assim que ela acabar.
func _soltar_aqui() -> void:
	_quer_por = pondo == "" and cabe_aqui and not curral_na_frente() and not mudanca(true).fim
	if not _quer_por:
		por_vaca()


## A cada imagem: a prévia das linhas que vão junto com a construção.
func _prever() -> void:
	if not movendo or pondo or robo:
		return
	if not cabe_aqui or curral_na_frente():
		telas.previa.esconder()
		return
	telas.previa.mostrar(self, mudanca(true).linhas, dinheiro)
	if _quer_por and _mudanca.fim:
		_quer_por = false
		por_vaca()


func quantas_vacas() -> int:
	return 2 if tem.has("vaca2") else 1


## Levando as vacas da ordenhadeira: o curral em que elas entram se eu soltar agora.
func curral_na_frente() -> String:
	return linhas.curral_perto(_curral.to_global(_curral_meio), quantas_vacas()) if movendo and levando == "vaca" else ""


func _recolher_vacas(q: String) -> void:
	_parar_vaca()
	sem_vaca = true
	_curral.visible = false
	_curral_corpo.collision_layer = 0
	_curral.position = Vector3(0, -60, 0)
	linhas.recolher(q, quantas_vacas(), tanque)
	tanque = 0.0


func devolver_vaca() -> void:
	if pondo:
		_largar_fantasma()
	elif movendo:
		_levado().transform = _volta
		_parar_vaca()


func _parar_vaca() -> void:
	movendo = false
	telas.previa.esconder()
	linhas.devolver()
	esquadro.sem_base()
	for c in _corpos_levados():
		c.collision_layer = Galinha.CAMADA if c.name == "barrado" else 1
	if levando == "envasadora":
		e2.por_envase(_levado().transform)
	if levando != "vaca":
		if levando == "galinheiro":
			e2.galinhas_em_casa()
		_sair_de_dentro(_levado().transform, levando)
		return
	_anima.play("Armature|Idle")
	# se o jogador ficou dentro dela, sai para o lado
	var p := _curral.to_local(jogador.position)
	if absf(p.x) < 0.8 and absf(p.z) < 1.5:
		jogador.position = vaca_em(Vector3(1.4, 0.1, 0.6))


## Quem ficou dentro da construção sai para a frente dela.
func _sair_de_dentro(t: Transform3D, qual: String) -> void:
	var o := _ocupa(qual)
	var p: Vector3 = t.affine_inverse() * jogador.position - o[0]
	var meio: Vector2 = o[1] / 2.0 + Vector2(0.2, 0.2)
	if absf(p.x) < meio.x and absf(p.z) < meio.y:
		jogador.position = t * (o[0] + Vector3(0.35, 0.1, -meio.y - 0.6))


## O chão de cada coisa: [meio, a partir do nó, e tamanho].
func _ocupa(qual: String) -> Array:
	match qual:
		"vaca": return [_curral_meio, Vector2(_curral_largo, 3.4)]
		"galinheiro": return [Vector3.ZERO, Vector2(4.2, 4.0)]
		"envasadora": return [Vector3(0, 0, -1.1), Vector2(2.2, 4.4)]
	if Linhas.tipo_de(qual) == "doca":      # com a vaga do caminhão
		return [Vector3(0, 0, -4.0), Vector2(2.6, 10.4)]
	return [Vector3.ZERO, Vector2.ONE * Linhas.tam(qual)]


## Onde a mira toca o chão, preso ao esquadro. O giro é do mundo: virar a câmera não vira a peça.
func _levar_vaca() -> void:
	var perto: float = {"vaca": VACA_LONGE, "galinheiro": GALINHEIRO_LONGE, "envasadora": 4.6, "curral": 7.0, "curral2": 7.0, "conteiner": 7.0, "lavoura": 6.6, "lavoura2": 6.6, "granja": 5.6, "curral#": 9.0, "granja#": 5.6, "lavoura#": 6.6}.get(Linhas.tipo_de(levando) + "#" if "#" in levando else levando, 3.6)
	var frente := -jogador.global_basis.z
	var longe := perto if robo else clampf((linhas.mira() - jogador.position).dot(frente), perto, perto + 6.0)
	var p := Esquadro.encaixar(jogador.position + frente * longe)
	_levado().position = Vector3(p.x, 0, p.z)
	_levado().rotation = Vector3(0, _giro, 0)
	if levando == "envasadora" and not pondo:
		e2.por_envase(_levado().transform)


## Dentro da cerca, sem encostar em nada e sem tapar a frente da venda e do fogão.
func _lugar_livre() -> bool:
	var p := _levado().position
	if absf(p.x) > TERRENO or absf(p.z) > TERRENO:
		return false
	var o := _ocupa(levando)
	var t := _levado().global_transform.translated_local(o[0])
	var meio := t.origin
	var largo: float = _curral_largo if levando == "vaca" else 3.4 if levando == "envasadora" else o[1].x
	if linhas.tapa(meio, largo, levando):
		return false
	for q: Vector3 in [VENDA + Vector3(0, 0, 2.4), FOGAO + Vector3(-0.3, 0, 1.9)] + e2.frentes(levando != "galinheiro"):
		if Vector2(meio.x - q.x, meio.z - q.z).length() < 2.3 + largo / 2.0:
			return false
	if Linhas.tipo_de(levando) in ["galinheiro", "granja"] and not linhas.cerca_cabe(_levado().global_transform, levando):
		return false
	var folga := 1.0 if linhas.pecas.has(levando) or pondo and pondo not in ["galinheiro", "envasadora"] else 0.0
	return vago(t, Vector3(o[1].x, 1.4, o[1].y + folga))


## Uma caixa deste tamanho cabe aqui, sem encostar em construção nem na vaca parada?
func vago(onde: Transform3D, tam: Vector3) -> bool:
	var f := BoxShape3D.new()
	f.size = tam
	var c := PhysicsShapeQueryParameters3D.new()
	c.shape = f
	c.transform = Transform3D(onde.basis.orthonormalized(), onde.origin + Vector3(0, 0.9, 0))
	c.collision_mask = 1 | 16 | Galinha.CAMADA
	return get_world_3d().direct_space_state.intersect_shape(c, 1).is_empty()


## O preço de agora. O segundo caminho do milho custa mais: a primeira escolha pesa.
func preco(c: Dictionary) -> float:
	if livre:
		return 0.0
	if c.id == "moinho" and comprado("extratora") or c.id == "extratora" and comprado("moinho"):
		return c.preco * SEGUNDO_CAMINHO
	return c.preco


func liberado(c: Dictionary) -> bool:
	return livre and c.get("onde", "") == "itens" or c.pede.all(func(p: String) -> bool: return tem.has(p))


## A primeira que falta, para a tela dizer o que buscar.
func proxima() -> Dictionary:
	if tem.has("fabrica"):      # a partir daqui quem manda é o gargalo
		return linhas.sugestao()
	for c: Dictionary in COMPRAS:
		if not comprado(c.id) and liberado(c) and not c.has("opcional"):
			return c
	return {}


## Onde se compra: vazio é na venda.
static func lugar_de(c: Dictionary) -> String:
	return {"fogao": "na cozinha", "galinheiro": "no galinheiro", "caminhonete": "na caminhonete", "curral": "no curral", "curral2": "no segundo curral", "misturador": "em um misturador novo", "lavoura": "na lavoura", "extratora": "na extratora", "conteiner": "no contêiner"}.get(c.get("onde", ""), "")


## A próxima melhoria da máquina que está na frente do jogador.
func melhoria_aqui() -> Dictionary:
	if not loja_aberta or movendo or alvo == "":
		return {}
	if Maquinas.e_copia(alvo):
		return planta.melhoria(alvo)
	if linhas.vacas.has(alvo):
		return linhas.mais_uma(alvo)
	for c: Dictionary in COMPRAS:
		if c.get("onde", "") == Linhas.tipo_de(alvo) and not tem.has(c.id) and liberado(c):
			return c
	return {}


## Na fazenda completa: mais uma deste tipo, guardada até o martelo pôr no lugar. Quantas quiser.
func guardar_maquina(tipo: String) -> void:
	guardados.append(tipo + "#")
	pega_ja = "martelo"
	Som.tela("comprar")


## O nome e a foto do que está guardado: uma compra da partida normal, ou uma máquina da fazenda completa.
static func nome_guardado(id: String) -> String:
	return Maquinas.TIPOS[id.trim_suffix("#")].nome if Maquinas.e_copia(id) else compra(id).nome


static func foto_guardado(id: String) -> String:
	if not Maquinas.e_copia(id):
		return id
	return LojaProto.arquivo("pecas/caminhao_1" if id == "doca#" else Maquinas.modelo(id.trim_suffix("#"), 1))


## A tecla T precisa ficar apertada um instante.
func _segurar(dt: float) -> void:
	var c := melhoria_aqui()
	var aperta := not robo and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and Input.is_physical_key_pressed(KEY_T)
	if segurando < 0.0 and aperta:      # já comprou: solte a tecla antes da próxima
		return
	if not aperta or c.is_empty() or dinheiro < preco(c):
		segurando = 0.0
		return
	segurando += dt
	if segurando >= SEGURAR_S:
		comprar(c.id)
		segurando = -1.0


func comprar(id: String) -> bool:
	if id == "nivel":
		planta.mudar_nivel(alvo, planta.fichas[alvo].nivel + 1)
		return true
	if id == "mais_vaca":
		return linhas.comprar_vaca(alvo if linhas.vacas.has(alvo) else "curral")
	var c: Dictionary = COMPRAS.filter(func(x: Dictionary) -> bool: return x.id == id)[0]
	if not loja_aberta or comprado(id) or not liberado(c) or dinheiro < preco(c):
		return false
	dinheiro -= preco(c)
	if not preparando:
		Som.tela("conquista" if id == "ordenhadeira" else "comprar")
	anotar(id, c.nome)
	if id in CONSTRUIR and not (robo or preparando or direto):
		guardados.append(id)
		pega_ja = "martelo"
		telas.anunciar(c.nome, "O martelo já está na mão: escolha o lugar")
	else:
		_montar(id)
	relatorio()
	return true


## A compra passa a valer: aparece na fazenda.
func _montar(id: String) -> void:
	tem[id] = true
	match id:
		"mao": telas.anunciar("MÃO FIRME", "Cada clique agora tira o dobro")
		"balde": telas.anunciar("BALDE DE 10 L", "O dobro em cada viagem")
		"carrinho": telas.anunciar("CARRINHO", "30 L de uma vez, no lugar do balde")
		"banco":
			Formas.banquinho(_curral, UBERE * Vector3(1, 0, 1) + Vector3(0.85, 0, 0.25))
			telas.anunciar("BANQUINHO", "Sentado, cada clique tira o dobro de novo")
		"panela", "panelao":
			if _panela:
				_panela.queue_free()
			_panela = Formas.panela(_fogao, id == "panelao")
			telas.anunciar("PANELA NOVA" if id == "panela" else "PANELA GRANDE", "Leve o leite até a cozinha e aperte E" if id == "panela" else "3 potes de uma vez")
		"ordenhadeira":
			_ligar_maquina()
			e2.comprar(id)
		"carrinho2":
			_carrinho.queue_free()
			_carrinho = Fazenda3D.por(jogador, "inicio/leite_60", Vector3(0, 0, -1.6))
			_carrinho.visible = false
			telas.anunciar("CARRINHO DE 60 L", "Uma panela cheia em cada viagem")
		"cesta2", "cesta3", "cesta4", "caixa2", "caixa3", "caixa4":
			var familia := "potes" if id.begins_with("caixa") else "ovos"
			_montar_familia(familia)
			telas.anunciar(nome_de(familia), compra(id).diz)
		"misturador2":
			_panela.scale = Vector3.ONE * 1.22
			e2.comprar(id)
		"receptor", "deposito", "curral", "misturador", "curral2", "granja", "misturador3", "lavoura", "lavoura2", "silo", "moinho", "extratora", "conteiner": linhas.comprar(id)
		"prensa2": telas.anunciar("EXTRATORA DUPLA", "Agora o milho acaba antes: escolha bem no silo")
		"doca2":
			Fazenda3D.por(linhas.pecas.conteiner, "fabrica/conteiner", Vector3(0, 2.62, 0)).get_node("carga").visible = false
			telas.anunciar("SEGUNDO CONTÊINER", "Agora cabem duas encomendas ao mesmo tempo")
		"irrigacao": telas.anunciar("IRRIGAÇÃO", "Cada lavoura agora dá 18 sacas por minuto")
		"turbo": telas.anunciar("MOTOR FORTE", "Cada misturador novo faz 75 potes por minuto")
		_: e2.comprar(id)
	_mostrar_carga()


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


## Deixa a fazenda como ela estaria logo depois desta compra.
func partir_de(id: String) -> void:
	preparando = true
	partiu = id
	loja_aberta = true
	tempo = PARTIDAS[id].tempo
	_curral.position = VACA_PRONTA
	var fabrica := id in ["fabrica", "cento", "exporta"]
	if id in ["cento", "exporta"]:
		tem["fabrica"] = true
	if id == "exporta":
		tem["cento"] = true
	for c: Dictionary in COMPRAS:
		dinheiro = preco(c)
		if not c.has("opcional"):
			comprar(c.id)
		if c.id == PARTIDAS[id].get("ate", id):
			break
	if fabrica:
		dinheiro = 99999.0
		for par: Array in Linhas.BASE:
			linhas.ligar("cano" if par in Linhas.LIGA.cano else "esteira", par[0], par[1])
		linhas.metros = 0
		linhas.leite = 120.0
		linhas.ovos = 24
		e2.envasar(e2.potes_de(12, 12, 0.0, true))
		linhas.feitos.clear()
		e2.ovos_usados = 0
		tem["fabrica"] = true
	if id in ["cento", "exporta"]:
		dinheiro = 999999.0
		for i in 8:
			linhas.comprar_vaca("curral")
		var falta := linhas.faltam()
		var antes := falta.filter(func(par: Array) -> bool: return par == ["deposito", "misturador3"])      # a mais apertada vai primeiro, com o terreno livre
		for par: Array in antes + falta.filter(func(par: Array) -> bool: return par not in antes) + (Milho.CRIACAO.slice(1).map(func(q: String) -> Array: return ["moinho", q]) if id == "exporta" else []):
			var erro := linhas.ligar("cano" if par in Linhas.LIGA.cano else "esteira", par[0], par[1])
			if erro:      # o que acabou de sair do lugar ainda ocupa o chão neste instante: tenta de novo logo depois
				_ligar_depois.append(par)
		linhas.metros = 0
		linhas.leite = 200.0
		linhas.ovos = 40
		linhas.dobrou = true
		tem["cento"] = true
		fim = true
		if id == "exporta":
			milho.graos = 8.0
			milho.pronto = true
			tem["porto"] = true
	ingrediente = "ovo"
	diamantes = 0
	dinheiro = PARTIDAS[id].get("dinheiro", 0.0)
	vendido = PARTIDAS[id].vendido
	potes_feitos = PARTIDAS[id].potes
	if e2.caminhao != "":
		e2.entregas = 1
	diario.clear()
	preparando = false
	linhas._desenhar_todas()
	_mostrar_carga()


## A fazenda completa, para ver os números ao vivo. Parte da ordenhadeira, que deixa a casa, a cozinha e a venda prontas.
func partir_completa() -> void:
	partir_de("ordenhadeira")
	livre = true
	dinheiro = 1e9
	paisagem.praca.position.y = -300.0
	paisagem.praca.visible = false      # as linhas ocupam o meio do terreno
	tem["receptor"] = true      # libera o cano e a esteira
	tem["deposito"] = true
	for tipo: String in Maquinas.TIPOS:      # o chão das que ainda estão na mão
		Linhas.largo[tipo + "#"] = Maquinas.largura(tipo, 1)
	preparando = true
	await Completa.montar(self)
	preparando = false
	linhas.redesenhar()
	pegar("corda")
	jogador.position = Vector3(-4.4, 0.1, -27)
	jogador.rotation.y = PI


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
		tempo += dt
		if not robo:
			_contar_parado(dt)
		if pega_ja and not movendo and ferramenta != pega_ja:
			pegar(pega_ja)
		pega_ja = ""
		_mirar()
		_segurar(dt)
		if tem.has("ordenhadeira") and not sem_vaca:
			tanque = minf(cabe_tanque(), tanque + AUTO_LPS * (Etapa2.VACAS_2 if tem.has("vaca2") else 1.0) * dt)
		if _ligar_depois:
			_ligar_em += 1
			if _ligar_em == 4:
				_ligar_o_resto()
		exporta.passo(dt)      # separa os potes da encomenda antes da caminhonete
		e2.passo(dt)
		linhas.passo(dt)
		planta.passo(dt)
		_lampadas_t += dt
		if _lampadas_t >= 0.5 and not planta.ligada:
			lampadas.passo(_lampadas_t)
			_lampadas_t = 0.0
		if livre:
			dinheiro = 1e9
		if movendo:
			cabe_aqui = curral_na_frente() != "" or _lugar_livre()
		_desde_clique += dt
		if _desde_clique > 0.4:
			ritmo = move_toward(ritmo, 0.0, dt * 1.5)


func _ligar_o_resto() -> void:
	var tinha := dinheiro
	var andou := linhas.metros
	dinheiro = 999999.0
	for par: Array in _ligar_depois:
		var erro := linhas.ligar("cano" if par in Linhas.LIGA.cano else "esteira", par[0], par[1])
		if erro:
			push_warning("partida %s: %s %s" % [partiu, par, erro])
	dinheiro = tinha
	linhas.metros = andou
	_ligar_depois.clear()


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
			var mexeu: Vector2 = e.relative * get_window().content_scale_factor      # o tamanho da tela não muda a velocidade do mouse
			jogador.rotate_y(-mexeu.x * 0.0022 * sensibilidade)
			camera.rotation.x = clampf(camera.rotation.x - mexeu.y * 0.0022 * sensibilidade, -1.5, 1.5)
	elif e is InputEventMouseButton and e.pressed and not parado and not robo and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED      # o mouse tinha se soltado: um clique prende de novo
		get_viewport().set_input_as_handled()


## Clicar fora da janela não pausa: só o Esc. O mouse se solta, e um clique no jogo prende de novo.
func _notification(o: int) -> void:
	if o == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and not robo and not direto and not parado:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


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
	if not paisagem.dentro:
		Som.passos(jogador, dt)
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
	for o: Array in [["vaca", vaca_em(Vector3(0, 0.7, 0.2))], ["venda", VENDA + Vector3(0, 1.1, 0.6)], ["fogao", FOGAO + Vector3(-0.3, 0.9, 0)]] + e2.alvos() + linhas.alvos():
		var p: Vector3 = o[1]
		var v := p - camera.global_position
		if Vector2(v.x, v.z).length() > (ALCANCE + 1.0 if o[0] in ["venda", "galinheiro", "caminhonete", "palete", "quadro"] or linhas.pecas.has(o[0]) else ALCANCE):
			continue
		var reto := frente.dot(v.normalized())
		if reto > melhor:
			melhor = reto
			alvo = o[0]
	if alvo == "" and paisagem.na_porta(jogador):
		alvo = "porta"


## Esta imagem não precisa ser desenhada? Só para o robô sem janela: as regras não passam por aqui.
func pula() -> bool:
	return cego and Engine.get_process_frames() % CEGO_PULA != 0


func _process(dt: float) -> void:
	if not parado:
		if movendo:
			_levar_vaca()
			var o := _ocupa(levando)
			var meio := _levado().global_transform * (o[0] as Vector3)
			esquadro.base(meio, o[1], _giro, cabe_aqui)
			esquadro.em(meio)
			_prever()
		elif ferramenta == "martelo" and guardados:
			esquadro.em(jogador.position + (linhas.mira() - jogador.position).limit_length(9.0))
		elif linhas.tipo_na_mao():
			linhas.pedir_esquadro()
		_andar(dt)      # a cada imagem, e não 60 vezes por segundo: em tela de 120 Hz o passo tremia
	_vigiar(dt)
	if not pula():
		ceu.atualizar(Partida.hora())
		Som.ambiente(Partida.hora(), paisagem.dentro)
	esquadro.noite = Ceu.escuro(Partida.hora())
	_jato_t -= dt
	if _jato_t <= 0.0:
		for j in _jatos:
			j.visible = false
	_soma_t -= dt
	if _somando >= 0.05 and _soma_t <= 0.0:      # clique rápido: um número a cada quarto de segundo, e não um por clique
		telas.flutuar("+" + litros(_somando), (_ordenha_em() + (jogador.position - _ordenha_em()).limit_length(2.6) + Vector3(0, 1.5, 0)) if linhas.pecas.has(alvo) else vaca_em(UBERE + Vector3(0, 0.75, 0)), Color("fffdf2"), 1.0 + ritmo * 0.5)
		_somando = 0.0
		_soma_t = 0.25
	_aperto = move_toward(_aperto, 0.0, dt * 4.0)
	_vaca.scale = Vector3(1.0 + _aperto * 0.012, 1.0 - _aperto * 0.02, 1.0)
	# na ordenha o balde vai para o chão, debaixo da vaca
	_balde_chao.visible = alvo == "vaca" and cabe() > 0.0
	var com_roda := nivel_de("leite") > 1
	_mao.visible = ferramenta == "leite" and not com_roda and not _balde_chao.visible
	_caixa.visible = ferramenta == "potes"
	_estante.visible = ferramenta == "ovos"
	_laco.visible = ferramenta == "corda"
	_martelo.visible = ferramenta == "martelo"
	_batida = move_toward(_batida, 0.0, dt * 3.2)
	_martelo.rotation_degrees.x = -14.0 - 62.0 * sin(_batida * PI)      # a martelada, quando a peça fica pronta
	_carrinho.visible = ferramenta == "leite" and com_roda
	var andando := Vector2(jogador.velocity.x, jogador.velocity.z).length()
	_balanco += andando * dt * 1.6
	_mao.position.y = -0.62 + sin(_balanco) * 0.018 * minf(andando, 1.0)
	_mao.rotation.z = sin(_balanco * 0.5) * 0.05
	if _caixa.get_parent() == camera:
		_caixa.position.y = _onde_caixa.y + sin(_balanco) * 0.012 * minf(andando, 1.0)
	elif _caixa.visible:
		_caixa.get_node("roda").rotation.x -= andando * dt / 0.23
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
		_maquina.get_node("roda").rotation.z -= dt * 9.0 * float(tanque < cabe_tanque())
	var ir := destino()
	_seta.visible = ir != Vector3.ZERO and not parado and not movendo
	_seta.scale = Vector3.ONE * clampf(camera.global_position.distance_to(ir) / 7.0, 1.0, 5.0)
	_seta.position = ir + Vector3(0, sin(Time.get_ticks_msec() * 0.004) * 0.12, 0)


## Para onde ir agora: a seta amarela só ajuda até a primeira venda e no primeiro whey.
func destino() -> Vector3:
	var na_venda := VENDA + Vector3(0, 4.7, 1.1)
	if vendido < 5.0:
		return na_venda if cargas.leite >= cabe_em("leite") else vaca_em(Vector3(0, 2.2, 0))
	if tem.has("panela") and potes_feitos == 0 and cargas.leite + na_panela >= LITROS_POTE:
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
	Formas.encher(_balde, cargas.leite / cabe_em("leite"))
	Formas.encher(_balde_chao.get_child(0), fmod(leite, 10.0) / 10.0 if nivel_de("leite") > 1 else cargas.leite / cabe_em("leite"))
	for i in 3:
		(_carrinho.get_node("tampa_%d" % i) as MeshInstance3D).material_override = Malhas.material(Formas.LEITE if cargas.leite >= (i + 1) * cabe_em("leite") / 3.0 - 0.01 else Formas.ESCURO)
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
			_giro = wrapf(_giro + PI / 2.0, -PI, PI)
		elif e.physical_keycode == KEY_R and ferramenta == "martelo":
			for i in guardados.count(guardados[0]) if guardados else 0:      # passa por todos os iguais
				guardados.append(guardados.pop_at(guardados.find(guardados[0])))
		elif e.physical_keycode == KEY_R:
			linhas.vira = not linhas.vira
		elif e.physical_keycode == KEY_E and movendo:
			_soltar_aqui()
		elif e.physical_keycode == KEY_E:
			usar()
		elif e.physical_keycode == KEY_K and planta.ligada:
			telas.arvore()
		elif e.physical_keycode == KEY_J and planta.ligada:
			telas.equipe()
		elif e.physical_keycode == KEY_F and Linhas.tipo_de(alvo) == "lavoura" and Maquinas.e_copia(alvo) and not linhas.tipo_na_mao():
			planta.trocar_grao(alvo)
		elif e.physical_keycode == KEY_G and Maquinas.e_copia(alvo):
			planta.mudar_nivel(alvo, planta.fichas[alvo].nivel - 1)
		elif e.physical_keycode in [KEY_Q, KEY_F] and Linhas.tipo_de(alvo) == "curral" and Maquinas.e_copia(alvo) and not linhas.tipo_na_mao():
			planta.mudar_vacas(alvo, planta.fichas[alvo].vacas + (2 if e.physical_keycode == KEY_F else -2))
		elif e.physical_keycode == KEY_Q and alvo == "fogao":
			if not por_na_mistura(true, false):
				telas.avisar("Sem leite para pôr, ou a panela está cheia")
		elif e.physical_keycode == KEY_F and linhas.tipo_na_mao():
			linhas.trocar()
		elif e.physical_keycode == KEY_F and alvo == "fogao":
			if not por_na_mistura(false, true):
				telas.avisar("Sem ovos para pôr, ou já tem um para cada pote")
		elif e.physical_keycode == KEY_B:
			if alvo == "venda" and loja_aberta:
				telas.abrir_loja()
			else:
				telas.avisar("A loja fica na venda" if loja_aberta else "A venda ainda não abriu a loja para você")
	if parado or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	if e is InputEventMouseButton and not e.pressed and e.button_index == MOUSE_BUTTON_LEFT and linhas.tipo_na_mao():
		linhas.soltou()
	if e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if not linhas.rodar(-1):
				_rodar(1)
		elif e.button_index == MOUSE_BUTTON_WHEEL_UP:
			if not linhas.rodar(1):
				_rodar(-1)
		elif movendo and e.button_index == MOUSE_BUTTON_LEFT:
			_soltar_aqui()
		elif movendo and e.button_index == MOUSE_BUTTON_RIGHT:
			devolver_vaca()
		elif ferramenta == "martelo":
			if e.button_index == MOUSE_BUTTON_LEFT:
				puxar()
		elif linhas.tipo_na_mao() and e.button_index == MOUSE_BUTTON_LEFT:
			linhas.apertou()
		elif linhas.tipo_na_mao() and e.button_index == MOUSE_BUTTON_RIGHT:
			linhas.cancelar()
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
	if preparando:
		return ""
	var t := "PROTOTIPO DOS 15 MINUTOS\n%s\n\n" % Time.get_datetime_string_from_system(false, true)
	if partiu:
		var p: Dictionary = PARTIDAS[partiu]
		t += "Partiu %s, em %s, já com %s vendidos e %d potes\n" % [p.nome.to_lower(), relogio(p.tempo), Dados.dinheiro(p.vendido), p.potes]
	for d in diario:
		var a: Array = COMPRAS.filter(func(c: Dictionary) -> bool: return c.id == d.id)
		t += "%s  %s%s\n" % [relogio(d.t), d.nome, "   (alvo %s)" % relogio(a[0].alvo * 60.0) if a else ""]
	t += "\nTempo: %s\nParado: %s\nJogando: %s\nVendido: %s\nCliques: %d\nViagens: %d\nAndou: %d m\nPotes: %d\nCom ovo: %d\nEntregas: %d\nVaca em: %s (capim +%d%%)\nGalinheiro mudou: %d\nLigações: %d, %d m\nPotes por minuto: %s\nVale por minuto: %s\nHipercalóricos: %d. No silo: %s\nEncomendas: %d no prazo, %d com atraso\n" % [relogio(tempo), relogio(ocioso), relogio(tempo - ocioso), Dados.dinheiro(vendido), apertadas, viagens, metros, potes_feitos, e2.ovos_usados, e2.entregas, "no curral" if sem_vaca else "%d, %d" % [roundi(vaca_em().x), roundi(vaca_em().z)], 0 if sem_vaca else roundi(e2.capim_em(vaca_em()) * 100.0), e2.mudou, linhas.ligadas(), linhas.metros, ", ".join(linhas.taxas().keys().map(func(q: String) -> String: return "%s %d" % [q, roundi(linhas.taxas()[q])])), Dados.dinheiro(milho.valor()), milho.total, Milho.PRIMEIRO[milho.primeiro], exporta.no_prazo, exporta.atrasadas]
	if not robo:
		DirAccess.make_dir_recursive_absolute("user://testes")
		if not has_meta("arquivo"):
			set_meta("arquivo", "user://testes/teste_%s.txt" % Time.get_datetime_string_from_system().replace(":", "-"))
		var f := FileAccess.open(get_meta("arquivo"), FileAccess.WRITE)
		if f:
			f.store_string(t)
	return t
