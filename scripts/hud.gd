class_name Hud
extends CanvasLayer
## Tela do jogo: meta, saldo e custos, barra de ferramentas, loja, skills e menu.

const NAVY := Color("142b38")
const TEAL := Color("0b7e86")
const CLARO := Color("a9d3d3")

var mundo: Node3D
var _jogo := Control.new()
var _fat: Label
var _barra: ProgressBar
var _saldo: Label
var _dia: Label
var _crono: Label             # o cronômetro da corrida até a meta
var _crono_t: Label
var _de_quanto: Label
var _custos := {}             # nome do custo -> linha no quadro do saldo
var _chama: Control           # aviso grande: há skill para escolher
var _chama_t: Label
var _viu_skills := false      # abriu a árvore depois do último ponto
var _grade: GridContainer
var _abas := {}
var _aba := "VACAS"
var _loja_saldo: Label
var _ajuda: Control
var _dica: Label
var _perto_loja: Label        # perto da casa: a loja está aberta
var _aviso: Label
var _aberto: TelaAberto
var _avisos: Array[String] = []      # esperam a vez: um aviso novo não apaga outro que ninguém leu
var _aviso_t := 0.0
var _barra_f: Barra            # as ferramentas
var _loja: Control
var _botoes := {}
var _skills: Control
var _sk_botoes := {}
var _sk_topo: Label
var _sk_escolha := ""          # skill clicada uma vez, à espera da confirmação
var _tela: Control
var _t_titulo: Label
var _t_texto: Label
var _t_crono: Label           # nas telas paradas ele aparece andando: a corrida não para
var _t_botao: Button
var _t_nova: Button
var _t_modo: Button
var _modos: TelaModos
var acoes := {}                # numa tela dos modos, o que cada botão faz: "botao", "nova", "visitar", "modo" e "voltar" (o ESC)
var _t_dados: Button
var _ranking: TelaRanking
var _jogador: TelaJogador
var _passos: TelaPassos
var _atualize: TelaAtualizar
var _conta: TelaConta
var _entre: TelaEntrar
var _na_vitoria := false
static var longe := false      # minimizado ou atrás de outra janela. A fábrica continua
var _medalha: Medalha
var _patente: Label
var _t_medalha: Medalha
var _patentes: Control
var _cartoes_p := []
var _premio := 0              # patente nova, à espera do passeio da câmera
var _passeio: Passeio
var _missoes: Control
var _cartoes_m := []
var _mi_num: Label            # a missão atual, no alto da tela de missões
var _mi_nome: Label
var _mi_como: Label
var _mi_barra: ProgressBar
var _mi_premio: Label
var _feita: Control           # aviso de missão cumprida
var _feita_nome: Label
var _feita_premio: Label
var _feita_t := 0.0
var _fazendas: TelaFazendas
var _t_visitar: Button
var _visita_m: Medalha
var _visita_t: Label
var _t_prefs: Button
var _t_sair: Button            # sair da conta
var _saindo := false
var _prefs: TelaPreferencias
var _porta: Control            # alguém tocou a campainha
var _porta_t: Label
var _pergunta_voz: Control     # a primeira vez que há com quem conversar
var _mic: Label
var _so_minha: Array[Control] = []      # quadros que não valem na fazenda dos outros
var _gente: Control            # quem está na fazenda agora
var _mapa: MiniMapa
var _gente_t: Label
var _gente_n: Label
var _falas: Control
var _ouvi: Label               # última fala ouvida
var _ouvi_t := 0.0
var _antes := []               # tela para onde o "Voltar" leva
var _em_dia: ColorRect         # por cima de tudo, enquanto a fazenda anda o tempo em que o jogador esteve fora
var _em_dia_t: Label
var _em_dia_b: ProgressBar


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_jogo.set_anchors_preset(Control.PRESET_FULL_RECT)
	_jogo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_jogo)
	_montar_jogo()
	_montar_loja()
	_montar_skills()
	_montar_patentes()
	_montar_missoes()
	_fazendas = TelaFazendas.new(self)
	_montar_tela()
	_ranking = TelaRanking.new(self)      # por cima do menu: abre também no fim da corrida
	add_child(_ranking)
	_jogador = TelaJogador.new(self)
	add_child(_jogador)
	_conta = TelaConta.new(self)
	add_child(_conta)
	_prefs = TelaPreferencias.new(self)
	_entre = TelaEntrar.new(self)
	add_child(_entre)
	_atualize = TelaAtualizar.new(self)
	add_child(_atualize)
	_montar_em_dia()
	_passos = TelaPassos.new(self)
	add_child(_passos)
	_aberto = TelaAberto.new(self)
	add_child(_aberto)
	Rede.mudou.connect(_pintar_vitoria)
	Rede.mudou.connect(_modos.pintar_fim)
	Rede.mudou.connect(func() -> void: _fazendas._pintar_minha())      # ligado à tela, some com ela: direto, a partida fechada seguia sendo pintada
	mundo.sala.mudou.connect(_pintar_gente)
	_pintar_gente()
	if mundo.visitando:
		continuar()
		avisar("Você chegou à fazenda de %s. ESC para voltar" % Rede.visita.nome)
		if mundo.chegada != "":
			avisar(mundo.chegada)
		return
	Partida.aviso.connect(avisar)
	Partida.vendeu.connect(func(n: int) -> void: avisar("Venda: %d %s por %s, já sem o frete" % [n, "pote" if n == 1 else "potes", Dados.dinheiro(n * Dados.PRECO_POTE - Dados.FRETE)]))
	Partida.ganhou_ponto.connect(func() -> void:
		_viu_skills = false
		_pintar_skills())
	Partida.promovido.connect(_promover)
	Partida.venceu.connect(func() -> void:
		if Partida.modo == "corrida":
			_acabou_a_corrida.call_deferred())
	Partida.missao_feita.connect(_cumprir)
	if Rede.com_modos:
		mostrar_tela(INICIO, "Como você quer jogar? Cada modo tem a sua fazenda.", "")
		if Rede.estreou_modos:
			nota_inicial("Novidade: agora o jogo tem dois modos. A sua fazenda está no %s, do jeito que você deixou." % Rede.MODOS[Rede.modo])
		Rede.estreou_modos = false
	elif Partida.tempo > 0.0:
		mostrar_tela("WHEY TO A MILLION", "Partida salva:  " + _resumo(), "Continuar", true)
	else:
		mostrar_tela("WHEY TO A MILLION", "Construa a sua fábrica de whey e fature $ 1.000.000 no menor tempo que puder.\n\nO cronômetro começa agora e não para mais. A fazenda também não: ela continua trabalhando com o jogo fechado.", "Começar")
	if Rede.nuvem.trouxe:
		Rede.nuvem.trouxe = false
		nota_inicial("Esta é a partida da sua conta, que você jogou em outro computador.")
	if Rede.voltou and Partida.tempo > 0.0:
		continuar()
		avisar("De volta à sua fazenda")
	elif Rede.ligada() and Rede.respondeu and not Rede.soube_mapa:      # quem já jogava antes dos mapas fica sabendo aqui
		nota_inicial("Novidade: o mapa da sua fazenda passa a ser enviado, sem o seu nome, para o futuro mentor do jogo aprender. Para desligar: tecla O.")
		Rede.soube_mapa = true
		Rede.gravar()
	Rede.voltou = false
	entrar_direto()
	if Rede.ligada() and not Rede.respondeu and not _aberto.visible and not _entre.visible and Rede.achada.is_empty() and not Rede._falta_conta():
		_jogador.abrir()
	Rede.mudou.connect(_perguntar_passos)
	_perguntar_passos()


## Na tela de início, a quem ainda não respondeu. Só depois de o servidor saber guardar.
func _perguntar_passos() -> void:
	if _tela.visible and not Partida.jogando and Rede.sabe_passos and Rede.respondeu and not Rede.soube_passos and not _aberto.visible and not _entre.visible and not _conta.visible and not _atualize.visible:
		_passos.visible = true


## A pessoa acabou de escolher o modo: a fazenda abre sem outra pergunta. Se esta já vai dar lugar à que veio da conta, quem entra é a outra.
func entrar_direto() -> void:
	if not Rede.direto or mundo._apagada or Rede.ligada() and not Rede.respondeu or _entre.visible or _conta.visible or _jogador.visible or _aberto.visible or _atualize.visible or _passos.visible:
		return
	Rede.direto = false
	continuar()
	if Partida.acabou():
		return
	if Rede.foi_ao_livre:
		avisar("A sua fazenda chegou ao Modo livre, com a patente %s" % Dados.PATENTES[Partida.patente()].nome)
	Rede.foi_ao_livre = false


func _acabou_a_corrida() -> void:
	_modos.fim()
	mundo.salvar()


