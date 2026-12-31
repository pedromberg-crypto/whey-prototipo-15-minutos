class_name TelasProto
extends CanvasLayer
## As telas do protótipo: placar, dicas, loja, escolha do ingrediente e resultado.

var jogo: Prototipo
var _raiz := Control.new()
var _dinheiro: Label
var _relogio: Label
var _meta: Label
var _meta_barra := ProgressBar.new()
var _rodape: VBoxContainer
var _acao: PanelContainer     # o que dá para fazer com o que está na frente
var _acao_linha: HBoxContainer
var _acao_era := ""
var _vagas: Array[Dictionary] = []
var _ritmo := ProgressBar.new()
var _ritmo_nome: Label
var _aviso: Label
var _aviso_t := 0.0
var _mira: Label
var _mapa: MiniMapa
var _faixa: VBoxContainer
var _fabrica: Control
var _meta_fabrica: Label
var _saindo: Label
var _partes := {}
var _faixa_tween: Tween
var _janela: Control
var _qual := ""
var _mexer := ProgressBar.new()


func _ready() -> void:
	_raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_raiz)
	# canto de cima, à esquerda: dinheiro e a próxima compra
	var c := _cartao(Vector2(20, 18))
	_dinheiro = Estilo.texto(c, "$ 0", 34, Estilo.VERDE, true)
	_meta = Estilo.texto(c, "", 16, Estilo.TINTA)
	_barra(_meta_barra, Estilo.OURO, 230)
	c.add_child(_meta_barra)
	# à direita: o relógio
	var r := _cartao(Vector2.ZERO)
	r.get_parent().set_anchors_preset(Control.PRESET_TOP_RIGHT)
	r.get_parent().grow_horizontal = Control.GROW_DIRECTION_BEGIN
	r.get_parent().offset_right = -20
	r.get_parent().offset_left = -20
	r.get_parent().offset_top = 18
	_relogio = Estilo.texto(r, "00:00", 28, Estilo.TINTA, true)
	_montar_fabrica()
	_montar_rodape()
	_montar_mapa()
	_mira = Estilo.texto(_raiz, "•", 22, Color.WHITE)
	_centro(_mira, 0)
	_barra(_mexer, Estilo.OURO, 260)
	_raiz.add_child(_mexer)
	_centro(_mexer, 118)
	_barra(_ritmo, Color("e8742a"), 260)
	_raiz.add_child(_ritmo)
	_centro(_ritmo, 92)
	_ritmo_nome = Estilo.etiqueta(_raiz, "", 16, Color(0.16, 0.1, 0.06, 0.86))
	_centro(_ritmo_nome, 66)
	_aviso = Estilo.etiqueta(_raiz, "", 19, Color("8a5a00"))
	_centro(_aviso, -170)
	_aviso.visible = false
	_faixa = VBoxContainer.new()
	_faixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(_faixa)
	_centro(_faixa, -245)
	_faixa.visible = false
	if not jogo.robo:
		inicio()


## O mini mapa do jogo, com a vaca, a venda e a cozinha. O círculo amarelo é o mesmo destino da seta amarela.
func _montar_mapa() -> void:
	_mapa = MiniMapa.new()
	_mapa.quem = jogo.jogador
	_mapa.marcas = func() -> Array:
		var l := [{"pos": Prototipo.VENDA, "icone": "venda", "cor": Estilo.VERDE, "preso": true}]
		for p: Vector3 in ([] if jogo.sem_vaca else [jogo.vaca_em(Vector3.ZERO)]) + jogo.linhas.vacas.keys().map(func(q: String) -> Vector3: return jogo.linhas.pecas[q].position):
			l.append({"pos": p, "icone": "vaca", "cor": Color("7a4b28"), "preso": true})
		if jogo.tem.has("panela"):
			l.append({"pos": Prototipo.FOGAO, "icone": "panela", "cor": Color("c4622a"), "preso": true})
		l.append_array(jogo.e2.no_mapa())
		return l
	_mapa.alvo = jogo.destino
	_raiz.add_child(_mapa)
	_mapa.offset_top -= 135.0      # acima das dicas do rodapé, que são largas
	_mapa.offset_bottom -= 135.0


## Rodapé fixo: a ação do momento, as ferramentas com os números e os comandos gerais.
func _montar_rodape() -> void:
	_rodape = VBoxContainer.new()
	_rodape.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rodape.add_theme_constant_override("separation", 7)
	_raiz.add_child(_rodape)
	_rodape.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 10)
	_rodape.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_rodape.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_acao = _faixa_escura(_rodape)
	_acao_linha = _acao.get_child(0)
	var h := HBoxContainer.new()
	h.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 8)
	_rodape.add_child(h)
	for i in Prototipo.FERRAMENTAS.size():
		var p := PanelContainer.new()
		p.custom_minimum_size = Vector2(150, 0)
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(p)
		var v := VBoxContainer.new()
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_theme_constant_override("separation", 2)
		p.add_child(v)
		var nome := Estilo.texto(v, "%d  %s" % [i + 1, Prototipo.FERRAMENTAS[i].nome], 16, Estilo.TINTA, true)
		nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var carga := Estilo.texto(v, "", 14, Estilo.TINTA_2)
		carga.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var barra := ProgressBar.new()
		_barra(barra, Color("fffdf2"), 120)
		barra.custom_minimum_size.y = 8
		v.add_child(barra)
		_vagas.append({"painel": p, "carga": carga, "barra": barra})
	var geral := _faixa_escura(_rodape)
	for t: Array in [["W A S D", "Andar"], ["Shift", "Correr"], ["Espaço", "Pular"], ["Números", "Trocar ferramenta"], ["Esc", "Pausa"]]:
		_comando(geral.get_child(0), t[0], t[1], 13)


