class_name OpcoesLoja
extends Control
## Pente fino 1, item V1: três modelos de loja, para o Pedro escolher. Não faz parte do jogo.
## Rodar loja.tscn. F1, F2 e F3 trocam o modelo; Tab troca a página; setas ou WASD escolhem; E constrói; R melhora.
## Para as fotos: loja.tscn -- pasta=C:/onde

const ROSCA := Color("f4ead2")      # o creme das melhorias: o dourado é só de construir
const MADEIRA := Color("8a5f3a")
const MADEIRA_ESC := Color("5b3d26")
const MADEIRA_CLARA := Color("b98a58")
const LOTES := [["Quintal", 0], ["Primeiras máquinas", 30], ["Venda automática", 120], ["Fábrica sozinha", 250], ["Fábrica grande", 400], ["Milho", 1200], ["Exportação", 4000]]
const SVG := {
	"casa": '<path d="M12 3 2.5 11h2.7v9.5h13.6V11h2.7z" fill="#fff"/><path d="M12 10.2v7M8.5 13.7h7" stroke="#000" stroke-width="2.4"/>',
	"mais": '<path d="M12 4v16M4 12h16" stroke="#fff" stroke-width="4.4" stroke-linecap="round"/>',
	"sobe": '<path d="M12 3 3.5 12H8.6v8.5h6.8V12h5.1z" fill="#fff"/>',
	"cadeado": '<path d="M7.5 11V7.8a4.5 4.5 0 0 1 9 0V11" fill="none" stroke="#fff" stroke-width="2.6"/><rect x="4.5" y="10.5" width="15" height="10.5" rx="2" fill="#fff"/>',
	"feito": '<path d="m4 12.5 5.5 5.5L20 7" fill="none" stroke="#fff" stroke-width="3.6" stroke-linecap="round" stroke-linejoin="round"/>',
	"caixa": '<path d="M3 8 12 3.5 21 8v9l-9 4.5L3 17z" fill="none" stroke="#fff" stroke-width="2.3" stroke-linejoin="round"/><path d="m3 8 9 4.5L21 8M12 12.500v9" fill="none" stroke="#fff" stroke-width="2.3"/>',
	"aqui": '<path d="M12 22 5 11.500a7.500 7.500 0 1 1 14 0z" fill="#fff"/>',
	"mao": '<g stroke="#8a4b2c" stroke-width=".7" stroke-linejoin="round"><path d="M7.200 16.500 8 22.500h7.700l1.200-6z" fill="#3f6c86"/><path d="M5.200 7.200q0-1.700 1.600-1.700h10.600q1.900 0 1.900 1.900v6.300q0 4-4 4H9.400q-4.200 0-4.200-4z" fill="#d99a6c"/><rect x="5.200" y="3.600" width="3.700" height="7.600" rx="1.700" fill="#e8b087"/><rect x="8.900" y="2.900" width="3.600" height="8.300" rx="1.700" fill="#e8b087"/><rect x="12.500" y="3.200" width="3.500" height="8" rx="1.700" fill="#e8b087"/><rect x="16" y="4.200" width="3.300" height="7" rx="1.600" fill="#e8b087"/><path d="M5.200 12.200q-1.900-.2-1.900 1.500 0 1.500 2.200 1.700l6 .5q1.900 0 1.900-1.700t-1.900-1.800z" fill="#e8b087"/></g>'}

