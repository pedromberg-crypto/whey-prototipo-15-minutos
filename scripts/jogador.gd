class_name Jogador
extends CharacterBody3D
## Primeira pessoa, ou terceira com F5. Ferramentas: 1 pistola de manuseio, 2 martelo de demolição.

const SENSIBILIDADE := 0.0022
const LANCAR := 9.0
const LONGE := 3.8               # da cabeça à câmera de fora

var mundo: Node3D
var camera := Camera3D.new()     # os olhos: a mira sai sempre daqui
var vista := 0                   # 0 primeira pessoa, 1 de costas, 2 de frente
const MARTELO := 2
const ATRAVESSA := 16            # o pote puxado de trás de uma esteira só bate na cerca, até chegar à mão

var corpo := Boneco.new()        # só aparece em terceira pessoa
var _fora := Camera3D.new()
var ferramenta := 1
var alvo: Object = null:          # o objeto pode sumir (vendido) entre um passo e outro
	get:
		return alvo if is_instance_valid(alvo) else null
var segurando: RigidBody3D = null
var distancia := 2.6

# construção
var construindo := ""            # tipo da peça na mão
var movendo: Peca = null         # peça já existente sendo mudada de lugar
var giro := 0
var ultima_compra := ""
var celula := Vector2i.ZERO
var _traco: Traco = null         # esteira ou tubo em construção
var _apertou := {}               # onde e quando o botão desceu, na construção de esteira e tubo
var _orig := [Vector2i.ZERO, 0]
var _pega := Vector2i.ZERO       # célula mirada quando a peça foi pega

var _molde := MeshInstance3D.new()
var _molde2 := MeshInstance3D.new()      # o pedaço antes da esquina
var _quadros := MultiMeshInstance3D.new()      # os quadrados do chão que a peça na mão vai ocupar
var _quadros_de := []            # [quadrado, está livre] de cada um deles
var _seta: MeshInstance3D
var _raio: MeshInstance3D
var _modelos := {}
var _na_marreta: Peca = null     # a peça que está levando marteladas
var _golpes := 0.0               # há quantos segundos
var _realce = null               # o que está aceso na mira. Sem tipo: pode ter sumido
var _derrubou := ""              # o tipo do que acabou de cair, até soltar o botão


func _init() -> void:
	collision_layer = 2
	collision_mask = 1 | 16 | Praca.CAMADA
	var c := CollisionShape3D.new()
	var s := CapsuleShape3D.new()
	s.radius = 0.32
	s.height = 1.75
	c.shape = s
	c.position.y = 0.88
	add_child(c)
	camera.position.y = 1.62
	camera.fov = 75
	camera.far = 2200
	camera.near = 0.06
	add_child(camera)
	_fora.top_level = true
	_fora.fov = camera.fov
	_fora.far = camera.far
	add_child(_fora)
	corpo.visible = false
	corpo.rotation.y = PI       # o modelo olha para trás
	add_child(corpo)
	_montar_modelos()


func _ready() -> void:
	_molde.mesh = BoxMesh.new()
	_molde.top_level = true
	add_child(_molde)
	_molde2.mesh = BoxMesh.new()
	_molde2.top_level = true
	_molde2.visible = false
	add_child(_molde2)
	var qd := PlaneMesh.new()
	qd.size = Vector2(0.9, 0.9)
	_quadros.multimesh = MultiMesh.new()
	_quadros.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_quadros.multimesh.use_colors = true
	_quadros.multimesh.mesh = qd
	var tinta := StandardMaterial3D.new()
	tinta.vertex_color_use_as_albedo = true
	tinta.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	tinta.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_quadros.material_override = tinta
	_quadros.top_level = true
	_quadros.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_quadros)
	var p := PrismMesh.new()
	p.size = Vector3(0.7, 0.9, 0.08)
	_seta = Malhas.por(_molde, p, Vector3.ZERO, Color("ffc46b"), Vector3(-90, 0, 0))
	_molde.visible = false
	var cil := CylinderMesh.new()
	cil.top_radius = 0.018
	cil.bottom_radius = 0.018
	cil.height = 1.0
	_raio = Malhas.por(self, cil, Vector3.ZERO, Color.WHITE)
	_raio.material_override = Malhas.material(Color("7fe0e2"), 2.0, true)
	_raio.top_level = true
	_raio.visible = false
	var ouvido := AudioListener3D.new()      # a voz dos outros chega à cabeça, não à câmera de fora
	camera.add_child(ouvido)
	ouvido.make_current()
	trocar(1)