## O painel da fábrica: quanto cada parte aguenta por minuto. A mais fraca fica em vermelho.
func _montar_fabrica() -> void:
	var c := _cartao(Vector2(20, 142))
	_fabrica = c.get_parent()
	_saindo = Estilo.texto(c, "", 16, Estilo.TINTA, true)
	for q: String in ["Leite", "Ovos", "Misturador", "Caminhonete"]:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		c.add_child(h)
		var n := Estilo.texto(h, q, 15, Estilo.TINTA)
		n.custom_minimum_size.x = 96
		var b := ProgressBar.new()
		_barra(b, Estilo.VERDE, 96)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(b)
		var v := Estilo.texto(h, "", 15, Estilo.TINTA, true)
		v.custom_minimum_size.x = 28
		_partes[q] = {"nome": n, "barra": b, "vale": v}
	_meta_fabrica = Estilo.texto(c, "", 13, Estilo.TINTA_2)


func _atualizar_fabrica() -> void:
	_fabrica.visible = jogo.tem.has("fabrica") and not jogo.parado
	if not _fabrica.visible:
		return
	_fabrica.position.y = _meta_barra.get_parent().get_parent().get_rect().end.y + 8.0      # logo abaixo do dinheiro
	_saindo.text = "Saindo agora: %d por minuto" % jogo.linhas.feitos.size()
	var ts := jogo.linhas.taxas()
	var pior := jogo.linhas.gargalo()
	var meta := jogo.linhas.meta()
	_meta_fabrica.text = "Vale %s por minuto\nMeta: %s" % [Dados.dinheiro(roundf(jogo.milho.valor() / 100.0) * 100.0), Dados.dinheiro(Milho.META)] if jogo.milho.aberto() else "Potes por minuto. Meta: %d" % int(meta)
	for q: String in _partes:
		var p: Dictionary = _partes[q]
		p.vale.text = str(roundi(ts[q]))
		p.barra.value = ts[q] / meta
		var cor := Color("b4452f") if q == pior else Estilo.VERDE if ts[q] >= meta - 0.5 else Color("c98a1b")
		if p.get("cor") != cor:
			p.cor = cor
			p.barra.add_theme_stylebox_override("fill", Estilo.caixa(cor, 7, 0))
			p.nome.add_theme_color_override("font_color", cor if q == pior else Estilo.TINTA)


func _faixa_escura(pai: Node) -> PanelContainer:
	var p := PanelContainer.new()
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", Estilo.caixa(Color(0.16, 0.1, 0.06, 0.86), 10, 6))
	pai.add_child(p)
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 8)
	p.add_child(h)
	return p


## Uma tecla desenhada e o que ela faz. Sem tecla, é só um recado.
func _comando(pai: Node, tecla: String, faz: String, tam: int) -> void:
	if tecla != "":
		Estilo.etiqueta(pai, tecla, tam, Estilo.PAPEL, Estilo.TINTA)
	var l := Estilo.texto(pai, faz + "  ", tam, Color.WHITE if tecla != "" else Estilo.OURO, true)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER


