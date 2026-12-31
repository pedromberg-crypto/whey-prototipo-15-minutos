class_name TelaPreferencias
extends RefCounted
## Tecla O, ou pelo menu: a voz geral, os volumes, o microfone, quem silenciar e o mapa para o mentor.

var hud: Hud
var fundo: Control
var _voz: Button
var _mic: Button
var _mapa: Button
var _passos: Button
var _volume := HSlider.new()
var _sons := HSlider.new()
var _aparelho := OptionButton.new()
var _nivel := ProgressBar.new()
var _teste: Label
var _lista: VBoxContainer
var _feita := []


func _init(h: Hud) -> void:
	hud = h
	var j := hud._cortina(func() -> void: hud.abrir_preferencias(false), "PREFERÊNCIAS", "O")
	fundo = j[0]
	var c := HBoxContainer.new()
	c.add_theme_constant_override("separation", 32)
	j[1].add_child(c)
	var esq := VBoxContainer.new()
	esq.custom_minimum_size = Vector2(500, 430)
	esq.add_theme_constant_override("separation", 12)
	c.add_child(esq)
	Estilo.texto(esq, "CONVERSA POR VOZ", 18, Estilo.TINTA, true)
	_voz = _chave(esq, "Voz geral", "Ouvir e falar com quem está a até 10 metros", func() -> void: Rede.definir_voz(not Rede.voz))
	_mic = _chave(esq, "Meu microfone", "Desligado, você só ouve. Tecla N", func() -> void: hud.trocar_microfone())
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 16)
	g.add_theme_constant_override("v_separation", 12)
	esq.add_child(g)
	_barra(g, _sons, "Sons do jogo", 1.0)
	_sons.value_changed.connect(func(x: float) -> void: Rede.volume_sons = x)
	_sons.drag_ended.connect(func(_m: bool) -> void:
		Rede.gravar()
		Som.tela("comprar"))
	_barra(g, _volume, "Volume das vozes", 2.0)
	_volume.value_changed.connect(func(x: float) -> void: Rede.volume_voz = x)
	_volume.drag_ended.connect(func(_m: bool) -> void: Rede.gravar())
	Estilo.texto(g, "Aparelho", 16, Estilo.TINTA, true)
	Estilo.botao(_aparelho, Color("a07a4c"), 15)
	_aparelho.custom_minimum_size = Vector2(300, 40)
	_aparelho.clip_text = true
	_aparelho.fit_to_longest_item = false
	_aparelho.item_selected.connect(func(i: int) -> void:
		Rede.aparelho = _aparelho.get_item_metadata(i)
		Rede.gravar()
		hud.mundo.voz.trocar_mic())
	g.add_child(_aparelho)
	Estilo.texto(g, "Teste", 16, Estilo.TINTA, true)
	_nivel.show_percentage = false
	_nivel.max_value = 1.0
	_nivel.custom_minimum_size = Vector2(300, 18)
	_nivel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_nivel.add_theme_stylebox_override("background", Estilo.caixa(Estilo.BEIRA, 6, 0))
	_nivel.add_theme_stylebox_override("fill", Estilo.caixa(Estilo.VERDE, 6, 0))
	g.add_child(_nivel)
	_teste = Estilo.texto(esq, "", 15, Estilo.TINTA_2, false, true)
	var dir := VBoxContainer.new()
	dir.custom_minimum_size.x = 430
	dir.add_theme_constant_override("separation", 12)
	c.add_child(dir)
	Estilo.texto(dir, "PESSOAS", 18, Estilo.TINTA, true)
	var r := ScrollContainer.new()
	r.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	r.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dir.add_child(r)
	_lista = VBoxContainer.new()
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista.add_theme_constant_override("separation", 8)
	r.add_child(_lista)
	Estilo.texto(dir, "MENTOR (EM BREVE)", 18, Estilo.TINTA, true)
	_mapa = _chave(dir, "Mapa da fazenda", "Vai sem o seu nome, para ele aprender", func() -> void: Rede.definir_mapa(not Rede.mapa))
	Estilo.texto(dir, "REGISTRO DE AÇÕES", 18, Estilo.TINTA, true)
	_passos = _chave(dir, "As minhas ações", "Sem o seu nome. Desligar apaga", func() -> void: Rede.definir_passos(not Rede.passos))
	fundo.visible = false