func _montar_modelos() -> void:
	for i in [1, 2]:
		var n := Node3D.new()
		n.position = Vector3(0.34, -0.27, -0.62)
		n.scale = Vector3.ONE * 0.62
		camera.add_child(n)
		_modelos[i] = n
	Fazenda3D.por(_modelos[1], "mao/puxador", Vector3.ZERO, false)
	por_martelo(_modelos[MARTELO])


## Marreta de cabo de madeira.
static func por_martelo(pai: Node3D) -> void:
	var n := Node3D.new()
	n.rotation_degrees = Vector3(-20, 0, 18)
	pai.add_child(n)
	Malhas.cilindro(n, 0.021, 0.46, Vector3(0, -0.02, 0), Color("9a6b3f"), Vector3.ZERO, 0.018)
	Malhas.cilindro(n, 0.028, 0.035, Vector3(0, -0.245, 0), Color("6b4526"))
	for i in 4:      # pano na pegada
		Malhas.cilindro(n, 0.0265, 0.022, Vector3(0, -0.2 + i * 0.027, 0), Color("cdb98a"), Vector3(0, 0, 6 if i % 2 else -5))
	Malhas.caixa(n, Vector3(0.15, 0.085, 0.085), Vector3(0, 0.2, 0), Color("6d7674"))
	Malhas.caixa(n, Vector3(0.05, 0.093, 0.093), Vector3(0, 0.2, 0), Color("8f3b26"))
	for x: float in [-1.0, 1.0]:
		Malhas.cilindro(n, 0.047, 0.03, Vector3(x * 0.086, 0.2, 0), Color("6d7674"), Vector3(0, 0, 90))
		Malhas.cilindro(n, 0.056, 0.042, Vector3(x * 0.118, 0.2, 0), Color("9aa3a1"), Vector3(0, 0, 90))
	Malhas.cilindro(n, 0.015, 0.02, Vector3(0, 0.25, 0), Color("c9955c"))


func livre() -> bool:
	return mundo.hud.presente() and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED


func alcance() -> float:
	return Dados.ALCANCE_MAO


func trocar(n: int) -> void:
	largar()
	cancelar()
	ferramenta = n
	_mostrar_ferramenta()


func _mostrar_ferramenta() -> void:
	for i: int in _modelos:
		_modelos[i].visible = i == ferramenta and vista == 0 and not mundo.visitando


## F5: primeira pessoa, de costas, de frente, e de novo.
func trocar_vista() -> void:
	vista = (vista + 1) % 3
	olhar()


func olhar() -> void:
	corpo.visible = vista != 0
	_mostrar_ferramenta()
	if vista != 0:
		corpo.cara = Rede.cara
		_por_camera()
	(_fora if vista != 0 else camera).make_current()


## Atrás ou na frente do personagem, e mais perto se houver algo no meio.
func _por_camera() -> void:
	var frente := -camera.global_basis.z
	var olho := camera.global_position + Vector3.UP * 0.3
	var para := olho + (-frente if vista == 1 else frente) * LONGE
	para.y = maxf(para.y, 0.25)
	var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(olho, para, collision_mask, [get_rid()]))
	if r:
		para = olho.lerp(r.position, 0.9)
	if para.distance_to(olho) > 0.05:
		_fora.look_at_from_position(para, camera.global_position + frente * 6.0 if vista == 1 else olho)


# ------------------------------------------------------------------ entrada

func _unhandled_input(e: InputEvent) -> void:
	if not livre():
		return
	if e is InputEventMouseMotion:
		rotate_y(-e.relative.x * SENSIBILIDADE)
		camera.rotation.x = clampf(camera.rotation.x - e.relative.y * SENSIBILIDADE, -1.5, 1.5)
	elif e is InputEventKey and e.physical_keycode == KEY_F5:
		if e.pressed and not e.echo:
			trocar_vista()
	elif e is InputEventKey and e.physical_keycode == KEY_E and na_porta():
		if e.pressed and not e.echo:
			interagir()
	elif mundo.visitando:      # visita só anda e olha
		return
	elif e is InputEventMouseButton:
		match e.button_index:
			MOUSE_BUTTON_LEFT: _botao_esquerdo(e.pressed)
			MOUSE_BUTTON_RIGHT: _botao_direito(e.pressed)
			MOUSE_BUTTON_WHEEL_UP: _rodar(-1, e.pressed)
			MOUSE_BUTTON_WHEEL_DOWN: _rodar(1, e.pressed)
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_1: trocar(1)
			KEY_2: trocar(2)
			KEY_R: _girar()
			KEY_E: interagir()
			KEY_Q: repetir_compra()
			KEY_G: vender()


