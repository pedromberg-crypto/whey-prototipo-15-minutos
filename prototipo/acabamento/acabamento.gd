extends Node3D
## Teste de acabamento (Q5 da quarta rodada): o mesmo pedaço da fazenda como é hoje e em 3 modelos. Não faz parte do jogo.
## Abrir: ACABAMENTO.bat. Tab troca o modelo, H troca a hora. Medir: MEDIR_ACABAMENTO.bat.
## Uso do programador: -- exporta (peças de hoje, para o Blender) | fotos=C:/onde | medir

const VIRA := {"inicio/caminhonete": -90, "inicio/cozinha": 28, "inicio/venda": 15}      # para onde cada peça olha na foto
const O := Vector3(24, 0, -43.6)
const NOMES := ["Hoje", "A. Limpo", "B. Artesanal", "C. Vivo"]
const HORAS := [["dia", 10.0], ["fim da tarde", 17.35], ["noite", 21.0]]
const VISTAS := {"geral": [Vector3(4.9, 2.15, 6.3), Vector3(-0.1, 1.25, -0.6), 52.0], "maquina": [Vector3(3.1, 2.0, 2.5), Vector3(0.35, 1.35, 0.1), 42.0],
	"piso": [Vector3(3.0, 1.5, 3.2), Vector3(0.9, 0.1, 0.8), 45.0], "cerca": [Vector3(3.4, 1.5, -3.4), Vector3(1.2, 0.75, -6.7), 45.0]}
const LETRA := ["", "a", "b", "b"]

var modo := 0
var hora := 0
var paisagem := Paisagem.new()
var ceu := CeuMelhorado.new()
var camera := Camera3D.new()
var _corpo := CharacterBody3D.new()
var _conjuntos: Array[Node3D] = []
var _extras := Node3D.new()      # só do C
var _linhas: Array[Linha3D] = []
var _rodas: Array[Node3D] = []
var _treme: Node3D
var _ponteiro: Node3D
var _luz := OmniLight3D.new()
var _luzes_cerca: Array[OmniLight3D] = []
var _t := 0.0
var _placa := Label.new()
var _cerca := []                 # [MultiMeshInstance3D, malha de hoje, malha A, malha B]
var _mats: Array[ShaderMaterial] = []
var _base := {}
var _so_lote := false
var _meia := 1.05      # metade do lado do item que vai ser fotografado
var _o := O
var _da_cena: Array = []      # o chão aberto das cenas de linhas
var _vapor: CPUParticles3D