func _atualizar_rodape() -> void:
	_rodape.visible = not jogo.parado
	for i in _vagas.size():
		var f: Dictionary = Prototipo.FERRAMENTAS[i]
		var v := _vagas[i]
		var livre := jogo.tem_ferramenta(f)
		var na_mao: bool = jogo.ferramenta == f.id
		if v.get("era") != [livre, na_mao]:
			v.era = [livre, na_mao]
			v.painel.add_theme_stylebox_override("panel", Estilo.caixa(Estilo.CARTAO if na_mao else Estilo.PAPEL, 10, 7, Estilo.OURO if na_mao else Estilo.MADEIRA, 4))
			v.painel.modulate.a = 1.0 if na_mao else 0.9 if livre else 0.68
		v.painel.visible = livre or not f.id in Linhas.LIGA      # os dois só aparecem na etapa deles
		v.barra.visible = livre and f.id not in ["corda", "cano", "esteira"]
		if not livre:
			v.carga.text = "Compre na venda"
		elif f.id == "corda":
			v.carga.text = "Muda de lugar"
		elif f.id in Linhas.LIGA:
			v.carga.text = "%s por metro" % Dados.dinheiro(Linhas.PRECO_METRO)
		elif f.id == "cesta":
			v.carga.text = "%d de %d ovos" % [jogo.e2.ovos_cesta, jogo.e2.cabe_cesta()]
			v.barra.value = float(jogo.e2.ovos_cesta) / jogo.e2.cabe_cesta()
		elif f.id == "caixa":
			v.carga.text = "%d de %d potes" % [jogo.potes, jogo.cabe_caixa()]
			v.barra.value = float(jogo.potes) / jogo.cabe_caixa()
		else:
			v.carga.text = "%s de %s" % [Prototipo.litros(snappedf(jogo.cargas[f.id], 0.1)), Prototipo.litros(jogo.cabe_em(f.id))]
			v.barra.value = jogo.cargas[f.id] / jogo.cabe_em(f.id)
	var cs := _comandos()
	var m := jogo.melhoria_aqui()
	if m:
		var falta: float = m.preco - jogo.dinheiro
		cs.append(["Segure T", "%s: %s" % [m.nome, Dados.dinheiro(m.preco)]] if falta <= 0.0 else ["", "%s: faltam %s" % [m.nome, Dados.dinheiro(ceilf(falta))]])
	if str(cs) != _acao_era:
		_acao_era = str(cs)
		for c in _acao_linha.get_children():
			_acao_linha.remove_child(c)
			c.queue_free()
		for c: Array in cs:
			_comando(_acao_linha, c[0], c[1], 19)
	_acao.visible = not cs.is_empty()


func _cartao(pos: Vector2) -> VBoxContainer:
	var p := PanelContainer.new()
	var s := Estilo.caixa(Estilo.PAPEL, 14, 12, Estilo.MADEIRA, 4)
	p.add_theme_stylebox_override("panel", s)
	p.position = pos
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	p.add_child(v)
	return v


func _barra(b: ProgressBar, cor: Color, larg: float) -> void:
	b.custom_minimum_size = Vector2(larg, 14)
	b.show_percentage = false
	b.max_value = 1.0
	b.step = 0.001
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_theme_stylebox_override("background", Estilo.caixa(Color("5b4632"), 7, 0))
	b.add_theme_stylebox_override("fill", Estilo.caixa(cor, 7, 0))


func _centro(c: Control, y: float) -> void:
	c.set_anchors_preset(Control.PRESET_CENTER)
	c.grow_horizontal = Control.GROW_DIRECTION_BOTH
	c.grow_vertical = Control.GROW_DIRECTION_BOTH
	c.offset_top = y
	c.offset_bottom = y
	c.offset_left = 0
	c.offset_right = 0


func _process(dt: float) -> void:
	_dinheiro.text = Dados.dinheiro(floorf(jogo.dinheiro))
	_relogio.text = Prototipo.relogio(jogo.tempo)
	var prox := jogo.proxima()
	var solto := jogo.linhas.faltam() if jogo.tem.has("deposito") else []
	if solto:
		_meta.text = "Falta%s %d %s. Ligue %s\n%s" % ["m" if solto.size() > 1 else "", solto.size(), "ligações" if solto.size() > 1 else "ligação", "o cano" if solto[0] in Linhas.LIGA.cano else "a esteira", Linhas.trajeto(solto[0][0], solto[0][1])]
		_meta_barra.value = 1.0 - solto.size() / float(solto.size() + jogo.linhas.ligadas())
	elif jogo.milho.escolhe():
		_meta.text = "Escolha na venda: moinho de ração, $ 8.000,\nou extratora, $ 15.000"
		_meta_barra.value = jogo.dinheiro / 15000.0
	elif jogo.loja_aberta and prox.is_empty():
		_meta.text = {"parada": "Caminhonete: %d de %d potes" % [jogo.e2.carga.size(), jogo.e2.cabe_caminhao()], "indo": "A caminhonete está indo", "fora": "A caminhonete está na cidade", "voltando": "A caminhonete está voltando"}[jogo.e2.caminhao]
		_meta_barra.value = jogo.e2.carga.size() / float(jogo.e2.cabe_caminhao())
	elif not jogo.loja_aberta:
		_meta.text = "Venda 20 L de leite: %d de 20" % int(jogo.vendido)
		_meta_barra.value = jogo.vendido / Prototipo.META_LOJA
	else:
		_meta.text = "Próxima: %s, %s%s" % [prox.nome, Dados.dinheiro(prox.preco), "\nÉ %s, segurando T" % Prototipo.lugar_de(prox) if Prototipo.lugar_de(prox) else ""]
		_meta_barra.value = jogo.dinheiro / prox.preco
	_atualizar_fabrica()
	_atualizar_rodape()
	var clicando := jogo.alvo == "fogao" and jogo.na_panela > 0.0 or (jogo.alvo == "vaca" or jogo.linhas.vacas.has(jogo.alvo)) and jogo.cabe() > 0.0 and not jogo.cheio()
	_ritmo.visible = clicando and not jogo.parado
	_ritmo.value = jogo.ritmo
	_ritmo_nome.visible = _ritmo.visible
	_ritmo_nome.text = "RITMO MÁXIMO!" if jogo.ritmo > 0.85 else "Ritmo +%d%%" % roundi(jogo.ritmo * Prototipo.RITMO_BONUS * 100.0)
	_mira.visible = not jogo.parado
	_mapa.visible = not jogo.parado
	_mexer.visible = (jogo.segurando > 0.0 or jogo.alvo == "fogao" and jogo.na_panela > 0.0) and not jogo.parado
	_mexer.value = jogo.segurando / Prototipo.SEGURAR_S if jogo.segurando > 0.0 else jogo.mexido
	_aviso_t -= dt
	_aviso.visible = _aviso_t > 0.0 and not jogo.parado


