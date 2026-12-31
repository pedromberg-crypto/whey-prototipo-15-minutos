class_name LojaProto
extends Control
## A loja, "A prateleira": as máquinas ficam nas tábuas da venda. Em cada uma, duas etiquetas: a dourada constrói mais uma, a creme melhora.
## Escolha do Pedro no pente fino 1, item V1, modelo B. Só desenha e escolhe: preço, ordem e compra são de jogo.gd e maquinas.gd.
## Tab troca a página; setas ou WASD escolhem; E constrói; R melhora.

const ROSCA := Color("f4ead2")      # o creme das melhorias: o dourado é só de construir
const MADEIRA := Color("8a5f3a")
const MADEIRA_ESC := Color("5b3d26")
const MADEIRA_CLARA := Color("b98a58")
const ALTO := 216.0
const SVG := {
	"casa": '<path d="M12 3 2.5 11h2.7v9.5h13.6V11h2.7z" fill="#fff"/><path d="M12 10.2v7M8.5 13.7h7" stroke="#000" stroke-width="2.4"/>',
	"mais": '<path d="M12 4v16M4 12h16" stroke="#fff" stroke-width="4.4" stroke-linecap="round"/>',
	"sobe": '<path d="M12 3 3.5 12H8.6v8.5h6.8V12h5.1z" fill="#fff"/>',
	"cadeado": '<path d="M7.5 11V7.8a4.5 4.5 0 0 1 9 0V11" fill="none" stroke="#fff" stroke-width="2.6"/><rect x="4.5" y="10.5" width="15" height="10.5" rx="2" fill="#fff"/>',
	"feito": '<path d="m4 12.5 5.5 5.5L20 7" fill="none" stroke="#fff" stroke-width="3.6" stroke-linecap="round" stroke-linejoin="round"/>',
	"caixa": '<path d="M3 8 12 3.5 21 8v9l-9 4.5L3 17z" fill="none" stroke="#fff" stroke-width="2.3" stroke-linejoin="round"/><path d="m3 8 9 4.5L21 8M12 12.500v9" fill="none" stroke="#fff" stroke-width="2.3"/>'}

## A partida normal. Cada tábua: [nome, máquinas, quando chega, compra que abre].
const PRATELEIRAS := [
	["Primeiras máquinas", ["misturador", "ordenhadeira", "galinheiro", "caminhonete"], "", ""],
	["Fábrica", ["envasadora", "receptor", "deposito", "curral"], "Chega depois da ordenhadeira", "ordenhadeira"],
	["Milho", ["lavoura", "silo", "moinho", "extratora"], "Chega com 120 potes por minuto", "cento"],
	["Exportação", ["conteiner"], "Chega com $ 21.000 por minuto", "porto"]]
## mais: as compras que constroem, na ordem. sobe: as que melhoram, com o ganho em %. foto: a de cada nível, ou a de cada compra feita.
const MAQUINAS := {
	"misturador": {"nome": "Misturador", "mais": ["panela", "misturador", "misturador3"], "sobe": [["panelao", 200], ["mexedor", 0], ["misturador2", 100], ["turbo", 67]], "foto": ["panela", "panelao", "mexedor", "mexedor", "mexedor"]},
	"ordenhadeira": {"nome": "Ordenhadeira", "mais": ["ordenhadeira"], "sobe": [["vaca2", 100]], "foto": ["inicio/ordenhadeira", "fabrica/ordenhadeira_2"]},
	"galinheiro": {"nome": "Galinheiro", "mais": ["galinheiro", "granja"], "sobe": [["galinheiro2", 100], ["galinheiro3", 67], ["galinheiro4", 58]], "foto": ["inicio/galinheiro", "fabrica/galinheiro_2", "fabrica/galinheiro_3", "fabrica/galinheiro_4"]},
	"caminhonete": {"nome": "Caminhonete", "mais": ["caminhonete"], "sobe": [["motor", 0], ["cliente", 0], ["caminhonete2", 100], ["caminhonete3", 100]], "foto": ["inicio/caminhonete"]},
	"envasadora": {"nome": "Envasadora", "mais": ["envasadora"], "sobe": [], "foto": ["fabrica/envasadora_1"]},
	"receptor": {"nome": "Receptor de leite", "mais": ["receptor"], "sobe": [], "foto": ["pecas/receptor_1"]},
	"deposito": {"nome": "Depósito de ovos", "mais": ["deposito"], "sobe": [], "foto": ["fabrica/deposito_ovos_1"]},
	"curral": {"nome": "Curral", "mais": ["curral", "curral2"], "sobe": [], "foto": ["fabrica/curral_2"]},
	"lavoura": {"nome": "Lavoura de milho", "mais": ["lavoura", "lavoura2"], "sobe": [["irrigacao", 50]], "foto": ["fabrica/lavoura_1", "fabrica/lavoura_2"]},
	"silo": {"nome": "Silo", "mais": ["silo"], "sobe": [], "foto": ["fabrica/silo_1"]},
	"moinho": {"nome": "Moinho de ração", "mais": ["moinho"], "sobe": [], "foto": ["fabrica/moinho_1"]},
	"extratora": {"nome": "Extratora", "mais": ["extratora"], "sobe": [["prensa2", 67]], "foto": ["fabrica/prensa_1", "fabrica/prensa_2"]},
	"conteiner": {"nome": "Contêiner", "mais": ["conteiner"], "sobe": [["doca2", 100]], "foto": ["fabrica/conteiner"]}}