## As construções. "mel" são os níveis que faltam: [nível, nome, de, para, unidade, ganho, preço]. Os números sem origem no README são só exemplo.
var cons := [
	{"nome": "Ordenhadeira", "lote": 1, "tem": 2, "faz": "20 L por minuto", "preco": 1500, "n": 2, "max": 2, "fotos": ["inicio/ordenhadeira", "fabrica/ordenhadeira_2"], "mel": []},
	{"nome": "Galinheiro", "lote": 1, "tem": 2, "faz": "24 ovos por minuto", "preco": 1800, "n": 2, "max": 4, "fotos": ["inicio/galinheiro", "fabrica/galinheiro_2", "fabrica/galinheiro_3", "fabrica/galinheiro_4"],
		"mel": [[3, "Nível 3", 24, 40, "ovos por minuto", 67, 3500], [4, "Nível 4", 40, 63, "ovos por minuto", 58, 5500]]},
	{"nome": "Caminhonete", "lote": 2, "tem": 1, "faz": "24 potes por viagem", "preco": 4000, "n": 1, "max": 3, "fotos": ["inicio/caminhonete", "inicio/caminhonete", "inicio/caminhonete"],
		"mel": [[2, "Reforçada", 24, 48, "potes por viagem", 100, 3500], [3, "Carroceria alta", 48, 96, "potes por viagem", 100, 10000]]},
	{"nome": "Envasadora", "lote": 2, "tem": 1, "faz": "120 potes por minuto", "preco": 5000, "n": 1, "max": 1, "fotos": ["fabrica/envasadora_1"], "mel": []},
	{"nome": "Receptor de leite", "lote": 3, "tem": 1, "faz": "guarda 240 L", "preco": 2000, "n": 1, "max": 3, "fotos": ["pecas/receptor_1", "pecas/receptor_2", "pecas/receptor_3"],
		"mel": [[2, "Nível 2", 240, 480, "L guardados", 100, 3000], [3, "Nível 3", 480, 960, "L guardados", 100, 7000]]},
	{"nome": "Depósito de ovos", "lote": 3, "tem": 1, "guardado": true, "faz": "guarda 48 ovos", "preco": 2000, "n": 1, "max": 3, "fotos": ["fabrica/deposito_ovos_1", "fabrica/deposito_ovos_2", "fabrica/deposito_ovos_3"],
		"mel": [[2, "Nível 2", 48, 96, "ovos guardados", 100, 3000], [3, "Nível 3", 96, 192, "ovos guardados", 100, 7000]]},
	{"nome": "Curral", "lote": 4, "tem": 1, "faz": "7 de 10 vacas", "preco": 3000, "n": 1, "max": 3, "fotos": ["fabrica/curral_2", "fabrica/curral_3", "fabrica/curral_4"],
		"mel": [[2, "Nível 2", 10, 15, "vacas", 50, 6000], [3, "Nível 3", 15, 20, "vacas", 33, 12000]]},
	{"nome": "Misturador", "lote": 4, "tem": 3, "faz": "45 potes por minuto", "preco": 13500, "n": 1, "max": 2, "fotos": ["fabrica/misturador_1", "fabrica/misturador_2"],
		"mel": [[2, "Motor forte", 45, 75, "potes por minuto", 67, 12000]]},
	{"nome": "Lavoura de milho", "lote": 5, "tem": 2, "faz": "12 sacas por minuto", "preco": 18000, "n": 1, "max": 2, "fotos": ["fabrica/lavoura_1", "fabrica/lavoura_2"],
		"mel": [[2, "Irrigação", 12, 18, "sacas por minuto", 50, 12000]]},
	{"nome": "Silo", "lote": 5, "tem": 1, "faz": "guarda 60 sacas", "preco": 7000, "n": 1, "max": 3, "fotos": ["fabrica/silo_1", "fabrica/silo_2", "fabrica/silo_3"],
		"mel": [[2, "Nível 2", 60, 120, "sacas guardadas", 100, 8000], [3, "Nível 3", 120, 240, "sacas guardadas", 100, 16000]]},
	{"nome": "Moinho de ração", "lote": 5, "tem": 1, "faz": "+50% leite e ovos", "preco": 11000, "n": 1, "max": 2, "fotos": ["fabrica/moinho_1", "fabrica/moinho_2"],
		"mel": [[2, "Nível 2", 50, 75, "% a mais de leite e ovos", 50, 15000]]},
	{"nome": "Extratora", "lote": 5, "tem": 1, "faz": "20 potes por minuto", "preco": 20000, "n": 1, "max": 2, "fotos": ["fabrica/prensa_1", "fabrica/prensa_2"],
		"mel": [[2, "Prensa dupla", 20, 40, "potes por minuto", 100, 90000]]},
	{"nome": "Contêiner", "lote": 6, "tem": 0, "faz": "encomendas que pagam até o dobro", "preco": 80000, "n": 1, "max": 1, "fotos": ["fabrica/conteiner"], "mel": []}]