## O que dá para fazer agora: [tecla, ação]. Muda com o que está na frente e com o que está na mão.
func _comandos() -> Array:
	const ALTERNA := "Mouse: esquerdo, direito"
	if jogo.movendo and jogo.levando != "vaca":
		return [["E", "Pôr aqui"] if jogo.cabe_aqui else ["", "Aqui não cabe"], ["R", "Girar"], ["Botão direito", "Devolver ao lugar"]]
	if jogo.curral_na_frente():
		return [["E", "Pôr as %d vacas no curral, para ficar" % jogo.quantas_vacas()], ["Botão direito", "Devolver ao lugar"]]
	if jogo.movendo:
		var c := roundi(jogo.e2.capim_em(jogo.vaca_em()) * 100.0)
		return [["E", "Pôr aqui" + (": pote +%d%% com este capim" % c if jogo.tem.has("ordenhadeira") else "")] if jogo.cabe_aqui else ["", "Aqui não cabe"], ["R", "Girar"], ["Botão direito", "Devolver ao lugar"]]
	var f := jogo.ferramenta
	var cs := []
	if jogo.linhas.tipo_na_mao() and jogo.alvo not in ["venda", "porta"]:
		return jogo.linhas.comandos()
	if Linhas.tipo_de(jogo.alvo) in ["lavoura", "silo", "moinho", "extratora"]:
		return [["E", "Levar para outro lugar"]] if f == "corda" else jogo.milho.comandos(jogo.alvo)
	match jogo.alvo:
		"porta":
			return [["E", "Sair de casa" if jogo.paisagem.dentro else "Entrar em casa"]]
		"vaca":
			if f == "corda":
				return [["E", "Levar a vaca para outro lugar"], ["1", "Balde"]]
			if f in ["caixa", "cesta"] and not jogo.tem.has("ordenhadeira"):
				return [["1", "Pegar o balde"], ["4", "Mudar a vaca de lugar"]]
			if jogo.cheio():
				return [["", "Cheio! É só andar até a %s: o leite vai com você" % ("cozinha" if jogo.tem.has("panela") else "venda")]]
			if jogo.tem.has("curral"):
				return [["E", "Pegar %s do latão" % Prototipo.litros(floorf(jogo.tanque))], [ALTERNA, "Ordenhar"], ["4", "Levar as vacas para o curral"]]
			if jogo.tem.has("ordenhadeira"):
				return [["E", "Pegar %s do latão" % Prototipo.litros(floorf(jogo.tanque))], [ALTERNA, "Ordenhar"], ["4", "Mudar de lugar: capim +%d%%, até +%d%%" % [roundi(jogo.e2.capim_em(jogo.vaca_em()) * 100.0), roundi(Etapa2.CAPIM_BONUS * 100.0)]]]
			return [[ALTERNA, "Ordenhar: quanto mais rápido, mais leite"], ["4", "Mudar a vaca de lugar"]]
		"venda":
			if jogo.carregado():
				cs.append(["E", "Vender por %s" % Dados.dinheiro(jogo.valor_na_mao())])
				if jogo.loja_aberta:
					cs.append(["B", "Loja"])
			elif jogo.loja_aberta:
				cs.append(["E", "Abrir a loja"])
			cs.append_array(_outras_cargas(0.01, true))
			return cs if cs else [["", "Traga leite para vender"]]
		"fogao":
			if not jogo.tem.has("panela"):
				return [["", "O fogão está sem panela. A venda tem"]]
			var l := jogo.por_na_panela()
			var ovos := jogo.e2.ovos_para(jogo.na_panela + l) if jogo.na_panela + l > 0.0 else jogo.e2.ovos_que_cabem()
			var diz_ovos := "%d %s" % [ovos, "ovo" if ovos == 1 else "ovos"]
			if jogo.potes_balcao > 0 and f == "caixa" and jogo.potes < jogo.cabe_caixa():
				cs.append(["E", "Pegar os potes"])
			elif l > 0.0 and ovos > 0:
				cs = [["E", "Pôr %s e %s" % [Prototipo.litros(l), diz_ovos]], ["Q", "Só leite"], ["F", "Só ovos"]]
			elif l > 0.0:
				cs.append(["E", "Pôr %s" % Prototipo.litros(l)])
			elif ovos > 0:
				cs.append(["E", "Pôr %s" % diz_ovos])
			elif jogo.potes_balcao > 0 and jogo.potes < jogo.cabe_caixa():
				cs.append(["E", "Pegar os potes"])
			if jogo.na_panela > 0.0:
				cs.append([ALTERNA, "Acelerar" if jogo.tem.has("mexedor") else "Mexer: quanto mais rápido, antes fica pronto"])
			if cs.is_empty() and jogo.potes > 0:
				cs.append(["", "Leve os potes para a venda" + (" ou para a caminhonete" if jogo.tem.has("caminhonete") else "")])
			return cs if cs else [["", "Traga 10 L de leite para cada pote"]]
		"galinheiro":
			if f == "corda":
				return [["E", "Levar o galinheiro para outro lugar"]]
			if jogo.e2.ovos_cesta >= jogo.e2.cabe_cesta():
				return [["", "Cesta cheia: leve até a cozinha"], ["4", "Mudar de lugar"]]
			return [["E", "Pegar %d %s" % [jogo.e2.ovos_ninho, "ovo" if jogo.e2.ovos_ninho == 1 else "ovos"]], ["4", "Mudar de lugar"]] if jogo.e2.ovos_ninho > 0 else [["", "Espere: sai um ovo a cada %s segundos" % str(jogo.e2.ovo_s()).trim_suffix(".0").replace(".", ",")], ["4", "Mudar de lugar"]]
		"palete":
			if jogo.potes >= jogo.cabe_caixa():
				return [["", "Caixa cheia: leve para a venda"]]
			var n := mini(jogo.e2.no_palete.size(), jogo.cabe_caixa() - jogo.potes)
			return [["E", "Pegar %d %s para vender agora" % [n, "pote" if n == 1 else "potes"]]] if n > 0 else [["", "Palete vazio: os potes chegam da envasadora"]]
		"receptor", "deposito", "curral", "misturador", "curral2", "granja", "misturador3":
			if f == "corda":
				return [["E", "Levar para outro lugar"]]
			var li := jogo.linhas
			if li.vacas.has(jogo.alvo):
				cs.append(["", "%d de %d vacas" % [li.vacas[jogo.alvo], Linhas.VACAS_NO_CURRAL]])
				if jogo.cabe() > 0.0 and not jogo.cheio():
					return cs + [[ALTERNA, "Ordenhar"]]      # sem mais nada: com a vaca nova no T, a linha já enche a tela
				return cs + [["4", "Mudar de lugar"]]
			if jogo.alvo == "granja":
				return [["", "63 ovos por minuto" if li.ligada("granja", "deposito") else "Falta ligar a esteira no depósito"], ["4", "Mudar de lugar"]]
			if Linhas.tipo_de(jogo.alvo) == "misturador":
				return [["", "Trabalhando" if li.lotes.has(jogo.alvo) else "Esperando leite" if li.completo(jogo.alvo) else "Falta ligar: leite e whey no cano, ovos na esteira"], ["4", "Mudar de lugar"]]
			if jogo.alvo == "receptor":
				cs.append(["E", "Pôr %s" % Prototipo.litros(floorf(li.cabe_da_mao()))] if li.cabe_da_mao() >= 1.0 else ["", "%d de %d L" % [int(li.leite), int(Linhas.CABE_LEITE)]])
				cs.append(["6", "Cano"])
			else:
				cs.append(["E", "Pôr %d ovos" % jogo.e2.ovos_cesta] if jogo.e2.ovos_cesta > 0 and li.ovos < Linhas.CABE_OVOS else ["", "%d de %d ovos" % [li.ovos, Linhas.CABE_OVOS]])
				cs.append(["7", "Esteira"])
			return cs + [["4", "Mudar de lugar"]]
		"caminhonete":
			if f == "caixa" and jogo.potes > 0:
				return [["E", "Pôr %d %s. Tem %d de %d" % [jogo.potes, "pote" if jogo.potes == 1 else "potes", jogo.e2.carga.size(), jogo.e2.cabe_caminhao()]]]
			if jogo.potes > 0:
				cs.append(["2", "Usar a caixa de whey"])
			if jogo.e2.carga.size() > 0:
				cs.append(["E", "Mandar vender por %s" % Dados.dinheiro(jogo.e2.valor_da_carga())])
			return cs if cs else [["", "A fábrica enche sozinha" if jogo.linhas.base() else "A envasadora enche: cuide do leite" if jogo.tem.has("envasadora") else "Traga os potes na caixa"]]
	if jogo.cheio():
		return [["", "Cheio: leve até a %s. O leite já vai com você" % ("cozinha" if jogo.tem.has("panela") else "venda")]]
	if jogo.vendido < 5.0:
		return [["", "Vá até a vaca e olhe para ela"]]
	return []