## A roda passa de uma ferramenta para a outra. Com algo na mão, aproxima ou afasta.
func _rodar(para: int, apertou := true) -> void:
	if segurando:
		distancia = clampf(distancia - para * 0.3, 1.4, alcance())
	elif apertou and construindo == "":
		trocar(posmod(ferramenta - 1 + para, Barra.FERRAMENTAS.size()) + 1)


func _botao_esquerdo(apertou: bool) -> void:
	if not apertou:
		largar()
		if movendo:
			fixar()
		elif _traco and _apertou:
			_soltou_traco()
		return
	if _traco:
		_mostrar_molde()
		var novo: bool = _traco.inicio == null
		if not novo or _traco.comecar():
			_apertou = {"novo": novo, "quando": Time.get_ticks_msec()}
		return
	if construindo != "":
		fixar()
		return
	if ferramenta != 1:
		return
	if alvo is Vaca or alvo is Produto:
		pegar(alvo)
	elif alvo is Peca:
		mover_peca(alvo)
	elif alvo is Caminhao and alvo.vaga:
		mover_peca(alvo.vaga)


func _botao_direito(apertou: bool) -> void:
	if not apertou:
		return
	if segurando is Produto:
		lancar()
	elif construindo != "":
		cancelar()


## Dá para passar pela porta da casa agora. De fora, com as mãos livres e sem uma peça na mira.
func na_porta() -> bool:
	if not mundo.paisagem.na_porta(self):
		return false
	return mundo.paisagem.dentro or not segurando and construindo == "" and not (alvo is Peca or alvo is Vaca or alvo is Caminhao)


func interagir() -> void:
	if na_porta():
		mundo.paisagem.passar_porta(self, str(Rede.visita.get("nome", "")) if mundo.visitando else Rede.nome)
		return
	if alvo is Caminhao:
		var carga: int = alvo.potes
		if not alvo.despachar():
			Partida.aviso.emit("O caminhão está vazio")
		else:
			Registro.anotar("caminhao", {"v": carga})
		return
	var c: Peca = null
	if alvo is Vaca:
		c = alvo.cercado
	elif alvo is Peca and alvo.tipo == "cercado":
		c = alvo
	if c:
		c.racao = Dados.COCHO_S
		Registro.anotar("cocho")
		Partida.aviso.emit("Cocho cheio por 20 minutos")


# ------------------------------------------------------------------ segurar

func pegar(o: RigidBody3D) -> void:
	if o is Vaca:
		mundo.soltar_vaca(o)
		o.collision_mask = 16      # na mão, passa por cima das peças
	segurando = o
	Registro.anotar("pegou", {"i": o.raca if o is Vaca else "pote"})
	o.segurado = true
	o.freeze = false
	o.gravity_scale = 0.0
	o.sleeping = false
	distancia = clampf(camera.global_position.distance_to(o.global_position), 1.8 if o is Produto else 2.8, alcance())
	if o is Produto and _no_meio(camera.global_position, o)[1]:      # debaixo ou atrás da esteira: vem até a mão sem emperrar nela
		o.collision_mask = ATRAVESSA
		distancia = 1.8


## O pote na mão está dentro de alguma peça?
func _enroscado(o: RigidBody3D) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var s := SphereShape3D.new()
	s.radius = 0.2
	q.shape = s
	q.transform.origin = Vector3(o.global_position.x, maxf(o.global_position.y, 0.22), o.global_position.z)
	q.collision_mask = 1
	return not get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


func largar(como := "largou") -> void:
	if not segurando:
		return
	var o := segurando
	segurando = null
	if not is_instance_valid(o):
		return
	Registro.anotar(como, {"i": o.raca if o is Vaca else "pote"})
	o.segurado = false
	if o is Produto and o.collision_mask == ATRAVESSA:
		o.collision_mask = Produto.BATE
		mundo.desenroscar(o)
	o.gravity_scale = 1.0
	o.linear_velocity = o.linear_velocity.limit_length(3.0)
	if o is Vaca:
		o.collision_mask = 1 | 4 | 16
		var c: Peca = mundo.cercado_em(o.global_position, o.raca)
		if c and not mundo.prender_vaca(o, c):
			Partida.aviso.emit("Esta plataforma está cheia")


func lancar() -> void:
	var o := segurando
	largar("lancou")
	o.linear_velocity = -camera.global_basis.z * LANCAR


