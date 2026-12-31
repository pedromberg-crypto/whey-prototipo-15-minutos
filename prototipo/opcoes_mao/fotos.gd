extends Node
## Pente fino 1, item V2: fotos das opções de caixa, cesta e carrinho. Uso: fotos.tscn -- pasta=C:/onde parte=mesa|mao de=potes|ovos

const ONDE := {      # na mão: lugar em relação à câmera. Os de roda ficam no chão, na frente de quem empurra
	"potes_a1": Vector3(0, -0.55, -1.1), "potes_a2": Vector3(0, -0.8, -1.05), "potes_a3": Vector3(0, -0.98, -1.0), "potes_a4": Vector3(0, 0, -0.95),
	"potes_b1": Vector3(0.36, -0.82, -0.95), "potes_b2": Vector3(0, -0.6, -0.85), "potes_b3": Vector3(0, -0.95, -1.05), "potes_b4": Vector3(0, 0, -1.6),
	"potes_c1": Vector3(0.36, -0.78, -0.95), "potes_c2": Vector3(0, -0.78, -0.95), "potes_c3": Vector3(0, 0, -0.95), "potes_c4": Vector3(0, 0, -1.25),
	"ovos_a1": Vector3(0.3, -0.62, -0.85), "ovos_a2": Vector3(0, -0.58, -0.85), "ovos_a3": Vector3(0, -0.72, -0.9), "ovos_a4": Vector3(0, 0, -1.6),
	"ovos_b1": Vector3(0.22, -0.42, -0.7), "ovos_b2": Vector3(0.2, -0.6, -0.8), "ovos_b3": Vector3(0, -0.85, -0.9), "ovos_b4": Vector3(0, 0, -1.0),
	"ovos_c1": Vector3(0.2, -0.52, -0.75), "ovos_c2": Vector3(0.05, -0.62, -0.85), "ovos_c3": Vector3(0, -1.0, -0.9), "ovos_c4": Vector3(0, 0, -1.55),
	"leite_60": Vector3(0, 0, -1.6), "carrinho": Vector3(0, 0, -1.65)}

var lugares: Dictionary
var pasta := "user://"
var parte := "mesa"
var de := ""


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var q := a.split("=", true, 1)
		if q[0] in ["pasta", "parte", "de"]:
			set(q[0], q[1])
	lugares = JSON.parse_string(FileAccess.get_file_as_string("res://prototipo/opcoes_mao/lugares.json"))
	if parte == "mesa":
		await _mesa()
	else:
		await _na_mao()
	print("FOTOS prontas")
	get_tree().quit()


## O recipiente com "quantos" potes ou ovos, um em cada lugar.
func montar(pai: Node3D, id: String, quantos: int) -> Node3D:
	if id == "carrinho":
		return Formas.carrinho(pai)
	var n := Fazenda3D.por(pai, "opcoes/" + id)
	if not lugares.has(id):
		return n
	var l: Dictionary = lugares[id]
	for i in mini(quantos, l.lugares.size()):
		var p: Array = l.lugares[i]
		var x := Formas.pote(n, Vector3(p[0], p[1], p[2])) if id.begins_with("potes") else Fazenda3D.por(n, "opcoes/ovo_caipira" if i % 5 in [1, 3] else "opcoes/ovo_em_pe", Vector3(p[0], p[1], p[2]))
		x.scale = Vector3.ONE * float(l.escala)
		x.rotation_degrees = Vector3(l.giro[0], i * 53 + 20 if l.giro[2] else 0, l.giro[2])
	return n


