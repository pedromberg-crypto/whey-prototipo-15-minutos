extends Node
## Terceira rodada: as fotos dos modelos para escolher. Só tira foto, não liga nada no jogo.
## Uso: fotos.tscn -- pasta=C:/onde partes=potes,esteira,deposito,juncao,mostra

const PRODUTOS := ["whey", "ovo", "nobre", "soja", "hiper", "oleo", "amendoim", "omega", "colageno"]
const ALTOS := [1.2, 1.4, 1.7, 2.0, 2.3]
var pasta := "user://"
var v: SubViewport
var c: Camera3D
var palco: Node3D


func _ready() -> void:
	var partes := "potes,esteira,deposito,juncao,mostra"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("pasta="):
			pasta = a.substr(6)
		if a.begins_with("partes="):
			partes = a.substr(7)
	for p in partes.split(","):
		await call("_" + p)
	print("FOTOS prontas ", partes)
	get_tree().quit()


func _novo(tam: Vector2i, chao: bool) -> void:
	if v:
		v.free()
	v = SubViewport.new()
	v.size = tam
	c = Camera3D.new()
	Vitrine.palco(v, c)
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(v)
	palco = Node3D.new()
	v.add_child(palco)
	if chao:
		v.transparent_bg = false
		c.projection = Camera3D.PROJECTION_PERSPECTIVE
		c.fov = 34
		var e: Environment = (v.find_children("*", "WorldEnvironment", true, false)[0] as WorldEnvironment).environment
		e.background_color = Color("a9d3e6")
		e.ambient_light_energy = 0.5
		var s: DirectionalLight3D = v.find_children("*", "DirectionalLight3D", true, false)[0]
		s.shadow_enabled = true
		s.light_energy = 0.85
		s.directional_shadow_max_distance = 60.0
		Malhas.caixa(palco, Vector3(300, 0.1, 300), Vector3(0, -0.05, 0), Color("56823f"))


func _foto(nome: String, corta := false) -> void:
	for i in 3:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var f := v.get_texture().get_image()
	if corta:
		f = f.get_region(f.get_used_rect())
	f.save_png("%s/%s.png" % [pasta, nome])


func _olha(de: Vector3, para: Vector3) -> void:
	c.look_at_from_position(de, para)


## Cada pote sozinho, sem fundo. Todos na mesma escala, para a diferença de tamanho aparecer.
func _potes() -> void:
	_novo(Vector2i(700, 700), false)
	c.size = 0.8
	for f: String in ["a", "b", "c"]:
		for p: String in PRODUTOS:
			var n := Fazenda3D.por(palco, "opcoes/t8_%s_%s" % [f, p])
			n.rotation_degrees.y = 14
			_olha(Vector3(0, 1.0, 3.2), Vector3(0, 0.3, 0))
			await _foto("p_%s_%s" % [f, p])
			await _foto("q_%s_%s" % [f, p], true)
			n.free()


func _graos() -> void:
	for q: Array in [["milho", "fabrica/saca_milho"], ["soja", "fabrica/saca_soja"], ["amendoim", "fabrica/saca_amendoim"], ["ovo", "opcoes/ovo_caipira"], ["peixe", "fabrica/caixa_peixe"]]:
		_novo(Vector2i(400, 400), false)
		var n := Fazenda3D.por(palco, q[1])
		for i in 2:
			await get_tree().process_frame
		var t := Vitrine.tamanho(n)
		c.size = t.size.length() * 1.05
		_olha(t.get_center() + Vector3(0.5, 0.4, 1.0) * 5.0, t.get_center())
		await _foto("g_" + q[0], true)


## Os nove andando na esteira do jogo, vistos por quem está em pé do lado.
func _esteira() -> void:
	for f: String in ["a", "b", "c"]:
		_novo(Vector2i(1500, 560), true)
		palco.add_child(Linha3D.criar("esteira", [Vector3(-7, 0.62, 0), Vector3(7, 0.62, 0)] as Array[Vector3]))
		for i in PRODUTOS.size():
			Fazenda3D.por(palco, "opcoes/t8_%s_%s" % [f, PRODUTOS[i]], Vector3(-3.6 + i * 0.9, 0.62, 0))
		_olha(Vector3(0.5, 2.6, 8.0), Vector3(0.05, 0.72, 0))
		c.fov = 17
		await _foto("est_%s" % f)
	_novo(Vector2i(900, 560), true)


