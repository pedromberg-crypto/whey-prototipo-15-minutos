class_name LojaProto
extends Control
## A loja: uma prateleira por vez, com até 5 máquinas grandes, e as outras prateleiras em abas. A dourada constrói, a creme melhora.
## Escolha do Pedro em 31/12/2026, modelo B da segunda leva. Só desenha e escolhe: preço, ordem e compra são de jogo.gd e maquinas.gd.
## Tab troca a página; W e S trocam a prateleira; A e D escolhem; E constrói; R melhora.

const ROSCA := Color("f4ead2")      # o creme das melhorias: o dourado é só de construir
const MADEIRA := Color("8a5f3a")
const MADEIRA_ESC := Color("5b3d26")
const MADEIRA_CLARA := Color("b98a58")
const CARTAO := Color("12302d")
const POR_TELA := 5             # cartões que cabem na prateleira
const SVG := {
	"casa": '<path d="M12 3 2.5 11h2.7v9.5h13.6V11h2.7z" fill="#fff"/><path d="M12 10.2v7M8.5 13.7h7" stroke="#000" stroke-width="2.4"/>',
	"mais": '<path d="M12 4v16M4 12h16" stroke="#fff" stroke-width="4.4" stroke-linecap="round"/>',
	"sobe": '<path d="M12 3 3.5 12H8.6v8.5h6.8V12h5.1z" fill="#fff"/>',
	"cadeado": '<path d="M7.5 11V7.8a4.5 4.5 0 0 1 9 0V11" fill="none" stroke="#fff" stroke-width="2.6"/><rect x="4.5" y="10.5" width="15" height="10.5" rx="2" fill="#fff"/>',
	"feito": '<path d="m4 12.5 5.5 5.5L20 7" fill="none" stroke="#fff" stroke-width="3.6" stroke-linecap="round" stroke-linejoin="round"/>',
	"caixa": '<path d="M3 8 12 3.5 21 8v9l-9 4.5L3 17z" fill="none" stroke="#fff" stroke-width="2.3" stroke-linejoin="round"/><path d="m3 8 9 4.5L21 8M12 12.500v9" fill="none" stroke="#fff" stroke-width="2.3"/>'}

## A partida normal. Cada tábua: [nome, máquinas, quando chega, compra que abre].
const PRATELEIRAS := [
	["Primeiras máquinas", ["misturador", "ordenhadeira", "galinheiro", "caminhonete", "envasadora"], "", ""],
	["Fábrica", ["receptor", "deposito", "curral"], "Chega depois da ordenhadeira", "ordenhadeira"],
	["Milho e exportação", ["lavoura", "silo", "moinho", "extratora", "conteiner"], "Chega com 120 potes por minuto", "cento"]]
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
## A fazenda completa: os tipos de Maquinas.TIPOS, até 5 por prateleira.
const COMPLETA := [
	["Leite e ovos", ["curral", "receptor", "granja", "organizador", "deposito"], "", ""],
	["Whey e entrega", ["misturador", "refinadora", "envase", "encaixotadora", "doca"], "", ""],
	["Milho, soja e amendoim", ["lavoura", "silo", "moinho", "extratora"], "", ""],
	["Peixe", ["tanque", "prensa"], "", ""]]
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
	return {"id": id, "preco": jogo.preco(c), "pode": jogo.liberado(c) and _aparece(id), "texto": "", "nome": c.nome, "diz": c.nome + ". " + c.diz}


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
	d.mais = {"id": tipo + "#", "preco": 0.0, "pode": true, "texto": "", "nome": "", "diz": "Construir mais um: %s" % x.nome.to_lower()}
	if q and n < Maquinas.NIVEIS:
		d.sobe = {"id": "sobe", "preco": 0.0, "pode": true, "texto": "+%d%%" % pl.ganho(tipo, n), "nome": "", "diz": "Nível %d: %s" % [n + 1, pl.faz(tipo, n + 1)] + (", na de menor nível" if d.menor else "")}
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
	var fundo := ColorRect.new()      # quase liso: a venda desfocada disputava com as máquinas
	fundo.color = Color(Campo.BREU, 0.78)
	fundo.mouse_filter = MOUSE_FILTER_IGNORE
	_cena.add_child(fundo)
	fundo.size = size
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
	var diz := recado if recado else _explica()
	if diz:
		_tx(_cena, diz, 18, Vector2(_x_do_pe(), size.y - 66), Campo.OURO_LETRA if recado else Campo.FRACO, 700 if recado else 600)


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
	desenhar()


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