func _montar_em_dia() -> void:
	_em_dia = ColorRect.new()
	_em_dia.color = Color(NAVY, 0.92)
	_em_dia.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_em_dia.visible = false
	add_child(_em_dia)
	var c := CenterContainer.new()
	_em_dia.add_child(c)
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var v := VBoxContainer.new()
	v.custom_minimum_size.x = 620
	v.add_theme_constant_override("separation", 18)
	c.add_child(v)
	_rotulo(v, "A FAZENDA NÃO PAROU", 36, Estilo.OURO, HORIZONTAL_ALIGNMENT_CENTER).add_theme_font_override("font", Estilo.forte())
	_em_dia_t = _rotulo(v, "", 19, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	_em_dia_b = ProgressBar.new()
	_em_dia_b.max_value = 1.0
	_em_dia_b.show_percentage = false
	_em_dia_b.custom_minimum_size.y = 14
	v.add_child(_em_dia_b)


## A fazenda trabalhou enquanto o jogador esteve fora, e as contas desse tempo estão sendo feitas. parte: de 0 a 1; negativa = acabou.
func em_dia(parte: float) -> void:
	_em_dia.visible = parte >= 0.0
	if parte >= 0.0:
		_em_dia_b.value = parte
		_em_dia_t.text = "Ela trabalhou enquanto você esteve fora.\nFazendo as contas desse tempo: %d%%" % int(parte * 100.0)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif Partida.jogando and not _tela.visible and not _janela_aberta() and not longe:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## Outra janela gravou a partida depois que esta abriu: a dela é a mais nova.
func outra_janela() -> void:
	if not _aberto.visible:
		_aberto.abrir("A sua partida foi salva por outra janela do jogo, e a dela é a mais nova.\nEsta parou aqui, para não passar por cima. Feche-a e continue na outra.")


func nota_inicial(t: String) -> void:
	_t_texto.text = t + "\n\n" + _t_texto.text


func _resumo() -> String:
	return "faturamento " + Dados.dinheiro(Partida.faturamento) + ("" if Partida.modo == "livre" else "\nO jogo foi atualizado desde o começo desta partida. O tempo dela não valerá para o ranking." if Partida.mudou_versao else "\nEsta partida está fora do ranking: %s." % Rede.MOTIVOS.get(Partida.fora, "") if Partida.fora != "" and Rede.nome != "" else "")


const TECLAS := [["W A S D", "Andar"], ["ESPAÇO", "Pular"], ["Botão esquerdo", "Segurar, usar, colocar"], ["Botão direito", "Lançar ou cancelar"], ["RODA", "Trocar ferramenta, afastar"], ["R", "Girar a peça"], ["E", "Interagir"], ["1  2", "Ferramentas"], ["B", "Loja"], ["K", "Skills"], ["M", "Missões"], ["P", "Patentes"], ["V", "Visitar fazendas"], ["F5", "Ver o personagem"], ["C", "Falas prontas"], ["N", "Ligar ou desligar o microfone"], ["O", "Preferências"], ["Q", "Repetir a compra"], ["G", "Vender o que está na mão"], ["TAB", "Ranking"], ["ESC", "Menu"]]
const PASSOS := [
	"A loja fica na casa, no fundo da fazenda: chegue perto, aperte B e compre vacas. Cada uma já vem na plataforma de ordenha dela.",
	"Encaixe as máquinas: SAÍDA amarela na ENTRADA azul, encostadas ou por tubo. No tubo, clique no começo e em cada esquina.",
	"Leve os potes ao caminhão, na mão ou por esteira. Com 100 ele sai sozinho.",
	"Faturando, você ganha pontos de skill. Aperte K e escolha a melhoria.",
]


# ------------------------------------------------------------------ montagem

func _fundo(cor := Color(NAVY, 0.86), raio := 9, margem := 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = cor
	s.set_corner_radius_all(raio)
	s.set_content_margin_all(margem)
	return s


func _painel(pai: Control, ancora: int, desloc: Vector2, tam: Vector2) -> VBoxContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _fundo())
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.custom_minimum_size = tam
	pai.add_child(p)
	p.set_anchors_and_offsets_preset(ancora, Control.PRESET_MODE_MINSIZE)
	p.position += desloc
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	p.add_child(v)
	return v


func _rotulo(pai: Node, t: String, tam: int, cor := Color.WHITE, alinha := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", cor)
	l.horizontal_alignment = alinha
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pai.add_child(l)
	return l


func _linha(pai: Node, nome: String, tam: int, cor := Color.WHITE) -> Label:
	var h := HBoxContainer.new()
	pai.add_child(h)
	var n := _rotulo(h, nome, 13, CLARO)
	n.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	n.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return _rotulo(h, "", tam, cor, HORIZONTAL_ALIGNMENT_RIGHT)


func _montar_jogo() -> void:
	var a := _painel(_jogo, Control.PRESET_TOP_LEFT, Vector2(18, 18), Vector2(300, 0))
	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 12)
	a.add_child(topo)
	_medalha = Medalha.criar(topo, 44)
	var ao_lado := VBoxContainer.new()
	ao_lado.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ao_lado.add_theme_constant_override("separation", -2)
	topo.add_child(ao_lado)
	_patente = _rotulo(ao_lado, "", 14, Color("ffe3b0"))
	_fat = _rotulo(ao_lado, "", 25)
	_barra = ProgressBar.new()
	_barra.step = 1.0
	_barra.show_percentage = false
	_barra.custom_minimum_size.y = 10
	_barra.add_theme_stylebox_override("background", _fundo(Color("38505c"), 5, 0))
	_barra.add_theme_stylebox_override("fill", _fundo(Color("35c4c0"), 5, 0))
	a.add_child(_barra)
	_de_quanto = _rotulo(a, "", 13, Color("c3dcdc"), HORIZONTAL_ALIGNMENT_RIGHT)
	var b := _painel(_jogo, Control.PRESET_TOP_LEFT, Vector2(18, 160), Vector2(300, 0))
	_saldo = _linha(b, "SALDO", 22)
	for c: String in ["Ordenha", "Ração", "No caminhão"]:
		_custos[c] = _linha(b, c, 14, Color("ffb3a6") if c != "No caminhão" else Color("a8e39a"))
	var e := _painel(_jogo, Control.PRESET_CENTER_TOP, Vector2(-120, 18), Vector2(240, 0))
	_crono_t = _rotulo(e, "", 13, CLARO, HORIZONTAL_ALIGNMENT_CENTER)
	_crono = _rotulo(e, "", 30, Estilo.OURO, HORIZONTAL_ALIGNMENT_CENTER)
	_crono.add_theme_font_override("font", Estilo.forte())
	_crono_t.visible = Rede.meu_inicio > 0.0 if mundo.visitando else Partida.modo != "livre"
	_crono.visible = _crono_t.visible
	_dia = _rotulo(e, "", 16, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	_montar_feita()
	_montar_chamada()
	_barra_f = Barra.new()
	_jogo.add_child(_barra_f)
	_barra_f.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 14)
	_barra_f.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_barra_f.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_so_minha.assign([a.get_parent(), b.get_parent(), _barra_f])
	_montar_gente()
	_montar_mapa()
	# mira, dica e aviso
	var m := Panel.new()
	m.add_theme_stylebox_override("panel", _fundo(Color(1, 1, 1, 0.85), 3, 0))
	m.custom_minimum_size = Vector2(6, 6)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_jogo.add_child(m)
	m.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	_dica = _faixa(0.63, 16, Color(NAVY, 0.8))
	_aviso = _faixa(0.34, 18, Color(TEAL, 0.92))
	_perto_loja = _faixa(0.25, 18, Color(Color("5a3a22"), 0.92))
	_perto_loja.text = "Aperte B para abrir a loja"
	_perto_loja.visible = false


## O mini mapa: a loja, os caminhões que estão na fazenda, as peças e quem mais está aqui.
func _montar_mapa() -> void:
	_mapa = MiniMapa.new()
	_mapa.patente = func() -> int: return mundo.paisagem.patente
	_mapa.pecas = func() -> Array:
		return mundo.pecas.map(func(p: Peca) -> Array: return [Rect2(p.area()), MiniMapa.CORES.get(p.tipo, MiniMapa.MAQUINA)])
	_mapa.marcas = func() -> Array:
		var l := []
		if not mundo.visitando:
			var casa := Paisagem.casa_em(mundo.paisagem.patente)
			l.append({"pos": Vector3(casa.get_center().x, 0, casa.end.y), "icone": "loja", "cor": MiniMapa.TELHADO, "preso": true})
		for c: Caminhao in mundo.caminhoes:
			if not c.fora:
				l.append({"pos": c.global_position, "icone": "caminhao", "cor": Color("2f6fae"), "preso": c == mundo.caminhao})
		for v: Visitante in mundo.sala.gente.values():
			if v.visible:
				l.append({"pos": v.global_position, "icone": "gente", "cor": Estilo.OURO, "preso": true})
		return l
	_jogo.add_child(_mapa)


## Quem está na fazenda, a última fala e as falas prontas da tecla C.
func _montar_gente() -> void:
	for q in _so_minha:
		q.visible = not mundo.visitando
	var g := _painel(_jogo, Control.PRESET_TOP_LEFT, Vector2(18, 18 if mundo.visitando else 322), Vector2(300, 0))
	_gente = g.get_parent()
	if mundo.visitando:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 12)
		g.add_child(h)
		_visita_m = Medalha.criar(h, 44, Partida.patente())
		var v := VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_theme_constant_override("separation", -2)
		h.add_child(v)
		_rotulo(v, "VISITA À FAZENDA DE", 13, CLARO)
		_rotulo(v, Rede.visita.nome, 24)
		_visita_t = _rotulo(v, "", 14, Color("ffe3b0"))
		_pintar_visita()
	_gente_t = _rotulo(g, "", 14, Color("a8e39a"))
	_gente_n = _rotulo(g, "", 16)
	_gente_n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_gente_n.custom_minimum_size.x = 276
	_mic = _rotulo(g, "", 14)
	_ouvi = _faixa(0.78, 18, Color(Color("5a3a22"), 0.92))
	var c := CenterContainer.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	_jogo.add_child(c)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _fundo(Color(NAVY, 0.94), 12, 18))
	c.add_child(p)
	var l := VBoxContainer.new()
	p.add_child(l)
	_rotulo(l, "FALAR   (aperte o número)", 16, CLARO)
	for i in Dados.FALAS.size():
		_rotulo(l, "%d   %s" % [i + 1, Dados.FALAS[i]], 19)
	_falas = c
	_falas.visible = false
	_montar_pergunta_voz()
	_montar_porta()


