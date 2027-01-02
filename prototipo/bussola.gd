class_name Bussola
extends Control
## A régua do alto: o que está na sua frente fica no meio. Embaixo de cada lugar, a distância. O destino fica amarelo e nunca some.

const MEIA := 330.0           # metade da largura
const ABRE := deg_to_rad(80.0)      # e quanto isso vale de cada lado
const DISCO := 14.5
const RUMOS := {"N": 0.0, "L": PI / 2.0, "S": PI, "O": -PI / 2.0}

var quem: Node3D
var _icones := {}             # guardados: imagem solta some antes de ser desenhada
var marcas := func() -> Array: return []      # -> [{pos: Vector3, icone: String}]
var alvo := func() -> Vector3: return Vector3.ZERO
var _marcas := []             # as de agora: mudam de lugar devagar, e a lista toda a cada imagem pesa
var _marcas_t := 0.0
var _era := []                # como estava no último desenho


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_CENTER_TOP)


func _process(dt: float) -> void:
	if not is_visible_in_tree() or not is_instance_valid(quem):
		return
	_marcas_t -= dt
	if _marcas_t <= 0.0:
		_marcas_t = 0.1
		_marcas = marcas.call()
	var ir: Vector3 = alvo.call()
	var agora := [quem.global_position, quem.global_rotation.y, ir, _marcas]
	if ir != Vector3.ZERO or agora != _era:      # parado, sem destino piscando, o desenho de antes serve
		_era = agora
		queue_redraw()


## Ângulo a partir de onde o jogador olha: 0 é em frente, positivo é à direita.
func angulo(p: Vector3) -> float:
	var v := quem.global_basis.inverse() * (p - quem.global_position)
	return atan2(v.x, -v.z)


func _some(x: float) -> float:
	return clampf((MEIA - absf(x)) / 70.0, 0.0, 1.0)


func _draw() -> void:
	if not is_instance_valid(quem):
		return
	var giro := quem.global_rotation.y
	for i in 36:
		var x := wrapf(i * TAU / 36.0 + giro, -PI, PI) / ABRE * MEIA
		if absf(x) < MEIA:
			var a := _some(x)
			draw_line(Vector2(x, 36), Vector2(x, 46), Color(Campo.BREU, a * 0.5), 5.0)
			draw_line(Vector2(x, 37), Vector2(x, 45), Color(1, 1, 1, a * 0.8), 2.0)
	for l: String in RUMOS:
		var x: float = wrapf(RUMOS[l] + giro, -PI, PI) / ABRE * MEIA
		if absf(x) < MEIA:
			_letra(Vector2(x, 27), l, 16, Color(1, 1, 1, _some(x)))
	var ir: Vector3 = alvo.call()
	var postas := []
	var l := []
	for m: Dictionary in _marcas:
		var x := angulo(m.pos) / ABRE * MEIA
		if absf(x) < MEIA:
			l.append([x, m.icone, _longe(m.pos), false])
	l.sort_custom(func(a: Array, b: Array) -> bool: return a[2] < b[2])
	if ir != Vector3.ZERO:      # o destino toma o lugar da marca que está ali
		var x := clampf(angulo(ir) / ABRE * MEIA, -MEIA + 34.0, MEIA - 34.0)
		var qual := "alvo"
		for m: Dictionary in _marcas:
			if Vector2(m.pos.x - ir.x, m.pos.z - ir.z).length() < 4.0:
				qual = m.icone
		l.push_front([x, qual, _longe(ir), true])
	for m: Array in l:      # o mais perto fica: dois discos nunca se cobrem
		if postas.any(func(o: float) -> bool: return absf(o - m[0]) < 44.0):
			continue
		postas.append(m[0])
		_marca(m[0], m[1], m[2], m[3])


func _longe(p: Vector3) -> float:
	return Vector2(p.x - quem.global_position.x, p.z - quem.global_position.z).length()


func _marca(x: float, qual: String, m: float, destino: bool) -> void:
	var a := 1.0 if destino else _some(x)
	var p := Vector2(x, 41)
	var r := DISCO + (2.0 + sin(Time.get_ticks_msec() * 0.006) if destino else 0.0)
	draw_circle(p + Vector2(0, 1), r + 2.5, Color(Campo.BREU, a * 0.55), true, -1.0, true)
	draw_circle(p, r, Color(Campo.OURO if destino else Color.WHITE, a), true, -1.0, true)
	if not _icones.has(qual):
		_icones[qual] = load("res://prototipo/icones/mapa/%s.svg" % qual)
	draw_texture_rect(_icones[qual], Rect2(p - Vector2(10, 10), Vector2(20, 20)), false, Color(1, 1, 1, a))
	_letra(Vector2(x, 71), "%d m" % roundi(m), 16, Color(1, 1, 1, a))


func _letra(p: Vector2, t: String, tam: int, cor: Color) -> void:
	var f := Campo.fonte(600)
	var o := Vector2(p.x - f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x / 2.0, p.y + tam * 0.35)
	draw_string_outline(f, o, t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, 6, Color(Campo.BREU, cor.a * 0.75))
	draw_string(f, o, t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, cor)
