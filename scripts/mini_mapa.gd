class_name MiniMapa
extends Control
## O mini mapa redondo do canto de baixo, à direita. O jogador fica parado no centro, com a seta para cima, e o mapa
## gira em volta dele. O N corre pela borda e mostra o norte: o lado da casa, -Z. Quem usa diz o que aparece.

const RAIO := 92.0
const ALCANCE := 34.0      # metros do centro até a borda
const ESCALA := RAIO / ALCANCE
const MARGEM := 20.0
const BEIRA := RAIO - 25.0      # até onde vão as marcas presas: não encostam no N
const GRAMA := Color("5f7f3a")
const PATIO := Color("7fa653")      # o gramado de dentro da cerca
const TERRA := Color("dcc096")
const MILHO := Color("b9a03c")
const CERCA := Color("f3e6c8")
const PRACA := Color("a9a294")
const TELHADO := Color("9c4a34")
const ESCURO := Color("1d2a30")
const CORES := {"cercado": Color("d9c08a"), "alimentador": Color("b98a4a"), "esteira": Color("4b565c"), "rapida": Color("35596b"),
	"tubo": Color("e8eef0"), "cruzamento": Color("e8eef0"), "vaga": Color("bfa67c")}
const MAQUINA := Color("2f8f94")

var quem: Node3D                       # o centro do mapa
var patente: Callable                  # -> int: qual casa está na cerca
var pecas := func() -> Array: return []       # -> [[Rect2 em metros, Color]]
## -> [{pos: Vector3, icone: String, cor: Color, preso: bool}]. Preso: fora do alcance, fica na borda e diz para que lado ir.
var marcas := func() -> Array: return []
var alvo := func() -> Vector3: return Vector3.ZERO      # o objetivo de agora, em amarelo. Zero: nenhum

var _disco := Control.new()      # recorta tudo no círculo
var _chao := Node2D.new()        # gira sem ser redesenhado
var _cima := Control.new()
var _refaz := 0.0


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2.ONE * RAIO * 2.0
	_disco.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	_disco.draw.connect(func() -> void: _disco.draw_circle(_meio(), RAIO, GRAMA, true, -1.0, true))
	_chao.draw.connect(_pintar_chao)
	_cima.draw.connect(_pintar_cima)
	add_child(_disco)
	_disco.add_child(_chao)
	add_child(_cima)
	for c: Control in [_disco, _cima]:
		c.mouse_filter = MOUSE_FILTER_IGNORE
		c.set_anchors_preset(PRESET_FULL_RECT)


func _ready() -> void:
	set_anchors_preset(PRESET_BOTTOM_RIGHT)
	offset_left = -MARGEM - RAIO * 2.0
	offset_top = offset_left
	offset_right = -MARGEM
	offset_bottom = -MARGEM


func _process(dt: float) -> void:
	if not is_visible_in_tree() or not is_instance_valid(quem):
		return
	_chao.transform = Transform2D(rumo(), _meio()) * Transform2D(0.0, Vector2.ONE * ESCALA, 0.0, -_no_plano(quem.global_position) * ESCALA)
	_refaz -= dt
	if _refaz <= 0.0:      # a fazenda muda pouco: duas vezes por segundo basta
		_refaz = 0.5
		_chao.queue_redraw()
	_cima.queue_redraw()


## Quanto o mapa está girado: o que está na frente do jogador fica para cima.
func rumo() -> float:
	return quem.global_rotation.y


## Onde um lugar do mundo cai no mapa, a partir do centro, em pontos da tela.
func no_mapa(p: Vector3) -> Vector2:
	return ((_no_plano(p) - _no_plano(quem.global_position)) * ESCALA).rotated(rumo())


## Onde fica o N, a partir do centro.
func norte() -> Vector2:
	return Vector2.UP.rotated(rumo()) * RAIO


