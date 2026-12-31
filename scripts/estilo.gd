class_name Estilo
## Cores e formas das telas: papel claro, madeira e botões grossos, com cara de fazenda.

const PAPEL := Color("f6e9cd")
const CARTAO := Color("fffaf0")
const BEIRA := Color("d8c096")
const MADEIRA := Color("7a4b28")
const TINTA := Color("3b2413")
const TINTA_2 := Color("6d5238")
const VERDE := Color("3b7d2b")
const OURO := Color("ffc93c")
const CINZA := Color("766c5e")
const AZUL := Color("0b7e86")

static var _forte: FontVariation


static func caixa(cor: Color, raio := 12, margem := 12, borda := Color.TRANSPARENT, grossura := 0, pe := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = cor
	s.set_corner_radius_all(raio)
	s.set_content_margin_all(margem)
	if grossura > 0 or pe > 0:
		s.border_color = borda
		s.set_border_width_all(grossura)
		s.border_width_bottom = grossura + pe
	return s


static func forte() -> Font:
	if not _forte:
		_forte = FontVariation.new()
		_forte.base_font = ThemeDB.fallback_font
		_forte.variation_embolden = 0.9
	return _forte


## Botão grosso: a beira de baixo mais escura some quando ele é apertado.
static func botao(b: Button, cor: Color, tam := 18, raio := 10) -> void:
	b.add_theme_font_override("font", forte())
	b.add_theme_font_size_override("font_size", tam)
	b.add_theme_stylebox_override("normal", caixa(cor, raio, 10, cor.darkened(0.35), 0, 5))
	b.add_theme_stylebox_override("hover", caixa(cor.lightened(0.12), raio, 10, cor.darkened(0.25), 0, 5))
	b.add_theme_stylebox_override("pressed", caixa(cor.darkened(0.12), raio, 10, cor.darkened(0.35), 0, 1))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.focus_mode = Control.FOCUS_NONE
	if not b.has_meta("som"):      # o mesmo botão é repintado muitas vezes
		b.set_meta("som", true)
		b.pressed.connect(func() -> void: Som.tela("clique"))


## Janela de papel com moldura de madeira, título e uma tecla para fechar. Devolve a coluna de dentro e o canto direito do título.
static func janela(pai: Control, titulo: String, tecla: String, fechar: Callable) -> Array:
	var p := PanelContainer.new()
	var s := caixa(PAPEL, 20, 18, MADEIRA, 6)
	s.shadow_color = Color(0, 0, 0, 0.35)
	s.shadow_size = 14
	p.add_theme_stylebox_override("panel", s)
	pai.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	p.add_child(v)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	v.add_child(h)
	var t := texto(h, titulo, 30, TINTA, true)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var canto := HBoxContainer.new()
	h.add_child(canto)
	var b := Button.new()
	b.text = "Fechar  [%s]" % tecla
	botao(b, Color("b4452f"), 15)
	b.pressed.connect(fechar)
	h.add_child(b)
	return [v, canto]


static func texto(pai: Node, t: String, tam: int, cor := TINTA, negrito := false, quebra := false) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", cor)
	if negrito:
		l.add_theme_font_override("font", forte())
	if quebra:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pai.add_child(l)
	return l


## Texto dentro de uma etiqueta colorida.
static func etiqueta(pai: Node, t: String, tam: int, cor: Color, letra := Color.WHITE) -> Label:
	var l := texto(pai, t, tam, letra, true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pintar(l, cor)
	return l


static func pintar(l: Label, cor: Color) -> void:
	var s := caixa(cor, 8, 5)
	s.content_margin_left = 10
	s.content_margin_right = 10
	l.add_theme_stylebox_override("normal", s)
