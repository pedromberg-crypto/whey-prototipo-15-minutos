class_name TelasProto
extends CanvasLayer
## As telas do protótipo: o que fica na tela durante o jogo, a loja, a escolha do ingrediente e o resultado.
## O estilo é o "Campo livre" (campo.gd). As janelas que ainda usam Estilo são as que faltam passar para ele.

const LUGAR := {"Leite": "Falta leite", "Ovos": "Faltam ovos", "Misturador": "Falta misturador", "Caminhonete": "Falta caminhonete"}

const TAMANHO := 0.78          # de tudo na tela: letras, ícones, loja e janelas
const PERTO_NUMERO := 5.5      # a esta distância a máquina mostra o número sozinha
const MIRA_NUMERO := 16.0      # e até aqui, quando se olha para ela

var jogo: Prototipo
var previa := PreviaMudar.new()      # as linhas da construção que está na mão
var _raiz := Control.new()
var _vivo := Control.new()     # some quando uma janela abre
var _placar: VBoxContainer
var _dinheiro: Label
var _meta: Label
var _saindo: Label
var _acao: VBoxContainer      # o que dá para fazer com o que está na frente
var _acao_era := ""
var _textos_t := 0.0
var _na_frente := []
var _alterna: Array[TextureRect] = []
var _mao := PainelMao.new()
var _guardados: VBoxContainer
var _guardados_era := ""
var _ritmo_nome: Label
var _aviso: Label
var _aviso_t := 0.0
var _mira := MiraCampo.new()
var _bussola := Bussola.new()
var _faixa: VBoxContainer
var _paradas := {}             # o que falta, em cima de cada máquina parada
var _placas := {}              # a produção escrita em cima de cada máquina
var _faixa_tween: Tween
var _conta_t := 0.0
var _taxas := {}
var _fluxos := {}              # o que passou em cada máquina no último minuto
var _faltas := []
var _pior := ""
var _janela: Control
var _qual := ""
var loja: LojaProto


func _ready() -> void:
	get_window().content_scale_factor = TAMANHO
	for c: Control in [_raiz, _vivo]:
		c.set_anchors_preset(Control.PRESET_FULL_RECT)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_raiz)
	_raiz.add_child(_vivo)
	Campo.penumbra(_vivo, Rect2(0, 0, 1, 0.17), Vector2.ZERO, Vector2(0, 1), 0.42)
	Campo.penumbra(_vivo, Rect2(0, 0.55, 0.45, 0.45), Vector2(0, 1), Vector2(1, 1), 0.62, true)
	Campo.penumbra(_vivo, Rect2(0.6, 0.35, 0.4, 0.65), Vector2(1, 1), Vector2(0, 1), 0.62, true)
	_vivo.add_child(_mira)
	_ritmo_nome = Campo.texto(_vivo, "", 20, Campo.OURO_LETRA, 700)
	_ritmo_nome.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_ritmo_nome.offset_left = 68
	_ritmo_nome.offset_top = -14
	_bussola.quem = jogo.jogador
	_bussola.marcas = _marcas
	_bussola.alvo = jogo.destino
	_vivo.add_child(_bussola)
	_acao = Campo.coluna(_vivo, 7)
	_centro(_acao, 66)
	_acao.grow_vertical = Control.GROW_DIRECTION_END
	# o placar fica na raiz: na loja ele continua no mesmo lugar
	_placar = _no_canto(Control.PRESET_BOTTOM_LEFT, _raiz)
	_dinheiro = Campo.texto(_placar, "$ 0", 52, Campo.CLARO, 800)
	_meta = Campo.texto(_placar, "", 19)
	_saindo = Campo.texto(_placar, "", 19, Campo.FRACO)
	_vivo.add_child(_mao)
	_encostar(_mao, Control.PRESET_BOTTOM_RIGHT)
	_vivo.add_child(previa)
	_guardados = _no_canto(Control.PRESET_TOP_RIGHT, _vivo, 4)
	_aviso = Campo.texto(_vivo, "", 23, Campo.OURO_LETRA, 700)
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_centro(_aviso, -165)
	_faixa = Campo.coluna(_raiz, -4)
	_centro(_faixa, -218)
	_faixa.visible = false
	if jogo.cego:
		_mira.set_process(false)
		_bussola.set_process(false)
	if not jogo.robo:
		inicio()


func _no_canto(qual: Control.LayoutPreset, pai: Control, espaco := -2) -> VBoxContainer:
	var v := Campo.coluna(pai, espaco)
	_encostar(v, qual)
	return v


static func _encostar(v: Control, qual: Control.LayoutPreset) -> void:
	v.set_anchors_and_offsets_preset(qual, Control.PRESET_MODE_MINSIZE, 32)
	v.grow_horizontal = Control.GROW_DIRECTION_BEGIN if qual in [Control.PRESET_TOP_RIGHT, Control.PRESET_BOTTOM_RIGHT] else Control.GROW_DIRECTION_END
	v.grow_vertical = Control.GROW_DIRECTION_BEGIN if qual in [Control.PRESET_BOTTOM_LEFT, Control.PRESET_BOTTOM_RIGHT] else Control.GROW_DIRECTION_END


## A vaca, a venda e a cozinha na bússola, e o que mais a fazenda tiver.
func _marcas() -> Array:
	var l := [{"pos": Prototipo.VENDA, "icone": "venda"}]
	if not jogo.sem_vaca:
		l.append({"pos": jogo.vaca_em(Vector3.ZERO), "icone": "vaca"})
	if jogo.planta.ligada:      # são muitas: a bússola marca só o começo de cada linha
		for x in jogo.planta.faixas:
			l.append({"pos": jogo.linhas.pecas[x.doca].position, "icone": "caminhao"})
	for q: String in jogo.linhas.vacas:
		l.append({"pos": jogo.linhas.pecas[q].position, "icone": "vaca"})
	if jogo.tem.has("panela"):
		l.append({"pos": Prototipo.FOGAO, "icone": "panela"})
	return l + jogo.e2.no_mapa()