func _montar_porta() -> void:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", Estilo.caixa(Color(NAVY, 0.96), 12, 16, Estilo.OURO, 3))
	p.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.offset_top = 244
	_jogo.add_child(p)
	var v := VBoxContainer.new()
	p.add_child(v)
	_porta_t = _rotulo(v, "", 21, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	_porta_t.add_theme_font_override("font", Estilo.forte())
	_rotulo(v, "[Z] Abrir a porta      [X] Não abrir", 18, Estilo.OURO, HORIZONTAL_ALIGNMENT_CENTER)
	_porta = p
	_porta.visible = false


## A lei pede que a conversa entre jogadores não comece ligada para menores (Lei 15.211/2025, art. 21).
func _montar_pergunta_voz() -> void:
	var c := CenterContainer.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	_jogo.add_child(c)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Estilo.caixa(Color(NAVY, 0.96), 12, 22, Color("7fc46b"), 2))
	c.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	p.add_child(v)
	_rotulo(v, "CONVERSAR POR VOZ", 24, Color("a8e39a")).add_theme_font_override("font", Estilo.forte())
	var t := _rotulo(v, "O microfone fica aberto: quem estiver a até 10 metros ouve você, e você ouve quem estiver perto. A voz não é gravada.\nEsta pergunta aparece uma vez. Depois, mude em Preferências (tecla O).", 17)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.custom_minimum_size.x = 560
	_rotulo(v, "1   Tenho 18 anos ou mais: ligar a voz", 19, Estilo.OURO)
	_rotulo(v, "2   Sou menor de idade, ou não quero: deixar desligada", 19, Estilo.OURO)
	_pergunta_voz = c
	_pergunta_voz.visible = false


func _pintar_voz() -> void:
	var quem: Array = mundo.sala.tocando
	_porta.visible = not quem.is_empty() and not _janela_aberta() and not _falas.visible
	if _porta.visible:
		_porta_t.text = "%s tocou a campainha%s" % [quem[0].nome, "" if quem.size() == 1 else "  (mais %d esperando)" % (quem.size() - 1)]
	var z: Voz = mundo.voz
	_pergunta_voz.visible = not Rede.respondeu_voz and mundo.sala.endereco_voz != "" and not mundo.sala.gente.is_empty() and not _janela_aberta() and not _falas.visible
	_mic.visible = Rede.respondeu_voz and mundo.sala.endereco_voz != "" and not mundo.sala.gente.is_empty()
	if not _mic.visible:
		return
	var s: Array = ["VOZ DESLIGADA   [O] preferências", Color("b9c4c8")]
	if Rede.voz:
		s = ["LIGANDO A VOZ...", Color("b9c4c8")]
		if not Rede.microfone:
			s = ["MICROFONE DESLIGADO   [N] ligar", Color("ffb3a8")]
		elif z.sem_mic:
			s = ["SEM MICROFONE   [O] escolher outro", Color("ffb3a8")]
		elif z.falando:
			s = ["ESTÃO OUVINDO VOCÊ   [N] desligar", Estilo.OURO]
		elif z.na_voz:
			s = ["MICROFONE ABERTO   [N] desligar", Color("a8e39a")]
	_mic.text = s[0]
	_mic.add_theme_color_override("font_color", s[1])
	_gente_n.text = ", ".join(mundo.sala.gente.keys().map(func(j: String) -> String:
		var v: Visitante = mundo.sala.gente[j]
		return v.nome + (" (silenciado)" if Rede.mudos.has(j) else " (falando)" if v.boca.falando() else "")))


## O dono continua vendendo durante a visita.
func _pintar_visita() -> void:
	_visita_m.n = Partida.patente()
	_visita_m.visible = Partida.modo != "corrida"
	_visita_t.text = "%s   •   %s" % ["Patente " + Dados.PATENTES[Partida.patente()].nome if _visita_m.visible else "Speed run", Dados.dinheiro(Partida.faturamento)]


func trocar_microfone() -> void:
	Rede.microfone = not Rede.microfone
	Registro.anotar("microfone", {"k": str(int(Rede.microfone))})
	Rede.gravar()


## A barra de teste das preferências usa o microfone mesmo sem ninguém por perto.
func testando_mic() -> bool:
	return _prefs != null and _prefs.fundo.visible


func abrir_preferencias(abrir: bool) -> void:
	if _tela.visible:
		_prefs.fundo.visible = abrir
	else:
		_abrir(_prefs.fundo, abrir)
	if abrir:
		_prefs.abrir()


func _pintar_gente() -> void:
	var nomes: Array = mundo.sala.gente.values().map(func(v: Visitante) -> String: return v.nome)
	_gente.visible = mundo.visitando or not nomes.is_empty()
	_gente_t.text = "Só você está aqui agora" if nomes.is_empty() else ("COM VOCÊ AQUI" if mundo.visitando else "VISITAS NA SUA FAZENDA") + "   [C] falar"
	_gente_n.text = ", ".join(nomes)
	_gente_n.visible = not nomes.is_empty()


func ouvir(quem: String, n: int) -> void:
	if n >= 1 and n <= Dados.FALAS.size():
		_ouvi.text = "%s:  %s" % [quem, Dados.FALAS[n - 1]]
		_ouvi_t = 5.0


## Só há com quem falar quando a sala está ligada.
func abrir_falas(abrir: bool) -> void:
	_falas.visible = abrir and mundo.sala.dentro


## A fazenda fechou, encheu ou deixou de existir.
func fim_da_visita(motivo: String) -> void:
	abrir_falas(false)
	mostrar_tela("FIM DA VISITA", motivo + ".", "Voltar para a minha fazenda")
	_t_dados.visible = false


## O aviso de missão cumprida.
func _montar_feita() -> void:
	var c := CenterContainer.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.anchor_right = 1.0
	c.offset_top = 138
	_jogo.add_child(c)
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", Estilo.caixa(Color("4f9a3a"), 14, 14, Color("2c5c1f"), 3, 4))
	c.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	p.add_child(v)
	Estilo.texto(v, "MISSÃO CUMPRIDA!", 24, Color.WHITE, true).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_feita_nome = Estilo.texto(v, "", 17, Color.WHITE)
	_feita_nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_feita_premio = Estilo.texto(v, "", 17, Color("ffe9a8"), true)
	_feita_premio.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_feita = c


func _cumprir(i: int) -> void:
	_feita_nome.text = Missoes.LISTA[i].nome
	_feita_premio.text = "Prêmio: %s.  Aperte M para ver" % Missoes.LISTA[i].premio
	_feita_t = 6.0