## A fazenda completa: os tipos de Maquinas.TIPOS, quatro por tábua.
const COMPLETA := [
	["Leite e ovos", ["curral", "receptor", "granja", "organizador"], "", ""],
	["Whey", ["deposito", "misturador", "refinadora", "envase"], "", ""],
	["Entrega e peixe", ["encaixotadora", "doca", "tanque", "prensa"], "", ""],
	["Milho, soja e amendoim", ["lavoura", "silo", "moinho", "extratora"], "", ""]]
## O tamanho de cada ferramenta na tábua, da menor para a maior.
const NA_TABUA := {"leite": [0.62, 0.78, 0.92, 1.0], "potes": [0.66, 0.84, 0.92, 1.12], "ovos": [0.62, 0.84, 0.96, 1.12]}
const FAMILIA := ["leite", "potes", "ovos"]
const VOCE := ["mao", "banco"]

static var icones := {}

var jogo: Prototipo
var pagina := 0
var sel := ""                 # c + máquina, f + família, v + o que melhora em você, l + tábua fechada
var recado := ""
var _alvos := {}              # chave: {n: Control, e: Callable, r: Callable}
var _cena: Control
var _rolo := 0.0
var _segue := true            # a rolagem vai até o que está escolhido


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	if icones.is_empty():
		for k: String in SVG:
			var i := Image.new()
			i.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="24" height="24">%s</svg>' % SVG[k].replace("#000", "#0b2422"), 10.0)
			i.generate_mipmaps()
			icones[k] = ImageTexture.create_from_image(i)
	resized.connect(desenhar)


## Abre na máquina ou na ferramenta desta compra.
func abrir(quer: String) -> void:
	for t: Array in _tabuas():
		for m: String in t[1]:
			if quer == m or not jogo.livre and (quer in MAQUINAS[m].mais or MAQUINAS[m].sobe.any(func(x: Array) -> bool: return x[0] == quer)):
				sel = "c" + m
	for f: String in FAMILIA:
		if quer and Prototipo.FAMILIAS[f].v.any(func(x: Array) -> bool: return x[3] == quer):
			pagina = 1
			sel = "f" + f
	if quer in VOCE:
		pagina = 1
		sel = "v" + quer
	if sel == "":
		sel = "c" + _tabuas()[0][1][0]
	desenhar()


func _tabuas() -> Array:
	return COMPLETA if jogo.livre else PRATELEIRAS


# ------------------------------------------------------------------ o que cada máquina tem, faz e custa

## {nome, faz, tem, guardadas, foto, nivel, niveis, menor, mais, sobe, espera}. mais e sobe: {id, preco, pode, texto, diz}, ou vazio.
func maquina(m: String) -> Dictionary:
	return _da_completa(m) if jogo.livre else _da_partida(m)


## A mesma regra de sempre: antes da ordenhadeira só as primeiras compras, e cada etapa traz as suas.
func _aparece(id: String) -> bool:
	var c := Prototipo.compra(id)
	var espera: String = {4: "cento", 5: "porto"}.get(c.get("etapa", 0), "fabrica" if "fabrica" in c.pede else "")
	return jogo.comprado(id) or (jogo.tem.has("ordenhadeira") or Prototipo.COMPRAS.find(c) < Prototipo.PRIMEIRAS) and (espera == "" or jogo.tem.has(espera))


func _aberta(t: Array) -> bool:
	return t[3] == "" or jogo.tem.has(t[3]) or t[1].any(func(m: String) -> bool: return jogo.comprado(MAQUINAS[m].mais[0]))


func _da_partida(m: String) -> Dictionary:
	var x: Dictionary = MAQUINAS[m]
	var tem: int = x.mais.filter(func(q: String) -> bool: return jogo.tem.has(q)).size()
	var guardadas: int = x.mais.filter(func(q: String) -> bool: return q in jogo.guardados).size()
	var feitas: int = x.sobe.filter(func(q: Array) -> bool: return jogo.tem.has(q[0])).size()
	var d := {"nome": x.nome, "tem": tem, "guardadas": guardadas, "nivel": feitas + 1, "niveis": x.sobe.size() + 1, "menor": false, "mais": {}, "sobe": {}, "espera": "", "foto": x.foto[mini(feitas, x.foto.size() - 1)]}
	for q: String in x.mais:
		if not jogo.comprado(q):
			d.mais = _compra(q)
			break
	if tem:
		for q: Array in x.sobe:
			if not jogo.tem.has(q[0]):
				d.sobe = _compra(q[0])
				d.sobe.texto = "+%d%%" % q[1] if q[1] else ""
				break
	if m == "misturador":
		if jogo.tem.has("misturador"):
			d.foto = "fabrica/misturador_2" if jogo.tem.has("turbo") else "fabrica/misturador_1"
		elif not jogo.tem.has("misturador2"):
			d.nome = "Panela da cozinha"
	d.faz = Prototipo.compra(x.mais[0]).diz if not tem else _faz(m)
	if not tem and not guardadas and not d.mais.pode:
		d.espera = _falta(d.mais.id)
	return d