func _ready() -> void:
	var args := {}
	for a in OS.get_cmdline_user_args():
		args[a.get_slice("=", 0)] = a.get_slice("=", 1)
	Rede.relogio = func() -> float: return HORAS[hora][1] * 60.0
	Partida.jogando = false
	_so_lote = args.has("lote") or args.has("cenas")
	if args.has("meia"):      # item grande fica mais para a frente, longe da casa
		_meia = float(args.meia)
		_o = O + Vector3(1.0, 0, 0.7) * maxf(0.0, _meia - 1.05)
	paisagem.ocupado = func() -> Array: return []
	paisagem.construido = func() -> Array: return _no_chao()
	paisagem.quem = func() -> Node3D: return _corpo
	add_child(ceu)
	add_child(paisagem)
	add_child(_corpo)
	var c := CollisionShape3D.new()
	c.shape = CapsuleShape3D.new()
	c.shape.radius = 0.35
	c.shape.height = 1.7
	c.position.y = 0.85
	_corpo.add_child(c)
	_corpo.add_child(camera)
	camera.position.y = 1.62
	camera.far = 3200.0
	camera.current = true
	var piso := StaticBody3D.new()
	Malhas.colisao(piso, Vector3(400, 2, 400), Vector3(0, -1, 0))
	add_child(piso)
	Formas.parede(self, Vector3(2, 3, 2), O + Vector3(0, 1.5, 0))
	Formas.parede(self, Vector3(100, 3, 0.3), Vector3(0, 1.5, -50.3))
	var hoje := _montar_hoje()
	_conjuntos.append(hoje)
	add_child(hoje)
	if args.has("exporta"):
		await _exportar(hoje)
		get_tree().quit()
		return
	for l: String in ["a", "b"]:
		_conjuntos.append(_montar_novo(l))
		add_child(_conjuntos[-1])
	_montar_extras()
	_trocar_cerca()
	var tela := CanvasLayer.new()
	add_child(tela)
	tela.add_child(_placa)
	_placa.add_theme_font_size_override("font_size", 26)
	_placa.add_theme_constant_override("outline_size", 10)
	_placa.add_theme_color_override("font_outline_color", Color("0b2422"))
	_placa.position = Vector2(24, 18)
	ver(0, 0)
	if args.has("lote"):
		_placa.visible = false
		await _fotos_lote(args.lote, args.fotos, args)
		get_tree().quit()
	elif args.has("cenas"):
		_placa.visible = false
		await _fotos_linhas(args.cenas, args.fotos, args)
		get_tree().quit()
	elif args.has("fotos"):
		_placa.visible = false
		await _fotos(args.fotos, args.get("quais", "0123"))
		get_tree().quit()
	elif args.has("medir"):
		await _medir()
		get_tree().quit()
	else:
		_corpo.position = O + Vector3(3.6, 0.1, 5.4)
		_corpo.rotation.y = atan2(3.6, 5.4)
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## As construções no chão, como o gramado pede: a máquina, o cano e a esteira.
func _no_chao() -> Array:
	var l := [Paisagem.no_gramado(Rect2(O.x - 1.0, O.z - 1.0, 2.0, 2.0))]
	if _da_cena:
		return _da_cena.map(func(r: Rect2) -> Array: return Paisagem.no_gramado(Rect2(r.position + Vector2(_o.x, _o.z), r.size)))
	if _so_lote:
		return [Paisagem.no_gramado(Rect2(_o.x - _meia, _o.z - _meia, _meia * 2.0, _meia * 2.0))]
	for p: Array in [[Vector3(0.5, 0, 0.97), Vector3(0.5, 0, 3.4), 0.9], [Vector3(0.5, 0, 3.4), Vector3(-9, 0, 3.4), 0.9], [Vector3(-0.5, 0, -0.97), Vector3(-0.5, 0, -2.9), 0.4], [Vector3(-0.5, 0, -2.9), Vector3(9, 0, -2.9), 0.4]]:
		var a: Vector3 = O + p[0]
		var b: Vector3 = O + p[1]
		l.append(Paisagem.no_gramado(Rect2(minf(a.x, b.x) - p[2] / 2.0, minf(a.z, b.z) - p[2] / 2.0, absf(a.x - b.x) + p[2], absf(a.z - b.z) + p[2])))
	return l


# ------------------------------------------------------------------ montar

func _caminhos() -> Array:
	return [["esteira", [Vector3(-9, 0.6, 3.4), Vector3(0.5, 0.6, 3.4), Vector3(0.5, 0.6, 0.97)] as Array[Vector3]],
		["cano", [Vector3(-0.5, 0.35, -0.97), Vector3(-0.5, 0.35, -2.9), Vector3(9, 0.35, -2.9)] as Array[Vector3]]]


func _montar_hoje() -> Node3D:
	var n := Node3D.new()
	n.position = O
	var m := Fazenda3D.por(n, "fabrica/misturador_3")
	m.name = "maquina"
	_rodas.append(m.get_node("roda"))
	for b: Array in [["boca_esteira_entrada", Vector3(0.5, 0, 0.97), 0.0], ["boca_cano_saida", Vector3(-0.5, 0, -0.97), PI]]:
		var x := Fazenda3D.por(n, "linhas/" + b[0], b[1])
		x.name = b[0]
		x.rotation.y = b[2]
		for fora: String in ["brilho", "tampa"]:
			if x.has_node(fora):
				x.get_node(fora).free()
	for p: Array in _caminhos():
		var l := Linha3D.criar(p[0], p[1], [p[0] == "cano", p[0] == "esteira"], 1.0, true)
		l.name = "linha_" + p[0]
		if p[0] == "cano":
			l.pintar(Linhas.WHEY[0], Linhas.WHEY[1])
		n.add_child(l)
		_linhas.append(l)
	return n