func _pintar_missao() -> void:
	var i := Partida.missao
	var acabou := i >= Missoes.LISTA.size()
	_mi_num.text = "MISSÕES" if acabou else "MISSÃO %d DE %d" % [i + 1, Missoes.LISTA.size()]
	_mi_nome.text = "Todas cumpridas!" if acabou else Missoes.LISTA[i].nome
	_mi_como.visible = not acabou
	_mi_premio.visible = not acabou
	_mi_barra.visible = false
	if acabou:
		return
	var p := Missoes.progresso(mundo, i)
	_mi_como.text = Missoes.LISTA[i].como
	_mi_barra.visible = p[1] > 1
	_mi_barra.max_value = p[1]
	_mi_barra.value = p[0]
	_mi_premio.text = ("%d de %d   •   " % [mini(p[0], p[1]), p[1]] if p[1] > 1 else "") + "Prêmio: " + Missoes.LISTA[i].premio


## Fica na tela até o jogador abrir as skills. Não para o jogo.
func _montar_chamada() -> void:
	var c := CenterContainer.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.anchor_right = 1.0
	c.offset_top = 138
	_jogo.add_child(c)
	c.grow_vertical = Control.GROW_DIRECTION_END
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", Estilo.caixa(Estilo.OURO, 14, 14, Color("a86a10"), 3, 4))
	c.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	p.add_child(v)
	_chama_t = Estilo.texto(v, "", 24, Estilo.TINTA, true)
	_chama_t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Estilo.texto(v, "Mais leite, máquinas mais rápidas ou preços menores, para sempre.", 15).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Estilo.texto(v, "Aperte  K  para escolher", 19, Color("7a2a12"), true).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chama = c


func _faixa(altura: float, tam: int, cor: Color) -> Label:
	var c := CenterContainer.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.anchor_right = 1.0
	c.anchor_top = altura
	c.anchor_bottom = altura
	_jogo.add_child(c)
	var l := Label.new()
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_stylebox_override("normal", _fundo(cor, 8, 9))
	c.add_child(l)
	return l


func _cortina(fechar: Callable, titulo: String, tecla: String) -> Array:
	var fundo := ColorRect.new()
	fundo.color = Color(0.05, 0.08, 0.1, 0.45)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	var c := CenterContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	fundo.add_child(c)
	return [fundo] + Estilo.janela(c, titulo, tecla, fechar)


func _montar_loja() -> void:
	var j := _cortina(func() -> void: abrir_loja(false), "LOJA", "B")
	_loja = j[0]
	_loja_saldo = Estilo.etiqueta(j[2], "", 18, Estilo.MADEIRA)
	var abas := HBoxContainer.new()
	abas.add_theme_constant_override("separation", 8)
	j[1].add_child(abas)
	for a: String in Dados.ABAS:
		var b := Button.new()
		b.text = a
		b.custom_minimum_size = Vector2(170, 44)
		b.pressed.connect(func() -> void: _trocar_aba(a))
		abas.add_child(b)
		_abas[a] = b
	_grade = GridContainer.new()
	_grade.columns = 5
	_grade.custom_minimum_size = Vector2(1080, 342)
	_grade.add_theme_constant_override("h_separation", 12)
	j[1].add_child(_grade)
	for a: String in Dados.ABAS:
		for id: String in Dados.ABAS[a]:
			_cartao(id)
	Estilo.texto(j[1], "A vaca já vem na plataforma de ordenha, e o preço é a soma das duas. Cada compra do mesmo item encarece 5% a próxima. Esteira, tubo e cruzamento têm preço fixo.", 14, Estilo.TINTA_2)
	_trocar_aba(_aba)
	_loja.visible = false


## Um item da loja: foto, nome, para que serve, o que faz e o preço.
func _cartao(id: String) -> void:
	var b := Button.new()
	b.custom_minimum_size = Vector2(206, 338)
	Estilo.botao(b, Estilo.CARTAO, 16, 14)
	for e: String in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(e, Estilo.caixa(Estilo.CARTAO if e != "disabled" else Color("ece0c8"), 14, 10, Estilo.VERDE if e in ["hover", "pressed"] else Estilo.BEIRA, 3, 3))
	b.pressed.connect(func() -> void:
		abrir_loja(false)
		mundo.jogador.por_na_mao(id))
	_grade.add_child(b)
	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 12)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 3)
	b.add_child(v)
	var foto := TextureRect.new()
	foto.texture = load("res://imagens/loja/%s.png" % id)
	foto.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	foto.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	foto.custom_minimum_size.y = 98
	foto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(foto)
	var nome: String = (Dados.RACAS if Dados.RACAS.has(id) else Dados.PECAS)[id].nome
	Estilo.texto(v, nome, 17, Estilo.TINTA, true, true)
	var serve: String = "Dá %s L de leite por segundo" % str(Dados.RACAS[id].lps).trim_suffix(".0").replace(".", ",") if Dados.RACAS.has(id) else Dados.PARA_QUE[id]
	Estilo.texto(v, serve, 14, Estilo.TINTA_2, false, true)
	var nota := Estilo.texto(v, "", 14, Color("1c5f64"), true, true)
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 8)
	v.add_child(h)
	Quadrados.criar(h, Dados.tamanho(id))
	var ocupa := Estilo.texto(h, Dados.ocupa(id), 12, Estilo.TINTA, true, true)
	ocupa.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ocupa.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var tem := Estilo.texto(v, "", 13, Estilo.TINTA_2)
	tem.size_flags_vertical = Control.SIZE_EXPAND | Control.SIZE_SHRINK_END
	_botoes[id] = {"b": b, "nota": nota, "tem": tem, "ocupa": ocupa, "preco": Estilo.etiqueta(v, "", 18, Estilo.VERDE)}


func _trocar_aba(a: String) -> void:
	_aba = a
	for x: String in _abas:
		Estilo.botao(_abas[x], Estilo.VERDE if x == a else Color("a07a4c"), 17)
	for id: String in _botoes:
		_botoes[id].b.visible = id in Dados.ABAS[a]


func _pintar_loja() -> void:
	_loja_saldo.text = "Seu saldo:  " + Dados.dinheiro(Partida.saldo)
	Estilo.pintar(_loja_saldo, Color("a63a28") if Partida.saldo < 0 else Estilo.MADEIRA)
	for id: String in Dados.ABAS[_aba]:
		var c: Dictionary = _botoes[id]
		if id == "cercado":      # a plataforma vem com a vaca. Sozinha, só para quem tem vaca sem lugar
			c.b.visible = mundo.falta_plataforma()
		var livre: Peca = mundo.plataforma_livre(id) if Dados.RACAS.has(id) else null
		var preco := Partida.preco_vaca(id, mundo.faltam_vacas(id, livre), livre == null) if Dados.RACAS.has(id) else Partida.preco(id)
		var gratis: bool = id in Dados.COM_METROS_GRATIS and Partida.metros_gratis > 0
		var pode: bool = gratis or Partida.pode_pagar(preco)
		c.b.disabled = not pode
		c.nota.text = "Só a vaca: há plataforma livre" if livre else Partida.nota(id)
		c.ocupa.text = "Usa a plataforma livre" if livre else Dados.ocupa(id)
		var n: int = mundo.vacas.filter(func(v: Vaca) -> bool: return v.raca == id).size() if Dados.RACAS.has(id) else mundo.pecas.filter(func(p: Peca) -> bool: return p.tipo == id).size()
		c.tem.text = "Você tem %d%s" % [n, " m" if id in Dados.POR_METRO else ""]
		var valor := Dados.dinheiro(preco) + (" / m" if id in Dados.POR_METRO else "")
		c.preco.text = "%d m grátis" % Partida.metros_gratis if gratis else valor if pode else valor + "\nfaltam " + Dados.dinheiro(ceilf(preco - Partida.saldo))
		c.preco.add_theme_font_size_override("font_size", 18 if pode else 14)
		if c.get("cor") != pode:
			c.cor = pode
			Estilo.pintar(c.preco, Estilo.VERDE if pode else Estilo.CINZA)


const COR_RAMO := {"FAZENDA": Color("3b7d2b"), "FÁBRICA": Color("0b6f77"), "OPERAÇÃO": Color("9a4a1c")}


