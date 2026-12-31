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
	for id: String in ["balde", "balde_vazio", "caixa", "caixa_vazia", "carrinho", "corda", "cesta", "cesta_vazia", "cano", "esteira", "martelo"] + Prototipo.COMPRAS.map(func(x: Dictionary) -> String: return x.id):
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
	print("ICONES prontos")
	get_tree().quit()