## As partes que não mudam (a correia e o leite que andam) vêm da linha de hoje. O resto é o modelo que passou pelo acabamento.
func _montar_novo(l: String) -> Node3D:
	var n := Node3D.new()
	n.position = O
	var mat := _material(l)
	for q: String in ["maquina", "linhas"]:
		var m: Node3D = (load("res://modelos/fazenda/acabamento/%s_%s.glb" % [q, l]) as PackedScene).instantiate()
		m.name = q
		n.add_child(m)
		for x: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
			if "lampada" in x.name:
				x.material_override = Malhas.material(Color("59c26a"), 0.6)
			else:
				x.material_override = mat
			if "roda" in x.name:
				_rodas.append(x)
	for p: Array in _caminhos():
		var k := Linha3D.criar(p[0], p[1], [p[0] == "cano", p[0] == "esteira"], 1.0, true)
		if p[0] == "cano":
			k.pintar(Linhas.WHEY[0], Linhas.WHEY[1])
		n.add_child(k)
		_linhas.append(k)
		for x: MeshInstance3D in k.find_children("*", "MeshInstance3D", true, false):
			var anda := ArrayMesh.new()
			for i in x.mesh.get_surface_count():
				if x.mesh.surface_get_material(i) is ShaderMaterial:
					anda.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, x.mesh.surface_get_arrays(i))
					anda.surface_set_material(anda.get_surface_count() - 1, x.mesh.surface_get_material(i))
			x.mesh = anda
	return n


func _material(l: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://prototipo/acabamento/acabamento.gdshader")
	m.set_shader_parameter("detalhe", load("res://modelos/fazenda/acabamento/detalhe.png"))
	m.set_shader_parameter("nivel", 0.0 if l == "a" else 1.0)
	_mats.append(m)
	return m


## Troca a malha da cerca inteira, mourão por mourão no mesmo lugar.
func _trocar_cerca() -> void:
	var qual := {}
	for v: String in ["cerca_1", "cerca_1_luz", "cerca_1_conserto"]:
		var malhas := []
		for l: String in ["a", "b"]:
			var cena: Node = (load("res://modelos/fazenda/acabamento/%s_%s.glb" % [v, l]) as PackedScene).instantiate()
			malhas.append((cena.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh)
			cena.free()
		qual[Fazenda3D.malha("lugar/" + v)] = malhas
	for n in paisagem._da_cerca.get_children():
		if n is MultiMeshInstance3D and qual.has(n.multimesh.mesh):
			_cerca.append([n, n.multimesh.mesh] + qual[n.multimesh.mesh])


func _montar_extras() -> void:
	add_child(_extras)
	_extras.position = O
	var m: Node3D = (load("res://modelos/fazenda/acabamento/extras_c.glb") as PackedScene).instantiate()
	_extras.add_child(m)
	var folha := ShaderMaterial.new()
	folha.shader = load("res://prototipo/acabamento/folha.gdshader")
	for x: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		var cor := StandardMaterial3D.new()
		cor.vertex_color_use_as_albedo = true
		cor.roughness = 0.7
		x.material_override = cor
		if "ponteiro" in x.name:
			_ponteiro = x
		if "trepadeira" in x.name:
			x.material_override = folha
			for i in 5:      # no vão da cerca atrás da máquina e em alguns dos lados
				var y := x.duplicate() as MeshInstance3D
				y.position = Vector3([-7.75, -5.25, -0.25, 4.75, 9.75][i] - 0.0, 0, -6.7)
				y.scale.x = -1.0 if i % 2 else 1.0
				_extras.add_child(y)
			x.queue_free()
	# vapor da panela
	var v := CPUParticles3D.new()
	_vapor = v
	v.amount = 26
	v.lifetime = 2.6
	v.position = Vector3(0.18, 2.5, -0.12)
	v.direction = Vector3(0.3, 1, 0)
	v.spread = 14.0
	v.gravity = Vector3(0.15, 0.25, 0)
	v.initial_velocity_min = 0.25
	v.initial_velocity_max = 0.45
	v.scale_amount_curve = _curva([0.25, 0.8, 1.4])
	v.mesh = _nevoa(0.62, Color(1, 1, 1, 0.34))
	v.color_ramp = _some()
	v.preprocess = 3.0
	_extras.add_child(v)
	# poeira baixa em volta
	var p := CPUParticles3D.new()
	p.amount = 14
	p.lifetime = 5.0
	p.position = Vector3(0.6, 0.12, 1.6)
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(2.4, 0.05, 1.6)
	p.direction = Vector3(1, 0.15, 0)
	p.gravity = Vector3.ZERO
	p.initial_velocity_min = 0.12
	p.initial_velocity_max = 0.3
	p.scale_amount_curve = _curva([0.6, 1.0, 1.5])
	p.mesh = _nevoa(0.7, Color(0.86, 0.70, 0.50, 0.13))
	p.color_ramp = _some()
	p.preprocess = 5.0
	_extras.add_child(p)
	_luz.position = Vector3(0.9, 2.72, -0.69)
	_luz.light_color = Color("ffd08a")
	_luz.omni_range = 5.5
	_extras.add_child(_luz)
	for x: Transform3D in _lampioes():
		var o := OmniLight3D.new()
		o.position = x * Vector3(-1.25, 2.05, 0.42) - O
		o.light_color = Color("ffc070")
		o.omni_range = 6.0
		_extras.add_child(o)
		_luzes_cerca.append(o)


## Os lampiões da cerca mais perto da cena.
func _lampioes() -> Array[Transform3D]:
	var l: Array[Transform3D] = []
	var mm: MultiMesh = paisagem._lampadas.multimesh
	for i in mm.instance_count:
		var t := mm.get_instance_transform(i)
		if t.origin.distance_to(O) < 12.0:
			l.append(t)
	return l


func _nevoa(t: float, cor: Color) -> QuadMesh:
	var g := GradientTexture2D.new()
	g.width = 64
	g.height = 64
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.5)
	g.fill_to = Vector2(1.0, 0.5)
	g.gradient = Gradient.new()
	g.gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.45), Color(1, 1, 1, 0)])
	g.gradient.offsets = PackedFloat32Array([0.0, 0.45, 0.95])
	var m := StandardMaterial3D.new()
	m.albedo_texture = g
	m.albedo_color = cor
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	var q := QuadMesh.new()
	q.size = Vector2(t, t)
	q.material = m
	return q