## Uma compra de hoje, do jeito que a etiqueta mostra.
func _compra(id: String) -> Dictionary:
	var c := Prototipo.compra(id)
	return {"id": id, "preco": jogo.preco(c), "pode": jogo.liberado(c) and _aparece(id), "texto": "", "diz": c.nome + ". " + c.diz, "proposta": c.has("proposta")}


func _falta(id: String) -> String:
	if not _aparece(id):
		return "Chega depois da ordenhadeira" if not jogo.tem.has("ordenhadeira") else "Chega com 120 potes por minuto" if Prototipo.compra(id).get("etapa", 0) == 4 else "Chega com $ 21.000 por minuto" if Prototipo.compra(id).get("etapa", 0) == 5 else "Chega com a fábrica toda ligada"
	var antes: Array = Prototipo.compra(id).pede.filter(func(p: String) -> bool: return not jogo.tem.has(p))
	if antes.is_empty():
		return ""
	if antes.all(func(p: String) -> bool: return p in jogo.guardados):
		return "Antes, escolha o lugar: " + Prototipo.compra(antes[0]).nome
	return "Antes: " + ", ".join(antes.map(func(p: String) -> String: return Prototipo.compra(p).get("nome", "120 potes por minuto" if p == "cento" else "a fábrica ligada")))


func _faz(m: String) -> String:
	var li := jogo.linhas
	match m:
		"misturador": return "%d potes por minuto" % roundi(60.0 * Linhas.LOTE / Prototipo.LITROS_POTE / li.lote_s()) if jogo.tem.has("misturador") else "%d %s por vez" % [int(jogo.cabe_panela() / Prototipo.LITROS_POTE), "pote" if jogo.cabe_panela() <= Prototipo.LITROS_POTE else "potes"]
		"ordenhadeira": return "%d L por minuto" % roundi(Prototipo.AUTO_LPS * 60.0 * (Etapa2.VACAS_2 if jogo.tem.has("vaca2") else 1.0))
		"galinheiro": return "%d ovos por minuto" % roundi(60.0 / jogo.e2.ovo_s())
		"caminhonete": return "%d potes por viagem" % jogo.e2.cabe_caminhao()
		"envasadora": return "embala sozinha"
		"receptor": return "guarda %d L" % int(Linhas.CABE_LEITE)
		"deposito": return "guarda %d ovos" % Linhas.CABE_OVOS
		"curral":
			var n: int = li.vacas.values().reduce(func(s: int, v: int) -> int: return s + v, 0)
			return "%d de %d vacas" % [n, li.vacas.size() * Linhas.VACAS_NO_CURRAL]
		"lavoura": return "%d sacas por minuto" % roundi(jogo.milho.por_lavoura())
		"silo": return "guarda %d sacas" % int(Milho.CABE_SILO)
		"moinho": return "+%d%% de leite e ovos" % roundi((Milho.RACAO - 1.0) * 100.0)
		"extratora": return "%d potes por minuto" % int(Milho.PRENSA_2 if jogo.tem.has("prensa2") else Milho.MOI)
		"conteiner": return "%d %s por vez" % [2 if jogo.tem.has("doca2") else 1, "encomendas" if jogo.tem.has("doca2") else "encomenda"]
	return ""


func _da_completa(tipo: String) -> Dictionary:
	var pl := jogo.planta
	var x: Dictionary = Maquinas.TIPOS[tipo]
	var q := pl.a_menor(tipo)
	var n: int = pl.fichas[q].nivel if q else 1
	var d := {"nome": x.nome, "tem": pl.quantas(tipo), "guardadas": jogo.guardados.count(tipo + "#"), "nivel": n, "niveis": Maquinas.NIVEIS, "menor": pl.quantas(tipo) > 1, "sobe": {}, "espera": "",
		"foto": "pecas/caminhao_%d" % n if tipo == "doca" else Maquinas.modelo(tipo, n), "faz": pl.faz(tipo, n)}
	d.mais = {"id": tipo + "#", "preco": 0.0, "pode": true, "texto": "", "diz": "Construir mais um: %s" % x.nome.to_lower()}
	if q and n < Maquinas.NIVEIS:
		d.sobe = {"id": "sobe", "preco": 0.0, "pode": true, "texto": "+%d%%" % pl.ganho(tipo, n), "diz": "Nível %d: %s" % [n + 1, pl.faz(tipo, n + 1)] + (", na de menor nível" if d.menor else "")}
	return d


# ------------------------------------------------------------------ comprar

func construir(m: String) -> void:
	var x: Dictionary = maquina(m).mais
	if x and x.pode:
		if jogo.livre:
			jogo.guardar_maquina(m)
			recado = "%s guardada. Saia da loja e ponha no lugar com o martelo" % Maquinas.TIPOS[m].nome
		else:
			_pagar(x.id)
	_escolher("c" + m)


func melhorar(m: String) -> void:
	var x: Dictionary = maquina(m).sobe
	if x and x.pode:
		if jogo.livre:
			recado = await jogo.planta.melhorar_a_menor(m)
			if not is_inside_tree():
				return
		else:
			_pagar(x.id)
	_escolher("c" + m)