## As famílias de ferramenta: [nome, quanto leva, foto, tamanho na tela, preço].
var fams := [
	{"nome": "Leite", "un": "L", "n": 2, "v": [["Balde de 5 L", 5, "balde", 0.62, 0], ["Balde de 10 L", 10, "balde", 0.78, 15], ["Carrinho com latões", 30, "carrinho", 0.92, 60], ["Carrinho de 60 L", 60, "inicio/leite_60", 1.0, 800]]},
	{"nome": "Potes", "un": "potes", "n": 1, "v": [["Caixa de 6", 6, "inicio/potes_1", 0.66, 0], ["Caixa de 12", 12, "inicio/potes_2", 0.84, 500], ["Caixa alta de 24", 24, "inicio/potes_3", 0.92, 2500], ["Carrinho de 48", 48, "inicio/potes_4", 1.12, 15000]]},
	{"nome": "Ovos", "un": "ovos", "n": 0, "v": [["Cartela de 6", 6, "inicio/ovos_1", 0.62, 0], ["Cartela com alça de 12", 12, "inicio/ovos_2", 0.84, 500], ["Armário de 24", 24, "inicio/ovos_3", 0.96, 2500], ["Estante de 48", 48, "inicio/ovos_4", 1.12, 9000]]}]
var voce := [{"nome": "Mão firme", "diz": "Cada clique tira o dobro de leite", "preco": 15, "tem": true, "foto": "mao"}, {"nome": "Banquinho", "diz": "Sentado, cada clique tira o dobro de novo", "preco": 50, "tem": false, "foto": "banco"}]

var dinheiro := 14000
var potes := 2650
var modelo := 0
var pagina := 0
var sel := "c1"               # c construção, m melhoria, f família, v você, l lote
var fotos := {}
var icones := {}
var alvos := {}               # chave: {n: Control, e: Callable, r: Callable}
var cena: Control
var modelos: Array
var rolagem := 0.0
var pronto := false


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	get_window().content_scale_factor = TelasProto.TAMANHO
	for k: String in SVG:
		var i := Image.new()
		i.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="24" height="24">%s</svg>' % SVG[k].replace("#000", "#0b2422"), 10.0)
		i.generate_mipmaps()
		icones[k] = ImageTexture.create_from_image(i)
	fotos.mao = icones.mao
	await _fotografar()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var f := TextureRect.new()
	f.texture = ImageTexture.create_from_image(Image.load_from_file("res://prototipo/opcoes_loja/venda.jpg"))
	f.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	f.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	f.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(f)
	var d := ColorRect.new()
	d.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var m := ShaderMaterial.new()
	m.shader = preload("res://prototipo/desfoque.gdshader")
	m.set_shader_parameter("breu", Campo.BREU)
	d.material = m
	add_child(d)
	modelos = [LojaA.new(self), LojaB.new(self), LojaC.new(self)]
	pronto = true
	desenhar()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("pasta="):
			await _tirar(a.trim_prefix("pasta="))


func _tirar(pasta: String) -> void:
	get_window().borderless = true
	get_window().size = Vector2i(1920, 1080)
	get_window().position = Vector2i.ZERO
	await get_tree().create_timer(0.4).timeout
	for q: Array in [["A1", 0, 0, "c1"], ["A2", 0, 1, "m1"], ["A3", 0, 2, "f0"], ["A4", 0, 0, "l6"], ["B1", 1, 0, "c1"], ["B2", 1, 1, "f0"], ["B3", 1, 0, "l6"], ["C1", 2, 0, "c1"], ["C2", 2, 1, "f0"], ["C3", 2, 0, "l6"], ["C4", 2, 0, "c8"]]:
		modelo = q[1]
		pagina = q[2]
		sel = q[3]
		rolagem = 0.0
		desenhar()
		desenhar()      # a rolagem se acerta na segunda
		await get_tree().create_timer(0.5).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [pasta, q[0]])
	print("FOTOS prontas")
	get_tree().quit()


# ---------- fotos dos modelos do jogo