# ------------------------------------------------------------------ construir

## O que aparece na mão: a vaca vem com a plataforma dela.
func _peca() -> String:
	return "cercado" if construindo in Dados.RACAS else construindo


## A peça comprada já aparece na mão; o dinheiro sai quando ela é fixada.
func por_na_mao(tipo: String) -> void:
	trocar(1)
	construindo = tipo
	ultima_compra = tipo
	if tipo in Dados.POR_METRO:
		_traco = Traco.new(mundo, tipo)


func repetir_compra() -> void:
	if ultima_compra != "" and construindo == "" and mundo.na_loja(true):
		por_na_mao(ultima_compra)


## O que está na mão e pode virar dinheiro: a peça que está mudando de lugar, ou uma vaca.
func _na_mao() -> Object:
	return movendo if movendo else segurando if segurando is Vaca else null


func vender() -> void:
	var o := _na_mao()
	if not o or not mundo.vender(o):
		return
	movendo = null
	segurando = null
	construindo = ""


func _dica_venda() -> String:
	var o := _na_mao()
	return "   •   [G] vende por " + Dados.dinheiro(mundo.valor_de_venda(o)) if o and mundo.nao_vende(o) == "" else ""


func mover_peca(p: Peca) -> void:
	if p.caminhao and (p.caminhao.fora or p.caminhao.potes > 0):
		Partida.aviso.emit("Só dá para mover o caminhão parado e vazio")
		return
	_orig = [p.celula, p.giro]
	movendo = p
	construindo = p.tipo
	giro = p.giro
	_mirar_celula()
	_pega = celula
	celula = p.celula
	giro = p.giro
	mundo.retirar(p)


func _girar() -> void:
	if _traco and _traco.inicio != null and _traco.tem_esquina():
		_traco.virar()
	else:
		giro = (giro + 1) % 4


## O primeiro clique só marca o começo. Os seguintes, ou segurar e arrastar, constroem o trecho, e a peça continua na mão.
func _soltou_traco() -> void:
	var d: Vector2i = (celula - _traco.inicio).abs()
	var marcou: bool = _apertou.novo and (d == Vector2i.ZERO or (maxi(d.x, d.y) == 1 and Time.get_ticks_msec() - _apertou.quando < 250))
	_apertou = {}
	if marcou:
		return
	_traco.mirar(celula, giro)
	if _traco.construir() and _traco.chegou():
		cancelar()


## Compra: põe a peça da mão. Mudança: a peça solta fica aqui ou, se não couber, volta para onde estava.
func fixar() -> void:
	if movendo:
		if mundo.pode_colocar(construindo, celula, giro):
			var p := movendo
			movendo = null
			construindo = ""
			mundo.fixar(p, celula, giro)
			if celula != _orig[0]:
				Registro.anotar("moveu", {"i": p.tipo})
			elif posmod(giro, 4) != posmod(_orig[1], 4):
				Registro.anotar("girou", {"i": p.tipo})
		else:
			Registro.anotar("sem_espaco", {"i": construindo})
			cancelar()
			Partida.aviso.emit("Não cabe aqui: a peça voltou para o lugar")
	elif mundo.construir_vaca(construindo, celula, giro) if construindo in Dados.RACAS else mundo.construir(construindo, celula, giro):
		construindo = ""


func cancelar() -> void:
	if movendo:
		mundo.fixar(movendo, _orig[0], _orig[1])
		movendo = null
	construindo = ""
	_apertou = {}
	if _traco and _traco.tipo == "tubo" and _traco.feito.size() > int(_traco.de_outra) and mundo.o_que_liga(mundo.canos[_traco.feito[-1]]).begins_with("não"):
		Partida.aviso.emit("O tubo ainda não liga nada: leve de uma SAÍDA até uma ENTRADA")
	_traco = null


func _mirar_celula() -> void:
	var o := camera.global_position
	var d := -camera.global_basis.z
	var plano := Vector3(d.x, 0, d.z).normalized()
	var t: Vector2i = Peca.tamanho(_peca(), giro)
	var maximo := alcance() + maxi(t.x, t.y) / 2.0
	var dist := maximo
	if d.y < -0.05:
		dist = clampf(Vector2(d.x, d.z).length() / -d.y * o.y, 1.0, maximo)
	var p := global_position + plano * dist
	if construindo == "vaga":      # gruda na rua, do lado para onde o jogador olha
		var rua: Rect2i = mundo.VIA
		var perto := p.z > rua.get_center().y
		giro = 0 if perto else 2
		var z := rua.end.y if perto else rua.position.y - 8
		celula = Vector2i(roundi(p.x - 1.5), z if absf(p.z - z - 4.0) < 8.0 else roundi(p.z - 4.0))
		return
	celula = Vector2i(roundi(p.x - t.x / 2.0), roundi(p.z - t.y / 2.0))