## Em cima de cada máquina parada, o que falta ligar nela.
func _atualizar_paradas() -> void:
	var li := jogo.linhas
	var falta := {}
	if not jogo.movendo and not _faixa.visible:
		for p: Array in _faltas:
			falta[p[0]] = p[1]
	for q: String in falta:
		if not _paradas.has(q):
			_paradas[q] = Campo.texto(_vivo, "", 21, Campo.OURO_LETRA, 700)
	for q: String in _paradas:
		var l: Label = _paradas[q]
		l.visible = falta.has(q) and li.pecas.has(q)
		if not l.visible:
			continue
		var p: Vector3 = li.pecas[q].global_position + Vector3(0, 3.7, 0)
		var longe := p.distance_to(jogo.camera.global_position)
		l.visible = longe < 45.0 and not jogo.camera.is_position_behind(p)
		if l.visible:
			l.text = falta[q]
			l.reset_size()
			l.position = jogo.camera.unproject_position(p) - Vector2(l.size.x / 2.0, l.size.y)
			l.position.y = maxf(l.position.y, 92.0)


## A produção em cima de cada máquina. Só com a fábrica ligada, e só de perto o bastante para saber qual é.
func _atualizar_placas() -> void:
	var fabrica := jogo.tem.has("fabrica")
	_saindo.visible = fabrica
	if not fabrica:
		return
	var li := jogo.linhas
	var pior := _pior
	var meta := int(li.meta())
	if jogo.exporta.aberto():
		_saindo.text = "Encomendas no prazo: %d de %d" % [jogo.exporta.no_prazo, Exporta.META]
	elif jogo.milho.aberto():
		_saindo.text = "A fábrica vale %s por minuto. A meta é %s" % [Dados.dinheiro(roundf(jogo.milho.valor() / 100.0) * 100.0), Dados.dinheiro(Milho.META)]
	else:
		_saindo.text = "Saindo %d potes por minuto. A meta é %d" % [li.feitos.size(), meta]
	_atualizar_numeros()


## O que cada máquina mostra: onde, quanto por minuto, de quê, o que falta, e se é ela que segura a fábrica.
func _numeros() -> Array:
	if _taxas.is_empty():
		return []
	var li := jogo.linhas
	var nos: Dictionary = li.pecas.duplicate()
	nos.merge({"panela": jogo.fogao(), "galinheiro": jogo.e2.casa_das_galinhas(), "envasadora": jogo.e2.envase(), "caminhonete": jogo.e2.carro_parado()})
	var conta := {"Leite": "receptor", "Ovos": "deposito", "Misturador": "misturador" if li.pecas.has("misturador") else "panela", "Caminhonete": "caminhonete"}
	var l := []
	for q: String in nos:
		var x: Dictionary = _fluxos.get(q, {})
		if not nos[q] or x.is_empty():
			continue
		var pior: bool = _pior != "" and conta[_pior] == q
		l.append({"id": q, "no": nos[q], "valor": _taxas[_pior] if pior else x.agora, "meta": li.meta(), "de": "litros" if x.unidade == "L" else x.unidade, "falta": LUGAR[_pior] if pior else x.falta, "pior": pior})
	return l


func _placa(q: String) -> VBoxContainer:
	if not _placas.has(q):
		var v := Campo.coluna(_vivo, -5)
		var sinal := Campo.imagem(v, load("res://prototipo/icones/mapa/falta.svg"), Vector2(34, 34))
		sinal.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		for i in 2:
			Campo.texto(v, "", [30, 18][i], Campo.CLARO, [800, 600][i]).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.modulate.a = 0.0
		_vivo.move_child(v, _mira.get_index())      # atrás da mira e do resto da tela
		_placas[q] = v
	return _placas[q]


## De longe, só um sinal na máquina que segura a fábrica. De perto, ou olhando para ela, o número e uma palavra. Uma de cada vez.
func _atualizar_numeros() -> void:
	var pode: bool = jogo.ferramenta not in ["martelo", "corda", "cano", "esteira"] and not _faixa.visible
	var tela := _vivo.size
	var melhor := ""
	var nota := INF
	var vale := {}
	for x: Dictionary in _numeros() if pode else []:
		var p: Vector3 = x.no.global_position + Vector3(0, 3.3, 0)
		if jogo.camera.is_position_behind(p):
			continue
		x.longe = _chao_ate(x.no)
		x.em = jogo.camera.unproject_position(p)
		var meio := jogo.camera.unproject_position(x.no.global_position + Vector3(0, 1.1, 0)).distance_to(tela / 2.0)
		vale[x.id] = x
		_placa(x.id)
		var n: float = meio / tela.y + x.longe / 30.0
		if (x.longe < PERTO_NUMERO or x.longe < MIRA_NUMERO and meio < tela.y * 0.16) and Rect2(Vector2.ZERO, tela).has_point(x.em.clamp(Vector2(0, 90), Vector2(INF, tela.y))) and n < nota:
			nota = n
			melhor = x.id
	for q: String in _placas:
		var v: VBoxContainer = _placas[q]
		var x: Dictionary = vale.get(q, {})
		var aberto := q == melhor
		var some: bool = x.is_empty() or not aberto and (not x.pior or x.longe > 48.0)
		v.modulate.a = move_toward(v.modulate.a, 0.0 if some else 1.0, get_process_delta_time() * 6.0)
		v.visible = v.modulate.a > 0.01 and not x.is_empty()
		if not v.visible:
			continue
		var numero: Label = v.get_child(1)
		var palavra: Label = v.get_child(2)
		v.get_child(0).visible = x.pior
		numero.visible = aberto
		palavra.visible = aberto
		if aberto:
			numero.text = str(roundi(x.valor)) if not x.pior else "%d de %d" % [roundi(x.valor), roundi(x.meta)]
			palavra.text = x.falta if x.falta else x.de + " por minuto"
			for l: Label in [numero, palavra]:
				l.add_theme_color_override("font_color", Campo.OURO_LETRA if x.pior else Campo.CLARO)
		v.reset_size()
		v.position = Vector2(x.em.x - v.size.x / 2.0, maxf(x.em.y - v.size.y, 92.0))      # embaixo da bússola