static func _no_plano(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


func _meio() -> Vector2:
	return Vector2.ONE * RAIO


func _pintar_chao() -> void:
	var c := Paisagem.CERCA
	_chao.draw_rect(Rect2(-126, -43, 65, 85), MILHO)
	_chao.draw_rect(Rect2(-c, -c, c * 2.0, c * 2.0), PATIO)
	_chao.draw_rect(Rect2(-4, -11, 236, 4), TERRA)
	var qual: int = patente.call() if patente.is_valid() else 0
	var praca := _no_plano(Praca.CENTRO)
	_chao.draw_circle(praca, Praca.RAIOS[qual], PRACA)
	_chao.draw_arc(praca, Praca.RAIOS[qual], 0, TAU, 32, PRACA.lightened(0.4), 0.5)
	for p: Array in pecas.call():
		_chao.draw_rect(p[0], p[1])
	# a cerca, com o vão do portão na estrada
	_chao.draw_polyline(PackedVector2Array([Vector2(c, -14), Vector2(c, -c), Vector2(-c, -c), Vector2(-c, c), Vector2(c, c), Vector2(c, -4)]), CERCA, 0.8)
	var casa := Paisagem.casa_em(qual)
	_chao.draw_rect(casa, TELHADO)
	_chao.draw_line(Vector2(casa.position.x, casa.get_center().y), Vector2(casa.end.x, casa.get_center().y), TELHADO.lightened(0.25), 0.6)


func _pintar_cima() -> void:
	if not is_instance_valid(quem):
		return
	var m := _meio()
	_cima.draw_arc(m, RAIO, 0, TAU, 72, ESCURO, 7.0, true)
	_cima.draw_arc(m, RAIO - 3.5, 0, TAU, 72, Color(1, 1, 1, 0.35), 1.0, true)
	for i: Dictionary in [{"pos": Praca.CENTRO, "icone": "praca", "cor": Color("3f8f6a"), "preso": true}] + marcas.call():
		var p := no_mapa(i.pos)
		if p.length() > BEIRA:
			if not i.preso:
				continue
			p = p.limit_length(BEIRA)
		_icone(m + p, i.icone, i.cor)
	var ir: Vector3 = alvo.call()
	if ir != Vector3.ZERO:
		var pulso := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.006)
		_cima.draw_arc(m + no_mapa(ir).limit_length(BEIRA), 13.0 + pulso * 3.0, 0, TAU, 32, Estilo.OURO, 3.0, true)
	# o jogador
	var seta := PackedVector2Array([m + Vector2(0, -11), m + Vector2(8, 9), m + Vector2(0, 4), m + Vector2(-8, 9)])
	_cima.draw_colored_polygon(seta, Color.WHITE)
	seta.append(seta[0])
	_cima.draw_polyline(seta, ESCURO, 2.0, true)
	# o norte
	var n := m + norte()
	_cima.draw_circle(n, 12.0, ESCURO, true, -1.0, true)
	_letra(n, "N", 17, Color.WHITE)


func _letra(p: Vector2, t: String, tam: int, cor: Color) -> void:
	var f := Estilo.forte()
	var l := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
	_cima.draw_string(f, p + Vector2(-l / 2.0, (f.get_ascent(tam) - f.get_descent(tam)) / 2.0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, cor)


## Um desenho dentro de um disco. Quem é gente é só um ponto, com a cor de quem é.
func _icone(p: Vector2, qual: String, cor: Color) -> void:
	if qual == "gente":
		_cima.draw_circle(p, 6.0, ESCURO, true, -1.0, true)
		_cima.draw_circle(p, 4.5, cor, true, -1.0, true)
		return
	_cima.draw_circle(p, 11.0, ESCURO, true, -1.0, true)
	_cima.draw_circle(p, 9.5, cor, true, -1.0, true)
	var b := Color.WHITE
	match qual:
		"loja":
			_cima.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -7), p + Vector2(7, -1), p + Vector2(-7, -1)]), b)
			_cima.draw_rect(Rect2(p + Vector2(-5, -1), Vector2(10, 6)), b)
			_cima.draw_rect(Rect2(p + Vector2(-1.5, 1), Vector2(3, 4)), cor)
		"praca":      # uma fonte
			_cima.draw_line(p + Vector2(0, 4), p + Vector2(0, -5), b, 2.0)
			_cima.draw_arc(p + Vector2(-3, -2), 3.0, PI, TAU, 8, b, 1.6, true)
			_cima.draw_arc(p + Vector2(3, -2), 3.0, PI, TAU, 8, b, 1.6, true)
			_cima.draw_rect(Rect2(p + Vector2(-6, 3), Vector2(12, 3)), b)
		"venda":
			_letra(p, "$", 15, b)
		"vaca":
			_cima.draw_line(p + Vector2(-7, -3), p + Vector2(7, -3), b, 3.0, true)      # orelhas
			_cima.draw_circle(p + Vector2(0, -1), 4.5, b, true, -1.0, true)
			_cima.draw_circle(p + Vector2(0, 3), 3.5, Color("f0a8a0"), true, -1.0, true)
		"panela":
			_cima.draw_line(p + Vector2(-7, -1), p + Vector2(7, -1), b, 2.0)      # alças
			_cima.draw_rect(Rect2(p + Vector2(-5, -2), Vector2(10, 7)), b)
			_cima.draw_line(p + Vector2(-4, -5), p + Vector2(4, -5), b, 2.0)
		"ovo":
			_cima.draw_circle(p + Vector2(0, 1.5), 5.0, b, true, -1.0, true)
			_cima.draw_circle(p + Vector2(0, -2), 3.6, b, true, -1.0, true)
		"caminhao":
			_cima.draw_rect(Rect2(p + Vector2(-7, -5), Vector2(8, 8)), b)
			_cima.draw_rect(Rect2(p + Vector2(2, -2), Vector2(5, 5)), b)
			for x: float in [-4.0, 4.0]:
				_cima.draw_circle(p + Vector2(x, 4), 2.0, ESCURO, true, -1.0, true)