## À direita do dinheiro.
func _x_do_pe() -> float:
	return 400.0 if jogo.livre else 330.0


## O que a escolhida ganha, por extenso. Só dela, ao lado do dinheiro.
func _explica() -> String:
	var x := {}
	if sel[0] == "c":
		var q := maquina(sel.substr(1))
		x = {} if q.espera else q.sobe if q.sobe else q.mais
	return x.get("diz", "")


## As abas das prateleiras, com a tecla que troca.
func _abas(nomes: Array, esta: int, fechadas: Array, teclas: Array) -> void:
	var w: float = (size.x - 80 - 12 * (nomes.size() - 1)) / nomes.size()
	for i in nomes.size():
		var r := Rect2(40 + i * (w + 12), 178, w, 54)
		_caixa(_cena, r, ROSCA if i == esta else CARTAO.lightened(0.04), 10)
		var cor: Color = Campo.BREU if i == esta else Color(Campo.FRACO, 0.75) if fechadas[i] else Campo.CLARO
		_tx(_cena, nomes[i], 20, r.position + Vector2(0, 12), cor, 700, w, HORIZONTAL_ALIGNMENT_CENTER)
		if fechadas[i]:
			_ico(_cena, "cadeado", r.position + Vector2(18, 17), 20, cor)
		_clica(_cena, r, _abrir.bind(i))
	var h := Campo.linha(_cena, 8)
	for k: Array in teclas + [["W", ""], ["S", "outra prateleira"]]:
		Campo.tecla(h, k[0], 14, Campo.FRACO)
		if k[1]:
			Campo.texto(h, k[1] + ("" if k[0] == "S" else "     "), 17, Campo.FRACO, 600, false)
	h.position = Vector2(size.x - 48 - h.get_combined_minimum_size().x, 120)


func _prancha(y: float) -> void:
	var t := Polygon2D.new()
	t.polygon = [Vector2(54, y - 12), Vector2(size.x - 54, y - 12), Vector2(size.x - 40, y), Vector2(40, y)]
	t.color = MADEIRA_CLARA
	_cena.add_child(t)
	_caixa(_cena, Rect2(40, y, size.x - 80, 14), MADEIRA, 0)
	_caixa(_cena, Rect2(40, y + 12, size.x - 80, 5), MADEIRA_ESC, 0)


## O lado esquerdo do cartão k, de n. Todos do mesmo tamanho, no meio da prateleira.
func _x_do_cartao(k: int, n: int) -> float:
	return size.x / 2.0 + (k - n / 2.0) * _largo()


func _largo() -> float:
	return (size.x - 80) / POR_TELA


## A prateleira aberta agora.
func _aba() -> int:
	if pagina == 1:
		return 3 if sel[0] == "v" else FAMILIA.find(sel.substr(1))
	var ts := _tabuas()
	for i in ts.size():
		if sel == "l%d" % i or sel[0] == "c" and sel.substr(1) in ts[i][1]:
			return i
	return 0


func _livre(i: int) -> bool:
	return jogo.livre or _aberta(_tabuas()[i])


func _maquinas() -> void:
	var ts := _tabuas()
	var i := _aba()
	_abas(ts.map(func(t: Array) -> String: return t[0]), i, range(ts.size()).map(func(k: int) -> bool: return not _livre(k)), [["E", "construir"], ["R", "melhorar"]])
	_prancha(520)
	var l: Array = ts[i][1]
	if _livre(i):
		for k in l.size():
			_cartao(l[k], _x_do_cartao(k, l.size()))
		return
	sel = "l%d" % i
	var w := _largo()
	for k in l.size():
		_pe(_cena, MAQUINAS[l[k]].foto[0], Vector2(_x_do_cartao(k, l.size()) + w / 2, 520), Vector2(250, 220), true)
		_tx(_cena, MAQUINAS[l[k]].nome, 22, Vector2(_x_do_cartao(k, l.size()), 566), Campo.FRACO, 700, w, HORIZONTAL_ALIGNMENT_CENTER)
	_ico(_cena, "cadeado", Vector2(size.x / 2 - 20, 640), 40, Campo.OURO_LETRA)
	_tx(_cena, ts[i][2], 26, Vector2(0, 696), Campo.OURO_LETRA, 800, size.x, HORIZONTAL_ALIGNMENT_CENTER)
	_alvo(_cena, sel, Rect2(40, 250, size.x - 80, 520))


