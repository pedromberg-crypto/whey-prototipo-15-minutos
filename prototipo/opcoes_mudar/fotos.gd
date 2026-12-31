extends Node
## Pente fino 1, item V5: três prévias de mudar uma construção com as linhas junto. Uso: fotos.tscn -- pasta=C:/onde estilo=a|b|c hora=12
## Situações: 1 cabe e tem dinheiro, 2 falta dinheiro, 3 uma das linhas não tem caminho.

const AQUI := Vector3(-22, 0, 24)
const VERDE := Color(0.45, 0.95, 0.5)
const AMBAR := Color(1.0, 0.76, 0.2)
const VERMELHO := Color(1.0, 0.33, 0.25)
const AZUL := Color(0.5, 0.82, 1.0)      # encurtou: devolve
const METRO := 40

## nome, tipo, caminho no chão, metros a mais ou a menos
var linhas := [
	{"nome": "Leite", "tipo": "cano", "p": [Vector2(-5.6, -2.2), Vector2(-4.0, -2.2), Vector2(-4.0, -0.3), Vector2(-2.3, -0.3)], "m": -2},
	{"nome": "Ovos", "tipo": "esteira", "p": [Vector2(5.6, 1.2), Vector2(2.0, 1.2), Vector2(2.0, 0.0), Vector2(-0.3, 0.0)], "m": 3},
	{"nome": "Potes", "tipo": "esteira", "p": [Vector2(-1.2, -1.4), Vector2(-1.2, -3.0), Vector2(3.4, -3.0)], "m": 4}]

var pasta := "user://"
var estilo := "a"
var j: Prototipo
var tela: Control
var chao: Node3D
var caso := 1


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("pasta="):
			pasta = a.trim_prefix("pasta=")
		if a.begins_with("estilo="):
			estilo = a.trim_prefix("estilo=")
	j = Prototipo.new()
	j.set_meta("arquivo", "user://foto_mudar_%s.txt" % estilo)
	j.direto = true
	add_child(j)
	for i in 10:
		await get_tree().physics_frame
	j.partir_de("cento")
	j.telas.fechar()
	j.pegar("corda")
	j.jogador.set_physics_process(false)
	j.jogador.position = AQUI + Vector3(0.3, 0.1, 6.6)
	j.jogador.rotation = Vector3.ZERO
	await get_tree().create_timer(3.5).timeout
	j._carrinho.visible = false
	j._seta.visible = false
	var c := CanvasLayer.new()
	c.layer = 5
	add_child(c)
	tela = Control.new()
	tela.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.add_child(tela)
	for k: int in [1, 2, 3]:
		caso = k
		j.parado = false
		j.dinheiro = [9000.0, 150.0, 9000.0][k - 1]
		j.telas.set_process(true)
		for i in 4:
			await get_tree().process_frame
		await _montar()
	print("FOTOS prontas")
	get_tree().quit()


func _montar() -> void:
	j.telas.set_process(false)
	(j.telas._lista.get_parent() as Control).visible = false
	j.parado = true
	j.set_process(false)
	for x in j.camera.get_children():
		if x is Node3D:
			x.visible = false
	j.jogador.position = AQUI + Vector3(0.3, 0.1, 6.6)
	j.jogador.rotation = Vector3.ZERO
	j.camera.rotation = Vector3(deg_to_rad(-15), 0, 0)
	j.camera.fov = 75
	if chao:
		chao.free()
	chao = Formas.grupo(j, AQUI)
	for q: Array in [["pecas/receptor_1", Vector3(-6.6, 0, -2.2), 90], ["fabrica/deposito_ovos_1", Vector3(6.6, 0, 1.2), -90], ["fabrica/envasadora_1", Vector3(4.6, 0, -3.0), 0], ["fabrica/misturador_1", Vector3(-1.3, 0.08, -0.4), 180]]:
		Fazenda3D.por(chao, q[0], q[1]).rotation_degrees.y = q[2]
	if caso == 3:
		Fazenda3D.por(chao, "fabrica/palete_filmado", Vector3(3.5, 0, 1.2))
	for x in tela.get_children():
		x.free()
	await get_tree().process_frame
	call("_estilo_" + estilo)
	_comandos()
	for i in 5:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/%s%d.jpg" % [pasta, estilo, caso], 0.93)