func _preco_vaca() -> float:
	var lugar: Peca = mundo.com_lugar(construindo, celula)
	return Partida.preco_vaca(construindo, mundo.faltam_vacas(construindo, lugar), lugar == null)


func _mostrar_molde() -> void:
	_molde.visible = construindo != ""
	_molde2.visible = false
	_quadros.visible = construindo != ""
	if construindo == "":
		return
	_mirar_celula()
	if movendo and construindo != "vaga":     # a peça anda junto com a mira, sem pular para ela
		celula += _orig[0] - _pega
	elif movendo and celula == _pega:
		celula = _orig[0]
		giro = _orig[1]
	var cels: Array[Vector2i] = [celula]
	var g := giro
	if _traco:
		_traco.mirar(celula, giro)
		_mostrar_traco()
		return
	var lugar: Peca = mundo.com_lugar(construindo, celula) if construindo in Dados.RACAS else null
	if lugar:      # só a vaca, na plataforma que já existe
		cels = [lugar.celula]
		g = lugar.giro
	_por_quadros(cels[0], g, lugar != null)
	var ok := lugar != null or cels.all(func(c: Vector2i) -> bool: return mundo.pode_colocar(_peca(), c, g, not movendo))
	if not movendo:
		var valor := _preco_vaca() if construindo in Dados.RACAS else Partida.preco(construindo)
		ok = ok and Partida.pode_pagar(valor)
	var t: Vector2i = Dados.PECAS[_peca()].tam
	var fundo := t.y * cels.size()
	var alt: float = Peca.ALTURA[_peca()]
	(_molde.mesh as BoxMesh).size = Vector3(0.36 if construindo == "tubo" else float(t.x), alt, fundo)
	var a := Vector2(cels[0]) + Vector2(Peca.tamanho(_peca(), g)) / 2.0
	var b := Vector2(cels[-1]) + Vector2(Peca.tamanho(_peca(), g)) / 2.0
	var m := (a + b) / 2.0
	_molde.global_position = Vector3(m.x, alt / 2.0, m.y)
	_molde.rotation = Vector3(0, -g * PI / 2.0, 0)
	_molde.material_override = _cor_do_molde(ok)
	_seta.visible = true
	_seta.position = Vector3(0, alt / 2.0 + 0.1, -fundo / 2.0 + 0.2)
	if _peca() in Dados.ENCAIXES:      # no chão, em frente à saída
		_seta.position = Vector3(Peca.coluna(_peca()), -alt / 2.0 + 0.15, -fundo / 2.0 - 0.4)


func _cor_do_molde(ok: bool) -> Material:
	return Malhas.material(Color(0.2, 0.8, 0.5, 0.45) if ok else Color(0.9, 0.25, 0.2, 0.45), 0.0, true)


## Um quadrado no chão para cada metro que a peça ocupa: verde se está livre, vermelho se não.
func _por_quadros(cel: Vector2i, g: int, livre_ja: bool) -> void:
	var t := Peca.tamanho(_peca(), g)
	var l: Array[Vector2i] = []
	for x in t.x:
		for z in t.y:
			l.append(cel + Vector2i(x, z))
	_pintar_quadros(l, func(c: Vector2i) -> bool: return livre_ja or mundo.ocupado(_peca(), c, not movendo) == "")


func _pintar_quadros(l: Array[Vector2i], pode: Callable) -> void:
	_quadros_de = l.map(func(c: Vector2i) -> Array: return [c, pode.call(c)])
	var mm := _quadros.multimesh
	if mm.instance_count < l.size():
		mm.instance_count = l.size() + 16
	mm.visible_instance_count = l.size()
	for i in l.size():
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(l[i].x + 0.5, 0.04, l[i].y + 0.5)))
		mm.set_instance_color(i, Color(0.25, 0.95, 0.55, 0.6) if _quadros_de[i][1] else Color(1.0, 0.25, 0.2, 0.75))


## Por que a peça na mão não cabe onde a mira está, ou vazio.
func _nao_cabe() -> String:
	if _traco or (construindo in Dados.RACAS and mundo.com_lugar(construindo, celula)):
		return ""
	return mundo.por_que_nao_cabe(_peca(), celula, giro, not movendo)