func _montar_skills() -> void:
	var j := _cortina(func() -> void: abrir_skills(false), "SKILLS", "K")
	_skills = j[0]
	_sk_topo = Estilo.etiqueta(j[2], "", 18, Estilo.MADEIRA)
	Estilo.texto(j[1], "Cada ponto compra 1 melhoria que vale para sempre. Escolha um ramo e siga de cima para baixo. A escolha não se desfaz.", 15, Estilo.TINTA_2)
	var g := HBoxContainer.new()
	g.add_theme_constant_override("separation", 16)
	j[1].add_child(g)
	for ramo: String in Dados.SKILLS:
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 8)
		g.add_child(col)
		Estilo.etiqueta(col, ramo, 17, COR_RAMO[ramo])
		var i := 0
		for s: Dictionary in Dados.SKILLS[ramo]:
			i += 1
			var b := Button.new()
			b.custom_minimum_size = Vector2(350, 96)
			b.focus_mode = Control.FOCUS_NONE
			b.pressed.connect(func() -> void: _clicar_skill(s.id))
			col.add_child(b)
			var h := HBoxContainer.new()
			h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 12)
			h.mouse_filter = Control.MOUSE_FILTER_IGNORE
			h.add_theme_constant_override("separation", 12)
			b.add_child(h)
			var num := Estilo.etiqueta(h, str(i), 20, COR_RAMO[ramo])
			num.custom_minimum_size = Vector2(40, 40)
			num.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			num.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			var v := VBoxContainer.new()
			v.mouse_filter = Control.MOUSE_FILTER_IGNORE
			v.alignment = BoxContainer.ALIGNMENT_CENTER
			v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			v.add_theme_constant_override("separation", 1)
			h.add_child(v)
			var nome := Estilo.texto(v, s.nome, 18, Estilo.TINTA, true)
			var nota := Estilo.texto(v, s.nota, 14, Estilo.TINTA_2, false, true)
			_sk_botoes[s.id] = [b, s, num, nome, nota, Estilo.texto(v, "", 13, Estilo.TINTA_2, true), COR_RAMO[ramo]]
	_skills.visible = false


## Primeiro clique escolhe, segundo confirma: a escolha não tem volta.
func _clicar_skill(id: String) -> void:
	if _sk_escolha != id:
		_sk_escolha = id
	elif Partida.aprender(id):
		_sk_escolha = ""
		avisar("Skill aprendida: " + _sk_botoes[id][1].nome)
	_pintar_skills()


func _pintar_skills() -> void:
	var livres := Partida.pontos_livres()
	var falta := "" if Partida.pontos_ganhos >= Dados.PONTOS_EM.size() else "   •   próximo ao faturar " + Dados.dinheiro(Dados.PONTOS_EM[Partida.pontos_ganhos])
	_sk_topo.text = _texto_pontos(livres) + falta
	for id: String in _sk_botoes:
		var x: Array = _sk_botoes[id]
		var b: Button = x[0]
		var tem := Partida.tem(id)
		var pode := livres > 0 and Partida.liberada(id)
		var certeza := pode and _sk_escolha == id
		b.disabled = not pode
		x[5].text = "APRENDIDA" if tem else "CLIQUE DE NOVO PARA CONFIRMAR" if certeza else "CLIQUE PARA ESCOLHER" if pode else "Falta 1 ponto" if Partida.liberada(id) else "Bloqueada: aprenda a de cima"
		var fundo: Color = x[6] if tem else Estilo.OURO if certeza else Estilo.CARTAO if pode else Color("e6d9bf")
		var beira: Color = (x[6] as Color).darkened(0.3) if tem else Color("e09a12") if pode else Estilo.BEIRA
		for e: String in ["normal", "disabled", "pressed", "hover"]:
			b.add_theme_stylebox_override(e, Estilo.caixa(fundo.lightened(0.25) if e == "hover" else fundo, 12, 10, beira, 3, 3))
		Estilo.pintar(x[2], Color(0, 0, 0, 0.25) if tem else x[6] if pode or Partida.liberada(id) else Estilo.CINZA)
		x[3].add_theme_color_override("font_color", Color.WHITE if tem else Estilo.TINTA)
		x[4].add_theme_color_override("font_color", Color.WHITE if tem else Estilo.TINTA_2)
		x[5].add_theme_color_override("font_color", Color.WHITE if tem else Color("8a3a0c") if pode else Estilo.TINTA_2)


## As quatro patentes, com a foto do prêmio e quanto falta.
func _montar_patentes() -> void:
	var j := _cortina(func() -> void: abrir_patentes(false), "PATENTES", "P")
	_patentes = j[0]
	Estilo.texto(j[1], "O faturamento soma tudo o que você já vendeu e nunca diminui. Ao bater a meta, a fazenda ganha o prêmio.", 15, Estilo.TINTA_2)
	var g := HBoxContainer.new()
	g.add_theme_constant_override("separation", 12)
	j[1].add_child(g)
	for i in Dados.PATENTES.size():
		var x: Dictionary = Dados.PATENTES[i]
		var p := PanelContainer.new()
		p.custom_minimum_size = Vector2(262, 430)
		g.add_child(p)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 7)
		p.add_child(v)
		var m := Medalha.criar(v, 84, i)
		Estilo.texto(v, x.nome.to_upper(), 23, Estilo.TINTA, true).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		Estilo.texto(v, "Começo" if i == 0 else Dados.dinheiro(x.meta), 17, Color("1c5f64"), true).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var foto := TextureRect.new()
		foto.texture = load("res://imagens/patentes/%d.jpg" % i)
		foto.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		foto.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		foto.custom_minimum_size.y = 136
		v.add_child(foto)
		var premio := Estilo.texto(v, x.premio, 15, Estilo.TINTA_2, false, true)
		premio.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		premio.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_cartoes_p.append([p, m, Estilo.etiqueta(v, "", 15, Estilo.CINZA)])
	_patentes.visible = false


func _pintar_patentes() -> void:
	var n := Partida.patente()
	for i in _cartoes_p.size():
		var x: Array = _cartoes_p[i]
		x[0].add_theme_stylebox_override("panel", Estilo.caixa(Estilo.CARTAO if i <= n + 1 else Color("ece0c8"), 14, 12, Color("e09a12") if i == n else Estilo.BEIRA, 5 if i == n else 3, 3))
		x[1].apagada = i > n
		x[2].text = "SUA PATENTE" if i == n else "CONQUISTADA" if i < n else "Faltam " + Dados.dinheiro(ceilf(Dados.PATENTES[i].meta - Partida.faturamento))
		Estilo.pintar(x[2], Color("a86a10") if i == n else Estilo.VERDE if i < n else Estilo.CINZA)


## O que fazer agora: a missão atual e quanto falta.
func _montar_missao(pai: Control) -> void:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Estilo.caixa(Color(NAVY, 0.95), 10, 12, Color("7fc46b"), 2))
	pai.add_child(p)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 24)
	p.add_child(h)
	var q := VBoxContainer.new()
	q.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	q.add_theme_constant_override("separation", 1)
	h.add_child(q)
	_mi_num = _rotulo(q, "", 13, Color("a8e39a"))
	_mi_nome = _rotulo(q, "", 19)
	_mi_nome.add_theme_font_override("font", Estilo.forte())
	_mi_como = _rotulo(q, "", 15, Color("dbe7ea"))
	_mi_como.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var r := VBoxContainer.new()
	r.custom_minimum_size.x = 300
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	r.add_theme_constant_override("separation", 6)
	h.add_child(r)
	_mi_barra = ProgressBar.new()
	_mi_barra.show_percentage = false
	_mi_barra.custom_minimum_size.y = 12
	_mi_barra.add_theme_stylebox_override("background", _fundo(Color("38505c"), 5, 0))
	_mi_barra.add_theme_stylebox_override("fill", _fundo(Color("7fc46b"), 5, 0))
	r.add_child(_mi_barra)
	_mi_premio = _rotulo(r, "", 14, CLARO)
	_mi_premio.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


## Todas as missões. Clicar em uma cumprida leva a câmera até o prêmio.
func _montar_missoes() -> void:
	var j := _cortina(func() -> void: abrir_missoes(false), "MISSÕES", "M")
	_missoes = j[0]
	_montar_missao(j[1])
	Estilo.texto(j[1], "Cada missão cumprida põe um enfeite na fazenda. Clique em uma cumprida para ver o prêmio.", 15, Estilo.TINTA_2)
	var g := GridContainer.new()
	g.columns = 4
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 10)
	j[1].add_child(g)
	for i in Missoes.LISTA.size():
		var b := Button.new()
		b.custom_minimum_size = Vector2(266, 102)
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(func() -> void: ver_enfeite(i))
		g.add_child(b)
		var v := VBoxContainer.new()
		v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 12)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_theme_constant_override("separation", 2)
		b.add_child(v)
		Estilo.texto(v, "%d. %s" % [i + 1, Missoes.LISTA[i].nome], 16, Estilo.TINTA, true)
		Estilo.texto(v, Missoes.LISTA[i].premio, 14, Estilo.TINTA_2)
		var e := Estilo.etiqueta(v, "", 13, Estilo.CINZA)
		e.size_flags_vertical = Control.SIZE_EXPAND | Control.SIZE_SHRINK_END
		_cartoes_m.append([b, e])
	_missoes.visible = false