func _some() -> Gradient:
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(1, 1, 1, 0), Color.WHITE, Color(1, 1, 1, 0)])
	g.offsets = PackedFloat32Array([0.0, 0.25, 1.0])
	return g


func _curva(l: Array) -> Curve:
	var c := Curve.new()
	c.max_value = 2.0
	for i in l.size():
		c.add_point(Vector2(float(i) / (l.size() - 1), l[i]))
	return c


# ------------------------------------------------------------------ trocar

func ver(m: int, h: int) -> void:
	modo = m
	hora = h
	for x: MeshInstance3D in _conjuntos[2].find_children("*lampada*", "MeshInstance3D", true, false):
		x.material_override = Malhas.material(Color("ffd894"), [1.4, 2.4, 3.2][h]) if m == 3 else Malhas.material(Color("59c26a"), 0.6)
	for i in _conjuntos.size():
		_conjuntos[i].visible = i == mini(m, 2)
		_conjuntos[i].process_mode = Node.PROCESS_MODE_INHERIT if _conjuntos[i].visible else Node.PROCESS_MODE_DISABLED
	_extras.visible = m == 3
	for c: Array in _cerca:
		c[0].multimesh.mesh = c[1 + mini(m, 2)]
		c[0].material_override = null if m == 0 else _mats[mini(m, 2) - 1]
	for k: String in paisagem.gramado._materiais:
		var s: ShaderMaterial = paisagem.gramado._materiais[k]
		var qual := "chao" if k.begins_with("chao") else "planta"
		s.shader = load("res://scripts/%s.gdshader" % qual if m == 0 else "res://prototipo/acabamento/%s.gdshader" % qual)
		s.set_shader_parameter("nivel", float(m - 1))
		s.set_shader_parameter("detalhe", load("res://modelos/fazenda/acabamento/detalhe.png"))
	ceu.atualizar(HORAS[h][1])
	_iluminar(m, h)
	_placa.text = "%s, %s\nTab: outro modelo    1 a 4: direto    H: outra hora    WASD: andar    Esc: sair" % [NOMES[m], HORAS[h][0]]