## O trecho mirado: uma caixa, ou duas quando há esquina.
func _mostrar_traco() -> void:
	var l := _traco.cels
	_pintar_quadros(l, func(c: Vector2i) -> bool: return _traco._cabe_em(l.find(c), l.size()) or (c == l[0] and _traco.cabe()))
	var largo := 0.36 if construindo == "tubo" else 1.0
	var cor := _cor_do_molde(_traco.cabe() and Partida.pode_pagar(Partida.preco_metros(construindo, _traco.novas().size())))
	var quina := l.size() - 1      # onde começa o último pedaço reto
	while quina > 0 and _traco.giros[quina - 1] == _traco.giros[-1]:
		quina -= 1
	var antes := 0.5 if _traco.ponta and l.size() > 1 else -0.5      # a ponta já existe: o molde começa depois dela
	if quina > 0:
		_molde2.visible = true
		_por_caixa(_molde2, l[0], l[quina], _traco.giros[0], antes, largo / 2.0, largo, cor)
		antes = largo / 2.0
	var fundo := _por_caixa(_molde, l[quina], l[-1], _traco.giros[-1], antes, 0.5, largo, cor)
	_seta.visible = construindo != "tubo"      # tubo não tem lado
	_seta.position = Vector3(0, Peca.ALTURA[construindo] / 2.0 + 0.1, -fundo / 2.0 + 0.2)


func _por_caixa(caixa: MeshInstance3D, de: Vector2i, ate: Vector2i, g: int, antes: float, depois: float, largo: float, cor: Material) -> float:
	var f := Vector2(Traco.frente(g))
	var a := Vector2(de) + Vector2(0.5, 0.5) + f * antes
	var b := Vector2(ate) + Vector2(0.5, 0.5) + f * depois
	var alt: float = Peca.ALTURA[construindo]
	(caixa.mesh as BoxMesh).size = Vector3(largo, alt, a.distance_to(b))
	caixa.global_position = Vector3((a.x + b.x) / 2.0, alt / 2.0, (a.y + b.y) / 2.0)
	caixa.rotation = Vector3(0, -g * PI / 2.0, 0)
	caixa.material_override = cor
	return a.distance_to(b)


# ------------------------------------------------------------------ a cada passo

func _physics_process(dt: float) -> void:
	if not Partida.jogando:
		return
	var i := Vector2.ZERO
	if livre():
		i.x = float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A))
		i.y = float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))
	var d := (global_basis * Vector3(i.x, 0, i.y)).normalized() * Dados.VELOCIDADE
	velocity.x = move_toward(velocity.x, d.x, 50.0 * dt)
	velocity.z = move_toward(velocity.z, d.z, 50.0 * dt)
	velocity.y = velocity.y - 18.0 * dt if not is_on_floor() else 0.0
	if is_on_floor() and livre() and Input.is_physical_key_pressed(KEY_SPACE):
		velocity.y = 6.0
	move_and_slide()
	if not mundo.paisagem.dentro:
		Som.passos(self, dt)
	if segurando:
		if is_instance_valid(segurando):
			var p := camera.global_position - camera.global_basis.z * distancia
			if segurando is Vaca:
				p.y -= 0.8
			p.y = maxf(p.y, 0.25)
			segurando.linear_velocity = ((p - segurando.global_position) * 12.0).limit_length(14.0)
			segurando.angular_velocity = segurando.angular_velocity * 0.8
			if segurando.collision_mask == ATRAVESSA and segurando is Produto and p.distance_to(segurando.global_position) < 0.3 and not _enroscado(segurando):
				segurando.collision_mask = Produto.BATE
			if segurando is Vaca:
				segurando.rotation = Vector3(0, rotation.y + PI / 2.0, 0)
		else:
			segurando = null
	if mundo.visitando:
		return
	alvo = segurando if segurando else mirar()
	if livre() and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		usar(dt)
	else:
		_parar_marreta()


func _process(_dt: float) -> void:
	if vista != 0:
		corpo.cara = Rede.cara
		corpo._mexer(Vector2(velocity.x, velocity.z).length(), 0.0 if is_on_floor() else absf(velocity.y) + 1.3)
		_por_camera()
	_modelos[MARTELO].rotation.x = -absf(sin(_golpes * TAU * 1.5)) * 0.9      # a batida
	_mostrar_molde()
	_realcar(alvo if ferramenta == 1 and construindo == "" and not segurando and not mundo.visitando else null)
	_raio.visible = segurando != null and is_instance_valid(segurando)
	if _raio.visible:
		var a: Vector3 = _modelos[1].to_global(Vector3(0, 0, -0.26)) if vista == 0 else to_global(Vector3(0.42, 0.95, -0.25))
		var b := segurando.global_position + (Vector3(0, 0.8, 0) if segurando is Vaca else Vector3.ZERO)
		_raio.global_position = (a + b) / 2.0
		var eixo := (b - a).normalized()
		_raio.global_basis = Basis(Quaternion(Vector3.UP, eixo)).scaled_local(Vector3(1, a.distance_to(b), 1))