## Os 5 níveis lado a lado, com uma pessoa de 1,75 m do lado.
func _deposito() -> void:
	for f: String in ["a", "b", "c"]:
		_novo(Vector2i(1800, 620), true)
		for n in 5:
			Fazenda3D.por(palco, "opcoes/t6_%s_%d" % [f, n + 1], Vector3(-6.2 + n * 3.1, 0, 0))
		var b := Boneco.new()
		b.cara = 4
		palco.add_child(b)
		b.position = Vector3(8.6, 0, 0.3)
		b.rotation_degrees.y = -20
		_olha(Vector3(8.0, 4.6, 20.0), Vector3(0.75, 1.02, 0))
		c.fov = 13.5
		await _foto("dep_%s" % f)
		_novo(Vector2i(900, 520), true)
		for k in 2:
			var d := Fazenda3D.por(palco, "opcoes/t6_%s_3" % f, Vector3(-1.9 + k * 3.8, 0, 0))
			if k == 0:
				for i in range(1, 5):
					(d.get_node("ovos_%d" % i) as Node3D).visible = false
		_olha(Vector3(5.5, 3.0, 13.5), Vector3(0, 0.95, 0))
		c.fov = 14
		await _foto("dep_%s_vazio" % f)


func _sacas(de: Vector3, ate: Vector3, n: int) -> void:
	for i in n:
		Fazenda3D.por(palco, "opcoes/t8_a_whey", de.lerp(ate, (i + 0.5) / n))


## Uma linha que chega e duas que saem.
func _juncao() -> void:
	for f: String in ["a", "b", "c"]:
		_novo(Vector2i(1100, 760), true)
		var y := 0.62
		var b := 0.56 if f == "c" else 0.5
		palco.add_child(Linha3D.criar("esteira", [Vector3(0, y, 5), Vector3(0, y, b)] as Array[Vector3]))
		palco.add_child(Linha3D.criar("esteira", [Vector3(0, y, -b), Vector3(0, y, -6)] as Array[Vector3]))
		palco.add_child(Linha3D.criar("esteira", [Vector3(b, y, 0), Vector3(7, y, 0)] as Array[Vector3]))
		var j := Fazenda3D.por(palco, "opcoes/t7_%s_esteira" % f)
		if j.has_node("braco"):
			(j.get_node("braco") as Node3D).rotation_degrees.y = 40
		if j.has_node("disco"):
			(j.get_node("disco") as Node3D).rotation_degrees.y = -90
		Fazenda3D.por(palco, "opcoes/t7_marco", Vector3(0.95, 0, 0.56))
		Fazenda3D.por(palco, "opcoes/t7_marco_2", Vector3(-0.56, 0, -0.95))
		_sacas(Vector3(0, y, 3.6), Vector3(0, y, 0.6), 3)
		_sacas(Vector3(0, y, -0.9), Vector3(0, y, -4.4), 3)
		_sacas(Vector3(0.9, y, 0), Vector3(4.6, y, 0), 4)
		if f != "b":
			Fazenda3D.por(palco, "opcoes/t8_a_whey", Vector3(0, 0.63, 0.0))
		else:
			Fazenda3D.por(palco, "opcoes/t8_a_whey", Vector3(0.42, y, 0.04))
		_olha(Vector3(3.0, 3.9, 4.6), Vector3(0.3, 0.55, 0.0))
		c.fov = 26
		await _foto("jun_%s" % f)
		_novo(Vector2i(700, 480), true)
		var a := 0.35
		palco.add_child(Linha3D.criar("cano", [Vector3(0, a, 4), Vector3(0, a, 0.3)] as Array[Vector3], [false, false], 1.0, true))
		palco.add_child(Linha3D.criar("cano", [Vector3(0, a, -0.3), Vector3(0, a, -5)] as Array[Vector3], [false, false], 1.0, true))
		palco.add_child(Linha3D.criar("cano", [Vector3(0.3, a, 0), Vector3(6, a, 0)] as Array[Vector3], [false, false], 1.0, true))
		var k := Fazenda3D.por(palco, "opcoes/t7_%s_cano" % f)
		for q: String in ["braco", "disco"]:
			if k.has_node(q):
				(k.get_node(q) as Node3D).rotation_degrees.y = -90
		_olha(Vector3(2.2, 2.4, 3.2), Vector3(0.12, 0.35, 0.0))
		c.fov = 24
		await _foto("can_%s" % f)