func _chao_ate(n: Node3D) -> float:
	var d := n.global_position - jogo.jogador.global_position
	return Vector2(d.x, d.z).length()


## O que esta ferramenta leva agora: [texto, parte cheia]. Parte negativa: não é de carregar.
func _carga_de(id: String) -> Array:
	match id:
		"corda": return ["Muda de lugar", -1.0]
		"martelo": return ["Constrói e muda de lugar", -1.0]
		"cano", "esteira": return ["%s por metro" % Dados.dinheiro(Linhas.PRECO_METRO), -1.0]
		"mao_livre": return ["", -1.0]
		"ovos": return ["%d de %d ovos" % [jogo.e2.ovos_cesta, jogo.e2.cabe_cesta()], float(jogo.e2.ovos_cesta) / jogo.e2.cabe_cesta()]
		"potes": return ["%d de %d potes" % [jogo.potes, jogo.cabe_caixa()], float(jogo.potes) / jogo.cabe_caixa()]
	return ["%s de %s" % [Prototipo.litros(snappedf(jogo.cargas[id], 0.1)), Prototipo.litros(jogo.cabe_em(id))], jogo.cargas[id] / jogo.cabe_em(id)]


## Trocou de ferramenta: os nomes aparecem ao lado dos ícones e somem sozinhos.
func mostrar_nomes() -> void:
	_mao.mostrar_nomes()


func _atualizar_mao() -> void:
	var l := []
	for i in Prototipo.FERRAMENTAS.size():
		var f: Dictionary = Prototipo.FERRAMENTAS[i]
		if jogo.tem_ferramenta(f):
			var k := _carga_de(f.id)
			var foto: String = Prototipo.FAMILIAS[f.id].v[jogo.nivel_de(f.id)][2] if Prototipo.FAMILIAS.has(f.id) else f.id
			if k[1] == 0.0 and foto not in ["carrinho", "leite_60"]:
				foto += "_vazio"
			l.append({"tecla": i + 1, "id": f.id, "nome": jogo.nome_de(f.id), "icone": foto, "carga": k[0] if k[1] != 0.0 and (k[1] > 0.0 or f.id == jogo.ferramenta) or f.id == jogo.ferramenta else ""})
	_mao.atualizar(l, jogo.ferramenta)


## No canto de cima: o que já foi comprado e ainda não tem lugar na fazenda.
func _atualizar_guardados() -> void:
	var martelo := jogo.ferramenta == "martelo"
	var chave := "%s %s %s" % [jogo.guardados, martelo, jogo.escolhido()]
	if chave == _guardados_era:
		return
	_guardados_era = chave
	_esvaziar(_guardados)
	if jogo.guardados.is_empty():
		return
	Campo.texto(_guardados, "Para construir", 18, Campo.FRACO).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var vistos := []
	for id in jogo.guardados:
		if id in vistos:
			continue
		vistos.append(id)
		var n := jogo.guardados.count(id)
		var este := martelo and id == jogo.escolhido()
		var h := Campo.linha(_guardados, 12)
		h.alignment = BoxContainer.ALIGNMENT_END
		Campo.texto(h, Prototipo.nome_guardado(id) + (" x%d" % n if n > 1 else ""), 22, Campo.OURO_LETRA if este else Campo.CLARO, 700)
		Campo.imagem(h, Campo.icone(Prototipo.foto_guardado(id)), Vector2(58, 54))
	if not martelo:
		var h := Campo.linha(_guardados, 9)
		h.alignment = BoxContainer.ALIGNMENT_END
		Campo.tecla(h, "8", 17, Campo.OURO_LETRA)
		Campo.texto(h, "Pegar o martelo", 18, Campo.OURO_LETRA)


static func _esvaziar(n: Node) -> void:
	for f in n.get_children():
		n.remove_child(f)
		f.queue_free()


## Uma tecla ou um botão do mouse, e o que ele faz.
func _comando(tecla: String, faz: String, tam: int) -> void:
	var h := Campo.linha(_acao, 10)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	var rato: String = {"Mouse: esquerdo, direito": "rato_esq", "Clique": "rato_esq", "Segure o esquerdo": "rato_esq", "Solte": "rato", "Botão direito": "rato_dir", "Scroll": "rato_roda"}.get(tecla, "")
	if rato:
		var i := Campo.imagem(h, load("res://prototipo/icones/mapa/%s.svg" % rato), Vector2(24, 33))
		if tecla.begins_with("Mouse"):
			_alterna.append(i)
		elif tecla in ["Segure o esquerdo", "Solte"]:
			faz = "%s: %s" % ["Segure" if tecla != "Solte" else "Solte", faz.left(1).to_lower() + faz.substr(1)]
	elif tecla:
		Campo.tecla(h, tecla, tam - 3)
	Campo.texto(h, faz, tam, Campo.CLARO if tecla else Campo.OURO_LETRA, 700)


func _atualizar_acao() -> void:
	var cs := _comandos()
	_mira.mao = jogo.ferramenta == "mao_livre" and jogo.alvo != "" and cs.any(func(x: Array) -> bool: return x[0] == "E")
	var m := jogo.melhoria_aqui()
	if m:
		var falta: float = jogo.preco(m) - jogo.dinheiro
		cs.append(["Segure T", m.nome] if m.id == "nivel" else ["Segure T", "%s: %s" % [m.nome, Dados.dinheiro(jogo.preco(m))]] if falta <= 0.0 else ["", "%s: faltam %s" % [m.nome, Dados.dinheiro(ceilf(falta))]])
		if m.id == "mais_vaca" and _taxas and _taxas["Leite"] > _taxas["Misturador"] + 1.0:
			cs.append(["", "Já sobra leite: %d, e os misturadores aguentam %d" % [roundi(_taxas["Leite"]), roundi(_taxas["Misturador"])]])
	if str(cs) != _acao_era:
		_acao_era = str(cs)
		_alterna.clear()
		_esvaziar(_acao)
		for i in cs.size():
			_comando(cs[i][0], cs[i][1], 25 if i == 0 else 21)


