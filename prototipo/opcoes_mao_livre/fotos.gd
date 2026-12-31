extends Node
## Pente fino 1, item V4: três ideias de mão livre e do painel de 8 lugares, dentro do jogo. Uso: fotos.tscn -- pasta=C:/onde estilo=a|b|c hora=12

## Um lugar por família, sempre com a evolução mais alta.
const LUGARES := [["mao_livre", "Mão livre", ""], ["leite_60", "Leite", "24 L"], ["potes_2", "Potes", "8"], ["ovos_3", "Ovos", ""], ["corda", "Corda", ""], ["cano", "Cano", ""], ["esteira", "Esteira", ""], ["martelo", "Martelo", ""]]

var pasta := "user://"
var j: Prototipo
var tela: Control
var maos := Node3D.new()
var icone := {}
var estilo := "a"


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("pasta="):
			pasta = a.trim_prefix("pasta=")
		if a.begins_with("estilo="):
			estilo = a.trim_prefix("estilo=")
	await _icones()
	j = Prototipo.new()
	j.set_meta("arquivo", "user://foto_livre_%s.txt" % estilo)
	j.direto = true
	add_child(j)
	for i in 10:
		await get_tree().physics_frame
	j.partir_de("cento")
	j.telas.fechar()
	j.pegar("corda")
	j.jogador.set_physics_process(false)
	await get_tree().create_timer(3.5).timeout
	j.telas.set_process(false)
	(j.telas._lista.get_parent() as Control).visible = false
	j.parado = true
	j.set_process(false)
	j.e2.set_process(false)
	j._carrinho.visible = false
	j._seta.visible = false
	for x in j.camera.get_children():
		if x is Node3D:
			x.visible = false
	j.camera.add_child(maos)
	j.camera.fov = 75
	var c := CanvasLayer.new()
	c.layer = 5
	add_child(c)
	tela = Control.new()
	tela.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(tela)
	var longe := [Vector3(Prototipo.VENDA.x - 4.0, 0.1, Prototipo.VENDA.z + 9.0), Prototipo.VENDA + Vector3(0, 0.1, 0), -4.0]
	for e: String in [estilo]:
		# 1: acabou de apertar 1. 2: perto da venda, dá para agir. 3: potes na mão, nomes apagados
		await _foto(longe, 0, true, false, e + "1")
		await _foto([Prototipo.VENDA + Vector3(0.3, 0.1, 3.3), Prototipo.VENDA + Vector3(0, 0.1, 0), -3.0], 0, false, true, e + "2")
		await _foto(longe, 2, false, false, e + "3")
	print("FOTOS prontas")
	get_tree().quit()


func _icones() -> void:
	var v := SubViewport.new()
	var c := Camera3D.new()
	v.size = Vector2i(512, 512)
	Vitrine.palco(v, c)
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(v)
	for q: Array in [["a", "mao_icone_a", Vector3(0.25, 0.1, 1)], ["b", "mao_icone_b", Vector3(0.15, 0.1, 1)], ["c", "mao_icone_c", Vector3(0.3, 0.1, 1)]]:
		if q[0] != estilo:
			continue
		var n := Node3D.new()
		v.add_child(n)
		Fazenda3D.por(n, "opcoes/" + q[1])
		for i in 2:
			await get_tree().process_frame
		var t := Vitrine.tamanho(n)
		c.size = t.size.length() * 1.05
		c.look_at_from_position(t.get_center() + (q[2] as Vector3).normalized() * 30.0, t.get_center())
		for i in 2:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var f := v.get_texture().get_image()
		f = f.get_region(f.get_used_rect())
		var l := maxi(f.get_width(), f.get_height())
		var k := Image.create(l, l, false, f.get_format())
		k.blit_rect(f, Rect2i(Vector2i.ZERO, f.get_size()), Vector2i((l - f.get_width()) / 2, (l - f.get_height()) / 2))
		k.resize(192, 192, Image.INTERPOLATE_LANCZOS)
		k.save_png("%s/icone_%s.png" % [pasta, q[0]])
		k.generate_mipmaps()
		icone[q[0]] = ImageTexture.create_from_image(k)
		n.free()
	v.queue_free()


func _uma(id: String, onde: Vector3, giro: Vector3, espelho := false, e := 1.5) -> void:
	var g := Formas.grupo(maos, onde)
	g.scale = Vector3(-e if espelho else e, e, e)
	Fazenda3D.por(g, "opcoes/" + id).rotation_degrees = giro