## A luz de cada modelo, por cima do céu do jogo.
func _iluminar(m: int, h: int) -> void:
	var a := ceu._amb
	var noite := h == 2
	a.glow_enabled = m == 3
	a.fog_density = 0.0007
	a.fog_sky_affect = 0.0
	ceu._sol.shadow_blur = 1.0
	a.adjustment_enabled = false
	_luz.light_energy = 0.0
	if m == 0:
		return
	ceu._sol.light_energy *= [0.0, 1.3, 1.45, 1.5][m]
	ceu._sol.shadow_blur = 1.6
	a.ambient_light_energy *= [0.0, 1.08, 1.02, 1.05][m]
	a.ambient_light_color = a.ambient_light_color.lerp(Color("a9c4ea"), 0.45)
	if m == 3:
		if h == 0:
			ceu._sol.light_color = ceu._sol.light_color.lerp(Color("ffd382"), 0.75)
		a.fog_density = 0.0030
		a.glow_intensity = 0.55
		a.glow_bloom = 0.04
		a.glow_hdr_threshold = 0.95
		_luz.light_energy = [0.0, 1.6, 3.4][h]
		for o in _luzes_cerca:
			o.light_energy = [0.0, 1.6, 3.2][h]
			o.visible = h > 0
	if noite:
		ceu._lua_luz.light_energy *= 1.25


func _process(dt: float) -> void:
	_t += dt
	for l in _linhas:
		if l.is_visible_in_tree():
			l.andar(dt * 0.9)
	for r in _rodas:
		if r.is_visible_in_tree():
			r.rotate_object_local(Vector3.RIGHT, dt * 1.6)
	if modo == 3:
		_conjuntos[2].get_node("maquina").position = Vector3(sin(_t * 71.0), sin(_t * 93.0) * 0.6, sin(_t * 83.0)) * 0.0022
		if _ponteiro:
			_ponteiro.rotation.x = 0.5 + sin(_t * 1.3) * 0.35 + sin(_t * 9.0) * 0.05
	elif _conjuntos.size() > 2:
		_conjuntos[2].get_node("maquina").position = Vector3.ZERO


func _physics_process(dt: float) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	var d := Vector3(int(Input.is_physical_key_pressed(KEY_D)) - int(Input.is_physical_key_pressed(KEY_A)), 0, int(Input.is_physical_key_pressed(KEY_S)) - int(Input.is_physical_key_pressed(KEY_W)))
	var v := _corpo.global_basis * d.normalized() * (6.5 if Input.is_physical_key_pressed(KEY_SHIFT) else 3.6)
	_corpo.velocity = Vector3(v.x, _corpo.velocity.y - 12.0 * dt, v.z)
	_corpo.move_and_slide()


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_corpo.rotate_y(-e.relative.x * 0.0025)
		camera.rotation.x = clampf(camera.rotation.x - e.relative.y * 0.0025, -1.4, 1.4)
	elif e is InputEventMouseButton and e.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_TAB: ver((modo + 1) % 4, hora)
			KEY_H: ver(modo, (hora + 1) % 3)
			KEY_1, KEY_2, KEY_3, KEY_4: ver(e.physical_keycode - KEY_1, hora)
			KEY_ESCAPE: get_tree().quit()


# ------------------------------------------------------------------ fotos, medida e exportação

func _olha(v: String) -> void:
	camera.fov = VISTAS[v][2]
	camera.look_at_from_position(O + VISTAS[v][0], O + VISTAS[v][1])


func _fotos(pasta: String, quais: String) -> void:
	get_window().size = Vector2i(1600, 900)
	for i in 40:      # o gramado confere o chão de tempos em tempos
		await get_tree().process_frame
	for m in 4:
		if str(m) not in quais:
			continue
		for h in 3:
			for v: String in VISTAS:
				if v != "geral" and h > 0:
					continue
				ver(m, h)
				_olha(v)
				for i in 30:
					await get_tree().process_frame
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png("%s/q5_%s_%d_%d.png" % [pasta, v, m, h])
	print("FOTOS prontas")


