extends Node
## Tira a foto da venda que fica atrás dos modelos de loja.
func _ready() -> void:
	var j := Prototipo.new()
	j.set_meta("arquivo", "user://foto.txt")
	j.direto = true
	add_child(j)
	for i in 20:
		await get_tree().physics_frame
	j.partir_de("cento")
	j.telas.fechar()
	j.jogador.position = Prototipo.VENDA + Vector3(0.6, 0.1, 3.6)
	var c := Camera3D.new()
	add_child(c)
	c.fov = 62
	c.global_position = Prototipo.VENDA + Vector3(0.7, 1.65, 3.9)
	c.look_at(Prototipo.VENDA + Vector3(0.0, 1.55, 0))
	c.current = true
	j.telas.visible = false
	await get_tree().create_timer(1.5).timeout
	c.current = true
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("res://prototipo/opcoes_loja/venda.jpg", 0.9)
	get_tree().quit()
