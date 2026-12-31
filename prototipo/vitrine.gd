class_name Vitrine
extends TextureRect
## Um modelo do jogo girando sozinho, para a loja. Também monta as peças para as fotos de icones.tscn.

const MODELO := {"panela": "inicio/panela_pequena", "ordenhadeira": "inicio/ordenhadeira",
	"galinheiro": "inicio/galinheiro", "vaca2": "fabrica/ordenhadeira_2",
	"caminhonete": "inicio/caminhonete", "envasadora": "fabrica/envasadora_1"}
## As melhorias aparecem em uma placa esmaltada, e nunca como a máquina: é assim que se separa uma da outra.
## [placa, divisas acesas (0 = todas), modelos do jogo que vão em relevo]. Sem modelo, a figura já vem na placa.
const PLACA := {"mao": ["mao", 0], "motor": ["motor", 0], "cliente": ["cliente", 0], "turbo": ["turbo", 0], "irrigacao": ["irrigacao", 0],
	"caminhonete2": ["caminhonete2", 2], "caminhonete3": ["caminhonete3", 3], "banco": ["vazia_verde", 0, "inicio/banquinho"],
	"panelao": ["vazia_vinho", 1, "inicio/panela_grande"], "mexedor": ["vazia_vinho", 2, "inicio/mexedor"], "misturador2": ["vazia_vinho", 3, "inicio/panela_grande", "inicio/mexedor"],
	"galinheiro2": ["vazia_mostarda", 1, "fabrica/galinheiro_2"], "galinheiro3": ["vazia_mostarda", 2, "fabrica/galinheiro_3"], "galinheiro4": ["vazia_mostarda", 3, "fabrica/galinheiro_4"],
	"prensa2": ["vazia_mato", 0, "fabrica/prensa_2"], "doca2": ["vazia_azul", 0, "fabrica/conteiner"]}

var _vista := SubViewport.new()
var _gira := Node3D.new()
var _camera := Camera3D.new()
var _placa := false           # a placa só balança: atrás ela não tem nada
var _t := 0.0


func _init() -> void:
	expand_mode = EXPAND_IGNORE_SIZE
	stretch_mode = STRETCH_KEEP_ASPECT_CENTERED
	mouse_filter = MOUSE_FILTER_IGNORE
	_vista.size = Vector2i(1100, 820)
	palco(_vista, _camera)
	_vista.add_child(_gira)
	add_child(_vista)
	texture = _vista.get_texture()


## Luz e câmera iguais para a loja e para os ícones.
static func palco(v: SubViewport, c: Camera3D) -> void:
	v.transparent_bg = true
	v.own_world_3d = true
	v.msaa_3d = Viewport.MSAA_4X
	v.render_target_update_mode = SubViewport.UPDATE_WHEN_PARENT_VISIBLE
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-48, -38, 0)
	sol.light_energy = 1.25
	v.add_child(sol)
	var a := WorldEnvironment.new()
	a.environment = Environment.new()
	a.environment.background_mode = Environment.BG_COLOR
	a.environment.background_color = Color(0, 0, 0, 0)
	a.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	a.environment.ambient_light_color = Color("dfe9f2")
	a.environment.ambient_light_energy = 0.75
	v.add_child(a)
	c.projection = Camera3D.PROJECTION_ORTHOGONAL
	v.add_child(c)
	c.current = true


func mostrar(id: String) -> void:
	for f in _gira.get_children():
		_gira.remove_child(f)
		f.queue_free()
	var n := Node3D.new()
	_gira.add_child(n)
	montar(n, id)
	var t := tamanho(n)
	n.position = -t.get_center()
	_placa = PLACA.has(id)
	_t = 0.0
	_gira.rotation.y = 0.0
	var largo := Vector2(t.size.x, t.size.z).length()
	_camera.size = maxf(t.size.y * 0.94 + largo * 0.34, largo * 0.76) * 1.06
	_camera.look_at_from_position(Vector3(0.75, 0.45, 1.0).normalized() * 30.0, Vector3.ZERO)
	create_tween().tween_property(_gira, "scale", Vector3.ONE, 0.28).from(Vector3.ONE * 0.86).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _process(dt: float) -> void:
	_t += dt
	_gira.rotation.y = 0.6 + sin(_t * 0.9) * 0.42 if _placa else _t * 0.45