func evoluir(f: String) -> void:
	var x := _proxima_de(f)
	if x:
		_pagar(x.id)
	_escolher("f" + f)


func aprender(id: String) -> void:
	if not jogo.comprado(id):
		_pagar(id)
	_escolher("v" + id)


func _pagar(id: String) -> void:
	recado = ""
	if jogo.comprar(id):
		jogo.telas.festa_dinheiro()
		if id in jogo.guardados:
			recado = "%s: guardado. Saia da loja e ponha no lugar com o martelo" % Prototipo.compra(id).nome


func _proxima_de(f: String) -> Dictionary:
	var n := jogo.nivel_de(f) + 1
	return _compra(Prototipo.FAMILIAS[f].v[n][3]) if n < 4 else {}


# ------------------------------------------------------------------ desenho

func desenhar() -> void:
	if sel == "":
		return
	if _cena:
		remove_child(_cena)
		_cena.queue_free()
	_alvos.clear()
	_cena = Control.new()
	_cena.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_cena)
	_cena.size = size
	_tx(_cena, "Venda", 52, Vector2(48, 26), Campo.CLARO, 800)
	var h := Campo.linha(_cena, 10)
	h.position = Vector2(size.x - 170, 40)
	Campo.tecla(h, "Esc", 17)
	Campo.texto(h, "Voltar", 21, Campo.CLARO, 700, false)
	_clica(_cena, Rect2(size.x - 180, 32, 150, 44), jogo.telas.fechar)
	_paginas()
	if pagina == 0:
		_maquinas()
	else:
		_ferramentas()
	if recado:
		_tx(_cena, recado, 18, Vector2(_x_do_pe(), size.y - 110), Campo.OURO_LETRA, 700)


func _tx(pai: Node, t: String, tam: int, pos: Vector2, cor := Campo.CLARO, peso := 600, largura := 0.0, lado := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Campo.texto(pai, t, tam, cor, peso, false)
	l.position = pos
	if largura:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.horizontal_alignment = lado
		l.custom_minimum_size.x = largura
		l.size = Vector2(largura, 0)
	return l


## Onde fica a foto deste modelo. Quem tira é icones.tscn, com -- so=loja.
static func arquivo(modelo: String) -> String:
	return "loja/" + modelo.replace("/", "_")


## Foto apoiada na tábua: "base" é o meio da beira de baixo. O que ainda não abriu aparece só como vulto.
func _pe(pai: Node, id: String, base: Vector2, tam: Vector2, vulto := false) -> TextureRect:
	var t := Campo.icone(id if id in ["mao", "banco"] else arquivo(id))
	var e := minf(tam.x / t.get_width(), tam.y / t.get_height())
	var r := TextureRect.new()
	r.texture = t
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	r.mouse_filter = MOUSE_FILTER_IGNORE
	pai.add_child(r)
	r.size = t.get_size() * e
	r.position = base - Vector2(r.size.x / 2.0, r.size.y)
	if vulto:
		var s := Shader.new()
		s.code = "shader_type canvas_item; void fragment(){ COLOR = vec4(0.30, 0.42, 0.40, texture(TEXTURE, UV).a); }"
		r.material = ShaderMaterial.new()
		r.material.shader = s
	return r


func _ico(pai: Node, id: String, pos: Vector2, lado: float, cor := Campo.CLARO) -> TextureRect:
	var i := Campo.imagem(pai, icones[id], Vector2.ONE * lado)
	i.position = pos
	i.size = Vector2.ONE * lado
	i.modulate = cor
	return i


func _caixa(pai: Node, r: Rect2, cor: Color, canto := 8, borda := Color(0, 0, 0, 0), grossa := 2) -> Panel:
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


func _clica(pai: Node, r: Rect2, faz: Callable, duas := Callable()) -> Control:
	var c := Control.new()
	pai.add_child(c)
	c.position = r.position
	c.size = r.size
	c.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	c.mouse_filter = MOUSE_FILTER_PASS
	c.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			(duas if e.double_click and duas.is_valid() else faz).call_deferred())
	return c


## Área que se escolhe com o mouse ou com as setas. Dois cliques: o mesmo que a tecla E.
func _alvo(pai: Node, chave: String, r: Rect2, e := Callable(), melhora := Callable()) -> void:
	_alvos[chave] = {"n": _clica(pai, r, _escolher.bind(chave, true), e), "e": e, "r": melhora}


func _escolher(chave: String, outra := false) -> void:
	if outra:
		recado = ""
	sel = chave
	_segue = true
	desenhar()