func _cartao(m: String, x: float) -> void:
	var q := maquina(m)
	var w := _largo()
	if sel == "c" + m:
		_caixa(_cena, Rect2(x + 4, 246, w - 8, 578), Color(1, 1, 1, 0.09), 14)
	_alvo(_cena, "c" + m, Rect2(x + 4, 246, w - 8, 578), construir.bind(m), melhorar.bind(m))
	_pe(_cena, q.foto, Vector2(x + w / 2, 520), Vector2(262, 236), q.espera != "")
	_tx(_cena, q.nome, 23, Vector2(x + 20, 556), Campo.CLARO, 800)
	if q.espera:
		_ico(_cena, "cadeado", Vector2(x + 20, 598), 20, Campo.OURO_LETRA)
		_tx(_cena, q.espera, 17, Vector2(x + 48, 596), Campo.OURO_LETRA, 700, w - 68)
		return
	var faz := _tx(_cena, q.faz, 17, Vector2(x + 20, 590))      # o texto inteiro está no pé da tela
	faz.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	faz.size.x = w - 36
	var tem: Array[String] = []
	if q.tem:
		tem.append("você tem %d" % q.tem)
	if q.guardadas:
		tem.append("%d para pôr no lugar" % q.guardadas)
	if q.tem and q.niveis > 1:
		tem.append(("a menor no nível %d de %d" if q.menor else "nível %d de %d") % [q.nivel, q.niveis])
	_tx(_cena, ", ".join(tem) if tem else "você ainda não tem", 15, Vector2(x + 20, 616), Campo.FRACO, 600, w - 36)
	var y := 668.0
	if q.mais:
		_botao(_cena, Rect2(x + 14, y, w - 28, 62), "mais", "Construir", "", q.mais, construir.bind(m))
		y += 74
	if q.sobe:
		_botao(_cena, Rect2(x + 14, y, w - 28, 62), "sobe", "Melhorar", q.sobe.texto if q.sobe.texto else q.sobe.nome, q.sobe, melhorar.bind(m))
	elif q.tem and q.niveis > 1:
		_ico(_cena, "feito", Vector2(x + 22, y + 18), 20, Campo.VERDE)
		_tx(_cena, "nível máximo", 17, Vector2(x + 50, y + 14), Campo.VERDE, 700)


## Botão de comprar. Cheio: dá para comprar. Apagado: falta dinheiro, ou outra compra antes, e diz qual.
func _botao(pai: Node, r: Rect2, tipo: String, titulo: String, sub: String, x: Dictionary, faz: Callable) -> void:
	var falta: float = x.preco - jogo.dinheiro
	var da: bool = x.pode and falta <= 0.0
	if not x.pode:
		sub = _falta(x.id)
	elif not da:
		sub = "faltam " + Dados.dinheiro(ceilf(falta))
	var cor := Campo.BREU if da else Campo.FRACO
	_caixa(pai, r, (Campo.OURO if tipo == "mais" else ROSCA) if da else CARTAO.lightened(0.05), 10, Color(0, 0, 0, 0) if da else Color(Campo.FRACO, 0.35))
	var meio := r.position.y + r.size.y / 2.0
	_ico(pai, tipo if x.pode else "cadeado", Vector2(r.position.x + 14, meio - 11), 22, cor)
	var y := meio - (26 if sub else 14)
	_tx(pai, titulo, 19, Vector2(r.position.x + 46, y), cor, 800)
	_tx(pai, "livre" if jogo.livre else Dados.dinheiro(x.preco), 19, Vector2(r.end.x - 134, y), cor, 800, 120, HORIZONTAL_ALIGNMENT_RIGHT)
	if sub:
		var l := _tx(pai, sub, 14, Vector2(r.position.x + 46, meio + 2), cor)
		l.clip_text = true
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		l.size.x = r.size.x - 58
	_clica(pai, r, faz)


