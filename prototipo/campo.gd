class_name Campo
## O estilo "Campo livre": sem caixas. A fazenda ocupa a tela e a informação fica em letra branca com sombra, nos cantos.
## Letra: Bricolage Grotesque (OFL, licença em fontes/OFL.txt).

const BREU := Color("0b2422")       # a sombra de tudo: letra, beiras e fundo da loja
const CLARO := Color("ffffff")
const FRACO := Color("d3dedb")      # o que é apoio
const OURO := Color("ffc93c")       # preenchimento: anel, alvo e botão de comprar
const OURO_LETRA := Color("ffd766")
const VERDE := Color("8fdc8a")      # comprado

const BASE := preload("res://prototipo/fontes/BricolageGrotesque.woff2")
static var _pesos := {}
static var _icones := {}


static func fonte(peso := 600) -> Font:
	if not _pesos.has(peso):
		var f := FontVariation.new()
		f.base_font = BASE
		f.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): peso}
		_pesos[peso] = f
	return _pesos[peso]


static func texto(pai: Node, t: String, tam: int, cor := CLARO, peso := 600, sombra := true) -> Label:
	var l := Label.new()
	l.text = t
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("font", fonte(peso))
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", cor)
	l.add_theme_constant_override("line_spacing", -2)
	if sombra:
		sombrear(l)
	pai.add_child(l)
	return l


## A beira escura segura a leitura em cima de nuvem, parede branca e grama clara.
static func sombrear(l: Label) -> void:
	l.add_theme_color_override("font_outline_color", Color(BREU, 0.72))
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_shadow_color", Color(BREU, 0.35))
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.add_theme_constant_override("shadow_outline_size", 12)


static func coluna(pai: Node, espaco := 0) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", espaco)
	pai.add_child(v)
	return v


static func linha(pai: Node, espaco := 10) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", espaco)
	pai.add_child(h)
	return h


static func imagem(pai: Node, t: Texture2D, tam: Vector2) -> TextureRect:
	var i := TextureRect.new()
	i.texture = t
	i.custom_minimum_size = tam
	i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	i.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	i.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pai.add_child(i)
	return i


## A foto do modelo 3D do próprio jogo. Quem gera é icones.tscn.
static func icone(nome: String) -> Texture2D:
	if not _icones.has(nome):
		_icones[nome] = load("res://prototipo/icones/%s.png" % nome)
	return _icones[nome]


## Uma tecla: só o contorno.
static func tecla(pai: Node, t: String, tam := 18, cor := CLARO) -> Label:
	var l := texto(pai, t, tam, cor, 700)
	var s := StyleBoxFlat.new()
	s.bg_color = Color(BREU, 0.45)
	s.border_color = cor
	s.set_border_width_all(2)
	s.set_corner_radius_all(6)
	s.content_margin_left = 9
	s.content_margin_right = 9
	s.content_margin_top = 1
	s.content_margin_bottom = 2
	s.anti_aliasing_size = 0.6
	l.add_theme_stylebox_override("normal", s)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.custom_minimum_size.x = 30
	return l


## Escurece um canto ou uma beira. "de" e "ate" vão de 0 a 1 dentro da área.
static func penumbra(pai: Node, area: Rect2, de: Vector2, ate: Vector2, forca: float, redonda := false) -> void:
	var g := Gradient.new()
	g.colors = [Color(BREU, forca), Color(BREU, 0.0)]
	g.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CUBIC
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 128
	t.height = 128
	t.fill = GradientTexture2D.FILL_RADIAL if redonda else GradientTexture2D.FILL_LINEAR
	t.fill_from = de
	t.fill_to = ate
	var r := TextureRect.new()
	r.texture = t
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pai.add_child(r)
	r.anchor_left = area.position.x
	r.anchor_top = area.position.y
	r.anchor_right = area.end.x
	r.anchor_bottom = area.end.y


static func botao(b: Button, tam := 24) -> void:
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", fonte(700))
	b.add_theme_font_size_override("font_size", tam)
	for q: Array in [["normal", OURO], ["hover", OURO.lightened(0.25)], ["pressed", OURO.darkened(0.12)], ["disabled", Color(CLARO, 0.16)]]:
		var s := StyleBoxFlat.new()
		s.bg_color = q[1]
		s.set_corner_radius_all(8)
		s.content_margin_left = 24
		s.content_margin_right = 24
		s.content_margin_top = 9
		s.content_margin_bottom = 10
		b.add_theme_stylebox_override(q[0], s)
	for c: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(c, BREU)
	b.add_theme_color_override("font_disabled_color", FRACO)