# ---------- contas e sinais

func _parada(l: Dictionary) -> bool:
	return caso == 3 and l.nome == "Ovos"


func _cor(l: Dictionary) -> Color:
	return VERMELHO if _parada(l) else AZUL if l.m < 0 else AMBAR if caso == 2 else VERDE


func _sinal_de(l: Dictionary) -> String:
	return "nao" if _parada(l) else "volta" if l.m < 0 else "falta" if caso == 2 else "ok"


func _valor(l: Dictionary) -> String:
	return "sem caminho" if _parada(l) else "devolve $ %d" % (-l.m * METRO) if l.m < 0 else "$ %d" % (l.m * METRO)


func _metros(l: Dictionary) -> String:
	return "%s%d m" % ["+" if l.m > 0 else "\u2212", absi(l.m)]


## O resumo, em uma frase: [sinal, texto, apoio]
func _resumo() -> Array:
	return [["ok", "Mudar custa $ 200", "3 linhas acompanham"], ["falta", "Faltam $ 50", "Mudar custa $ 200, e você tem $ 150"], ["nao", "A esteira de ovos não passa", "O palete está no caminho"]][caso - 1]


## Cada sinal tem forma própria: círculo com certo, triângulo com exclamação, quadrado com xis, seta de volta.
class Sinal extends Control:
	var qual := "ok"
	func _draw() -> void:
		var r := size.x / 2.0
		var c := size / 2.0
		var breu := Campo.BREU
		var g := r * 0.26
		match qual:
			"ok":
				draw_circle(c, r, VERDE, true, -1, true)
				draw_polyline([c + Vector2(-0.45, 0.02) * r, c + Vector2(-0.12, 0.38) * r, c + Vector2(0.48, -0.34) * r], breu, g, true)
			"falta":
				draw_colored_polygon([c + Vector2(0, -1.08) * r, c + Vector2(1.12, 0.88) * r, c + Vector2(-1.12, 0.88) * r], AMBAR)
				draw_line(c + Vector2(0, -0.42) * r, c + Vector2(0, 0.26) * r, breu, g, true)
				draw_circle(c + Vector2(0, 0.6) * r, g * 0.62, breu, true, -1, true)
			"nao":
				draw_rect(Rect2(c - Vector2(0.92, 0.92) * r, Vector2(1.84, 1.84) * r), VERMELHO)
				for s: float in [-1.0, 1.0]:
					draw_line(c + Vector2(-0.45 * s, -0.45) * r, c + Vector2(0.45 * s, 0.45) * r, Color.WHITE, g, true)
			"volta":
				draw_circle(c, r, AZUL, true, -1, true)
				draw_arc(c + Vector2(0, 0.06) * r, r * 0.45, -PI * 0.9, PI * 0.55, 20, breu, g * 0.85, true)
				draw_colored_polygon([c + Vector2(-0.82, -0.08) * r, c + Vector2(-0.1, -0.08) * r, c + Vector2(-0.46, 0.42) * r], breu)


func _sinal(pai: Node, qual: String, lado: float) -> Sinal:
	var s := Sinal.new()
	s.qual = qual
	s.custom_minimum_size = Vector2(lado, lado)
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pai.add_child(s)
	return s


func _na_tela(p: Vector3) -> Vector2:
	return j.camera.unproject_position(AQUI + p)


## Um grupo de letras com o meio em "onde".
func _solto(n: Control, onde: Vector2) -> void:
	n.reset_size()
	n.position = onde - n.size / 2


func _comandos() -> void:
	var h := Campo.linha(tela, 9)
	for q: Array in ([["E", "Pôr aqui"]] if caso == 1 else []) + [["R", "Girar"], ["Botão direito", "Deixar onde estava"]]:
		Campo.tecla(h, q[0], 17)
		Campo.texto(h, q[1] + "   ", 19)
	_solto(h, Vector2(tela.size.x / 2, tela.size.y - 40))