static func tamanho(n: Node3D) -> AABB:
	var t := AABB()
	var primeiro := true
	for m: VisualInstance3D in n.find_children("*", "VisualInstance3D", true, false):
		if m.is_visible_in_tree():
			var a := n.global_transform.affine_inverse() * m.global_transform * m.get_aabb()
			t = a if primeiro else t.merge(a)
			primeiro = false
	return t


## Ferramentas e compras, com os modelos do jogo.
static func montar(n: Node3D, id: String) -> void:
	if PLACA.has(id):
		_montar_placa(n, PLACA[id])
		return
	match id:
		"balde", "balde_vazio":
			Formas.encher(Formas.balde(n), 0.75 if id == "balde" else 0.0)
		"carrinho", "carrinho2":
			Formas.carrinho(n)
		"martelo":
			Fazenda3D.por(n, "inicio/martelo_so").rotation_degrees = Vector3(0, 90, -38)
		"corda":
			Formas.laco(n)
		"caixa", "caixa2", "caixa_vazia":
			Formas.caixote(n)
			for k in 0 if id == "caixa_vazia" else 6:
				var p := Formas.pote(n, Vector3(-0.14 + (k % 3) * 0.14, 0.12, -0.075 + (k / 3) * 0.15))
				p.scale = Vector3.ONE * 0.4
		"cesta", "cesta2", "cesta_vazia":
			for o in Fazenda3D.por(n, "inicio/cesta").find_children("ovo_*", "", true, false):
				o.visible = id != "cesta_vazia"
		"cano", "esteira":
			var y: float = Linha3D.ALTO[id]
			n.add_child(Linha3D.criar(id, [Vector3(0, y, 0.75), Vector3(0, y, -0.75)] as Array[Vector3], [true, true], 1.0, true))
		"curral", "curral2":
			Fazenda3D.por(n, Linhas.MODELOS[id])
			Malhas.vaca(Formas.grupo(n, Vector3(-0.65, 0.05, 0.15)), "holandesa")
		"lavoura", "lavoura2":
			Fazenda3D.por(n, Linhas.MODELOS[id])
			Fazenda3D.por(n, "fabrica/plantas_milho")
		_:
			var m := Fazenda3D.por(n, Linhas.MODELOS.get(id, MODELO.get(id, "")))
			if id.begins_with("galinheiro") or id == "granja":
				Fazenda3D.por(n, "inicio/cercado")
			if m.has_node("leite"):
				m.get_node("leite").visible = true


## A placa, as divisas do nível e, em relevo, o modelo que o jogo já tem.
static func _montar_placa(n: Node3D, q: Array) -> void:
	var p := Fazenda3D.por(n, "melhorias/" + q[0])
	for i in 3:
		if q[1] and i >= q[1]:
			var m := StandardMaterial3D.new()
			m.albedo_color = Color("d9cdb2")
			(p.get_node("divisa_%d" % i) as MeshInstance3D).material_override = m
	if q.size() < 3:
		return
	var chato := Node3D.new()      # achata depois de girar
	n.add_child(chato)
	var g := Node3D.new()
	chato.add_child(g)
	for k in range(2, q.size()):
		Fazenda3D.por(g, q[k])
	if q[2] == "fabrica/conteiner":      # dois, um em cima do outro
		Fazenda3D.por(g, q[2], Vector3(0, 2.62, 0))
	g.basis = Basis(Vector3.RIGHT, 0.34) * Basis(Vector3.UP, -0.62)      # gira e depois tomba para a frente: as quinas ficam em pé
	var t := AABB()
	var primeiro := true
	for m: MeshInstance3D in g.find_children("*", "MeshInstance3D", true, false):
		var x := Transform3D.IDENTITY
		var no: Node = m
		while no != chato:
			x = (no as Node3D).transform * x
			no = no.get_parent()
		var a := x * m.get_aabb()
		t = a if primeiro else t.merge(a)
		primeiro = false
	var e := minf(1.14 / t.size.x, 1.04 / t.size.y)
	var fundo := 0.34 / t.size.z
	chato.scale = Vector3(e, e, fundo)
	chato.position = Vector3(0, 1.0, 0.07) - Vector3(t.get_center().x * e, t.get_center().y * e, t.position.z * fundo)