## Os dois botões piscam um de cada vez: é assim que se ordenha.
func _piscar_rato() -> void:
	if _alterna.is_empty():
		return
	var lado := "rato_esq" if Time.get_ticks_msec() % 440 < 220 else "rato_dir"
	for i in _alterna:
		i.texture = load("res://prototipo/icones/mapa/%s.svg" % lado)


func _centro(c: Control, y: float) -> void:
	c.set_anchors_preset(Control.PRESET_CENTER)
	c.grow_horizontal = Control.GROW_DIRECTION_BOTH
	c.grow_vertical = Control.GROW_DIRECTION_BOTH
	c.offset_top = y
	c.offset_bottom = y
	c.offset_left = 0
	c.offset_right = 0


func _process(dt: float) -> void:
	if jogo.pula():
		return
	if jogo.cego:
		dt *= Prototipo.CEGO_PULA
		_mira._process(dt)
		_bussola._process(dt)
	_vivo.visible = not jogo.parado
	_placar.visible = not jogo.parado or _qual == "loja"
	_dinheiro.text = "Dinheiro livre" if jogo.livre else Dados.dinheiro(floorf(jogo.dinheiro))
	_conta_t -= dt
	if _conta_t <= 0.0:      # as contas da fábrica passam por todas as linhas: cinco vezes por segundo basta
		_conta_t = 0.5 if jogo.planta.ligada else 0.2
		_meta.text = _diz_meta()
		if jogo.tem.has("fabrica"):
			_taxas = jogo.linhas.taxas()
			_pior = jogo.linhas.gargalo()
			_faltas = jogo.linhas.paradas()
			for q: String in jogo.linhas.pecas.keys() + ["panela", "galinheiro", "envasadora", "caminhonete"]:
				_fluxos[q] = jogo.linhas.fluxo.numeros(q, _faltas)
	_meta.visible = _qual != "loja"
	_saindo.visible = _saindo.visible and _meta.visible
	if _qual == "loja":
		_faixa.visible = false
	if jogo.parado:
		return
	_atualizar_placas()
	_atualizar_paradas()
	if jogo.planta.ligada:
		_saindo.visible = true
	_textos_t -= dt
	var na_frente := [jogo.alvo, jogo.ferramenta, jogo.movendo]
	if _textos_t <= 0.0 or na_frente != _na_frente:      # o que se lê não precisa ser refeito a cada imagem. Mudou a mira ou a mão: na hora
		_textos_t = 0.05
		_na_frente = na_frente
		_atualizar_mao()
		_atualizar_guardados()
		_atualizar_acao()
	_piscar_rato()
	var clicando := jogo.alvo == "fogao" and jogo.na_panela > 0.0 or (jogo.alvo == "vaca" or jogo.linhas.vacas.has(jogo.alvo)) and jogo.cabe() > 0.0 and not jogo.cheio()
	_mira.ritmo = jogo.ritmo if clicando else -1.0
	_mira.carga = _carga_de(jogo.ferramenta)[1]
	_mira.perto = jogo.alvo in ["vaca", "galinheiro", "fogao", "palete", "receptor", "deposito", "silo", "conteiner"] or jogo.linhas.vacas.has(jogo.alvo)
	_mira.feito = jogo.segurando / Prototipo.SEGURAR_S if jogo.segurando > 0.0 else jogo.mexido if jogo.alvo == "fogao" and jogo.na_panela > 0.0 else -1.0
	_ritmo_nome.visible = clicando and jogo.ritmo > 0.02
	_ritmo_nome.text = "Ritmo máximo!" if jogo.ritmo > 0.85 else "Ritmo +%d%%" % roundi(jogo.ritmo * Prototipo.RITMO_BONUS * 100.0)
	_aviso_t -= dt
	_aviso.visible = _aviso_t > 0.0
	_aviso.modulate.a = clampf(_aviso_t / 0.4, 0.0, 1.0)


## O que buscar agora, embaixo do dinheiro.
func _diz_meta() -> String:
	if jogo.planta.ligada:
		return _diz_completa()
	var solto := jogo.linhas.faltam() if jogo.tem.has("deposito") else []
	if jogo.guardados and _qual != "loja":
		return "Falta escolher o lugar: %s" % Prototipo.nome_guardado(jogo.escolhido())
	if solto:
		return "Falta%s %d %s. Ligue %s\n%s" % ["m" if solto.size() > 1 else "", solto.size(), "ligações" if solto.size() > 1 else "ligação", "o cano" if solto[0] in Linhas.LIGA.cano else "a esteira", Linhas.trajeto(solto[0][0], solto[0][1])]
	if jogo.exporta.diz():
		return jogo.exporta.diz()
	if jogo.milho.escolhe():
		return "Escolha na venda: moinho de ração ou extratora.\nO que ficar para depois custa %d vezes mais" % int(Prototipo.SEGUNDO_CAMINHO)
	if not jogo.loja_aberta:
		return "Venda 20 litros de leite: %d de 20" % int(jogo.vendido)
	var prox := jogo.proxima()
	if prox.is_empty():
		return {"": "", "parada": "Caminhonete: %d de %d potes" % [jogo.e2.carga.size(), jogo.e2.cabe_caminhao()], "indo": "A caminhonete está indo", "fora": "A caminhonete está na cidade", "voltando": "A caminhonete está voltando"}[jogo.e2.caminhao]
	var falta: float = jogo.preco(prox) - jogo.dinheiro
	var lugar := Prototipo.lugar_de(prox)
	if falta > 0.0:
		return "%s: faltam %s" % [prox.nome, Dados.dinheiro(ceilf(falta))]
	return "%s: já dá para comprar %s" % [prox.nome, lugar + ", segurando T" if lugar else "na venda"]