## As ferramentas guardadas que têm carga, para lembrar de trocar.
func _outras_cargas(minimo: float, com_potes: bool) -> Array:
	var cs := []
	for i in Prototipo.FERRAMENTAS.size():
		var id: String = Prototipo.FERRAMENTAS[i].id
		if id != jogo.ferramenta and (jogo.cargas.get(id, 0.0) >= minimo or com_potes and id == "caixa" and jogo.potes > 0):
			cs.append([str(i + 1), "Usar " + {"balde": "o balde", "carrinho": "o carrinho", "caixa": "a caixa de whey"}[id]])
	return cs


func avisar(t: String) -> void:
	if jogo.preparando:
		return
	_aviso.text = t
	_aviso_t = 2.6


## Número que sobe e some, no lugar onde aconteceu.
func flutuar(t: String, pos: Vector3, cor: Color, esc := 1.0) -> void:
	if jogo.robo:
		return
	var l := Malhas.texto(jogo, t, pos + Vector3(randf_range(-0.12, 0.12), 0, 0), int(64 * esc), cor)
	l.scale = Vector3.ONE * clampf(jogo.camera.global_position.distance_to(pos) / 6.0, 0.25, 1.2)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.shaded = false
	l.outline_size = 16
	l.outline_modulate = Color("3b2413")
	var w := create_tween().set_parallel()
	w.tween_property(l, "position:y", pos.y + 0.75 * esc, 0.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	w.tween_property(l, "modulate:a", 0.0, 0.35).set_delay(0.6)
	w.tween_property(l, "outline_modulate:a", 0.0, 0.35).set_delay(0.6)
	w.chain().tween_callback(l.queue_free)


func festa_dinheiro() -> void:
	_dinheiro.pivot_offset = _dinheiro.size / 2.0
	_dinheiro.scale = Vector2.ONE * 1.3
	create_tween().tween_property(_dinheiro, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func anunciar(titulo: String, linha: String) -> void:
	if jogo.preparando:
		return
	for f in _faixa.get_children():
		f.queue_free()
	Estilo.etiqueta(_faixa, titulo, 34, Estilo.VERDE)
	Estilo.etiqueta(_faixa, linha, 19, Color(0.16, 0.1, 0.06, 0.86))
	_faixa.visible = true
	_faixa.modulate.a = 1.0
	if _faixa_tween:
		_faixa_tween.kill()
	_faixa_tween = create_tween()
	_faixa_tween.tween_interval(2.6)
	_faixa_tween.tween_property(_faixa, "modulate:a", 0.0, 0.5)
	_faixa_tween.tween_callback(_faixa.hide)


# ------------------------------------------------------------------ janelas

func _abrir(qual: String, titulo: String, larg: float, pode_fechar := true) -> VBoxContainer:
	_tirar()
	_qual = qual
	jogo.parado = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_janela = Control.new()
	_janela.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.add_child(_janela)
	var fundo := ColorRect.new()
	fundo.color = Color(0.1, 0.06, 0.03, 0.45)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	_janela.add_child(fundo)
	var meio := CenterContainer.new()
	meio.set_anchors_preset(Control.PRESET_FULL_RECT)
	_janela.add_child(meio)
	var v: VBoxContainer = Estilo.janela(meio, titulo, "Esc", fechar)[0]
	v.custom_minimum_size.x = larg
	if not pode_fechar:
		v.get_child(0).get_child(2).visible = false
	return v


func _tirar() -> void:
	if _janela:
		_janela.queue_free()
		_janela = null
	_qual = ""


func fechar() -> void:
	_tirar()
	jogo.parado = false
	if not jogo.robo:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func esc() -> void:
	if _qual in ["loja", "pausa"]:
		fechar()
	elif _qual == "":
		pausa()


func _botao(pai: Node, t: String, cor: Color, faz: Callable, tam := 20) -> Button:
	var b := Button.new()
	b.text = t
	Estilo.botao(b, cor, tam)
	b.pressed.connect(faz)
	pai.add_child(b)
	return b


func inicio() -> void:
	var v := _abrir("inicio", "Os primeiros minutos", 900, false)
	Estilo.texto(v, "Você tem uma vaca, um balde e uma venda ao lado de casa. Compre a ordenhadeira e, depois, faça a fazenda trabalhar sozinha.", 19, Estilo.TINTA, false, true)
	for l: String in ["W A S D ou setas andam, Shift corre, o mouse olha", "Na vaca e na panela: alterne os botões do mouse o mais rápido que puder", "Os números trocam a ferramenta da mão. A corda muda as coisas de lugar", "O rodapé mostra os comandos de cada lugar", "Esc para o jogo, o relógio, e ajusta a velocidade do mouse"]:
		Estilo.texto(v, "•  " + l, 18, Estilo.TINTA_2)
	Estilo.texto(v, "Aqui o que se testa é o ritmo. Ainda não tem som.", 16, Estilo.CINZA, false, true)
	_botao(v, "Do começo", Estilo.VERDE, fechar, 24)
	Estilo.texto(v, "Ou pule o que já está validado:", 18, Estilo.TINTA_2, true)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	v.add_child(h)
	for id: String in Prototipo.PARTIDAS:
		var b := _botao(h, Prototipo.PARTIDAS[id].nome, Estilo.AZUL, func() -> void:
			jogo.partir_de(id)
			fechar(), 20)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL


func pausa() -> void:
	var v := _abrir("pausa", "Parado", 380)
	_botao(v, "Continuar", Estilo.VERDE, fechar)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	v.add_child(h)
	var t := Estilo.texto(h, "Mouse: %d%%" % roundi(jogo.sensibilidade * 100.0), 20, Estilo.TINTA, true)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for m: Array in [["  -  ", -0.25], ["  +  ", 0.25]]:
		_botao(h, m[0], Estilo.AZUL, func() -> void:
			jogo.sensibilidade = clampf(jogo.sensibilidade + m[1], 0.25, 4.0)
			t.text = "Mouse: %d%%" % roundi(jogo.sensibilidade * 100.0))
	_botao(v, "Recomeçar do zero", Color("8a5a00"), func() -> void: get_tree().reload_current_scene())
	_botao(v, "Sair", Color("b4452f"), func() -> void: get_tree().quit())


func apresentar_loja() -> void:
	if jogo.robo:
		return
	var v := _abrir("presente", "A venda gostou do seu leite", 560, false)
	Estilo.texto(v, "Você vendeu 20 L. Tome $ 10 de presente: dá para comprar as duas primeiras melhorias agora mesmo.", 19, Estilo.TINTA, false, true)
	_botao(v, "Ver a loja", Estilo.VERDE, abrir_loja, 22)


func abrir_loja(aba := "") -> void:
	if jogo.robo:
		return
	var prox := jogo.proxima()
	if aba == "":      # abre onde está a próxima compra
		aba = "itens" if prox.get("onde", "") == "itens" else "novidades"
	var v := _abrir("loja", "Venda", 860)
	v.add_theme_constant_override("separation", 9)
	Estilo.texto(v, "Você tem %s" % Dados.dinheiro(floorf(jogo.dinheiro)), 22, Estilo.VERDE, true)
	var ja := Prototipo.COMPRAS.filter(func(c: Dictionary) -> bool: return jogo.tem.has(c.id))
	if ja:
		Estilo.texto(v, "Você já tem: " + ", ".join(ja.map(func(c: Dictionary) -> String: return c.nome)), 16, Estilo.TINTA_2, false, true)
	var abas := HBoxContainer.new()
	abas.add_theme_constant_override("separation", 8)
	v.add_child(abas)
	for q: Array in [["novidades", "Novidades"], ["itens", "Melhorias de itens"]]:
		var pode := Prototipo.COMPRAS.filter(func(c: Dictionary) -> bool: return _na_aba(c, q[0]) and not jogo.tem.has(c.id) and jogo.liberado(c) and jogo.dinheiro >= c.preco).size()
		var b := _botao(abas, q[1] + (" (%d)" % pode if pode else ""), Estilo.MADEIRA if q[0] == aba else Color("b39a78"), func() -> void: abrir_loja(q[0]), 19)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var vazia := true
	var mostra := Prototipo.COMPRAS if jogo.tem.has("ordenhadeira") else Prototipo.COMPRAS.slice(0, Prototipo.PRIMEIRAS)
	for c: Dictionary in mostra:
		var tem: bool = jogo.tem.has(c.id)
		if tem or not _na_aba(c, aba) or c.has("etapa") and not jogo.tem.has("cento") or "fabrica" in c.pede and not jogo.tem.has("fabrica"):
			continue
		vazia = false
		var livre := jogo.liberado(c)
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", Estilo.caixa(Estilo.CARTAO, 10, 8, Estilo.BEIRA, 2))
		p.modulate.a = 1.0 if livre and not tem else 0.55
		v.add_child(p)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 14)
		p.add_child(h)
		var n := Estilo.texto(h, c.nome, 19, Estilo.TINTA, true)
		n.custom_minimum_size.x = 230
		var diz: String = c.diz
		if not livre:
			diz = "Antes: " + ", ".join(Prototipo.COMPRAS.filter(func(x: Dictionary) -> bool: return x.id in c.pede and not jogo.tem.has(x.id)).map(func(x: Dictionary) -> String: return x.nome))
		var d := Estilo.texto(h, diz, 17, Estilo.TINTA_2)
		d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if true:
			var b := _botao(h, Dados.dinheiro(c.preco), Estilo.VERDE, func() -> void:
				if jogo.comprar(c.id) and _qual == "loja":
					abrir_loja(), 18)
			b.custom_minimum_size.x = 110
			b.disabled = not livre or jogo.dinheiro < c.preco
			b.add_theme_stylebox_override("disabled", Estilo.caixa(Color("c9bda6"), 10, 10))
			b.add_theme_color_override("font_disabled_color", Color("7a6e5c"))
	if vazia:
		Estilo.texto(v, "Nada novo aqui por enquanto.", 18, Estilo.TINTA_2)
	var nas_maquinas := mostra.filter(func(c: Dictionary) -> bool: return Prototipo.lugar_de(c) != "" and not jogo.tem.has(c.id) and jogo.liberado(c))
	if nas_maquinas:
		Estilo.texto(v, "Na própria máquina, segurando T: " + ". ".join(nas_maquinas.map(func(c: Dictionary) -> String: return "%s, %s, %s" % [c.nome, Dados.dinheiro(c.preco), Prototipo.lugar_de(c)])), 17, Estilo.AZUL, true, true)
	Estilo.texto(v, "Mais para a frente", 18, Estilo.TINTA_2, true)
	var g := HFlowContainer.new()
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	v.add_child(g)
	for f: String in Prototipo.FUTURO:
		Estilo.etiqueta(g, f, 16, Color("cfc3ab"), Color("6f6350"))


static func _na_aba(c: Dictionary, aba: String) -> bool:
	return c.get("onde", "novidades") == aba


## Depois da ordenhadeira: os 5 diamantes pagam o primeiro ingrediente. Por enquanto, só o ovo.
func escolha() -> void:
	if jogo.preparando:
		return
	if jogo.robo:
		jogo.escolher("ovo")
		return
	_tirar()
	jogo.parado = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	anunciar("A VACA PRODUZ SOZINHA!", "Você ganhou 5 diamantes")
	await get_tree().create_timer(2.4).timeout
	var v := _abrir("ingrediente", "5 diamantes: escolha o primeiro ingrediente", 760, false)
	for i: Array in Prototipo.INGREDIENTES:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 14)
		v.add_child(h)
		var b := _botao(h, i[1] if i[0] == "ovo" else i[1] + " (em breve)", Estilo.AZUL, func() -> void:
			jogo.escolher(i[0])
			fechar()
			anunciar("A FAZENDA TRABALHA SOZINHA", "Com a corda, leve a vaca para o capim: o pote vale até 40% a mais"), 18)
		b.custom_minimum_size.x = 210
		b.disabled = i[0] != "ovo"
		b.add_theme_stylebox_override("disabled", Estilo.caixa(Color("c9bda6"), 10, 10))
		b.add_theme_color_override("font_disabled_color", Color("7a6e5c"))
		Estilo.texto(h, i[2], 18, Estilo.TINTA_2)