## Cada máquina sozinha no mesmo lugar: como é hoje, e com o acabamento novo de dia e à noite. lote=fabrica/prensa_1,fabrica/prensa_2
func _fotos_lote(lista: String, pasta: String, args: Dictionary) -> void:
	var gira := deg_to_rad(float(args.get("gira", "0")))      # vira a frente do item para a câmera
	var alto := float(args.get("alto", "3.44"))
	var longe_ := 0.0
	var modos: Array = [0] if args.has("so_hoje") else [0, 3]
	get_window().size = Vector2i(1000, 1000)
	for c in _conjuntos:
		c.visible = false
	for i in 40:
		await get_tree().process_frame
	var vapor := {}
	for f in DirAccess.get_files_at("res://modelos/fazenda/acabamento"):
		if f.begins_with("vapor_"):
			vapor.merge(JSON.parse_string(FileAccess.get_file_as_string("res://modelos/fazenda/acabamento/" + f)))
	var acesas := {}
	for f in DirAccess.get_files_at("res://modelos/fazenda/acabamento"):
		if f.begins_with("luz_"):
			acesas.merge(JSON.parse_string(FileAccess.get_file_as_string("res://modelos/fazenda/acabamento/" + f)))
	var planta := "milho"
	if args.has("planta"):
		planta = args.planta
	for id: String in lista.split(","):
		for m: int in modos:
			var n: Node3D
			if m == 0:
				n = Fazenda3D.por(self, id, _o)
			else:
				n = (load("res://modelos/fazenda/acabamento/%s.glb" % id) as PackedScene).instantiate()
				add_child(n)
				n.position = _o
				for x: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
					x.material_override = _mats[1]
					if x.name.begins_with("luminaria"):      # a sombra dela caía em cima do letreiro
						x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			n.rotation.y = gira
			if args.has("cabe"):      # a câmera se ajeita sozinha ao tamanho da peça
				n.rotation.y = deg_to_rad(float(VIRA.get(id, rad_to_deg(gira))))
				var t := Vitrine.tamanho(n)
				alto = t.size.y
				longe_ = t.size.length() * 0.5 / float(args.cabe)
				_meia = maxf(t.size.x, t.size.z) * 0.5 + 0.1
				_o = O + Vector3(1.0, 0, 0.7) * maxf(0.0, _meia - 1.05)
				n.position = _o - n.basis * Vector3(t.get_center().x, 0, t.get_center().z) - Vector3(0, minf(0.0, t.position.y), 0)
				_mats[1].set_shader_parameter("poeira", 1.0 if longe_ > 0.9 else 0.12)
				await get_tree().create_timer(1.2).timeout
			if "lavoura" in id:      # a lavoura nunca aparece sem planta
				var pe: Node3D
				if m == 0:
					pe = Fazenda3D.por(n, "fabrica/plantas_" + planta)
				else:
					pe = (load("res://modelos/fazenda/acabamento/fabrica/plantas_%s.glb" % planta) as PackedScene).instantiate()
					n.add_child(pe)
					for x: MeshInstance3D in pe.find_children("*", "MeshInstance3D", true, false):
						x.material_override = _mats[1]
			for h: int in [0, 2]:
				if m == 0 and h == 2:
					continue
				ver(m, h)
				for c in _conjuntos:
					c.visible = false
				for x in _extras.get_children():      # do teste, só o mato da cerca
					x.visible = x is MeshInstance3D
				_mats[1].set_shader_parameter("acesa", 0.9 if h == 0 else 2.6)
				if m == 3 and n.has_node("lampada"):
					n.get_node("lampada").material_override = Malhas.material(Color("59c26a"), 1.4)
				var luzes: Array[Node] = []
				if m == 3 and vapor.get(id):
					var v := _vapor.duplicate() as CPUParticles3D
					v.position = Vector3(vapor[id][0], vapor[id][1] + 0.05, vapor[id][2])
					v.visible = true
					n.add_child(v)
					luzes.append(v)
				if m == 3 and h == 2:
					for x: Node in n.find_children("luminaria*", "MeshInstance3D", true, false):
						var o := OmniLight3D.new()
						var meio: Vector3 = (x as MeshInstance3D).transform * (x as MeshInstance3D).mesh.get_aabb().get_center()
						o.position = meio + Vector3(0.25, -0.12, 0).rotated(Vector3.UP, -gira)      # um palmo à frente, para o lado da frente do item
						o.light_color = Color("ffc878")
						o.light_energy = 1.7
						o.omni_range = 4.0
						n.add_child(o)
						luzes.append(o)
				if m == 3 and h == 2:
					for p: Array in acesas.get(id, []):
						var o := OmniLight3D.new()
						o.position = Vector3(p[0], p[1] - 0.15, p[2])
						o.light_color = Color("ffc878")
						o.light_energy = 1.5 if _meia < 3.0 else 3.5
						o.omni_range = maxf(4.0, _meia * 1.3)
						n.add_child(o)
						luzes.append(o)
				camera.fov = 46.0
				var longe := maxf(_meia / 1.05 * (0.86 if _meia < 1.5 else 0.7), alto / 3.44)
				if longe_:
					longe = longe_
				camera.look_at_from_position(_o + Vector3(4.2, 0, 2.9) * longe + Vector3(0, alto * 0.5 + (1.7 if longe_ else 0.88) * longe, 0), _o + Vector3(0.0 if longe_ else 0.1, alto * 0.5, 0.0))
				for i in 16:
					await get_tree().process_frame
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png("%s/lote_%s_%d_%d.png" % [pasta, id.replace("/", "_"), m, h])
				for o in luzes:
					o.free()
			n.free()
	print("FOTOS prontas")