## O que dá para fazer agora: [tecla, ação]. Muda com o que está na frente e com o que está na mão.
func _comandos() -> Array:
	const ALTERNA := "Mouse: esquerdo, direito"
	if jogo.movendo and jogo.levando != "vaca":
		return [["Clique", "Pôr aqui"] if jogo.cabe_aqui and jogo.pode_mudar(true) else ["", "Aqui não cabe" if not jogo.cabe_aqui else "Aqui não dá para pôr" if jogo.mudanca(true).fim else "Vendo por onde as linhas passam"], ["R", "Girar"], ["Botão direito", "Guardar de novo" if jogo.pondo else "Devolver ao lugar"]]
	if jogo.curral_na_frente():
		return [["E", "Pôr as %d vacas no curral, para ficar" % jogo.quantas_vacas()], ["Botão direito", "Devolver ao lugar"]]
	if jogo.movendo:
		var c := roundi(jogo.e2.capim_em(jogo.vaca_em()) * 100.0)
		return [["E", "Pôr aqui" + (": pote +%d%% com este capim" % c if jogo.tem.has("ordenhadeira") else "")] if jogo.cabe_aqui and jogo.pode_mudar(true) else ["", "Aqui não cabe" if not jogo.cabe_aqui else "Aqui não dá para pôr" if jogo.mudanca(true).fim else "Vendo por onde as linhas passam"], ["R", "Girar"], ["Botão direito", "Devolver ao lugar"]]
	var f := jogo.ferramenta
	var cs := []
	if jogo.alvo == "quadro":
		return [["E", "Contratar ou dispensar a equipe"]]
	if jogo.linhas.tipo_na_mao() and jogo.alvo not in ["venda", "porta"]:
		return jogo.linhas.comandos()
	if f == "martelo" and jogo.alvo not in ["venda", "porta"]:
		if jogo.guardados:
			cs.append(["Clique", "Construir: %s" % Prototipo.nome_guardado(jogo.escolhido())])
			if jogo.guardados.size() > 1:
				cs.append(["R", "Escolher outra"])
		if jogo.da_para_mudar(jogo.alvo):
			cs.append(["E", "Mudar de lugar"])
		return cs if cs else [["", "Olhe para uma construção para mudar de lugar"]]
	if Maquinas.e_copia(jogo.alvo):
		return jogo.planta.comandos(jogo.alvo) + ([["E", "Levar para outro lugar, com as ligações"]] if f == "corda" else [])
	if Linhas.tipo_de(jogo.alvo) in ["lavoura", "silo", "moinho", "extratora", "conteiner"]:
		if f == "corda":
			return [["E", "Levar para outro lugar"]]
		return jogo.exporta.comandos() if jogo.alvo == "conteiner" else jogo.milho.comandos(jogo.alvo)
	match jogo.alvo:
		"porta":
			return [["E", "Sair de casa" if jogo.paisagem.dentro else "Entrar em casa"]]
		"vaca":
			if f == "corda":
				return [["E", "Levar a vaca para outro lugar"], ["2", "Pegar o leite"]]
			if f in ["mao_livre", "potes", "ovos"] and not jogo.tem.has("ordenhadeira"):
				return [["2", "Pegar o leite"], ["5", "Mudar a vaca de lugar"]]
			if jogo.cheio():
				return [["", "Cheio! É só andar até a %s: o leite vai com você" % ("cozinha" if jogo.tem.has("panela") else "venda")]]
			if jogo.tem.has("curral"):
				return [["E", "Pegar %s do latão" % Prototipo.litros(floorf(jogo.tanque))], [ALTERNA, "Ordenhar"], ["5", "Levar as vacas para o curral"]]
			if jogo.tem.has("ordenhadeira"):
				return [["E", "Pegar %s do latão" % Prototipo.litros(floorf(jogo.tanque))], [ALTERNA, "Ordenhar"], ["5", "Mudar de lugar: capim +%d%%, até +%d%%" % [roundi(jogo.e2.capim_em(jogo.vaca_em()) * 100.0), roundi(Etapa2.CAPIM_BONUS * 100.0)]]]
			return [[ALTERNA, "Ordenhar: quanto mais rápido, mais leite"], ["5", "Mudar a vaca de lugar"]]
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
			if jogo.potes_balcao > 0 and f == "potes" and jogo.potes < jogo.cabe_caixa():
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
				return [["", "Mão cheia: leve os ovos até a cozinha"], ["5", "Mudar de lugar"]]
			return [["E", "Pegar %d %s" % [jogo.e2.ovos_ninho, "ovo" if jogo.e2.ovos_ninho == 1 else "ovos"]], ["5", "Mudar de lugar"]] if jogo.e2.ovos_ninho > 0 else [["", "Espere: sai um ovo a cada %s segundos" % str(jogo.e2.ovo_s()).trim_suffix(".0").replace(".", ",")], ["5", "Mudar de lugar"]]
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
				return cs + [["5", "Mudar de lugar"]]
			if jogo.alvo == "granja":
				return [["", "63 ovos por minuto" if li.ligada("granja", "deposito") else "Falta ligar a esteira no depósito"], ["5", "Mudar de lugar"]]
			if Linhas.tipo_de(jogo.alvo) == "misturador":
				return [["", "Trabalhando" if li.lotes.has(jogo.alvo) else "Esperando leite" if li.completo(jogo.alvo) else "Falta ligar: leite e whey no cano, ovos na esteira"], ["5", "Mudar de lugar"]]
			if jogo.alvo == "receptor":
				cs.append(["E", "Pôr %s" % Prototipo.litros(floorf(li.cabe_da_mao()))] if li.cabe_da_mao() >= 1.0 else ["", "%d de %d L" % [int(li.leite), int(Linhas.CABE_LEITE)]])
				cs.append(["6", "Cano"])
			else:
				cs.append(["E", "Pôr %d ovos" % jogo.e2.ovos_cesta] if jogo.e2.ovos_cesta > 0 and li.ovos < Linhas.CABE_OVOS else ["", "%d de %d ovos" % [li.ovos, Linhas.CABE_OVOS]])
				cs.append(["7", "Esteira"])
			return cs + [["5", "Mudar de lugar"]]
		"caminhonete":
			if f == "potes" and jogo.potes > 0:
				return [["E", "Pôr %d %s. Tem %d de %d" % [jogo.potes, "pote" if jogo.potes == 1 else "potes", jogo.e2.carga.size(), jogo.e2.cabe_caminhao()]]]
			if jogo.potes > 0:
				cs.append(["3", "Usar a caixa de whey"])
			if jogo.e2.carga.size() > 0:
				cs.append(["E", "Mandar vender por %s" % Dados.dinheiro(jogo.e2.valor_da_carga())])
			return cs if cs else [["", "A fábrica enche sozinha" if jogo.linhas.base() else "A envasadora enche: cuide do leite" if jogo.tem.has("envasadora") else "Traga os potes na caixa"]]
	if jogo.cheio():
		return [["", "Cheio: leve até a %s. O leite já vai com você" % ("cozinha" if jogo.tem.has("panela") else "venda")]]
	if jogo.vendido < 5.0:
		return ([["W A S D", "Andar"], ["Shift", "Correr"]] if jogo.metros < 7.0 else []) + [["", "Vá até a vaca e olhe para ela"]]
	return []