## Os pontos do caminho, a cada "passo" metros: [ponto, direção]
func _passos(p: Array, passo: float) -> Array:
	var r := []
	for i in p.size() - 1:
		var a: Vector2 = p[i]
		var b: Vector2 = p[i + 1]
		var n := maxi(1, roundi(a.distance_to(b) / passo))
		for k in n:
			r.append([a.lerp(b, (k + 0.5) / n), (b - a).normalized(), a.distance_to(b) / n])
	return r


## Até onde a linha vai: inteira, ou parada na frente do palete.
func _ate(l: Dictionary) -> Array:
	return [l.p[0], Vector2(4.4, 1.2)] if _parada(l) else l.p


func _meio(l: Dictionary) -> Vector2:
	return {"Leite": Vector2(-4.0, -1.2), "Ovos": Vector2(3.5, 1.2), "Potes": Vector2(1.2, -3.0)}[l.nome]


# ---------- A. A linha pronta: o cano e a esteira como vão ficar, com a etiqueta em cima de cada um

func _estilo_a() -> void:
	for l: Dictionary in linhas:
		var y: float = Linha3D.ALTO[l.tipo]
		var pedacos := []
		if _parada(l) or caso != 2 or l.m < 0:
			pedacos = [_ate(l)]
		else:      # tracejada: não foi paga
			for q: Array in _passos(l.p, 1.15):
				pedacos.append([q[0] - q[1] * q[2] * 0.33, q[0] + q[1] * q[2] * 0.33])
		for p: Array in pedacos:
			var c: Array[Vector3] = []
			for v: Vector2 in p:
				c.append(Vector3(v.x, y, v.y))
			var n := Linha3D.criar(l.tipo, c, [false, false])
			chao.add_child(n)
			n.virar_previa(_cor(l))
		var h := Campo.linha(tela, 9)
		_sinal(h, _sinal_de(l), 30)
		var t := Campo.coluna(h, -4)
		Campo.texto(t, "%s %s" % [l.nome, "" if _parada(l) else _metros(l)], 20, Campo.CLARO, 700)
		Campo.texto(t, _valor(l), 18, Color.WHITE if _parada(l) else _cor(l).lightened(0.3), 700)
		var m := _meio(l)
		_solto(h, _na_tela(Vector3(m.x, 1.45 if not _parada(l) else 2.15, m.y)))
	_total(Vector2(tela.size.x / 2, tela.size.y / 2 + 250))


func _total(onde: Vector2) -> void:
	var r := _resumo()
	var h := Campo.linha(tela, 13)
	_sinal(h, r[0], 44)
	var t := Campo.coluna(h, -3)
	Campo.texto(t, r[1], 30, Campo.CLARO, 800)
	Campo.texto(t, r[2], 19, Campo.FRACO)
	_solto(h, onde)


# ---------- B. Riscado no chão: a planta em giz, e a conta em uma nota ao lado

func _tinta(m: MeshInstance3D, cor: Color) -> void:
	m.material_override = Malhas.material(cor, 0.0, true)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _faixa(a: Vector2, b: Vector2, largo: float, cor: Color, y := 0.2) -> void:
	var d := b - a
	var m := Malhas.caixa(chao, Vector3(largo, 0.02, d.length()), Vector3((a.x + b.x) / 2, y, (a.y + b.y) / 2), Color.WHITE)
	m.rotation.y = atan2(d.x, d.y)
	_tinta(m, cor)