func _mesa() -> void:
	var v := SubViewport.new()
	var c := Camera3D.new()
	Vitrine.palco(v, c)
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(v)
	var linhas := [["leite", ["carrinho", "leite_60"]]]
	for f: String in ["potes", "ovos"]:
		for m: String in ["a", "b", "c"]:
			linhas.append([f + "_" + m, range(1, 5).map(func(i: int) -> String: return "%s_%s%d" % [f, m, i])])
	for q: Array in linhas:
		v.size = Vector2i(1800, 760)
		var n := Node3D.new()
		v.add_child(n)
		var x := 0.0
		var lados := Vector3(0.62, 0.52, 1.0).normalized()
		var dir := Vector3(lados.z, 0, -lados.x).normalized()      # a fila anda para o lado da câmera
		var ant := 0.0
		for id: String in q[1]:
			var g := Node3D.new()
			n.add_child(g)
			montar(g, id, 99)
			await get_tree().process_frame
			var t := Vitrine.tamanho(g)
			var meia := 0.0
			for i in 8:
				meia = maxf(meia, absf((t.get_endpoint(i) - t.get_center()).dot(dir)))
			x += ant + meia + (0.14 if ant else 0.0)
			ant = meia
			g.position = dir * x - Vector3(t.get_center().x, 0, t.get_center().z)
		await _foto_justa(v, c, n, lados, "%s/fila_%s.png" % [pasta, q[0]], 0)
		n.free()
		v.size = Vector2i(384, 384)
		for id: String in q[1]:
			for cheio: bool in [true, false]:
				var m := Node3D.new()
				v.add_child(m)
				montar(m, id, 99 if cheio else 0)
				await _foto_justa(v, c, m, Vector3(1.0, 0.55, 0.7) if id == "carrinho" else Vector3(0.75, 0.62, 1.0), "%s/icone_%s_%s.png" % [pasta, id, "cheio" if cheio else "vazio"], 192)
				m.free()


func _foto_justa(v: SubViewport, c: Camera3D, n: Node3D, lado: Vector3, arq: String, quadrado: int) -> void:
	for i in 2:
		await get_tree().process_frame
	var t := Vitrine.tamanho(n)
	c.size = t.size.length() * (1.05 if quadrado else 0.55)
	c.look_at_from_position(t.get_center() + lado.normalized() * 30.0, t.get_center())
	for i in 2:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var f := v.get_texture().get_image()
	f = f.get_region(f.get_used_rect())
	if quadrado:
		var l := maxi(f.get_width(), f.get_height())
		var q := Image.create(l, l, false, f.get_format())
		q.blit_rect(f, Rect2i(Vector2i.ZERO, f.get_size()), Vector2i((l - f.get_width()) / 2, (l - f.get_height()) / 2))
		q.resize(quadrado, quadrado, Image.INTERPOLATE_LANCZOS)
		f = q
	f.save_png(arq)


func _na_mao() -> void:
	var j := Prototipo.new()
	j.set_meta("arquivo", "user://foto_%s.txt" % de)
	j.direto = true
	add_child(j)
	for i in 10:
		await get_tree().physics_frame
	j.partir_de("cento")
	j.telas.fechar()
	j.pegar("corda")      # solta a esteira que a partida deixa na mão
	j.jogador.set_physics_process(false)
	await get_tree().create_timer(3.0).timeout
	j.telas.visible = false
	j.parado = true
	j.set_process(false)
	j.e2.set_process(false)
	j._carrinho.visible = false
	j._seta.visible = false
	for x in j.camera.get_children():
		if x is Node3D:
			x.visible = false
	j.jogador.position = Vector3(Prototipo.VENDA.x - 4.0, 0.1, Prototipo.VENDA.z + 9.0)
	j.jogador.look_at(Prototipo.VENDA + Vector3(0, 0.1, 0))
	j.camera.rotation = Vector3(deg_to_rad(-4), 0, 0)
	j.camera.fov = 75
	var tela := CanvasLayer.new()
	add_child(tela)
	var ponto := ColorRect.new()
	ponto.color = Color.WHITE
	ponto.size = Vector2(8, 8)
	tela.add_child(ponto)
	ponto.position = get_viewport().get_visible_rect().size / 2.0 - Vector2(4, 4)
	for id: String in ONDE:
		if not id.begins_with(de) and not (de == "ovos" and id in ["leite_60", "carrinho"]):
			continue
		var chao: bool = ONDE[id].y == 0.0
		for cheio: bool in [true, false]:
			var g := Node3D.new()
			(j.jogador if chao else j.camera).add_child(g)
			g.position = ONDE[id]
			montar(g, id, 99 if cheio else 0)
			for i in 3:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("%s/mao_%s_%s.jpg" % [pasta, id, "cheio" if cheio else "vazio"], 0.92)
			g.free()