func _fotografar() -> void:
	var v := SubViewport.new()
	var c := Camera3D.new()
	v.size = Vector2i(640, 640)
	Vitrine.palco(v, c)
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(v)
	var ids := ["balde", "carrinho", "inicio/leite_60", "banco"]
	var lugares: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://modelos/fazenda/inicio/lugares_mao.json"))
	for k in range(1, 5):
		ids.append_array(["inicio/potes_%d" % k, "inicio/ovos_%d" % k])
	for x: Dictionary in cons:
		for q: String in x.fotos:
			if q not in ids:
				ids.append(q)
	for id: String in ids:
		var n := Node3D.new()
		v.add_child(n)
		if id.begins_with("inicio/potes_") or id.begins_with("inicio/ovos_"):
			var g := Fazenda3D.por(n, id)
			var l: Dictionary = lugares[id.trim_prefix("inicio/")]
			for k in l.lugares.size():
				var pt := Vector3(l.lugares[k][0], l.lugares[k][1], l.lugares[k][2])
				var x := Formas.pote(g, pt) if "potes" in id else Fazenda3D.por(g, "inicio/ovo_caipira" if k % 5 in [1, 3] else "inicio/ovo_em_pe", pt)
				x.scale = Vector3.ONE * float(l.escala)
		elif "/" in id:
			var m := Fazenda3D.por(n, id)
			if m.has_node("leite"):
				m.get_node("leite").visible = true
			if "lavoura" in id:
				Fazenda3D.por(n, "fabrica/plantas_milho")
			if "curral" in id:
				Malhas.vaca(Formas.grupo(n, Vector3(-0.65, 0.05, 0.15)), "holandesa")
		else:
			Vitrine.montar(n, id)
		await get_tree().process_frame
		await get_tree().process_frame
		var t := Vitrine.tamanho(n)
		c.size = t.size.length() * 1.05
		c.look_at_from_position(t.get_center() + (Vector3(1.0, 0.55, 0.7) if id == "carrinho" else Vector3(0.75, 0.5, 1.0)).normalized() * 30.0, t.get_center())
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var f := v.get_texture().get_image()
		f = f.get_region(f.get_used_rect())
		f.generate_mipmaps()
		fotos[id] = ImageTexture.create_from_image(f)
		n.free()
	v.queue_free()


# ---------- desenho

func desenhar() -> void:
	if cena:
		cena.free()
	alvos.clear()
	cena = Control.new()
	add_child(cena)
	cena.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	tx(cena, "Venda", 52, Vector2(48, 26), Campo.CLARO, 800)
	var h := Campo.linha(cena, 10)
	h.position = Vector2(size.x - 170, 40)
	Campo.tecla(h, "Esc", 17)
	Campo.texto(h, "Voltar", 21, Campo.CLARO, 700, false)
	tx(cena, Dados.dinheiro(dinheiro), 50, Vector2(36, size.y - 92), Campo.CLARO, 800)
	modelos[modelo].desenhar(cena)