func _pintar_missoes() -> void:
	_pintar_missao()
	for i in _cartoes_m.size():
		var b: Button = _cartoes_m[i][0]
		var e: Label = _cartoes_m[i][1]
		var feita := i < Partida.missao
		var atual := i == Partida.missao
		b.disabled = not feita
		for x: String in ["normal", "hover", "pressed", "disabled"]:
			b.add_theme_stylebox_override(x, Estilo.caixa(Estilo.CARTAO if feita or atual else Color("ece0c8"), 12, 10, Color("e09a12") if atual else Estilo.VERDE if x in ["hover", "pressed"] else Estilo.BEIRA, 4 if atual else 3, 3))
		e.text = "CUMPRIDA   •   ver prêmio" if feita else "MISSÃO ATUAL" if atual else "Depois"
		Estilo.pintar(e, Estilo.VERDE if feita else Color("a86a10") if atual else Estilo.CINZA)


func abrir_missoes(abrir: bool) -> void:
	_pintar_missoes()
	_abrir(_missoes, abrir)


## O jogo para enquanto a câmera mostra o enfeite.
func ver_enfeite(i: int) -> void:
	if i >= mundo.paisagem.enfeites.size():
		return
	abrir_missoes(false)
	_jogo.visible = false
	_passeio = Passeio.do_enfeite(mundo, i)
	_passeio.acabou.connect(continuar)


func abrir_patentes(abrir: bool) -> void:
	_pintar_patentes()
	_abrir(_patentes, abrir)


func _texto_pontos(n: int) -> String:
	return "%d %s" % [n, "ponto livre" if n == 1 else "pontos livres"]


func _montar_tela() -> void:
	_tela = ColorRect.new()
	(_tela as ColorRect).color = NAVY       # esconde o terreno
	_tela.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_tela)
	var c := CenterContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tela.add_child(c)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 56)
	c.add_child(h)
	var v := VBoxContainer.new()
	v.custom_minimum_size.x = 480
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 14)
	h.add_child(v)
	_t_medalha = Medalha.criar(v, 150)
	_t_titulo = _rotulo(v, "", 46, Estilo.OURO, HORIZONTAL_ALIGNMENT_CENTER)
	_t_titulo.add_theme_font_override("font", Estilo.forte())
	_t_crono = _rotulo(v, "", 26, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	_t_texto = _rotulo(v, "", 18, Color("e4eef2"), HORIZONTAL_ALIGNMENT_CENTER)
	_t_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var vao := Control.new()
	vao.custom_minimum_size.y = 6
	v.add_child(vao)
	_modos = TelaModos.new(self)
	v.add_child(_modos)
	_t_botao = _botao_grande(v, Estilo.VERDE)
	_t_botao.pressed.connect(func() -> void:
		if _agir("botao"):
			pass
		elif _t_titulo.text == "FIM DA VISITA":
			Rede.voltar()
		elif _premio > 0 and _antes.is_empty():
			_passear()
		elif _antes.is_empty():
			continuar()
		else:
			_voltar())
	var lado := HBoxContainer.new()
	lado.add_theme_constant_override("separation", 14)
	v.add_child(lado)
	_t_nova = _botao_grande(lado, Color("2f4c5a"))
	_t_nova.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_t_nova.pressed.connect(func() -> void:
		if _agir("nova"):
			pass
		elif _t_titulo.text == SAIR:      # vale também na fazenda de um vizinho
			_sair_da_conta()
		elif mundo.visitando:
			Rede.voltar()
		elif _antes.is_empty():
			_confirmar_nova()
		else:
			mundo.nova_partida())
	_t_modo = _botao_grande(lado, Color("2f4c5a"))
	_t_modo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_t_modo.pressed.connect(func() -> void:
		if not _agir("modo"):
			_modos.trocar())
	_t_visitar = _botao_grande(v, Estilo.AZUL)
	_t_visitar.text = "Visitar fazendas"
	_t_visitar.pressed.connect(func() -> void:
		if _agir("visitar"):
			return
		continuar()
		abrir_fazendas(true))
	_t_dados = _botao_grande(v, Color("2f4c5a"))
	_t_dados.text = "Ranking e dados"
	_t_dados.pressed.connect(func() -> void: _jogador.abrir())
	var par := HBoxContainer.new()
	par.add_theme_constant_override("separation", 14)
	v.add_child(par)
	_t_prefs = _botao_grande(par, Color("2f4c5a"))
	_t_prefs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_t_prefs.text = "Preferências"
	_t_prefs.pressed.connect(func() -> void: abrir_preferencias(true))
	_t_sair = _botao_grande(par, Color("7a3b2c"))
	_t_sair.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_t_sair.text = "Sair da conta"
	_t_sair.pressed.connect(_confirmar_saida)
	_montar_ajuda(h)


## Primeiros passos e teclas, ao lado do menu.
func _montar_ajuda(pai: Control) -> void:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Estilo.caixa(Estilo.PAPEL, 20, 20, Estilo.MADEIRA, 6))
	pai.add_child(p)
	var v := VBoxContainer.new()
	v.custom_minimum_size.x = 560
	v.add_theme_constant_override("separation", 9)
	p.add_child(v)
	Estilo.texto(v, "COMO JOGAR", 20, Estilo.TINTA, true)
	for i in PASSOS.size():
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		v.add_child(h)
		var n := Estilo.etiqueta(h, str(i + 1), 16, Estilo.VERDE)
		n.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		Estilo.texto(h, PASSOS[i], 16, Estilo.TINTA, false, true).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(HSeparator.new())
	Estilo.texto(v, "TECLAS", 20, Estilo.TINTA, true)
	var g := GridContainer.new()
	g.columns = 4
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 6)
	v.add_child(g)
	for t: Array in TECLAS:
		Estilo.etiqueta(g, t[0], 13, Color("5a3a22"))
		Estilo.texto(g, t[1], 15).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ajuda = p


## Nas telas dos modos, é a tela que diz o que cada botão faz.
func _agir(botao: String) -> bool:
	if _modos.ocupada():
		return true
	if acoes.has(botao):
		(acoes[botao] as Callable).call()
		return true
	return false


func _botao_grande(pai: Control, cor: Color) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(240, 56)
	Estilo.botao(b, cor, 21, 12)
	pai.add_child(b)
	return b


# ------------------------------------------------------------------ telas

func mostrar_tela(titulo: String, texto: String, botao: String, com_nova := false) -> void:
	_antes = []
	acoes = {}
	_t_nova.text = "Nova partida"
	_t_nova.visible = com_nova and not (Rede.com_modos and titulo == INICIO)      # apagar uma fazenda, só de dentro dela
	_modos.visible = Rede.com_modos and titulo in [INICIO, TelaModos.TROCAR]
	_modos.pintar()
	_t_botao.visible = not (_modos.visible and titulo == INICIO)
	_t_modo.text = "Trocar de modo"
	_t_modo.visible = Rede.com_modos and titulo == "MENU"
	_t_nova.custom_minimum_size.x = 0      # os dois dividem a linha
	_t_modo.custom_minimum_size.x = 0
	_t_visitar.text = "Visitar fazendas"
	_t_dados.visible = Rede.ligada()
	_t_visitar.visible = Rede.ligada() and titulo in ["MENU", "VISITA", "WHEY TO A MILLION"]
	_t_prefs.visible = _t_visitar.visible
	if _modos.visible and (Rede.modo == "" or Partida.acabou()):      # visitar começa pela minha fazenda
		_t_visitar.visible = false
	_t_sair.visible = Rede.na_conta() and titulo in ["MENU", "VISITA", "WHEY TO A MILLION"]
	_prefs.fundo.visible = false
	_na_vitoria = false
	_t_medalha.visible = titulo.begins_with("PATENTE")
	_parar_passeio()
	_avisos.clear()
	if titulo in ["WHEY TO A MILLION", "FIM DA VISITA"] or Partida.acabou():      # o jogo é ao vivo: as outras telas não param a fábrica
		Partida.jogando = false
		get_tree().paused = true
	elif Partida.jogando:
		mundo.jogador.largar()
		mundo.jogador.cancelar()
	_loja.visible = false
	_skills.visible = false
	_patentes.visible = false
	_missoes.visible = false
	_fazendas.fundo.visible = false
	_falas.visible = false
	_ranking.visible = false
	_ajuda.visible = titulo in ["MENU", "WHEY TO A MILLION"]
	_t_crono.visible = titulo in ["MENU", "WHEY TO A MILLION", "NOVA PARTIDA?"] and Partida.tempo > 0.0 and Partida.modo != "livre" and not _modos.visible
	_pintar_crono()
	_t_titulo.text = titulo
	_t_texto.text = texto
	_t_botao.text = botao
	_tela.visible = true
	_jogo.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_conta.ver()