## O que sai, do lado da saída. A saída das máquinas fica em -z.
func _mostra() -> void:
	const FILA := [["fabrica/misturador_3", "whey"], ["fabrica/extratora_4", "amendoim"], ["fabrica/refinadora_4", "nobre"]]
	for f: String in ["a", "b", "c"]:
		_novo(Vector2i(1500, 760), true)
		for i in 3:
			var x := 4.9 - i * 4.9
			var nome: String = FILA[i][0] if ResourceLoader.exists("res://modelos/fazenda/%s.glb" % FILA[i][0]) else "fabrica/prensa_4"
			var m := Fazenda3D.por(palco, nome, Vector3(x, 0, 0))
			palco.add_child(Linha3D.criar("esteira", [Vector3(x - 0.45, 0.62, -1.0), Vector3(x - 0.45, 0.62, -9)] as Array[Vector3]))
			Fazenda3D.por(palco, "linhas/boca_esteira_saida", Vector3(x - 0.45, 0, -0.98)).rotation_degrees.y = 180
			var t := Vitrine.tamanho(m)
			var p := Node3D.new()
			palco.add_child(p)
			var pote := Fazenda3D.por(p, "opcoes/t8_a_" + FILA[i][1])
			if f == "c":
				p.position = Vector3(x, t.end.y - 0.02, 0)
				Fazenda3D.por(p, "opcoes/t1_c")
				pote.scale = Vector3.ONE * 3.6
				pote.position.y = 0.09
			else:
				p.position = Vector3(x + 1.0, 0, -1.55)
				Fazenda3D.por(p, "opcoes/t1_" + f)
				pote.scale = Vector3.ONE * (1.95 if f == "a" else 1.7)
				pote.position = Vector3(0, 1.45, 0) if f == "a" else Vector3(0.07, 1.86 - 0.17 * 1.7, 0)
				if f == "b":
					pote.scale.z *= 0.55
			for k in 5:
				Fazenda3D.por(palco, "opcoes/t8_a_" + FILA[i][1], Vector3(x - 0.45, 0.62, -1.8 - k * 1.2))
		_olha(Vector3(-4.5, 4.0, -17.5), Vector3(0.5 if f != "c" else 0.0, 1.95 if f != "c" else 2.4, 0))
		c.fov = 21 if f != "c" else 25
		await _foto("mos_%s" % f)
		_olha(Vector3(-9.0, 2.2, -36.0), Vector3(0, 2.0, 0))
		c.fov = 19
		await _foto("mos_%s_longe" % f)


## A segunda tentativa do T1: discreto, em cima do que a máquina já tem.
func _discreto() -> void:
	const FILA := [["fabrica/misturador_3", "whey"], ["fabrica/prensa_4", "amendoim"], ["fabrica/refinadora_4", "nobre"]]
	const MUITAS := [["fabrica/misturador_1", "whey"], ["fabrica/prensa_2", "hiper"], ["fabrica/refinadora_2", "nobre"], ["fabrica/misturador_4", "soja"], ["fabrica/prensa_5", "oleo"], ["fabrica/misturador_5", "ovo"], ["fabrica/prensa_3", "amendoim"], ["fabrica/refinadora_5", "nobre"], ["fabrica/prensa_1", "omega"], ["fabrica/misturador_2", "ovo"], ["fabrica/prensa_4", "colageno"], ["fabrica/refinadora_3", "nobre"]]
	for f: String in ["a", "b", "c"]:
		for longe in [false, true]:
			_novo(Vector2i(1500, 760), true)
			var fila: Array = MUITAS if longe else FILA
			for i in fila.size():
				var o := Vector3(3.5 - i * 3.5, 0, 0) if not longe else Vector3(9.0 - (i % 4) * 6.0, 0, (i / 4) * 8.0)
				var m := Fazenda3D.por(palco, fila[i][0], o)
				palco.add_child(Linha3D.criar("esteira", [o + Vector3(-0.45, 0.62, -1.0), o + Vector3(-0.45, 0.62, -4.5 if longe else -9)] as Array[Vector3]))
				var b := Fazenda3D.por(palco, "linhas/boca_esteira_saida", o + Vector3(-0.45, 0, -0.98))
				b.rotation_degrees.y = 180
				var k: String = fila[i][1]
				match f:
					"a": Fazenda3D.por(b, "opcoes/t1_disco_" + k, Vector3(-0.47, 1.24, 0.2)).scale = Vector3.ONE * 0.86
					"b":
						var l: Node3D = m.find_child("lampada", true, false)
						var p: Vector3 = l.global_position if l else o + Vector3(1, 2.6, -1)
						var h := Fazenda3D.por(palco, "opcoes/t1_bandeira_" + k, p + Vector3(0, -0.62, -0.16))
						h.rotation_degrees.y = 180
					"c": Fazenda3D.por(b, "opcoes/t8_a_" + k, Vector3(0, 1.43, 0.12)).scale = Vector3.ONE * 1.15
				for n in 2 if longe else 5:
					Fazenda3D.por(palco, "opcoes/t8_a_" + k, o + Vector3(-0.45, 0.62, -1.8 - n * 1.2))
			if longe:
				_olha(Vector3(-13.0, 6.5, -24.0), Vector3(-0.5, 0.6, 5))
				c.fov = 19
			else:
				_olha(Vector3(-3.0, 2.9, -14.5), Vector3(-0.2, 1.45, 0))
				c.fov = 17
			await _foto("dis_%s%s" % [f, "_longe" if longe else ""])