func _barra(g: Control, b: HSlider, nome: String, ate: float) -> void:
	Estilo.texto(g, nome, 16, Estilo.TINTA, true)
	b.max_value = ate
	b.step = 0.05
	b.custom_minimum_size = Vector2(300, 28)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_stylebox_override("slider", Estilo.caixa(Estilo.BEIRA, 5, 5))
	b.add_theme_stylebox_override("grabber_area", Estilo.caixa(Estilo.VERDE, 5, 5))
	b.add_theme_stylebox_override("grabber_area_highlight", Estilo.caixa(Estilo.VERDE, 5, 5))
	g.add_child(b)


func _chave(pai: Control, nome: String, texto: String, muda: Callable) -> Button:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Estilo.caixa(Estilo.CARTAO, 10, 10, Estilo.BEIRA, 3))
	pai.add_child(p)
	var h := HBoxContainer.new()
	p.add_child(h)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 0)
	h.add_child(v)
	Estilo.texto(v, nome, 18, Estilo.TINTA, true)
	Estilo.texto(v, texto, 14, Estilo.TINTA_2)
	var b := Button.new()
	b.custom_minimum_size = Vector2(140, 44)
	b.pressed.connect(func() -> void:
		muda.call()
		_pintar())
	h.add_child(b)
	return b


func abrir() -> void:
	_volume.set_value_no_signal(Rede.volume_voz)
	_sons.set_value_no_signal(Rede.volume_sons)
	_aparelho.clear()
	for a in AudioServer.get_input_device_list():
		_aparelho.add_item("Padrão do computador" if a == "Default" else a)
		_aparelho.set_item_metadata(_aparelho.item_count - 1, a)
		if a == Rede.aparelho or (a == "Default" and Rede.aparelho == ""):
			_aparelho.select(_aparelho.item_count - 1)
	_feita = []
	_pintar()


func passar() -> void:
	if not fundo.visible:
		return
	var z: Voz = hud.mundo.voz
	_nivel.value = pow(z.nivel, 0.5)
	_teste.text = "Ligue a voz e o microfone para testar." if not (Rede.voz and Rede.microfone) else "Não consegui abrir o microfone. Veja se ele está ligado e escolha outro aparelho." if z.sem_mic else "Fale: a barra verde precisa se mexer. Com caixa de som, os outros podem ouvir eco; prefira fone."
	if _gente() != _feita:
		_pintar()


## Quem está aqui agora e, depois, quem foi silenciado antes.
func _gente() -> Array:
	var r := []
	for j: String in hud.mundo.sala.gente:
		r.append([j, hud.mundo.sala.gente[j].nome, true, Rede.mudos.has(j)])
	for j: String in Rede.mudos:
		if not hud.mundo.sala.gente.has(j):
			r.append([j, Rede.mudos[j], false, true])
	return r


func _pintar() -> void:
	for x: Array in [[_voz, Rede.voz], [_mic, Rede.microfone]]:
		x[0].text = "LIGADO" if x[1] and x[0] == _mic else "LIGADA" if x[1] else "DESLIGADO" if x[0] == _mic else "DESLIGADA"
		Estilo.botao(x[0], Estilo.VERDE if x[1] else Estilo.CINZA, 16)
	_mapa.text = "LIGADO" if Rede.mapa else "DESLIGADO"
	Estilo.botao(_mapa, Estilo.VERDE if Rede.mapa else Estilo.CINZA, 16)
	_passos.text = "LIGADO" if Rede.passos else "DESLIGADO"
	Estilo.botao(_passos, Estilo.VERDE if Rede.passos else Estilo.CINZA, 16)
	_feita = _gente()
	for f in _lista.get_children():
		f.queue_free()
	if _feita.is_empty():
		Estilo.texto(_lista, "Ninguém na fazenda agora. Quando alguém chegar, aparece aqui, e você pode silenciar só essa pessoa.", 16, Estilo.TINTA_2, false, true)
	for x: Array in _feita:
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", Estilo.caixa(Estilo.CARTAO, 10, 8, Estilo.BEIRA, 3))
		_lista.add_child(p)
		var h := HBoxContainer.new()
		p.add_child(h)
		var v := VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_theme_constant_override("separation", 0)
		h.add_child(v)
		Estilo.texto(v, x[1], 17, Estilo.TINTA, true)
		Estilo.texto(v, ("Silenciado" if x[3] else "Você ouve esta pessoa") + ("" if x[2] else ", não está aqui agora"), 14, Estilo.TINTA_2)
		var b := Button.new()
		b.text = "Voltar a ouvir" if x[3] else "Silenciar"
		b.custom_minimum_size = Vector2(150, 42)
		Estilo.botao(b, Estilo.VERDE if x[3] else Color("b4452f"), 15)
		b.pressed.connect(func() -> void: hud.mundo.sala.silenciar(x[0], x[1], not x[3]))
		h.add_child(b)