func _ferramentas() -> void:
	var i := _aba()
	var fechadas := FAMILIA.map(func(f: String) -> bool: return not _tem_familia(f)) + [false]
	_abas(["Leite", "Potes", "Ovos", "Você"], i, fechadas, [["E", "comprar"]])
	_prancha(520)
	var w := _largo()
	if i == 3:
		for k in VOCE.size():
			var id: String = VOCE[k]
			var c := Prototipo.compra(id)
			var x := _x_do_cartao(k, VOCE.size())
			if sel == "v" + id:
				_caixa(_cena, Rect2(x + 4, 246, w - 8, 578), Color(1, 1, 1, 0.09), 14)
			_alvo(_cena, "v" + id, Rect2(x + 4, 246, w - 8, 578), aprender.bind(id))
			_pe(_cena, id, Vector2(x + w / 2, 512), Vector2(230, 230))
			_tx(_cena, c.nome, 23, Vector2(x + 20, 556), Campo.CLARO, 800)
			_tx(_cena, c.diz, 17, Vector2(x + 20, 590), Campo.CLARO, 600, w - 36)
			if jogo.comprado(id):
				_estado(x, "você já tem")
			else:
				_botao(_cena, Rect2(x + 14, 668, w - 28, 62), "mais", "Comprar", "", _compra(id), aprender.bind(id))
		return
	var f: String = FAMILIA[i]
	var v: Array = Prototipo.FAMILIAS[f].v
	var n := jogo.nivel_de(f)
	_alvo(_cena, "f" + f, Rect2(40, 246, size.x - 80, 578), evoluir.bind(f))
	for k in v.size():
		var x := _x_do_cartao(k, v.size())
		var perto: bool = k in [n, n + 1] and not fechadas[i]
		if k == n + 1 and perto:
			_caixa(_cena, Rect2(x + 4, 246, w - 8, 578), Color(1, 1, 1, 0.09), 14)
		var r := _pe(_cena, v[k][2] if v[k][2] in ["balde", "carrinho"] else "inicio/" + v[k][2], Vector2(x + w / 2, 520), Vector2(230, 210) * NA_TABUA[f][k], k > n + 1 or fechadas[i])
		if k < n:
			r.modulate.a = 0.4
		_tx(_cena, v[k][0], 21, Vector2(x + 20, 556), Campo.CLARO if perto else Campo.FRACO, 800)
		_tx(_cena, "leva %d %s" % [v[k][1], Prototipo.FAMILIAS[f].un], 17, Vector2(x + 20, 590), Campo.CLARO if perto else Campo.FRACO)
		if fechadas[i]:
			continue
		if k == n:
			_estado(x, "em uso")
		elif k == n + 1:
			_botao(_cena, Rect2(x + 14, 668, w - 28, 62), "mais", "Comprar", "", _proxima_de(f), evoluir.bind(f))
		elif k < n:
			_tx(_cena, "já teve", 17, Vector2(x + 20, 682), Campo.FRACO)
	if fechadas[i]:
		_ico(_cena, "cadeado", Vector2(size.x / 2 - 20, 650), 40, Campo.OURO_LETRA)
		_tx(_cena, "Chega com: " + Prototipo.compra(_pede_familia(f)).nome.to_lower(), 26, Vector2(0, 706), Campo.OURO_LETRA, 800, size.x, HORIZONTAL_ALIGNMENT_CENTER)


func _estado(x: float, t: String) -> void:
	_ico(_cena, "feito", Vector2(x + 22, 686), 20, Campo.VERDE)
	_tx(_cena, t, 18, Vector2(x + 50, 682), Campo.VERDE, 700)


func _pede_familia(f: String) -> String:
	return Prototipo.FERRAMENTAS.filter(func(q: Dictionary) -> bool: return q.id == f)[0].pede


func _tem_familia(f: String) -> bool:
	return jogo.livre or _pede_familia(f) == "" or jogo.tem.has(_pede_familia(f))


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


## Troca de prateleira. fim: entra pela última máquina, quando se vem da direita.
func _abrir(i: int, fim := false) -> void:
	var de := -1 if fim else 0
	if pagina == 1:
		i = posmod(i, 4)
		_escolher("v" + VOCE[de] if i == 3 else "f" + FAMILIA[i], true)
	else:
		i = posmod(i, _tabuas().size())
		_escolher("c" + _tabuas()[i][1][de] if _livre(i) else "l%d" % i, true)


func _andar(d: Vector2) -> void:
	var i := _aba()
	if d.y:
		_abrir(i + int(d.y))
		return
	var l: Array = VOCE if sel[0] == "v" else _tabuas()[i][1] if sel[0] == "c" else []
	var k := l.find(sel.substr(1)) + int(d.x)
	if l and k >= 0 and k < l.size():
		_escolher(sel[0] + l[k], true)
	else:
		_abrir(i + int(d.x), d.x < 0)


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