## As linhas (lote 3), pelas folhas de cenas_linhas.gd: cenas=esteira,cano. so=curva tira só uma.
func _fotos_linhas(folhas: String, pasta: String, args: Dictionary) -> void:
	var cenas: RefCounted = load("res://prototipo/acabamento/cenas_linhas.gd").new()
	cenas.mat = _mats[1]
	_o = O + Vector3(2.5, 0, 3.0)
	for i in 30:
		await get_tree().process_frame
	for f: String in folhas.split(","):
		get_window().size = Vector2i(1600, 900) if f == "junto" else Vector2i(1000, 1000)
		for nome: String in cenas.FOLHAS[f]:
			if args.get("so", nome) != nome:
				continue
			for m: int in [0, 3]:
				cenas.vivo = m == 3
				var x: Array = cenas.montar(nome)
				var n: Node3D = x[0]
				_da_cena = cenas.chao
				add_child(n)
				n.position = _o
				await get_tree().create_timer(1.2).timeout      # a terra pisada abre aos poucos
				if m == 3 or f == "junto":
					print("PESO ", nome, " ", m, " ", _tris(n))
				for h: int in [0, 2] if m == 3 else [0]:
					ver(m, h)
					for c in _conjuntos:
						c.visible = false
					for e in _extras.get_children():
						e.visible = e is MeshInstance3D
					for mat: ShaderMaterial in [_mats[1], Linha3D.material_vivo()]:
						mat.set_shader_parameter("acesa", 0.9 if h == 0 else 2.6)
					camera.fov = x[1][2]
					camera.look_at_from_position(_o + x[1][0], _o + x[1][1])
					for i in 14:
						await get_tree().process_frame
					await RenderingServer.frame_post_draw
					get_viewport().get_texture().get_image().save_png("%s/linha_%s_%d_%d.png" % [pasta, nome, m, h])
				n.free()
	print("FOTOS prontas")


static func _tris(n: Node) -> int:
	var t := 0
	for x: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		for i in x.mesh.get_surface_count():
			var a := x.mesh.surface_get_arrays(i)
			t += (a[Mesh.ARRAY_INDEX].size() if a[Mesh.ARRAY_INDEX] else a[Mesh.ARRAY_VERTEX].size()) / 3
	return t