func tx(pai: Node, t: String, tam: int, pos: Vector2, cor := Campo.CLARO, peso := 600, largura := 0.0, lado := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Campo.texto(pai, t, tam, cor, peso, false)
	l.position = pos
	if largura:
		l.size.x = largura
		l.custom_minimum_size.x = largura
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.horizontal_alignment = lado
	return l


## Foto apoiada no chão: "base" é o meio da beira de baixo.
func pe(pai: Node, id: String, base: Vector2, tam: Vector2, sombra := false) -> TextureRect:
	var t: Texture2D = fotos[id]
	var e := minf(tam.x / t.get_width(), tam.y / t.get_height())
	var r := TextureRect.new()
	r.texture = t
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	r.mouse_filter = MOUSE_FILTER_IGNORE
	pai.add_child(r)
	r.size = t.get_size() * e
	r.position = base - Vector2(r.size.x / 2.0, r.size.y)
	if sombra:
		vulto(r)
	return r


## O que ainda não abriu aparece só como vulto.
func vulto(r: TextureRect) -> void:
	var s := Shader.new()
	s.code = "shader_type canvas_item; void fragment(){ COLOR = vec4(0.30, 0.42, 0.40, texture(TEXTURE, UV).a); }"
	r.material = ShaderMaterial.new()
	r.material.shader = s


func ico(pai: Node, id: String, pos: Vector2, lado: float, cor := Campo.CLARO) -> TextureRect:
	var i := Campo.imagem(pai, icones[id], Vector2.ONE * lado)
	i.position = pos
	i.size = Vector2.ONE * lado
	i.modulate = cor
	return i


func caixa(pai: Node, r: Rect2, cor: Color, canto := 8, borda := Color(0, 0, 0, 0), grossa := 2) -> Panel:
	var p := Panel.new()
	var s := StyleBoxFlat.new()
	s.bg_color = cor
	s.set_corner_radius_all(canto)
	if borda.a:
		s.border_color = borda
		s.set_border_width_all(grossa)
	p.add_theme_stylebox_override("panel", s)
	p.mouse_filter = MOUSE_FILTER_IGNORE
	pai.add_child(p)
	p.position = r.position
	p.size = r.size
	return p


## Área que se escolhe com o mouse ou com as setas.
func alvo(pai: Node, chave: String, r: Rect2, e := Callable(), melhora := Callable()) -> void:
	var c := Control.new()
	pai.add_child(c)
	c.position = r.position
	c.size = r.size
	c.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	c.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			if ev.double_click and e.is_valid():
				e.call_deferred()
			else:
				escolher.call_deferred(chave))
	alvos[chave] = {"n": c, "e": e, "r": melhora}


func escolher(chave: String) -> void:
	sel = chave
	desenhar()
	desenhar()


## Botão de preço. Dourado com casa: mais uma construção. Creme com seta: melhoria. Só contorno: falta dinheiro.
func preco(pai: Node, pos: Vector2, tipo: String, texto: String, valor: int, faz: Callable, tam := 17, largura := 0.0, tecla := "") -> Control:
	var da := dinheiro >= valor
	var b := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = (Campo.OURO if tipo != "sobe" else ROSCA) if da else Color(Campo.BREU, 0.55)
	s.border_color = Color(Campo.FRACO, 0.55)
	s.set_border_width_all(0 if da else 2)
	s.set_corner_radius_all(7)
	s.content_margin_left = 10
	s.content_margin_right = 11
	s.content_margin_top = 4
	s.content_margin_bottom = 5
	b.add_theme_stylebox_override("panel", s)
	b.position = pos
	b.custom_minimum_size.x = largura
	pai.add_child(b)
	var h := Campo.linha(b, 7)
	var cor := Campo.BREU if da else Campo.FRACO
	var i := Campo.imagem(h, icones[tipo], Vector2.ONE * (tam + 1))
	i.modulate = cor
	if texto:
		Campo.texto(h, texto, tam, cor, 600, false)
	var v := Campo.texto(h, Dados.dinheiro(valor), tam, cor, 800, false)
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	if tecla:
		Campo.texto(h, tecla, tam - 3, Color(cor, 0.75), 800, false).size_flags_vertical = SIZE_SHRINK_CENTER
	b.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	b.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			faz.call_deferred())
	b.size = b.get_combined_minimum_size()
	return b


func barra(pai: Node, r: Rect2, parte: float) -> void:
	caixa(pai, r, Color(1, 1, 1, 0.2), int(r.size.y / 2))
	caixa(pai, Rect2(r.position, Vector2(maxf(r.size.x * parte, r.size.y), r.size.y)), Campo.OURO, int(r.size.y / 2))


func faltam_potes(l: int) -> int:
	return maxi(LOTES[l][1] - potes, 0)


func do_lote(l: int) -> Array:
	return range(cons.size()).filter(func(i: int) -> bool: return cons[i].lote == l)


func quanto(m: Array, i: int) -> String:
	return ("+%d%s" if "%" in m[4] else "%d %s") % [m[i], m[4]]


# ---------- comprar

func _pagar(v: int) -> bool:
	if dinheiro < v:
		return false
	dinheiro -= v
	return true