## As ferramentas guardadas que têm carga, para lembrar de trocar.
func _outras_cargas(minimo: float, com_potes: bool) -> Array:
	var cs := []
	for i in Prototipo.FERRAMENTAS.size():
		var id: String = Prototipo.FERRAMENTAS[i].id
		if id != jogo.ferramenta and (jogo.cargas.get(id, 0.0) >= minimo or com_potes and id == "potes" and jogo.potes > 0):
			cs.append([str(i + 1), "Usar " + {"leite": "o leite", "potes": "os potes"}[id]])
	return cs


func avisar(t: String) -> void:
	if jogo.preparando:
		return
	_aviso.text = t
	_faixa.visible = false
	_aviso_t = 2.6


## Tira o anúncio da frente, para quem vai construir ver o chão.
func limpar() -> void:
	_faixa.visible = false


## Número que sobe e some, no lugar onde aconteceu.
func flutuar(t: String, pos: Vector3, cor: Color, esc := 1.0) -> void:
	var longe := jogo.camera.global_position.distance_to(pos)
	if jogo.robo or longe > (26.0 if t.begins_with("+$") else 11.0):      # de longe não dá para ler: só suja a tela
		return
	var l := Malhas.texto(jogo, t, pos + Vector3(randf_range(-0.12, 0.12), 0, 0), int(64 * esc), cor)
	l.scale = Vector3.ONE * clampf(longe / 6.0, 0.25, 4.0)      # do mesmo tamanho na tela, de perto ou de longe
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.shaded = false
	l.outline_size = 16
	l.outline_modulate = Campo.BREU
	l.font = Campo.fonte(800)
	var w := create_tween().set_parallel()
	w.tween_property(l, "position:y", pos.y + 0.75 * esc, 0.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	w.tween_property(l, "modulate:a", 0.0, 0.35).set_delay(0.6)
	w.tween_property(l, "outline_modulate:a", 0.0, 0.35).set_delay(0.6)
	w.chain().tween_callback(l.queue_free)


func festa_dinheiro() -> void:
	_dinheiro.pivot_offset = Vector2(0, _dinheiro.size.y)
	_dinheiro.scale = Vector2.ONE * 1.25
	create_tween().tween_property(_dinheiro, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func anunciar(titulo: String, linha: String) -> void:
	if jogo.preparando:
		return
	_esvaziar(_faixa)
	Campo.texto(_faixa, titulo.left(1) + titulo.substr(1).to_lower(), 54, Campo.CLARO, 800).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Campo.texto(_faixa, linha, 23).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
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
	if _qual in ["loja", "pausa", "encomendas", "arvore", "equipe"]:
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
	var v := _abrir("inicio", "Os primeiros minutos", 640, false)
	Estilo.texto(v, "Você tem uma vaca, um balde e uma venda ao lado de casa. Compre a ordenhadeira e, depois, faça a fazenda trabalhar sozinha.", 19, Estilo.TINTA, false, true)
	for l: String in ["W A S D ou setas andam, Shift corre, o mouse olha", "Na vaca e na panela: alterne os botões do mouse o mais rápido que puder", "Os números ou a roda do mouse trocam a ferramenta, na lista da direita", "Embaixo da mira aparece o que dá para fazer em cada lugar", "Esc para o jogo, o relógio, e ajusta a velocidade do mouse"]:
		Estilo.texto(v, "•  " + l, 18, Estilo.TINTA_2)
	Estilo.texto(v, "Aqui o que se testa é o ritmo.", 16, Estilo.CINZA, false, true)
	_botao(v, "Do começo", Estilo.VERDE, fechar, 24)
	_botao(v, "Fazenda completa, com tudo ligado", Color("8a5a00"), func() -> void:
		fechar()
		jogo.partir_completa(), 22)
	Estilo.texto(v, "Ou pule o que já está validado:", 18, Estilo.TINTA_2, true)
	var h := GridContainer.new()
	h.columns = 2
	h.add_theme_constant_override("h_separation", 10)
	h.add_theme_constant_override("v_separation", 8)
	v.add_child(h)
	for id: String in Prototipo.PARTIDAS:
		var b := _botao(h, Prototipo.PARTIDAS[id].nome, Estilo.AZUL, func() -> void:
			jogo.partir_de(id)
			fechar(), 20)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL


## O resumo da fazenda completa: o total e a linha de produção da máquina na mira, ou da faixa em que o jogador está.
func _diz_completa() -> String:
	var pl := jogo.planta
	var t := pl.total_previsto()
	_saindo.text = "Saindo agora: %d potes por minuto\nK: habilidades   J: equipe" % roundi(pl.total_agora())
	var qual := jogo.alvo.trim_suffix("_b") if Maquinas.e_copia(jogo.alvo) else ""
	var perto := 12.0
	if qual == "":
		for q: String in pl.fichas:
			var d := Vector2(jogo.linhas.pecas[q].position.x - jogo.jogador.position.x, jogo.linhas.pecas[q].position.z - jogo.jogador.position.z).length()
			if d < perto:
				perto = d
				qual = q
	var diz := "A fazenda toda: até %d potes, %s por minuto" % [roundi(t.potes), Dados.dinheiro(roundf(t.valor))]
	if t.salario > 0.0:
		diz += ", menos %s de salários" % Dados.dinheiro(t.salario)
	if qual:
		var g := pl.grupo_de(qual)
		var p := pl.previsto(g)
		diz += "\n%s: até %d potes, %s por minuto. Quem segura: %s" % [pl.nome_do_grupo(g), roundi(p.potes), Dados.dinheiro(roundf(p.valor)), p.segura]
	return diz


## As 12 habilidades do jogo original. Clicar liga ou desliga, e o total muda na hora.
func arvore() -> void:
	var pl := jogo.planta
	var v := _abrir("arvore", "Árvore de habilidades", 1080)
	var conta := Estilo.texto(v, "", 22, Estilo.TINTA, true)
	var sem := pl.skill.duplicate()
	pl.skill.clear()
	var base := pl.total_previsto()
	pl.skill = sem
	var escreve := func() -> void:
		var t := pl.total_previsto()
		conta.text = "Sem nenhuma: %d potes, %s por minuto.   Com as ligadas: %d potes, %s por minuto (%+d%%)" % [roundi(base.potes), Dados.dinheiro(roundf(base.valor)), roundi(t.potes), Dados.dinheiro(roundf(t.valor)), roundi((t.valor / maxf(base.valor, 1.0) - 1.0) * 100.0)]
	escreve.call()
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 18)
	v.add_child(h)
	for ramo: Array in Maquinas.SKILLS:
		var c := VBoxContainer.new()
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.custom_minimum_size.x = 340
		c.add_theme_constant_override("separation", 6)
		h.add_child(c)
		Estilo.texto(c, ramo[0], 22, Estilo.TINTA, true)
		for s: Array in ramo[1]:
			var b := _botao(c, "", Estilo.CINZA, func() -> void: pass, 19)
			var pinta := func() -> void:
				b.text = ("Ligada: " if pl.skill.has(s[0]) else "") + s[1]
				Estilo.botao(b, Estilo.VERDE if pl.skill.has(s[0]) else Estilo.AZUL if s[3] == "" else Estilo.CINZA, 19)
			pinta.call()
			b.disabled = s[3] != ""
			b.pressed.connect(func() -> void:
				pl.trocar_skill(s[0])
				pinta.call()
				escreve.call())
			Estilo.texto(c, s[2] + {"": "", "preco": ". Entra junto com os preços", "falta": ". Isso ainda não existe aqui"}[s[3]], 15, Estilo.TINTA_2, false, true)
	_botao(v, "Voltar", Estilo.VERDE, fechar)


## O quadro de vagas: em cada linha de produção, quem trabalha nela. Clicar contrata ou dispensa, e a conta muda na hora.
func equipe() -> void:
	var pl := jogo.planta
	var v := _abrir("equipe", "Quadro de vagas", 1180)
	Estilo.texto(v, "Cada pessoa trabalha em uma linha e recebe por minuto. O ganho só aparece se ela ajudar a parte que segura a linha.", 18, Estilo.TINTA_2, false, true)
	var total := Estilo.texto(v, "", 20, Estilo.TINTA, true)
	var g := GridContainer.new()
	g.columns = Maquinas.EQUIPE.size() + 2
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 7)
	v.add_child(g)
	Estilo.texto(g, "", 18)
	for f: String in Maquinas.EQUIPE:
		var x: Dictionary = Maquinas.EQUIPE[f]
		var c := VBoxContainer.new()
		c.custom_minimum_size.x = 176
		g.add_child(c)
		Estilo.texto(c, x.nome, 20, Estilo.TINTA, true)
		Estilo.texto(c, "%s. %s por minuto" % [x.diz, Dados.dinheiro(x.paga)], 14, Estilo.TINTA_2, false, true)
	Estilo.texto(g, "Sobra por minuto", 18, Estilo.TINTA, true)
	var contas: Array[Label] = []
	var escreve := func() -> void:
		var t := pl.total_previsto()
		total.text = "A fazenda toda: %s por minuto, menos %s de salários. Sobram %s" % [Dados.dinheiro(roundf(t.valor)), Dados.dinheiro(t.salario), Dados.dinheiro(roundf(t.valor - t.salario))]
		for i in contas.size():
			var p := pl.previsto(pl.grupo_de(pl.faixas[i].pecas[0]))
			contas[i].text = Dados.dinheiro(roundf(p.valor - p.salario))
	for i in pl.faixas.size():
		var nome := Estilo.texto(g, "%s\n%s" % [pl.faixas[i].nome, pl.faixas[i].diz], 15, Estilo.TINTA, true, true)
		nome.custom_minimum_size.x = 210
		for f: String in Maquinas.EQUIPE:
			var tem_posto := pl.posto(i, f) != ""
			var b := _botao(g, "", Estilo.CINZA, func() -> void: pass, 17)
			var pinta := func() -> void:
				var esta: bool = pl.equipe.has("%d:%s" % [i, f])
				b.text = "Sem serviço aqui" if not tem_posto else "Dispensar" if esta else "Contratar"
				Estilo.botao(b, Estilo.CINZA if not tem_posto else Estilo.VERDE if esta else Estilo.AZUL, 17)
			pinta.call()
			b.disabled = not tem_posto
			b.pressed.connect(func() -> void:
				pl.contratar(i, f)
				pinta.call()
				escreve.call())
		contas.append(Estilo.texto(g, "", 19, Estilo.TINTA, true))
	escreve.call()
	_botao(v, "Voltar", Estilo.VERDE, fechar)