## Etiqueta de preço. Dourada com o mais: constrói. Creme com a seta: melhora. Só o contorno: falta dinheiro. Com cadeado: falta outra compra.
func _preco(pai: Node, pos: Vector2, tipo: String, texto: String, x: Dictionary, faz: Callable) -> Control:
	var da: bool = x.pode and jogo.dinheiro >= x.preco
	var b := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = (Campo.OURO if tipo == "mais" else ROSCA) if da else Color(Campo.BREU, 0.55)
	s.border_color = Color(Campo.FRACO, 0.55)
	s.set_border_width_all(0 if da else 2)
	s.set_corner_radius_all(7)
	s.content_margin_left = 10
	s.content_margin_right = 11
	s.content_margin_top = 4
	s.content_margin_bottom = 5
	b.add_theme_stylebox_override("panel", s)
	b.position = pos
	pai.add_child(b)
	var h := Campo.linha(b, 7)
	var cor := Campo.BREU if da else Campo.FRACO
	Campo.imagem(h, icones[tipo if x.pode else "cadeado"], Vector2.ONE * 17).modulate = cor
	if texto:
		Campo.texto(h, texto, 16, cor, 600, false)
	Campo.texto(h, "livre" if jogo.livre else Dados.dinheiro(x.preco), 16, cor, 800, false)
	b.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	b.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			faz.call_deferred())
	b.size = b.get_combined_minimum_size()
	return b


## Uma tábua, com a beira clara, e os suportes embaixo.
func _tabua(c: Control, x: float, y: float, w: float) -> void:
	for s: float in [0.02, 0.98]:
		var p := Polygon2D.new()
		var m := x + w * s
		p.polygon = [Vector2(m - 9, y + 16), Vector2(m + 9, y + 16), Vector2(m + 4, y + 50), Vector2(m - 4, y + 50)]
		p.color = MADEIRA_ESC
		c.add_child(p)
	var t := Polygon2D.new()
	t.polygon = [Vector2(x + 14, y - 12), Vector2(x + w - 14, y - 12), Vector2(x + w, y), Vector2(x, y)]
	t.color = MADEIRA_CLARA
	c.add_child(t)
	_caixa(c, Rect2(x, y, w, 17), MADEIRA, 0)
	_caixa(c, Rect2(x, y + 14, w, 5), MADEIRA_ESC, 0)


func _luz(c: Control, r: Rect2) -> void:
	_caixa(c, r, Color(1, 1, 1, 0.13), 10)


func _fio(c: Control, x: float, y: float) -> void:
	_caixa(c, Rect2(x, y + 12, 2, 16), Color(ROSCA, 0.7), 0)


func _paginas() -> void:
	var x := 36.0
	for i in 2:
		var esta := i == pagina
		var g := _clica(_cena, Rect2(x, 104, 10, 52), _ir.bind(i))
		if i == 1:
			_pe(g, "balde", Vector2(28, 40), Vector2(34, 34))
		else:
			_ico(g, "casa", Vector2(13, 11), 28, Campo.OURO_LETRA if esta else Campo.CLARO)
		var l := _tx(g, ["Máquinas", "Ferramentas"][i], 23, Vector2(52, 8), Campo.OURO_LETRA if esta else Campo.CLARO, 700)
		g.size.x = 68 + l.get_combined_minimum_size().x
		if esta:
			_caixa(g, Rect2(0, 48, g.size.x, 4), Campo.OURO, 0)
		x += g.size.x + 14
	var h := Campo.linha(_cena, 0)
	h.position = Vector2(x + 4, 118)
	Campo.tecla(h, "Tab", 14, Campo.FRACO)


func _maquinas() -> void:
	# o que quer dizer cada etiqueta
	var g := Campo.linha(_cena, 7)
	for q: Array in [["mais", Campo.OURO, "construir mais um"], ["sobe", ROSCA, "melhorar"]]:
		var p := _caixa(g, Rect2(0, 0, 26, 24), q[1], 6)
		p.custom_minimum_size = Vector2(26, 24)
		_ico(p, q[0], Vector2(5, 4), 16, Campo.BREU)
		Campo.texto(g, q[2] + ("    " if q[0] == "mais" else ""), 17, Campo.FRACO, 600, false)
	g.position = Vector2(size.x - 48 - g.get_combined_minimum_size().x, 116)
	var janela := Control.new()
	janela.clip_contents = true
	_cena.add_child(janela)
	janela.position = Vector2(0, 164)
	janela.size = Vector2(size.x, size.y - 273)
	var r := Control.new()
	janela.add_child(r)
	r.mouse_filter = MOUSE_FILTER_PASS
	var ts := _tabuas()
	r.size = Vector2(size.x, ALTO * ts.size())
	var fundo := maxf(0.0, r.size.y - janela.size.y)
	if _segue:
		for i in ts.size():
			if sel == "l%d" % i or sel.substr(1) in ts[i][1] and sel[0] == "c":
				_rolo = clampf(_rolo, (i + 1) * ALTO - janela.size.y, i * ALTO)
	_segue = false
	_rolo = clampf(_rolo, 0.0, fundo)
	r.position.y = -_rolo
	janela.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			_rolo = clampf(_rolo + (-70 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 70), 0.0, fundo)
			r.position.y = -_rolo)
	var w := (size.x - 84) / 4
	var falta := ""
	for i in ts.size():
		var y := i * ALTO + 160
		if not jogo.livre and not _aberta(ts[i]):
			_fechada(r, i, y)
			if falta == "":
				falta = "%s: %s" % [ts[i][0], ts[i][2].left(1).to_lower() + ts[i][2].substr(1)]
			continue
		_tabua(r, 36, y, size.x - 72)
		for k in ts[i][1].size():
			_uma(r, ts[i][1][k], 42 + k * w, y, w)
		_tx(r, "%d. %s" % [i + 1, ts[i][0]], 14, Vector2(58, y - 157), Color(Campo.FRACO, 0.8), 700)
	if falta and sel[0] != "l":      # a que vem, sempre à vista
		var h := Campo.linha(_cena, 9)
		Campo.imagem(h, icones.cadeado, Vector2(20, 20)).modulate = Campo.FRACO
		Campo.texto(h, "Próxima prateleira. " + falta, 18, Campo.FRACO, 600, false)
		h.position = Vector2(size.x - 48 - h.get_combined_minimum_size().x, size.y - 46)
	if sel[0] == "c":
		_embaixo(sel.substr(1))


