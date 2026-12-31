extends Node
## Pente fino 1, item V3: fotos dos três estilos de melhoria. Uso: fotos.tscn -- pasta=C:/onde

const GESSO := Color("aeb8b2")
const LADO := {"a": Vector3(0.3, 0.22, 1.0), "b": Vector3(0.34, 0.12, 1.0), "c": Vector3(0.5, 0.4, 1.0)}


## O que é gesso fica claro e sem cor: só a parte nova chama o olho.
static func gesso(n: Node) -> void:
	var m := StandardMaterial3D.new()
	m.albedo_color = GESSO
	m.roughness = 1.0
	for x: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false) + ([n] if n is MeshInstance3D else []):
		x.material_override = m


static func montar(pai: Node3D, id: String) -> void:
	var n := Fazenda3D.por(pai, "opcoes/mel_" + id)
	if n.has_node("gesso"):
		gesso(n.get_node("gesso"))
	match id:
		"c_motor":
			var k := Fazenda3D.por(pai, "inicio/caminhonete")
			k.rotation_degrees.y = 180 - 22
			gesso(k)
			n.scale = Vector3.ONE * 2.1
			n.rotation_degrees.y = -22
			n.position = Vector3(-0.62, 0.95, 1.5)
		"c_cliente":
			var k := Fazenda3D.por(pai, "inicio/caminhonete")
			k.rotation_degrees.y = 104
			k.position = Vector3(0, 0, 0.6)
			gesso(k)
			n.scale = Vector3.ONE * 2.5
			n.position = Vector3(0.75, 0.95, -1.1)


func _ready() -> void:
	var pasta := "user://"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("pasta="):
			pasta = a.substr(6)
	var v := SubViewport.new()
	var c := Camera3D.new()
	v.size = Vector2i(1200, 1200)
	Vitrine.palco(v, c)
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(v)
	for e: String in ["a", "b", "c"]:
		for q: String in ["mao", "motor", "cliente"]:
			var n := Node3D.new()
			v.add_child(n)
			montar(n, e + "_" + q)
			for i in 2:
				await get_tree().process_frame
			var t := Vitrine.tamanho(n)
			c.size = t.size.length() * 1.05
			c.look_at_from_position(t.get_center() + LADO[e].normalized() * 30.0, t.get_center())
			for i in 2:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var f := v.get_texture().get_image()
			f = f.get_region(f.get_used_rect())
			var l := maxi(f.get_width(), f.get_height())
			var k := Image.create(l, l, false, f.get_format())
			k.blit_rect(f, Rect2i(Vector2i.ZERO, f.get_size()), Vector2i((l - f.get_width()) / 2, (l - f.get_height()) / 2))
			k.save_png("%s/%s_%s.png" % [pasta, e, q])
			k.resize(192, 192, Image.INTERPOLATE_LANCZOS)
			k.save_png("%s/icone_%s_%s.png" % [pasta, e, q])
			n.free()
	print("FOTOS prontas")
	get_tree().quit()