## Os símbolos do whey, para escolher.
func _simbolos() -> void:
	_novo(Vector2i(700, 700), false)
	c.size = 0.62
	for s: String in ["", "_medidor", "_garrafa"]:
		var n := Fazenda3D.por(palco, "opcoes/t8_a_whey" + s)
		_olha(Vector3(0, 0.6, 3.2), Vector3(0, 0.19, 0))
		await _foto("sim%s" % s)
		n.free()


# ------------------------------------------------------------------ T9, a vila
const TERRA := Color("a9824f")
## Cada plano: peça -> [lugar, giro], e os pedaços de caminho [x, z, largura, fundo].
const VILA := {
	"a": {"fogao": [Vector3(-6.5, 0, -43.4), 0], "vagas": [Vector3(6.4, 0, -42.6), 180], "venda": [Vector3(11.6, 0, -42.4), 0], "equipe": [Vector3(18.6, 0, -42.2), 180],
		"terra": [[-9, -41.4, 31, 3.0]], "meio": -39.9},
	"b": {"fogao": [Vector3(18.6, 0, -39.6), 90], "venda": [Vector3(22.6, 0, -44.4), 0], "equipe": [Vector3(29.6, 0, -44.2), 180], "vagas": [Vector3(34.4, 0, -39.6), 90],
		"terra": [[20.2, -42.4, 13.4, 6.4]], "meio": -40.4},
	"c": {"fogao": [Vector3(-7.4, 0, -41.9), 90], "equipe": [Vector3(-8.4, 0, -36.8), -90], "venda": [Vector3(10.4, 0, -41.8), -90], "vagas": [Vector3(9.6, 0, -37.0), 90],
		"terra": [[-5.4, -44.2, 13.6, 9.0]], "meio": -40.0}}
const TAMANHO := {"fogao": Vector2(3.5, 2.3), "venda": Vector2(5.2, 3.4), "equipe": Vector2(5.4, 4.4), "vagas": Vector2(2.6, 0.9)}
const PECA := {"fogao": "inicio/cozinha", "venda": "inicio/venda", "equipe": "fabrica/casa_equipe", "vagas": "fabrica/quadro_vagas"}


func _plano(r: Rect2, y: float, cor: Color) -> void:
	Malhas.caixa(palco, Vector3(r.size.x, 0.04, r.size.y), Vector3(r.get_center().x, y, r.get_center().y), cor)


func _tracejado(ps: Array, cor: Color) -> void:
	for i in ps.size() - 1:
		var a: Vector3 = ps[i]
		var b: Vector3 = ps[i + 1]
		var n := maxi(1, roundi(a.distance_to(b) / 1.6))
		for k in n:
			var m := a.lerp(b, (k + 0.5) / n)
			var t := Malhas.caixa(palco, Vector3(0.32, 0.03, 0.85), Vector3(m.x, 0.1, m.z), cor)
			if a.distance_to(b) > 0.01:
				t.look_at_from_position(t.position, t.position + (b - a))


