extends Node
## Tira as fotos dos modelos que a tela usa. Rodar icones.tscn depois de mudar um modelo e importar de novo. Só algumas: -- so=mao,motor

const LADO := 384


func _ready() -> void:
	var v := SubViewport.new()
	var c := Camera3D.new()
	v.size = Vector2i(LADO, LADO)
	Vitrine.palco(v, c)
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(v)
	var so := PackedStringArray()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("so="):
			so = a.trim_prefix("so=").split(",")
	for id: String in ["balde", "balde_vazio", "carrinho", "corda", "cano", "esteira", "martelo"] + Prototipo.COMPRAS.map(func(x: Dictionary) -> String: return x.id):
		if so and id not in so:
			continue
		var n := Node3D.new()
		v.add_child(n)
		Vitrine.montar(n, id)
		for i in 2:
			await get_tree().process_frame
		var t := Vitrine.tamanho(n)
		c.size = t.size.length() * 1.05
		c.look_at_from_position(t.get_center() + (Vector3(0.34, 0.12, 1.0) if Vitrine.PLACA.has(id) else Vector3(1.0, 0.55, 0.7) if id.begins_with("carrinho") else Vector3(0.75, 0.62, 1.0)).normalized() * 30.0, t.get_center())
		for i in 3:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var f := v.get_texture().get_image()
		f = f.get_region(f.get_used_rect())
		var l := maxi(f.get_width(), f.get_height())
		var q := Image.create(l, l, false, f.get_format())
		q.blit_rect(f, Rect2i(Vector2i.ZERO, f.get_size()), Vector2i((l - f.get_width()) / 2, (l - f.get_height()) / 2))
		q.resize(192, 192, Image.INTERPOLATE_LANCZOS)
		q.save_png("res://prototipo/icones/%s.png" % id)
		n.queue_free()
		await get_tree().process_frame
	if so.is_empty() or "loja" in so:
		await _loja(v, c)
	print("ICONES prontos")
	get_tree().quit()


## As fotos da loja: cada modelo sozinho, recortado, para apoiar na tábua.
func _loja(v: SubViewport, c: Camera3D) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://prototipo/icones/loja"))
	var lugares: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://modelos/fazenda/inicio/lugares_mao.json"))
	for id: String in LojaProto.modelos():
		var n := Node3D.new()
		v.add_child(n)
		if id in ["panela", "panelao", "mexedor"]:
			Fazenda3D.por(n, "inicio/panela_pequena" if id == "panela" else "inicio/panela_grande")
			if id == "mexedor":
				Fazenda3D.por(n, "inicio/mexedor")
		elif "/" not in id:
			Vitrine.montar(n, id)
		else:
			var m := Fazenda3D.por(n, id)
			var l: Dictionary = lugares.get(id.trim_prefix("inicio/"), {})
			for k in l.get("lugares", []).size():
				var p := Vector3(l.lugares[k][0], l.lugares[k][1], l.lugares[k][2])
				var x := Formas.pote(m, p) if "potes" in id else Fazenda3D.por(m, "inicio/ovo_caipira" if k % 5 in [1, 3] else "inicio/ovo_em_pe", p)
				x.scale = Vector3.ONE * float(l.escala)
			if m.has_node("leite"):
				m.get_node("leite").visible = true
			if "lavoura" in id:
				Fazenda3D.por(n, "fabrica/plantas_milho")
			if "curral" in id:
				Malhas.vaca(Formas.grupo(n, Vector3(-0.65, 0.05, 0.15)), "holandesa")
		for i in 2:
			await get_tree().process_frame
		var t := Vitrine.tamanho(n)
		c.size = t.size.length() * 1.05
		c.look_at_from_position(t.get_center() + (Vector3(1.0, 0.55, 0.7) if id == "carrinho" else Vector3(0.75, 0.5, 1.0)).normalized() * 30.0, t.get_center())
		for i in 3:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var f := v.get_texture().get_image()
		f = f.get_region(f.get_used_rect())
		var e := minf(1.0, 320.0 / maxi(f.get_width(), f.get_height()))
		f.resize(maxi(1, int(f.get_width() * e)), maxi(1, int(f.get_height() * e)), Image.INTERPOLATE_LANCZOS)
		f.save_png("res://prototipo/icones/%s.png" % LojaProto.arquivo(id))
		n.queue_free()
		await get_tree().process_frame