func construir(i: int) -> void:
	var c: Dictionary = cons[i]
	if not faltam_potes(c.lote) and _pagar(c.preco):
		c.tem += 1
		c.preco = roundi(c.preco * 1.35 / 100.0) * 100
	escolher("c%d" % i)


func melhorar(i: int, manter := "") -> void:
	var c: Dictionary = cons[i]
	if c.mel and _pagar(c.mel[0][6]):
		var m: Array = c.mel.pop_front()
		c.n = m[0]
		c.faz = quanto(m, 3)
	escolher(manter if manter else "c%d" % i)


func evoluir(f: int) -> void:
	var x: Dictionary = fams[f]
	if x.n < 3 and _pagar(x.v[x.n + 1][4]):
		x.n += 1
	escolher("f%d" % f)


func aprender(i: int) -> void:
	if not voce[i].tem and _pagar(voce[i].preco):
		voce[i].tem = true
	escolher("v%d" % i)


# ---------- teclado

func _input(e: InputEvent) -> void:
	if not pronto or not e is InputEventKey or not e.pressed or e.echo:
		return
	var k: int = e.physical_keycode
	if k in [KEY_F1, KEY_F2, KEY_F3]:
		modelo = k - KEY_F1
		ir(0)
	elif k == KEY_TAB:
		ir(pagina + 1)
	elif k in [KEY_E, KEY_ENTER, KEY_R]:
		var q: Callable = alvos.get(sel, {}).get("r" if k == KEY_R else "e", Callable())
		if q.is_valid():
			q.call()
	elif k == KEY_ESCAPE:
		get_tree().quit()
	else:
		var d: Vector2 = {KEY_A: Vector2.LEFT, KEY_LEFT: Vector2.LEFT, KEY_D: Vector2.RIGHT, KEY_RIGHT: Vector2.RIGHT, KEY_W: Vector2.UP, KEY_UP: Vector2.UP, KEY_S: Vector2.DOWN, KEY_DOWN: Vector2.DOWN}.get(k, Vector2.ZERO)
		if d:
			_andar(d)


func ir(p: int) -> void:
	pagina = posmod(p, modelos[modelo].PAGINAS.size())
	rolagem = 0.0
	escolher(["c1", "m1", "f0"][pagina] if modelo == 0 else ["c1", "f0"][pagina])


func _andar(d: Vector2) -> void:
	if not alvos.has(sel):
		return
	var de: Vector2 = alvos[sel].n.get_global_rect().get_center()
	var melhor := ""
	var menor := INF
	for q: String in alvos:
		var v: Vector2 = alvos[q].n.get_global_rect().get_center() - de
		var frente := v.dot(d)
		var lado := absf(v.dot(d.orthogonal()))
		if q != sel and frente > 4.0 and lado < frente * 2.5 + 40.0 and frente + lado * 2.0 < menor:
			menor = frente + lado * 2.0
			melhor = q
	if melhor:
		escolher(melhor)
	elif d.x:
		ir(pagina + int(d.x))


## As páginas, em cima. Cada uma com o seu desenho: casa, seta ou balde.
func paginas(pai: Node, nomes: Array) -> void:
	var x := 36.0
	for i in nomes.size():
		var esta := i == pagina
		var g := Control.new()
		pai.add_child(g)
		g.position = Vector2(x, 104)
		if nomes[i][1] == "balde":
			pe(g, "balde", Vector2(28, 40), Vector2(34, 34))
		else:
			ico(g, nomes[i][1], Vector2(13, 11), 28, Campo.OURO_LETRA if esta else Campo.CLARO)
		var l := tx(g, nomes[i][0], 23, Vector2(52, 8), Campo.OURO_LETRA if esta else Campo.CLARO, 700)
		var w: float = 68 + l.get_combined_minimum_size().x
		if esta:
			caixa(g, Rect2(0, 48, w, 4), Campo.OURO, 0)
		g.size = Vector2(w, 52)
		g.mouse_default_cursor_shape = CURSOR_POINTING_HAND
		g.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton and ev.pressed:
				ir.call_deferred(i))
		x += w + 14
	var h := Campo.linha(pai, 0)
	h.position = Vector2(x + 4, 118)
	Campo.tecla(h, "Tab", 14, Campo.FRACO)