## Nova partida apaga a atual, então pede um segundo clique.
func _confirmar_nova() -> void:
	var volta := [_t_titulo.text, _t_texto.text, _t_botao.text, true]
	mostrar_tela("NOVA PARTIDA?", "Isto apaga a %s:  %s\n\n%sNão dá para desfazer." % ["sua fazenda do " + Rede.MODOS[Rede.modo] if Rede.com_modos else "partida atual", _resumo(), "A do outro modo não muda. " if Rede.com_modos else ""], "Voltar", true)
	_t_nova.text = "Apagar e começar"
	_t_dados.visible = false
	_antes = volta


const INICIO := "WHEY TO A MILLION"
const SAIR := "SAIR DA CONTA?"

func _confirmar_saida() -> void:
	var volta := [_t_titulo.text, _t_texto.text, _t_botao.text, true]
	var quem := Rede.usuario()
	mostrar_tela(SAIR, "%sA sua partida fica guardada na conta. Para continuar, entre de novo com o seu usuário e a sua senha.\n\nO jogo fecha e o lançador abre." % ("Você entrou como %s.\n\n" % quem if quem != "" else ""), "Voltar", true)
	if Rede.lancador() == "":
		_t_texto.text = _t_texto.text.trim_suffix("\n\nO jogo fecha e o lançador abre.")
	if Rede.nuvem._falhou != "":
		_t_texto.text += "\n\nATENÇÃO: a última cópia ainda não chegou à conta (%s). Ela continua neste computador." % Rede.nuvem._falhou
	_t_nova.text = "Sair da conta"
	_t_dados.visible = false
	_antes = volta


func _sair_da_conta() -> void:
	if _saindo:
		return
	_saindo = true
	_t_botao.disabled = true
	_t_nova.disabled = true
	_t_texto.text = "Guardando a sua partida e saindo..."
	mundo.salvar()
	await Rede.deixar_conta()      # fecha o jogo, ou abre a fazenda de novo sem a conta


func _voltar() -> void:
	if mundo.visitando:      # o menu da visita tem os botões dele
		abrir_menu()
	else:
		mostrar_tela.callv(_antes)


## O jogo é online e não tem pausa: a fábrica trabalha com o menu aberto.
func abrir_menu(extra := "") -> void:
	_premio = 0
	if mundo.visitando:
		mostrar_tela("VISITA", "Você está na fazenda de %s.\nA sua fábrica continua trabalhando enquanto você está aqui%s." % [Rede.visita.nome, ", e o cronômetro da corrida também" if Rede.meu_inicio > 0.0 else ""], "Continuar a visita", true)
		_t_nova.text = "Voltar para a minha fazenda"
		_t_visitar.text = "Visitar outra fazenda"
		_t_dados.visible = false
		return
	var salvou: bool = mundo.salvar()
	mostrar_tela("MENU", "%s%s" % ["A fábrica continua trabalhando. Partida salva\nProdução: %s   •   gargalo: %s" % [_potes_min(), mundo.gargalo()] if salvou else "ATENÇÃO: não consegui salvar. Veja se há espaço no disco", extra + ("\n" + Rede.estado_metricas() if Rede.ligada() else "") + ("\n" + Rede.nuvem.estado() if Rede.nuvem.estado() != "" else "")], "Continuar", true)


func _potes_min() -> String:
	var n := Partida.potes_por_minuto()
	return "%d %s por minuto" % [n, "pote" if n == 1 else "potes"]


func continuar() -> void:
	if _saindo or _entre.visible or _atualize.visible or _aberto.visible or _conta.visible or _passos.visible or _modos.ocupada():
		return
	if Rede.com_modos and Rede.modo == "" and not mundo.visitando:      # falta escolher o modo
		return
	if Partida.acabou():
		_modos.fim()
		return
	_premio = 0
	_parar_passeio()
	_tela.visible = false
	_jogo.visible = true
	get_tree().paused = false
	Partida.jogando = true
	if not longe:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _promover(n: int) -> void:
	mostrar_tela("PATENTE " + Dados.PATENTES[n].nome.to_upper(), "", "Ver a fazenda", true)
	_t_medalha.n = n
	_premio = n
	_na_vitoria = true
	_pintar_vitoria()


## O resultado do envio chega depois, com a tela já aberta.
func _pintar_vitoria() -> void:
	if not _na_vitoria or not _antes.is_empty() or _premio == 0:
		return
	var x: Dictionary = Dados.PATENTES[_premio]
	var t := "Você faturou %s%s!\nPrêmio: %s." % [Dados.dinheiro(x.meta), " em " + Dados.relogio(Partida.tempo_final) if _premio == 1 and Partida.modo != "livre" else "", x.premio]
	if _premio == 1 and Partida.modo != "livre":      # só o primeiro milhão conta para o ranking
		if Partida.fora != "" and Rede.nome != "":
			t += "\n\nEsta partida está fora do ranking: %s." % Rede.MOTIVOS.get(Partida.fora, "")
		elif Rede.resultado != "":
			t += "\n\n" + Rede.resultado
	if _premio == 1 and Partida.modo != "livre":
		t += "\n\nA corrida acabou, a fazenda não: continue jogando à vontade."
	elif _premio + 1 < Dados.PATENTES.size():
		t += "\n\nPróxima patente: %s, com %s." % [Dados.PATENTES[_premio + 1].nome, Dados.dinheiro(Dados.PATENTES[_premio + 1].meta)]
	else:
		t += "\n\nEsta é a patente mais alta. A partida continua."
	_t_texto.text = t


## A câmera voa até o prêmio, que sai do chão. A fábrica continua.
func _passear() -> void:
	var n := _premio
	_tela.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_passeio = Passeio.da_patente(mundo, n)
	_passeio.acabou.connect(continuar)
	mundo.paisagem.subir(n)


func _parar_passeio() -> void:
	if _passeio:
		_passeio.queue_free()
		_passeio = null
		mundo.jogador.olhar()


func abrir_loja(abrir: bool) -> void:
	_abrir(_loja, abrir)


func abrir_skills(abrir: bool) -> void:
	_sk_escolha = ""
	_viu_skills = _viu_skills or abrir
	_pintar_skills()
	_abrir(_skills, abrir)


func abrir_fazendas(abrir: bool) -> void:
	_abrir(_fazendas.fundo, abrir)
	if abrir:
		_fazendas.abrir()


func abrir_ranking(abrir: bool) -> void:
	_abrir(_ranking, abrir)
	if abrir:
		_ranking.abrir()


## A loja, as skills e o ranking não param o relógio.
func _abrir(painel: Control, abrir: bool) -> void:
	if abrir:
		Registro.anotar("abriu", {"k": {_loja: "loja", _skills: "skills", _patentes: "patentes", _missoes: "missoes", _fazendas.fundo: "fazendas", _prefs.fundo: "prefs", _ranking: "ranking"}[painel]})
		mundo.jogador.largar()
		mundo.jogador.cancelar()
	_loja.visible = abrir and painel == _loja
	_skills.visible = abrir and painel == _skills
	_patentes.visible = abrir and painel == _patentes
	_missoes.visible = abrir and painel == _missoes
	_fazendas.fundo.visible = abrir and painel == _fazendas.fundo
	_prefs.fundo.visible = abrir and painel == _prefs.fundo
	_falas.visible = false
	_ranking.visible = abrir and painel == _ranking
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if abrir or _tela.visible else Input.MOUSE_MODE_CAPTURED