func _foto(onde: Array, na_mao: int, nomes: bool, perto: bool, arq: String) -> void:
	j.jogador.position = onde[0]
	j.jogador.look_at(onde[1])
	j.jogador.rotation.x = 0
	j.camera.rotation = Vector3(deg_to_rad(onde[2]), 0, 0)
	for x in maos.get_children():
		x.free()
	if na_mao == 0:
		if estilo == "b":
			_uma("mao_solta", Vector3(0.3, -0.43, -0.64), Vector3(16, 14, -8))
			_uma("mao_solta", Vector3(-0.3, -0.43, -0.64), Vector3(16, 14, -8), true)
		elif estilo == "c" and perto:
			_uma("mao_pega", Vector3(0.2, -0.24, -0.6), Vector3(20, 20, 22))
	else:
		var l: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://modelos/fazenda/inicio/lugares_mao.json")).potes_2
		var n := Fazenda3D.por(maos, "inicio/potes_2", Vector3(l.onde[0], l.onde[1], l.onde[2]))
		for i in 8:
			Formas.pote(n, Vector3(l.lugares[i][0], l.lugares[i][1], l.lugares[i][2])).scale = Vector3.ONE * float(l.escala)
	for x in tela.get_children():
		x.free()
	var t := tela.size
	var p := ColorRect.new()
	p.color = Color.WHITE
	tela.add_child(p)
	p.size = Vector2(5, 5)
	p.position = t / 2 - p.size / 2
	if perto and estilo == "a":      # a mão aparece na mira só quando dá para agir
		for q: Array in [[Vector2(-2, 0), Campo.BREU], [Vector2(2, 0), Campo.BREU], [Vector2(0, -2), Campo.BREU], [Vector2(0, 3), Campo.BREU], [Vector2.ZERO, Color.WHITE]]:
			var i := Campo.imagem(tela, icone.a, Vector2(54, 54))
			i.size = Vector2(54, 54)
			i.position = t / 2 + Vector2(14, 12) + q[0]
			i.modulate = q[1]
	call("_painel_" + estilo, t, na_mao, nomes)
	for i in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [pasta, arq], 0.93)


func _tex(i: int) -> Texture2D:
	return icone[estilo] if i == 0 else Campo.icone(LUGARES[i][0])


func _foto_em(i: int, meio: Vector2, lado: float, forte: bool) -> void:
	var x := Campo.imagem(tela, _tex(i), Vector2.ONE * lado)
	x.size = Vector2.ONE * lado
	x.position = meio - x.size / 2
	x.modulate.a = 1.0 if forte else 0.86


func _letra(s: String, meio: Vector2, tam: int, cor: Color, peso := 700, lado := 0) -> void:
	var l := Campo.texto(tela, s, tam, cor, peso)
	l.size = l.get_minimum_size()
	l.position = meio - Vector2(l.size.x * [0.5, 1.0, 0.0][lado], l.size.y / 2)


## A. A coluna de hoje, com um lugar por família. Com a mão livre, o canto de baixo fica vazio.
func _painel_a(t: Vector2, esta: int, nomes: bool) -> void:
	var base := t.y - (120.0 if esta else 34.0)
	for i in 8:
		var y := base - (7 - i) * 41.0
		var cor := Campo.OURO_LETRA if i == esta else Campo.CLARO
		_foto_em(i, Vector2(t.x - 62, y), 38, i == esta)
		_letra(str(i + 1), Vector2(t.x - 28, y), 18, cor)
		if nomes:
			_letra(LUGARES[i][1], Vector2(t.x - 92, y), 18, cor, 700 if i == esta else 600, 1)
	if esta:
		_foto_em(esta, Vector2(t.x - 54, t.y - 52), 74, true)
		_letra("8 de 12 potes", Vector2(t.x - 104, t.y - 48), 20, Campo.CLARO, 600, 1)


## B. O cinto: uma fileira embaixo, no meio, com a ferramenta da mão mais alta que as outras.
func _painel_b(t: Vector2, esta: int, nomes: bool) -> void:
	var passo := 57.0
	var x0 := t.x - 62 - passo * 7
	var y := t.y - 26.0
	for q: Array in [[9.0, Color(Campo.BREU, 0.55)], [4.0, Color("b98350")]]:      # o couro do cinto
		var f := Line2D.new()
		f.width = q[0]
		f.default_color = q[1]
		f.begin_cap_mode = Line2D.LINE_CAP_ROUND
		f.end_cap_mode = Line2D.LINE_CAP_ROUND
		for k in 25:
			var u := k / 24.0
			f.add_point(Vector2(lerpf(x0 - 40, x0 + passo * 7 + 40, u), y - 22 + 8 * sin(u * PI)))
		tela.add_child(f)
	for i in 8:
		var x := x0 + i * passo
		var cor := Campo.OURO_LETRA if i == esta else Campo.CLARO
		_foto_em(i, Vector2(x, y - (62 if i == esta else 46)), 62 if i == esta else 38, i == esta)
		_letra(str(i + 1), Vector2(x, y + 4), 17, cor)
		if nomes and i != esta:
			_letra(LUGARES[i][1], Vector2(x, y - 78), 14, cor, 600)
	if nomes or esta:
		_letra(LUGARES[esta][1] if not esta else "8 de 12 potes", Vector2(x0 + esta * passo, y - 106), 19, Campo.OURO_LETRA)


## C. O leque: o que está na mão fica grande no canto, e as outras famílias em volta dele.
func _painel_c(t: Vector2, esta: int, nomes: bool) -> void:
	var c := Vector2(t.x - 70, t.y - 66)
	_foto_em(esta, c, 96, true)
	_letra(str(esta + 1), c + Vector2(50, 40), 19, Campo.OURO_LETRA)
	var k := 0
	for i in 8:
		if i == esta:
			continue
		var a := deg_to_rad(187.0 + k * (84.0 / 6.0))
		var d := Vector2(cos(a), sin(a))
		_foto_em(i, c + d * 250, 40, false)
		_letra(str(i + 1), c + d * 214, 16, Campo.CLARO)
		if nomes:
			_letra(LUGARES[i][1], c + d * 250 + (Vector2(-28, 0) if k < 4 else Vector2(0, -32)), 16, Campo.CLARO, 600, 1 if k < 4 else 0)
		k += 1
	if nomes or esta:
		_letra(LUGARES[esta][1] if not esta else "8 de 12", c + Vector2(0, -62), 18, Campo.OURO_LETRA)