func _estilo_b() -> void:
	for l: Dictionary in linhas:
		var cor := _cor(l)
		var p := _ate(l)
		if caso == 2 and l.m > 0:
			for q: Array in _passos(p, 0.9):
				_faixa(q[0] - q[1] * q[2] * 0.3, q[0] + q[1] * q[2] * 0.3, 0.6, Color(cor, 0.9))
		else:
			for i in p.size() - 1:
				var d: Vector2 = (p[i + 1] - p[i]).normalized() * 0.3
				_faixa(p[i] - (d if i else Vector2.ZERO), p[i + 1] + (d if i < p.size() - 2 else Vector2.ZERO), 0.6, Color(cor, 0.9), 0.2 + i * 0.004)
			for q: Array in _passos(p, 1.0):      # divisas: para onde anda
				var lado := Vector2(-q[1].y, q[1].x)
				for s: float in [-1.0, 1.0]:
					_faixa(q[0] - q[1] * 0.14 + lado * 0.2 * s, q[0] + q[1] * 0.1, 0.08, Color(Campo.BREU, 0.9), 0.23)
		if _parada(l):
			for s: float in [-1.0, 1.0]:
				_faixa(Vector2(2.0 - 0.55 * s, 0.7), Vector2(2.0 + 0.55 * s, 1.7), 0.26, VERMELHO, 0.22)
		var n := _sinal(tela, _sinal_de(l), 34)
		var m := _meio(l)
		_solto(n, _na_tela(Vector3(m.x, 0.25, m.y) if not _parada(l) else Vector3(3.5, 1.75, 1.2)))
	# a nota
	var c := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = Color("f4ead2")
	s.set_corner_radius_all(4)
	s.set_content_margin_all(20)
	c.add_theme_stylebox_override("panel", s)
	tela.add_child(c)
	var v := Campo.coluna(c, 7)
	Campo.texto(v, "Mudar o misturador", 23, Campo.BREU, 800, false)
	for l: Dictionary in linhas:
		var h := Campo.linha(v, 10)
		_sinal(h, _sinal_de(l), 24)
		Campo.texto(h, l.nome, 20, Campo.BREU, 700, false).custom_minimum_size.x = 66
		Campo.texto(h, "" if _parada(l) else _metros(l), 20, Color("4a5a54"), 600, false).custom_minimum_size.x = 58
		var x := Campo.texto(h, "sem caminho" if _parada(l) else "%s$ %d" % ["\u2212 " if l.m < 0 else "", absi(l.m) * METRO], 20, Color("9c2f20") if _parada(l) else Campo.BREU, 700, false)
		x.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		x.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var risco := ColorRect.new()
	risco.color = Color(Campo.BREU, 0.35)
	risco.custom_minimum_size.y = 2
	v.add_child(risco)
	var r := _resumo()
	var h := Campo.linha(v, 11)
	_sinal(h, r[0], 34)
	var t := Campo.coluna(h, -3)
	Campo.texto(t, ["Total $ 200", "Faltam $ 50", "Não dá para pôr aqui"][caso - 1], 25, Campo.BREU, 800, false)
	Campo.texto(t, ["3 linhas acompanham", "Total $ 200, você tem $ 150", "O palete está no caminho dos ovos"][caso - 1], 17, Color("4a5a54"), 600, false)
	c.reset_size()
	c.position = Vector2(tela.size.x - c.size.x - 34, tela.size.y - c.size.y - 90)


# ---------- C. Barbante e estacas: esticado cabe, frouxo falta dinheiro, arrebentado não tem caminho

func _corda(a: Vector3, b: Vector3, barriga: float, cor: Color) -> void:
	var ant := a
	for i in range(1, 11):
		var u := i / 10.0
		var p := a.lerp(b, u) - Vector3(0, barriga * 4.0 * u * (1.0 - u), 0)
		var m := Malhas.caixa(chao, Vector3(0.075, 0.075, ant.distance_to(p) + 0.02), (ant + p) / 2, Color.WHITE)
		if not ant.is_equal_approx(p):
			m.look_at_from_position(AQUI + (ant + p) / 2, AQUI + p, Vector3.UP)
		_tinta(m, cor)
		ant = p