func _uma(r: Control, m: String, x: float, y: float, w: float) -> void:
	var q := maquina(m)
	var esta := sel == "c" + m
	if esta:
		_luz(r, Rect2(x + 2, y - 138, w - 8, 190))
	_alvo(r, "c" + m, Rect2(x, y - 160, w, 170), construir.bind(m), melhorar.bind(m))
	_pe(r, q.foto, Vector2(x + 92, y - 1), Vector2(160, 128) * (1.07 if esta else 1.0), q.espera != "")
	_tx(r, q.nome, 20, Vector2(x + 184, y - 118), Campo.CLARO if q.espera == "" else Campo.FRACO, 700)
	if q.espera:
		_ico(r, "cadeado", Vector2(x + 184, y - 86), 18, Campo.FRACO)
		_tx(r, q.espera, 16, Vector2(x + 208, y - 88), Campo.FRACO, 600, w - 220)
	else:
		_tx(r, q.faz, 16, Vector2(x + 184, y - 90), Campo.CLARO, 600, w - 190)
		var duas: bool = _linhas_de(q.faz, w - 190) > 1
		if q.tem or q.guardadas:
			var h := Campo.linha(r, 6)
			h.position = Vector2(x + 184, y - (45 if duas else 63))
			if q.tem:
				Campo.texto(h, "você tem %d" % q.tem, 16, Campo.OURO_LETRA, 700, false)
			if q.guardadas:
				Campo.imagem(h, icones.caixa, Vector2(17, 17)).modulate = Campo.OURO_LETRA
				Campo.texto(h, str(q.guardadas) if q.tem else "%d %s" % [q.guardadas, "guardado" if q.guardadas == 1 else "guardados"], 16, Campo.OURO_LETRA, 700, false)
			if q.niveis > 1 and q.tem:      # os níveis: cheio é o que já tem
				for k in q.niveis:
					_caixa(r, Rect2(x + 185 + k * 20, y - (22 if duas else 32), 15, 7), ROSCA if k < q.nivel else Color(1, 1, 1, 0.26), 2)
				if q.menor:
					_tx(r, "a menor", 14, Vector2(x + 189 + q.niveis * 20, y - (30 if duas else 40)), Campo.FRACO)
	if q.mais:
		_fio(r, x + 40, y)
		_preco(r, Vector2(x + 14, y + 24), "mais", "", q.mais, construir.bind(m))
	if q.sobe:
		_fio(r, x + 210, y)
		_preco(r, Vector2(x + 154, y + 24), "sobe", q.sobe.texto, q.sobe, melhorar.bind(m))
	elif q.tem and q.niveis > 1:
		_ico(r, "feito", Vector2(x + 160, y + 31), 16, Campo.VERDE)
		_tx(r, "nível máximo", 16, Vector2(x + 182, y + 28), Campo.VERDE, 700)


static func _linhas_de(t: String, w: float) -> int:
	return ceili(Campo.fonte(600).get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x / w)


## No pé da tela, o que cada tecla faz com a máquina escolhida.
func _embaixo(m: String) -> void:
	var q := maquina(m)
	var v := Campo.coluna(_cena, 2)
	v.position = Vector2(_x_do_pe(), size.y - 82)
	for t: Array in [["E", q.mais], ["R", q.sobe]]:
		if t[1].is_empty():
			continue
		var falta: float = t[1].preco - jogo.dinheiro
		var h := Campo.linha(v, 10)
		Campo.tecla(h, t[0], 15, Campo.CLARO if t[1].pode and falta <= 0.0 else Campo.FRACO)
		Campo.texto(h, t[1].diz + (". " + _falta(t[1].id) if not t[1].pode else ". Faltam %s" % Dados.dinheiro(ceilf(falta)) if falta > 0.0 else ""), 18, Campo.CLARO, 600, false)
	if v.get_child_count() == 0:
		Campo.texto(v, "%s: nada para comprar aqui agora" % q.nome, 18, Campo.FRACO, 600, false)