func final() -> void:
	if jogo.robo:
		return
	if jogo.milho.pronto:
		anunciar("%s POR MINUTO!" % Dados.dinheiro(Milho.META), "A lavoura pagou a escolha que você fez")
	else:
		anunciar("60 POTES POR MINUTO!", "Leite, ovos, misturador e caminhonete no mesmo ritmo")
	await get_tree().create_timer(2.4).timeout
	resultado()


func resultado() -> void:
	var v := _abrir("resultado", "Fim do teste", 860, false)
	Estilo.texto(v, "Você chegou em %s. O alvo do desenho é %s." % [Prototipo.relogio(jogo.tempo), Prototipo.relogio(53.0 * 60.0 if jogo.milho.pronto else Prototipo.ALVO_60 * 60.0)], 22, Estilo.VERDE, true)
	var g := GridContainer.new()
	g.columns = 6      # duas compras por linha: a lista cresceu e os botões saíam da tela
	g.add_theme_constant_override("h_separation", 34)
	v.add_child(g)
	for t: String in ["Compra", "Você", "Alvo", "Compra", "Você", "Alvo"]:
		Estilo.texto(g, t, 16, Estilo.CINZA, true)
	g.add_theme_constant_override("v_separation", 1)
	for c: Dictionary in Prototipo.COMPRAS:
		if jogo.milho.pronto != c.has("etapa"):      # cada fim mostra a sua etapa
			continue
		if c.has("depois") and not jogo.tem.has(c.id):      # são da meta seguinte
			continue
		var d: Array = jogo.diario.filter(func(x: Dictionary) -> bool: return x.id == c.id)
		Estilo.texto(g, c.nome, 18, Estilo.TINTA)
		Estilo.texto(g, Prototipo.relogio(d[0].t) if d else "antes" if jogo.partiu and jogo.tem.has(c.id) else "não", 18, Estilo.TINTA, true)
		Estilo.texto(g, Prototipo.relogio(c.alvo * 60.0), 18, Estilo.TINTA_2)
	Estilo.texto(v, "Cliques: %d. Viagens: %d. Andou %d m. Potes: %d, %d com ovo." % [jogo.apertadas, jogo.viagens, jogo.metros, jogo.potes_feitos, jogo.e2.ovos_usados], 17, Estilo.TINTA_2, false, true)
	if jogo.ocioso > 0.0:
		Estilo.texto(v, "Ficou %s sem mexer em nada: jogando, foram %s." % [Prototipo.relogio(jogo.ocioso), Prototipo.relogio(jogo.tempo - jogo.ocioso)], 17, Estilo.TINTA_2, false, true)
	Estilo.texto(v, "O resultado ficou guardado em arquivo.", 15, Estilo.CINZA)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	v.add_child(h)
	_botao(h, "Continuar jogando" if jogo.milho.pronto else "Continuar até 120 por minuto", Estilo.VERDE, fechar)
	_botao(h, "Jogar de novo", Color("8a5a00"), func() -> void: get_tree().reload_current_scene())
	_botao(h, "Sair", Color("b4452f"), func() -> void: get_tree().quit())