func pausa() -> void:
	var v := _abrir("pausa", "Parado", 420)
	Estilo.texto(v, "Tempo de jogo: %s" % Prototipo.relogio(jogo.tempo), 20, Estilo.TINTA, true)
	Estilo.texto(v, "W A S D anda, Shift corre, Espaço pula. Os números ou a roda do mouse trocam a ferramenta.", 16, Estilo.TINTA_2, false, true)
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
	var hs := HBoxContainer.new()
	hs.add_theme_constant_override("separation", 12)
	v.add_child(hs)
	var s := Estilo.texto(hs, "Sons: %d%%" % roundi(Rede.volume_sons * 100.0), 20, Estilo.TINTA, true)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for m: Array in [["  -  ", -0.2], ["  +  ", 0.2]]:
		_botao(hs, m[0], Estilo.AZUL, func() -> void:
			Rede.volume_sons = clampf(Rede.volume_sons + m[1], 0.0, 1.0)
			Rede.gravar()
			s.text = "Sons: %d%%" % roundi(Rede.volume_sons * 100.0))
	_botao(v, "Recomeçar do zero", Color("8a5a00"), func() -> void: get_tree().reload_current_scene())
	_botao(v, "Sair", Color("b4452f"), func() -> void: get_tree().quit())


func apresentar_loja() -> void:
	if jogo.robo:
		return
	var v := _abrir("presente", "A venda gostou do seu leite", 560, false)
	Estilo.texto(v, "Você vendeu 20 L. Tome $ 10 de presente: dá para comprar as duas primeiras melhorias agora mesmo.", 19, Estilo.TINTA, false, true)
	_botao(v, "Ver a loja", Estilo.VERDE, abrir_loja, 22)