## A prateleira fechada: um pano por cima do que vem.
func _fechada(r: Control, i: int, y: float) -> void:
	var t: Array = PRATELEIRAS[i]
	var w := size.x - 72
	if sel == "l%d" % i:
		_luz(r, Rect2(30, y - 158, w + 12, 200))
	_tabua(r, 36, y, w)
	for k in t[1].size():
		_pe(r, MAQUINAS[t[1][k]].foto[0], Vector2(348 + (k - (t[1].size() - 1) / 2.0) * 145, y - 1), Vector2(140 if t[1].size() > 1 else 330, 104), true)
	var cores := [Color("a4532f"), Color("efe6d2")]
	var n := 22
	var pw := 600.0 / n
	for k in n:      # o pano listrado da venda, preso na tábua de cima
		var p := Polygon2D.new()
		var x := 48 + k * pw
		var h1 := 44 + 8 * sin(k * 0.9)
		var h2 := 44 + 8 * sin((k + 1) * 0.9)
		p.polygon = [Vector2(x, y - 144), Vector2(x + pw, y - 144), Vector2(x + pw, y - 144 + h2), Vector2(x + pw / 2, y - 136 + (h1 + h2) / 2), Vector2(x, y - 144 + h1)]
		p.color = cores[k % 2].darkened(0.12 * (k % 3))
		r.add_child(p)
	_ico(r, "cadeado", Vector2(690, y - 122), 38, Campo.CLARO)
	_tx(r, "%d. %s" % [i + 1, t[0]], 30, Vector2(744, y - 126), Campo.CLARO, 800)
	_tx(r, "Traz: " + ", ".join(t[1].map(func(m: String) -> String: return MAQUINAS[m].nome.to_lower())), 18, Vector2(690, y - 80))
	var foi: float = {"cento": jogo.linhas.feitos.size() / Linhas.META_2, "porto": jogo.milho.valor() / Milho.META if jogo.tem.has("cento") else 0.0}.get(t[3], -1.0) if jogo.tem.has("fabrica") else -1.0
	if foi >= 0.0:
		_caixa(r, Rect2(690, y - 44, 420, 12), Color(1, 1, 1, 0.2), 6)
		_caixa(r, Rect2(690, y - 44, clampf(420 * foi, 12, 420), 12), Campo.OURO, 6)
	_tx(r, t[2], 18, Vector2(1126 if foi >= 0.0 else 690, y - 51), Campo.OURO_LETRA, 700)
	_alvo(r, "l%d" % i, Rect2(36, y - 160, w, 200))


## À direita do dinheiro.
func _x_do_pe() -> float:
	return 400.0 if jogo.livre else 330.0


func _ferramentas() -> void:
	var w := 1130.0
	for i in 3:
		var f: String = FAMILIA[i]
		var x: Dictionary = Prototipo.FAMILIAS[f]
		var y := 336.0 + i * 222
		var n := jogo.nivel_de(f)
		var pede: String = Prototipo.FERRAMENTAS.filter(func(q: Dictionary) -> bool: return q.id == f)[0].pede
		var tem := pede == "" or jogo.tem.has(pede) or jogo.livre
		if sel == "f" + f:
			_luz(_cena, Rect2(30, y - 160, w + 12, 212))
		_tabua(_cena, 36, y, w)
		_tx(_cena, x.nome, 24, Vector2(56, y - 92), Campo.CLARO, 800)
		_tx(_cena, "leva %d %s" % [x.v[n][1], x.un] if tem else "chega com: " + Prototipo.compra(pede).nome.to_lower(), 16, Vector2(56, y - 60), Campo.OURO_LETRA if tem else Campo.FRACO, 700, 130.0)
		_alvo(_cena, "f" + f, Rect2(36, y - 160, w, 178), evoluir.bind(f))
		for k in 4:
			var m := 310.0 + k * 236
			var r := _pe(_cena, x.v[k][2] if x.v[k][2] in ["balde", "carrinho"] else "inicio/" + x.v[k][2], Vector2(m, y - 1), Vector2(150, 124) * NA_TABUA[f][k], k > n + 1 or not tem)
			if k < n:
				r.modulate.a = 0.5
			if k:
				var s := _ico(_cena, "sobe", Vector2(m - 130, y - 62), 20, ROSCA if k <= n + 1 and tem else Color(1, 1, 1, 0.3))
				s.pivot_offset = Vector2(10, 10)
				s.rotation = PI / 2
			if k == n and tem:
				_fio(_cena, m - 1, y)
				var e := Campo.texto(_cena, "em uso", 16, Campo.BREU, 800, false)
				var b := StyleBoxFlat.new()
				b.bg_color = Campo.VERDE
				b.set_corner_radius_all(7)
				b.content_margin_left = 12
				b.content_margin_right = 12
				b.content_margin_top = 3
				b.content_margin_bottom = 4
				e.add_theme_stylebox_override("normal", b)
				e.position = Vector2(m - 38, y + 24)
			elif k == n + 1 and tem:
				_fio(_cena, m - 1, y)
				var c := _proxima_de(f)
				var b := _preco(_cena, Vector2(m, y + 24), "mais", "leva %d" % x.v[k][1], c, evoluir.bind(f))
				b.position.x = m - b.size.x / 2
				if c.proposta and not jogo.livre:
					_tx(_cena, "(número proposto)", 13, Vector2(m - 100, y + 56), Color(Campo.FRACO, 0.9), 600, 200, HORIZONTAL_ALIGNMENT_CENTER)
			else:
				_tx(_cena, "já teve" if k < n else "%d %s" % [x.v[k][1], x.un], 15, Vector2(m - 100, y + 26), Color(Campo.FRACO, 0.8), 600, 200, HORIZONTAL_ALIGNMENT_CENTER)
	# o que melhora em você fica em um quadro, fora das prateleiras
	_caixa(_cena, Rect2(1216, 178, 386, 594), Color(MADEIRA_ESC, 0.55), 4, MADEIRA, 9)
	_tx(_cena, "Melhora em você", 22, Vector2(1246, 200), Campo.CLARO, 800)
	for i in 2:
		var id: String = VOCE[i]
		var x := Prototipo.compra(id)
		var y := 244.0 + i * 262
		if sel == "v" + id:
			_luz(_cena, Rect2(1230, y - 2, 358, 254))
		_alvo(_cena, "v" + id, Rect2(1230, y, 358, 250), aprender.bind(id))
		_pe(_cena, id, Vector2(1310, y + 128), Vector2(116, 116))
		_tx(_cena, x.nome, 20, Vector2(1384, y + 44), Campo.CLARO, 700, 200)
		_tx(_cena, x.diz, 16, Vector2(1250, y + 144), Campo.CLARO, 600, 320)
		if jogo.comprado(id):
			_ico(_cena, "feito", Vector2(1250, y + 207), 18, Campo.VERDE)
			_tx(_cena, "você já tem", 17, Vector2(1274, y + 203), Campo.VERDE, 700)
		else:
			_preco(_cena, Vector2(1250, y + 200), "mais", "", _compra(id), aprender.bind(id))
	_pe_da_ferramenta()