## Acende o que o botão esquerdo vai pegar, para a pessoa saber antes de clicar.
func _realcar(o: Object) -> void:
	if o is Caminhao and not o.vaga:
		o = null
	if o == _realce:
		return
	for liga in [false, true]:
		var n: Object = o if liga else _realce
		if is_instance_valid(n) and n is Node:
			for g: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
				g.material_overlay = Malhas.material(Color(1.0, 0.86, 0.4, 0.3), 0.0, true) if liga else null
	_realce = o


## Botão esquerdo segurado com o martelo.
func usar(dt: float) -> void:
	if ferramenta == MARTELO:
		_martelar(dt)


## A peça na mira do martelo. O caminhão extra é a vaga dele; o primeiro caminhão não tem vaga e fica.
func _a_demolir() -> Peca:
	if ferramenta != MARTELO:
		return null
	return alvo if alvo is Peca else alvo.vaga if alvo is Caminhao else null


func _tempo_de_demolir(p: Peca) -> float:
	return Dados.DEMOLIR_METRO_S if p.tipo in Dados.POR_METRO else Dados.DEMOLIR_S


## Segurar derruba uma peça só. Esteira e tubo vão metro a metro, para limpar uma linha inteira de uma vez.
func _martelar(dt: float) -> void:
	var p := _a_demolir()
	if p != _na_marreta:
		_na_marreta = p
		_golpes = 0.0
	if not p or mundo.nao_demole(p) != "" or _derrubou != "" and not (p.tipo == _derrubou and p.tipo in Dados.POR_METRO):
		_golpes = 0.0
		return
	_golpes += dt
	if _golpes < _tempo_de_demolir(p):
		return
	_derrubou = p.tipo
	_na_marreta = null
	_golpes = 0.0
	alvo = null
	mundo.demolir(p)


func _parar_marreta() -> void:
	_na_marreta = null
	_golpes = 0.0
	_derrubou = ""


func _dica_do_martelo(p: Peca) -> String:
	var motivo: String = mundo.nao_demole(p)
	if motivo != "":
		return motivo if p.caminhao else "%s   •   %s: não dá para demolir" % [p.nome(), motivo]
	if _golpes > 0.0 and p == _na_marreta:
		return "Demolindo: %d%%" % int(_golpes / _tempo_de_demolir(p) * 100.0)
	var volta: float = mundo.valor_de_venda(p, Dados.REVENDA_MARTELO)
	return "Segure para demolir: %s%s   •   %s" % [p.nome(), "" if p.vacas.is_empty() else " com a vaca" if p.vacas.size() == 1 else " com as %d vacas" % p.vacas.size(), "volta " + Dados.dinheiro(volta) if volta > 0.0 else "veio de graça, não volta dinheiro"]


func mirar() -> Object:
	var o := camera.global_position
	var d := -camera.global_basis.z
	var q := PhysicsRayQueryParameters3D.create(o, o + d * alcance(), 1 | 4 | 8, [get_rid()])
	var r := get_world_3d().direct_space_state.intersect_ray(q)
	var c: Object = r.collider if r else null
	if c is Vaca or c is Produto or ferramenta != 1:
		return c if c is Vaca or c is Produto or c is Peca or c is Caminhao else null
	var pote := _pote_na_mira(o, d)
	return pote if pote else c if c is Peca or c is Caminhao else null


## O pote mais perto do centro da mira. Potes são pequenos: aceita mirar quase em cima. A esteira e o tubo são blocos cheios
## para a física, mas o jogador enxerga por baixo e por cima deles: não tapam o pote. Máquina e caminhão tapam.
func _pote_na_mira(o: Vector3, d: Vector3) -> Produto:
	var perto := []
	for p: Produto in mundo.produtos:
		var v := p.global_position - o
		var t := v.dot(d)
		if t > 0.3 and t < alcance():
			var lado := (v - d * t).length()
			if lado < 0.3:
				perto.append([lado, p])
	perto.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for x: Array in perto:
		if _no_meio(o, x[1])[0] == null:
			return x[1]
	return null


