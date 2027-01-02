class_name MiraCampo
extends Control
## O ponto da mira e os anéis em volta: branco é o quanto a ferramenta encheu, amarelo é o que está em andamento, e o de fora é o ritmo.

var carga := -1.0        # menos que zero: sem anel
var perto := false       # olhando para um lugar onde a carga importa
var feito := -1.0        # panela mexida ou tecla segurada. Entra no lugar da carga
var ritmo := -1.0
var mao := false         # mão livre, e o que está na frente se usa com a mão: a mãozinha aparece ao lado
var _mao := 0.0
var _forca := 0.0
var _era := []           # como estava no último desenho


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_CENTER)


func _process(dt: float) -> void:
	if is_visible_in_tree():
		_forca = move_toward(_forca, 1.0 if perto or feito >= 0.0 else 0.3, dt * 4.0)
		_mao = move_toward(_mao, float(mao), dt * 7.0)
		var agora := [_forca, _mao, carga, feito, ritmo]
		if agora != _era:
			_era = agora
			queue_redraw()


func _draw() -> void:
	draw_circle(Vector2.ZERO, 4.0, Color(Campo.BREU, 0.55), true, -1.0, true)
	draw_circle(Vector2.ZERO, 2.6, Color.WHITE, true, -1.0, true)
	if _mao > 0.0:
		var r := Rect2(Vector2(14, 12 + 8 * (1.0 - _mao)), Vector2(54, 54))
		for d: Vector2 in [Vector2(-2, 0), Vector2(2, 0), Vector2(0, -2), Vector2(0, 3)]:
			draw_texture_rect(Campo.icone("mao_livre"), Rect2(r.position + d, r.size), false, Color(Campo.BREU, _mao * 0.8))
		draw_texture_rect(Campo.icone("mao_livre"), r, false, Color(1, 1, 1, _mao))
	var v := feito if feito >= 0.0 else carga
	if v >= 0.0:
		_anel(44.0, 5.5, v, Campo.OURO if feito >= 0.0 else Color.WHITE, _forca)
	if ritmo >= 0.0:
		_anel(54.0, 4.0, ritmo, Campo.OURO, 1.0)


func _anel(r: float, g: float, v: float, cor: Color, a: float) -> void:
	draw_arc(Vector2.ZERO, r, 0, TAU, 64, Color(Campo.BREU, 0.4 * a), g + 2.0, true)
	draw_arc(Vector2.ZERO, r, 0, TAU, 64, Color(1, 1, 1, 0.25 * a), g - 1.0, true)
	if v > 0.004:
		draw_arc(Vector2.ZERO, r, -PI / 2.0, -PI / 2.0 + TAU * minf(v, 1.0), 64, Color(cor, a), g, true)