func _estilo_c() -> void:
	const ALTO := 0.86
	for l: Dictionary in linhas:
		var cor := _cor(l)
		var pts := []
		var p := _ate(l)
		for i in p.size() - 1:
			var n := maxi(1, roundi(p[i].distance_to(p[i + 1]) / 2.4))
			for k in n:
				pts.append(p[i].lerp(p[i + 1], k / float(n)))
		pts.append(p[-1])
		for i in pts.size():
			var q := Fazenda3D.por(chao, "inicio/estaca", Vector3(pts[i].x, 0.05, pts[i].y))
			q.rotation.y = i * 1.3
			if i:
				_corda(Vector3(pts[i - 1].x, ALTO, pts[i - 1].y), Vector3(pts[i].x, ALTO, pts[i].y), 0.5 if caso == 2 and l.m > 0 else 0.03, cor)
		if _parada(l):      # a ponta arrebentada, dos dois lados do palete
			_corda(Vector3(4.4, ALTO, 1.2), Vector3(4.25, 0.2, 2.0), -0.05, cor)
			Fazenda3D.por(chao, "inicio/estaca", Vector3(2.0, 0.05, 1.2))
			_corda(Vector3(2.0, ALTO, 1.2), Vector3(2.6, 0.2, 1.9), -0.05, cor)
			for i in 2:
				_corda(Vector3(2.0, ALTO, [1.2, 0.0][i]), Vector3([2.0, -0.3][i], ALTO, 0.0), 0.03, cor)
				Fazenda3D.por(chao, "inicio/estaca", Vector3([2.0, -0.3][i], 0.05, 0.0))
		_bandeira(l, cor)
	_total(Vector2(tela.size.x / 2, tela.size.y / 2 + 250))


## A bandeirinha: triângulo se cabe, caída se falta dinheiro, quadrada se não passa.
func _bandeira(l: Dictionary, cor: Color) -> void:
	var m := _meio(l)
	var b := Vector3(m.x, 0, m.y) if not _parada(l) else Vector3(3.5, 0, 0.55)
	if l.nome == "Leite":
		b.x = -5.1
	var alto := 2.0
	_tinta(Malhas.caixa(chao, Vector3(0.07, alto, 0.07), b + Vector3(0, alto / 2, 0), Color.WHITE), Color("7a5534"))
	var caida: bool = caso == 2 and l.m > 0
	var f := [Vector2(0, 0), Vector2(1.75, 0), Vector2(1.5, -0.35), Vector2(1.75, -0.7), Vector2(0, -0.7)]
	if caida:
		f = [Vector2(0, 0), Vector2(1.6, -0.42), Vector2(1.6, -1.12), Vector2(0, -0.7)]
	if _parada(l):
		f = [Vector2(0, 0), Vector2(1.9, 0), Vector2(1.9, -0.75), Vector2(0, -0.75)]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(1, f.size() - 1):
		for k: Vector2 in [f[0], f[i], f[i + 1]]:
			st.add_vertex(Vector3(k.x, k.y, 0))
	if f.size() == 5:      # o corte da bandeira é para dentro
		st.clear()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for t: Array in [[0, 1, 2], [0, 2, 4], [4, 2, 3]]:
			for k: int in t:
				st.add_vertex(Vector3(f[k].x, f[k].y, 0))
	var n := MeshInstance3D.new()
	n.mesh = st.commit()
	chao.add_child(n)
	n.position = b + Vector3(0.03, alto, 0.02)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = cor.darkened(0.05)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	n.material_override = mat
	var t := Label3D.new()
	t.text = "%s\n%s" % [l.nome, "não passa" if _parada(l) else ("\u2212" if l.m < 0 else "") + "$ %d" % (absi(l.m) * METRO)]
	t.font = Campo.fonte(800)
	t.font_size = 64
	t.pixel_size = 0.0042
	t.line_spacing = -14
	t.outline_size = 0
	t.modulate = Color.WHITE if _parada(l) else Campo.BREU
	t.shaded = false
	chao.add_child(t)
	t.position = b + Vector3(0.72 if not _parada(l) else 0.97, alto - (0.58 if caida else 0.36), 0.04)
	if caida:
		t.rotation.z = atan2(-0.42, 1.6)
	var s := _sinal(tela, _sinal_de(l), 30)
	_solto(s, _na_tela(b + Vector3(0, alto + 0.22, 0)))