## O que há entre os olhos e o pote: [a máquina ou o caminhão que o tapa, ou null; se há esteira ou tubo no caminho].
func _no_meio(o: Vector3, p: Produto) -> Array:
	var q := PhysicsRayQueryParameters3D.create(o, p.global_position, 1, [get_rid()])
	var passa := false
	for i in 12:
		var r := get_world_3d().direct_space_state.intersect_ray(q)
		if not r or r.position.distance_to(p.global_position) < 0.2:
			return [null, passa]
		if not (r.collider is Peca and (r.collider.tipo in Dados.ESTEIRAS or r.collider.tipo in Dados.CANOS)):
			return [r.collider, passa]
		passa = true
		q.exclude = q.exclude + [r.rid]
	return [null, passa]


func dica() -> String:
	if na_porta():
		return "[E] Sair de casa" if mundo.paisagem.dentro else "[E] Entrar em casa"
	if construindo != "":
		var nao := _nao_cabe()
		if nao != "":
			return "Não cabe: %s   •   ocupa %s%s%s   •   direito cancela" % [nao, Dados.quadrados(construindo), "" if construindo in ["vaga", "cruzamento"] else "   •   [R] gira", _dica_venda()]
		if movendo:
			return "Solte para colocar aqui   •   [R] gira%s%s   •   botão direito cancela" % [": a seta é a SAÍDA" if construindo in Dados.ENCAIXES else "", _dica_venda()]
		if _traco:
			var nome: String = Dados.PECAS[construindo].nome
			if _traco.inicio == null:
				return "%s   •   clique onde começa   •   direito cancela" % nome
			if _traco.motivo != "":
				return _traco.motivo
			return "%s: %d m por %s   •   clique constrói%s   •   direito termina" % [nome, _traco.novas().size(), Dados.dinheiro(Partida.preco_metros(construindo, _traco.novas().size())), "   •   [R] troca a esquina" if _traco.tem_esquina() else ""]
		if construindo in Dados.RACAS:
			var lugar: Peca = mundo.com_lugar(construindo, celula)
			return "%s%s por %s   •   botão esquerdo coloca%s   •   direito cancela" % ["2 × " if mundo.faltam_vacas(construindo, lugar) == 2 else "", Dados.RACAS[construindo].nome + (" nesta plataforma" if lugar else " com plataforma"), Dados.dinheiro(_preco_vaca()), "" if lugar else "   •   ocupa %s   •   [R] gira: a seta é a SAÍDA" % Dados.quadrados(construindo)]
		if construindo == "vaga":
			return "Caminhão extra por %s   •   ocupa %s   •   encoste na rua   •   botão esquerdo coloca   •   direito cancela" % [Dados.dinheiro(Partida.preco(construindo)), Dados.quadrados(construindo)]
		if construindo == "cruzamento":
			return "Cruzamento por %s   •   ponha em cima de um cano   •   [R] gira: a seta é o cano de cima   •   direito cancela" % Dados.dinheiro(Partida.preco(construindo))
		return "%s por %s   •   ocupa %s   •   botão esquerdo coloca   •   [R] gira%s   •   direito cancela" % [Dados.PECAS[construindo].nome, Dados.dinheiro(Partida.preco(construindo)), Dados.quadrados(construindo), ": a seta é a SAÍDA" if construindo in Dados.ENCAIXES else ""]
	if segurando:
		if segurando is Vaca:
			var c: Peca = mundo.cercado_em(segurando.global_position, segurando.raca)
			return "Leve a vaca até uma plataforma de ordenha vazia" + _dica_venda() if not c else ("Solte agora: ela entra na plataforma" if c.vagas_para(segurando.raca) > 0 else "Esta plataforma está cheia")
		return "Solte sobre o caminhão para vender   •   botão direito lança"
	if _a_demolir():
		return _dica_do_martelo(_a_demolir())
	if alvo is Vaca:
		var guardado := "   •   %d L guardados" % int(alvo.leite) if alvo.leite >= 1.0 else ""
		return "%s: %s%s" % [alvo.nome(), alvo.situacao() if alvo.cercado else "leve para uma plataforma de ordenha", guardado]
	if alvo is Produto:
		return alvo.nome()
	if alvo is Caminhao:
		return alvo.descricao()
	if alvo is Peca:
		return alvo.descricao() + ("   •   [E] encher o cocho" if alvo.tipo == "cercado" else "")
	return ""