## A loja: a venda fica desfocada atrás, e as máquinas e as ferramentas ficam nas tábuas (loja.gd).
func abrir_loja(quer := "") -> void:
	if jogo.robo:
		return
	_tirar()
	_qual = "loja"
	jogo.parado = true
	_faixa.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_janela = Control.new()
	_janela.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.add_child(_janela)
	_raiz.move_child(_janela, _placar.get_index())      # o dinheiro continua por cima, no lugar de sempre
	var fundo := ColorRect.new()
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	var m := ShaderMaterial.new()
	m.shader = preload("res://prototipo/desfoque.gdshader")
	m.set_shader_parameter("breu", Campo.BREU)
	fundo.material = m
	_janela.add_child(fundo)
	loja = LojaProto.new()
	loja.jogo = jogo
	_janela.add_child(loja)
	var prox: String = "" if jogo.livre else jogo.proxima().get("id", "")
	loja.abrir(quer if quer else "" if prox == "mais_vaca" else prox)      # a vaca se compra no curral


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


## As encomendas do contêiner. O jogo para enquanto se escolhe.
func encomendas() -> void:
	if jogo.robo:
		return
	var x := jogo.exporta
	var v := _abrir("encomendas", "Encomendas", 780)
	for o in x.ativas:
		var h := HBoxContainer.new()
		v.add_child(h)
		var t := Estilo.texto(h, "%s\n%s" % [Exporta.leva(o), "Paga %s, %s" % [Dados.dinheiro(o.paga), Exporta.falta_tempo(o)] if o.resta > 0.0 else "Atrasada: paga " + Dados.dinheiro(o.atraso)], 20, Estilo.VERDE, true)
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_botao(h, "Desistir", Color("b4452f"), func() -> void:
			x.desistir(o)
			encomendas(), 18)
	if x.vagas() > 0:
		for i in x.ofertas.size():
			var o := x.ofertas[i]
			var h := HBoxContainer.new()
			h.add_theme_constant_override("separation", 14)
			v.add_child(h)
			var t := Estilo.texto(h, "%s\n%s: em %s, paga %s. Com atraso, %s" % [Exporta.pede(o), o.pressa, Prototipo.relogio(o.prazo), Dados.dinheiro(o.paga), Dados.dinheiro(o.atraso)], 20, Estilo.TINTA, true)
			t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var b := _botao(h, "Aceitar", Estilo.VERDE, func() -> void:
				if x.aceitar(i):
					fechar(), 20)
			b.disabled = not x.pronto_para_carregar()
	Estilo.texto(v, "Falta ligar a esteira da envasadora no contêiner" if not x.pronto_para_carregar() else "No silo agora: %s. Entregue %d no prazo: já foram %d" % [Milho.PRIMEIRO[jogo.milho.primeiro], Exporta.META, x.no_prazo], 17, Estilo.TINTA_2, false, true)


func final() -> void:
	if jogo.robo:
		return
	if jogo.exporta.pronto:
		anunciar("%d ENCOMENDAS NO PRAZO!" % Exporta.META, "A fazenda agora exporta")
	elif jogo.milho.pronto:
		anunciar("%s POR MINUTO!" % Dados.dinheiro(Milho.META), "A lavoura pagou a escolha que você fez")
	else:
		anunciar("60 POTES POR MINUTO!", "Leite, ovos, misturador e caminhonete no mesmo ritmo")
	await get_tree().create_timer(2.4).timeout
	resultado()


func resultado() -> void:
	var etapa := 5 if jogo.exporta.pronto else 4 if jogo.milho.pronto else 0
	var v := _abrir("resultado", "Fim do teste", 860, false)
	Estilo.texto(v, "Você chegou em %s. O alvo do desenho é %s." % [Prototipo.relogio(jogo.tempo), Prototipo.relogio({0: Prototipo.ALVO_60, 4: 53.0, 5: 72.0}[etapa] * 60.0)], 22, Estilo.VERDE, true)
	var g := GridContainer.new()
	g.columns = 6      # duas compras por linha: a lista cresceu e os botões saíam da tela
	g.add_theme_constant_override("h_separation", 34)
	v.add_child(g)
	for t: String in ["Compra", "Você", "Alvo", "Compra", "Você", "Alvo"]:
		Estilo.texto(g, t, 16, Estilo.CINZA, true)
	g.add_theme_constant_override("v_separation", 1)
	for c: Dictionary in Prototipo.COMPRAS:
		if c.get("etapa", 0) != etapa:      # cada fim mostra a sua etapa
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
	_botao(h, {0: "Continuar até 120 por minuto", 4: "Continuar: exportação", 5: "Continuar jogando"}[etapa], Estilo.VERDE, fechar)
	_botao(h, "Jogar de novo", Color("8a5a00"), func() -> void: get_tree().reload_current_scene())
	_botao(h, "Sair", Color("b4452f"), func() -> void: get_tree().quit())