func _pe_da_ferramenta() -> void:
	var x := {}
	if sel[0] == "f":
		var pede: String = Prototipo.FERRAMENTAS.filter(func(q: Dictionary) -> bool: return q.id == sel.substr(1))[0].pede
		x = _proxima_de(sel.substr(1)) if pede == "" or jogo.tem.has(pede) or jogo.livre else {}
	elif not jogo.comprado(sel.substr(1)):
		x = _compra(sel.substr(1))
	if x.is_empty():
		return
	var h := Campo.linha(_cena, 10)
	h.position = Vector2(_x_do_pe(), size.y - 58)
	var falta: float = x.preco - jogo.dinheiro
	Campo.tecla(h, "E", 15, Campo.CLARO if x.pode and falta <= 0.0 else Campo.FRACO)
	Campo.texto(h, x.diz + (". " + _falta(x.id) if not x.pode else ". Faltam %s" % Dados.dinheiro(ceilf(falta)) if falta > 0.0 else ""), 18, Campo.CLARO, 600, false)


# ------------------------------------------------------------------ teclado

func _input(e: InputEvent) -> void:
	if not e is InputEventKey or not e.pressed or e.physical_keycode == KEY_ESCAPE:
		return
	get_viewport().set_input_as_handled()
	var k: int = e.physical_keycode
	if k == KEY_TAB and not e.echo:
		_ir(pagina + 1)
	elif k in [KEY_E, KEY_ENTER, KEY_R] and not e.echo:
		var q: Callable = _alvos.get(sel, {}).get("r" if k == KEY_R else "e", Callable())
		if q.is_valid():
			q.call()
	else:
		var d: Vector2 = {KEY_A: Vector2.LEFT, KEY_LEFT: Vector2.LEFT, KEY_D: Vector2.RIGHT, KEY_RIGHT: Vector2.RIGHT, KEY_W: Vector2.UP, KEY_UP: Vector2.UP, KEY_S: Vector2.DOWN, KEY_DOWN: Vector2.DOWN}.get(k, Vector2.ZERO)
		if d:
			_andar(d)


func _ir(p: int) -> void:
	pagina = posmod(p, 2)
	_escolher(["c" + _tabuas()[0][1][0], "fleite"][pagina], true)


func _andar(d: Vector2) -> void:
	if not _alvos.has(sel):
		return
	var de: Vector2 = _alvos[sel].n.get_global_rect().get_center()
	var melhor := ""
	var menor := INF
	for q: String in _alvos:
		var v: Vector2 = _alvos[q].n.get_global_rect().get_center() - de
		var frente := v.dot(d)
		var lado := absf(v.dot(d.orthogonal()))
		if q != sel and frente > 4.0 and lado < frente * 2.5 + 40.0 and frente + lado * 2.0 < menor:
			menor = frente + lado * 2.0
			melhor = q
	if melhor:
		_escolher(melhor, true)
	elif d.x:
		_ir(pagina + int(d.x))


## Todos os modelos que a loja mostra, para icones.gd tirar as fotos.
static func modelos() -> Array:
	var l := ["balde", "carrinho", "inicio/leite_60", "fabrica/misturador_1", "fabrica/misturador_2"]
	for k in range(1, 5):
		l.append_array(["inicio/potes_%d" % k, "inicio/ovos_%d" % k])
	for m: String in MAQUINAS:
		l.append_array(MAQUINAS[m].foto)
	for tipo: String in Maquinas.TIPOS:
		for n in range(1, Maquinas.NIVEIS + 1):
			l.append("pecas/caminhao_%d" % n if tipo == "doca" else Maquinas.modelo(tipo, n))
	var unicos := []
	for x: String in l:
		if x not in unicos:
			unicos.append(x)
	return unicos