func _vila() -> void:
	var tudo := {}
	for f: String in VILA:
		var pl: Dictionary = VILA[f]
		var pecas := {}
		for q: String in TAMANHO:
			var t: Vector2 = TAMANHO[q]
			if absi(pl[q][1]) == 90:
				t = Vector2(t.y, t.x)
			pecas[q] = Rect2(Vector2(pl[q][0].x, pl[q][0].z) - t / 2.0, t)
		var patio := Rect2(pl.terra[0][0], pl.terra[0][1], pl.terra[0][2], pl.terra[0][3])
		var ida := Trajeto.new().comecar(Etapa2.VAGA, PI / 2.0).reto(Etapa2.VAGA.x - Etapa2.LADO - Etapa2.RAIO).curva(90, Etapa2.RAIO)
		var choca := []
		var lugares := []
		for id: String in Linhas.LUGARES:
			var i := 0
			for p: Vector3 in Linhas.LUGARES[id]:
				var l := 6.4 if id in ["curral", "curral2", "conteiner"] else 5.6 if id.begins_with("lavoura") else 4.4 if id == "granja" else 2.4
				lugares.append([id, i, Rect2(p.x - l / 2.0, p.z - l / 2.0, l, l)])
				i += 1
		for i in 3:
			lugares.append(["envasadora", i, Rect2(Etapa2.LUGARES_ENVASE[i].x - 1.2, Etapa2.LUGARES_ENVASE[i].z - 1.2, 2.4, 2.4)])
			lugares.append(["galinheiro", i, Rect2(Etapa2.LUGARES_GALINHEIRO[i].x - 2.6, Etapa2.LUGARES_GALINHEIRO[i].z - 2.6, 5.2, 5.2)])
		for casa in [0, 3]:
			_novo(Vector2i(1240, 760), true)
			var onde := Paisagem.casa_em(casa)
			var canto: Vector2 = onde.position - Paisagem.CASAS[casa].position
			Fazenda3D.por(palco, "lugar/casa_%d" % (casa + 1), Vector3(canto.x, 0, canto.y))
			var porta := canto.x + float(Interior.PORTA[casa])
			_plano(patio, 0.02, TERRA)
			_plano(Rect2(porta - 1.2, onde.end.y - 0.4, 2.4, pl.meio - onde.end.y + 0.4), 0.03, TERRA)      # o caminho da porta
			if f == "b":
				_plano(Rect2(minf(porta, 20.4) - 1.2, pl.meio - 1.2, 20.4 - porta + 1.4, 2.4), 0.035, TERRA)
			for q: String in TAMANHO:
				var r: Rect2 = pecas[q]
				_plano(r.grow(0.5), 0.015, TERRA)
				var n := Fazenda3D.por(palco, PECA[q], pl[q][0])
				n.rotation_degrees.y = pl[q][1]
				if onde.intersects(r):
					choca.append("%s entra na casa %d" % [q, casa + 1])
				if r.intersects(Rect2(porta - 1.2, onde.end.y, 2.4, 6)):
					choca.append("%s tampa a porta da casa %d" % [q, casa + 1])
				if r.intersects(Rect2(3.5, -35.3, 45, 3.6)):
					choca.append("%s na rua dos caminhoes" % q)
				for p: Vector3 in ida._p:
					if r.grow(1.3).has_point(Vector2(p.x, p.z)):
						choca.append("%s no caminho da caminhonete" % q)
						break
			if casa == 0:
				for l: Array in lugares:
					var bate: bool = l[2].intersects(patio) or pecas.values().any(func(r: Rect2) -> bool: return l[2].intersects(r))
					if bate:
						choca.append("lugar %d de %s" % [l[1] + 1, l[0]])
			for x in range(-13, 13):      # a cerca
				var cx := x * 4.0
				if absf(cx) > onde.size.x / 2.0 - 0.6:
					Malhas.caixa(palco, Vector3(3.9, 0.9, 0.12), Vector3(cx, 0.6, -50.3), Color("8a5f3a"))
			Fazenda3D.por(palco, "inicio/caminhonete", Etapa2.VAGA).rotation.y = PI / 2.0
			for k in 7:      # a copa das árvores do fundo só para dar escala
				Malhas.esfera(palco, 1.7 + (k % 3) * 0.5, Vector3(-34 + k * 12.5, 1.4, -61.5 + (k % 2) * 2.0), Color("4c7a36"))
			_olha(Vector3(12.0, 21.0, -14.0) if f != "b" else Vector3(24.0, 21.0, -14.0), Vector3(3.5 if f != "b" else 15.5, 0, -44.0))
			c.fov = 46
			await _foto("vila_%s_%d_vista" % [f, casa + 1])
			_tracejado(Array(ida._p), Color("ffd24a"))
			_tracejado([Vector3(5.5, 0, -23.5), Vector3(5.5, 0, -33.5), Vector3(46, 0, -33.5)], Color("6fd0ff"))
			c.projection = Camera3D.PROJECTION_ORTHOGONAL
			c.size = 38.0
			c.look_at_from_position(Vector3(7.0, 60, -45.0), Vector3(7.0, 0, -45.0), Vector3(0, 0, -1))
			await _foto("vila_%s_%d" % [f, casa + 1])
		tudo[f] = {"choca": choca, "pecas": pecas}
		print("VILA ", f, " ", choca)