func _medir() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	get_window().size = Vector2i(1920, 1080)
	var r := ["# Peso de cada modelo", "", "- **Placa de vídeo:** " + RenderingServer.get_video_adapter_name(), "- **Tela:** 1920 x 1080, sem limite de quadros", "- **Quando:** " + Time.get_datetime_string_from_system().replace("T", " "), "",
		"| Modelo | Triângulos da máquina | Cena: quadros por segundo | Cena: ms por quadro | Cena: pior 1% em ms | 40 máquinas: quadros por segundo | 40 máquinas: ms por quadro | 40 máquinas: pior 1% em ms | Triângulos na tela, com 40 |", "|---|---|---|---|---|---|---|---|---|"]
	var muitas := []
	for m in 3:
		var g := Node3D.new()
		add_child(g)
		g.visible = false
		for i in 40:
			var x := _conjuntos[m].duplicate(0) as Node3D
			x.position = O + Vector3(-12.0 + (i % 8) * 4.2, 0, 14.0 + (i / 8) * 7.0)
			for k: Node in x.get_children():
				if k is Linha3D or k.name == "linhas" or str(k.name).begins_with("linha"):
					k.free()
			g.add_child(x)
			x.visible = true
		muitas.append(g)
	for i in 60:
		await get_tree().process_frame
	for m in 4:
		var l := []
		for cheia in [false, true]:
			ver(m, 0)
			for g in 3:
				muitas[g].visible = cheia and g == mini(m, 2)
			if cheia:
				camera.fov = 60.0
				camera.look_at_from_position(O + Vector3(2.7, 7.0, 54.0), O + Vector3(2.7, 0.5, 24.0))
			else:
				_olha("geral")
			for i in 90:
				await get_tree().process_frame
			var ms := []
			var antes := Time.get_ticks_usec()
			var fim := antes + 4000000
			while Time.get_ticks_usec() < fim:
				await get_tree().process_frame
				var agora := Time.get_ticks_usec()
				ms.append((agora - antes) / 1000.0)
				antes = agora
			var media: float = ms.reduce(func(s: float, n: float) -> float: return s + n, 0.0) / ms.size()
			ms.sort()
			l.append_array(["%d" % roundi(1000.0 / media), ("%.2f" % media).replace(".", ","), ("%.2f" % ms[int(ms.size() * 0.99)]).replace(".", ",")])
		var maquina := _tris(_conjuntos[mini(m, 2)].get_node("maquina")) + (_tris(_extras.get_child(0)) if m == 3 else 0)
		r.append("| %s | %d | %s | %d |" % [NOMES[m], maquina, " | ".join(l), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
	var f := FileAccess.open("res://producao/quarta-rodada/peso.md", FileAccess.WRITE)
	f.store_string("\n".join(r) + "\n")
	print("\n".join(r))
	print("MEDIDO")


## As peças de hoje, do jeito que o jogo monta, para o Blender dar o acabamento.
func _exportar(hoje: Node3D) -> void:
	await get_tree().process_frame
	var pasta := ProjectSettings.globalize_path("res://producao/3d/blender/fonte/acabamento/")
	DirAccess.make_dir_recursive_absolute(pasta)
	var grupos := {"maquina": ["maquina"], "linhas": ["boca_esteira_entrada", "boca_cano_saida", "linha_esteira", "linha_cano"]}
	for g: String in grupos:
		var n := Node3D.new()
		add_child(n)
		for q: String in grupos[g]:
			for x: MeshInstance3D in hoje.get_node(q).find_children("*", "MeshInstance3D", true, false):
				var malha := ArrayMesh.new()
				for i in x.mesh.get_surface_count():
					if x.mesh.surface_get_material(i) is ShaderMaterial:
						continue
					var a := x.mesh.surface_get_arrays(i)
					a[Mesh.ARRAY_TEX_UV] = null
					malha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
					malha.surface_set_material(malha.get_surface_count() - 1, x.mesh.surface_get_material(i))
				if malha.get_surface_count() == 0:
					continue
				var y := MeshInstance3D.new()
				y.mesh = malha
				y.name = str(x.name) if g == "maquina" else "corpo"
				n.add_child(y)
				y.global_transform = Transform3D(Basis(), -O) * x.global_transform
		var d := GLTFDocument.new()
		var s := GLTFState.new()
		d.append_from_scene(n, s)
		print("EXPORTA ", g, " ", d.write_to_filesystem(s, pasta + g + ".glb"))
