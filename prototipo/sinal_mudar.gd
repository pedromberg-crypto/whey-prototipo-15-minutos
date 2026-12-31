class_name SinalMudar
extends Control
## O sinal de cada linha na mudança. A forma também diz, e não só a cor:
## círculo com certo = "ok", triângulo com exclamação = "falta", quadrado com xis = "nao", círculo com seta de volta = "volta".

const CORES := {"ok": Color(0.45, 0.95, 0.5), "falta": Color(1.0, 0.76, 0.2), "nao": Color(1.0, 0.33, 0.25), "volta": Color(0.5, 0.82, 1.0)}

var qual := "ok"


static func por(pai: Node, q: String, lado: float) -> SinalMudar:
	var s := SinalMudar.new()
	s.qual = q
	s.custom_minimum_size = Vector2(lado, lado)
	s.size_flags_vertical = SIZE_SHRINK_CENTER
	s.mouse_filter = MOUSE_FILTER_IGNORE
	pai.add_child(s)
	return s


func _draw() -> void:
	var r := size.x / 2.0
	var c := size / 2.0
	var g := r * 0.26
	var cor: Color = CORES[qual]
	match qual:
		"ok":
			draw_circle(c, r, cor, true, -1, true)
			draw_polyline([c + Vector2(-0.45, 0.02) * r, c + Vector2(-0.12, 0.38) * r, c + Vector2(0.48, -0.34) * r], Campo.BREU, g, true)
		"falta":
			draw_colored_polygon([c + Vector2(0, -1.08) * r, c + Vector2(1.12, 0.88) * r, c + Vector2(-1.12, 0.88) * r], cor)
			draw_line(c + Vector2(0, -0.42) * r, c + Vector2(0, 0.26) * r, Campo.BREU, g, true)
			draw_circle(c + Vector2(0, 0.6) * r, g * 0.62, Campo.BREU, true, -1, true)
		"nao":
			draw_rect(Rect2(c - Vector2(0.92, 0.92) * r, Vector2(1.84, 1.84) * r), cor)
			for s: float in [-1.0, 1.0]:
				draw_line(c + Vector2(-0.45 * s, -0.45) * r, c + Vector2(0.45 * s, 0.45) * r, Color.WHITE, g, true)
		"volta":
			draw_circle(c, r, cor, true, -1, true)
			draw_arc(c + Vector2(0, 0.06) * r, r * 0.45, -PI * 0.9, PI * 0.55, 20, Campo.BREU, g * 0.85, true)
			draw_colored_polygon([c + Vector2(-0.82, -0.08) * r, c + Vector2(-0.1, -0.08) * r, c + Vector2(-0.46, 0.42) * r], Campo.BREU)