func _input(e: InputEvent) -> void:
	if _em_dia.visible:      # as contas levam alguns segundos: nada mais responde até lá
		if e is InputEventKey:
			get_viewport().set_input_as_handled()
		return
	if _aberto.visible:
		if e is InputEventKey:
			get_viewport().set_input_as_handled()
		return
	if _atualize.visible:      # só dá para atualizar ou sair
		if e is InputEventKey and not _atualize.escrevendo():
			get_viewport().set_input_as_handled()
		return
	if _conta.visible or _entre.visible or _saindo:
		if e is InputEventKey:
			get_viewport().set_input_as_handled()
		return
	if _passeio:
		if (e is InputEventKey or e is InputEventMouseButton) and e.pressed and not e.is_echo():
			get_viewport().set_input_as_handled()
			continuar()
		return
	if not (e is InputEventKey and e.pressed and not e.echo):
		return
	if _fazendas.escrevendo():
		if e.physical_keycode == KEY_ESCAPE:
			abrir_fazendas(false)
			get_viewport().set_input_as_handled()
		return
	if _falas.visible:
		var n: int = e.physical_keycode - KEY_0
		if n >= 1 and n <= Dados.FALAS.size():
			mundo.sala.falar(n)
		if n >= 1 and n <= 9 or e.physical_keycode in [KEY_C, KEY_ESCAPE]:
			abrir_falas(false)
			get_viewport().set_input_as_handled()
			return
	if _porta.is_visible_in_tree() and e.physical_keycode in [KEY_Z, KEY_X]:
		mundo.sala.atender(e.physical_keycode == KEY_Z)
		get_viewport().set_input_as_handled()
		return
	if _pergunta_voz.is_visible_in_tree() and e.physical_keycode in [KEY_1, KEY_2]:
		Rede.definir_voz(e.physical_keycode == KEY_1)
		get_viewport().set_input_as_handled()
		return
	if _prefs.fundo.visible and e.physical_keycode in [KEY_O, KEY_ESCAPE]:
		abrir_preferencias(false)
		get_viewport().set_input_as_handled()
		return
	if _passos.visible:
		return
	if _jogador.visible:
		if e.physical_keycode == KEY_ESCAPE and Rede.respondeu:
			_jogador.fechar()
		return
	if e.physical_keycode == KEY_TAB and (not _tela.visible or _ranking.visible or _t_titulo.text == TelaModos.FIM and not _modos.ocupada()):
		abrir_ranking(not _ranking.visible)
		get_viewport().set_input_as_handled()
	elif e.physical_keycode == KEY_V and not _tela.visible:
		abrir_fazendas(not _fazendas.fundo.visible)
	elif e.physical_keycode == KEY_C and not _tela.visible and not _janela_aberta():
		abrir_falas(true)
	elif e.physical_keycode == KEY_O and not _tela.visible:
		abrir_preferencias(true)
	elif e.physical_keycode == KEY_N and not _tela.visible:
		trocar_microfone()
	elif mundo.visitando and e.physical_keycode in [KEY_B, KEY_K, KEY_P, KEY_M]:
		return      # só na minha fazenda
	elif e.physical_keycode == KEY_B and not _tela.visible:
		if _loja.visible:
			abrir_loja(false)
		elif mundo.na_loja(true):
			abrir_loja(true)
	elif e.physical_keycode == KEY_K and not _tela.visible:
		abrir_skills(not _skills.visible)
	elif e.physical_keycode == KEY_P and not _tela.visible and Partida.modo == "corrida":
		avisar("As patentes são do Modo livre. No Speed run, o que vale é o tempo")
	elif e.physical_keycode == KEY_P and not _tela.visible:
		abrir_patentes(not _patentes.visible)
	elif e.physical_keycode == KEY_M and not _tela.visible:
		abrir_missoes(not _missoes.visible)
	elif e.physical_keycode == KEY_ESCAPE:
		if _janela_aberta():
			abrir_loja(false)
		elif _modos.ocupada():
			pass
		elif acoes.has("voltar"):
			(acoes.voltar as Callable).call()
		elif not _antes.is_empty():
			_voltar()
		elif _tela.visible and Partida.tempo > 0.0:
			continuar()
		elif not _tela.visible:
			abrir_menu()


func _janela_aberta() -> bool:
	return _loja.visible or _skills.visible or _patentes.visible or _missoes.visible or _ranking.visible or _fazendas.fundo.visible or _prefs.fundo.visible


func _notification(o: int) -> void:
	if not is_node_ready() or DisplayServer.get_name() == "headless":
		return
	if o == NOTIFICATION_APPLICATION_FOCUS_OUT:
		afastar()
	elif o == NOTIFICATION_APPLICATION_FOCUS_IN:
		chegar()


## O jogador está diante da fazenda, e não no menu, vendo um prêmio ou em outra janela.
func presente() -> bool:
	return Partida.jogando and not longe and not _tela.visible and not _passeio


## O jogador foi para outra janela. A fábrica continua.
func afastar() -> void:
	if longe:
		return
	longe = true
	# o sistema segura a imagem de uma janela escondida, e isso atrasaria a fábrica
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 30
	if Partida.jogando:
		mundo.jogador.largar()
		mundo.jogador.cancelar()
		mundo.salvar(false)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func chegar() -> void:
	if not longe:
		return
	longe = false
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	Engine.max_fps = 0
	if Partida.jogando and not _tela.visible and not _janela_aberta():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## Cada aviso fica 3 segundos. Com outro esperando, passa a vez depois de 1,8.
func avisar(t: String, seg := AVISO_S) -> void:
	if Partida.pondo_em_dia:      # o que aconteceu com o jogador fora vem num resumo só, no fim
		return
	var venda := t.begins_with("Venda:")      # são muitas: só a última interessa, e ela não segura as outras
	if _aviso_t <= 0.0 or t == _aviso.text or seg > AVISO_S or venda and _aviso.text.begins_with("Venda:"):
		_aviso.text = t
		if _avisos.is_empty() or seg > AVISO_S:
			_aviso_t = seg
	elif t not in _avisos:
		if venda:
			_avisos.assign(_avisos.filter(func(x: String) -> bool: return not x.begins_with("Venda:")))
		_avisos.append(t)
		if _avisos.size() > 4:      # os mais novos importam mais
			_avisos.pop_front()


const AVISO_S := 3.0
const AVISO_VEZ_S := 1.2

func _passar_avisos(dt: float) -> void:
	if _aviso_t > 0.0:
		_aviso_t -= dt
	if _avisos and _aviso_t <= AVISO_VEZ_S:
		_aviso.text = _avisos.pop_front()
		_aviso_t = AVISO_S
	_aviso.visible = _aviso_t > 0.0


func _process(dt: float) -> void:
	_prefs.passar()
	_pintar_crono()
	get_viewport().disable_3d = _tela.visible and Partida.jogando      # o menu cobre tudo: sobra força para a fábrica
	if not _jogo.visible:
		return
	_mapa.quem = mundo.jogador
	_pintar_voz()
	_ouvi_t -= dt
	_ouvi.visible = _ouvi_t > 0.0
	_fazendas.passar(dt)
	if mundo.visitando:
		_pintar_dia()
		_pintar_visita()
		_passar_avisos(dt)
		_dica.visible = mundo.jogador.na_porta() and not _janela_aberta()
		if _dica.visible:
			_dica.text = mundo.jogador.dica()
		_chama.visible = false
		_feita.visible = false
		return
	_fat.text = Dados.dinheiro(Partida.faturamento)
	var n := Partida.patente()
	_medalha.n = n
	_medalha.visible = Partida.modo != "corrida"
	_patente.text = "PATENTE " + Dados.PATENTES[n].nome.to_upper() if _medalha.visible else "SPEED RUN"
	var de: float = Dados.PATENTES[n].meta
	var ate: float = Dados.PATENTES[mini(n + 1, Dados.PATENTES.size() - 1)].meta
	_barra.max_value = maxf(1.0, ate - de)
	_barra.value = Partida.faturamento - de if ate > de else 1.0
	_saldo.text = Dados.dinheiro(Partida.saldo)
	_saldo.add_theme_color_override("font_color", Color("ff9c8f") if Partida.saldo < 0 else Color.WHITE)
	_de_quanto.text = "Meta: " + Dados.dinheiro(ate) if n == 0 and Partida.modo != "livre" else "%s com %s" % [Dados.PATENTES[n + 1].nome, Dados.dinheiro(ate)] if ate > de else "Patente máxima"
	for c: String in ["Ordenha", "Ração"]:
		_custos[c].text = "−%s por min" % Dados.dinheiro(Partida.custo_min(c))
	_custos["No caminhão"].text = "+%s" % Dados.dinheiro(mundo.caminhoes.reduce(func(n: float, c: Caminhao) -> float: return n + c.rende(), 0.0))
	_pintar_dia()
	var livres := Partida.pontos_livres()
	var pulso := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.005)
	var janela := _janela_aberta()
	_feita_t -= dt
	_feita.visible = _feita_t > 0.0 and not janela
	_chama.visible = livres > 0 and not _viu_skills and not janela and not _feita.visible
	_chama_t.text = "VOCÊ GANHOU %s!" % ("1 SKILL" if livres == 1 else "%d SKILLS" % livres)
	_chama.modulate.a = 0.82 + 0.18 * pulso
	_barra_f.pintar(mundo.jogador.ferramenta, dt)
	_dica.text = mundo.jogador.dica()
	_dica.visible = _dica.text != "" and not janela
	_perto_loja.visible = not janela and not mundo.visitando and mundo.jogador.construindo == "" and mundo.na_loja()
	if _loja.visible and not mundo.na_loja():
		abrir_loja(false)
	_passar_avisos(dt)
	if _loja.visible:
		_pintar_loja()
	if _missoes.visible:
		_pintar_missao()


func _pintar_crono() -> void:
	var fim := Partida.tempo_final > 0.0
	var t := Dados.relogio(Partida.cronometro())
	_crono_t.text = "META BATIDA EM" if fim else "TEMPO ATÉ $ 1 MILHÃO"
	_crono.text = t
	_t_crono.text = "Meta batida em " + t if fim else "Cronômetro: " + t


func _pintar_dia() -> void:
	var h := Partida.hora()
	_dia.text = "Dia %d   •   %02d:%02d" % [Partida.dia(), int(h), int(fmod(h, 1.0) * 60.0)]
