class_name Linha3D
extends Node3D
## O desenho de um cano ou de uma esteira, por qualquer caminho: retas, curvas em qualquer ângulo, subidas e rampas.
## As peças são de modelos/fazenda/linhas. As de cada linha viram uma malha só, com um desenho por material.

const ALTO := {"cano": 0.35, "esteira": 0.6}      # o meio do cano e o alto da correia, no modelo
const RAIO := {"cano": 0.27, "esteira": 0.5}      # das curvas
const CURVA := 0.95                                # o raio da curva da esteira. Onde falta espaço ela fecha, mas continua redonda
const ESSE := 0.62                                # o raio das duas curvas de um desvio curto, em S
const BEIRA := 0.05                               # metros retos que sobram na boca, antes da curva da esteira
const RETO := 0.35                                # e do cano

const PE := {"esteira_pe": 0.25, "cano_pe": 0.2, "esteira_motor": 0.1, "cano_juncao": 0.14, "esteira_mesa": 0.3, "ponta_cano": 0.12, "ponta_esteira": 0.12}      # no modelo, o que fica abaixo disto não sai do chão quando a linha sobe

const CORREIA_VIVA := "res://prototipo/acabamento/correia.gdshader"
const DETALHE := "res://modelos/fazenda/acabamento/detalhe.png"
const SOMBRA := {"cano": Vector2(0.11, 0.22), "esteira": Vector2(0.42, 0.2)}      # metade da largura e a altura da caixa que faz a sombra

static var vivo := false              # o acabamento Vivo: peças de modelos/fazenda/acabamento/linhas. Fica desligado até a aprovação no jogo
static var _do_vivo: ShaderMaterial
static var _pecas := {}
static var _esticadas := {}
static var _malha_roda: Mesh
static var _lugar_roda: Vector3
static var _dobras := {}               # as curvas já feitas, com o zero na quina: elas se repetem muito
static var _vidro: ShaderMaterial
static var _previas := {}
static var _da_sombra: StandardMaterial3D
static var _soltas: Array[int] = []

var caminho: Array[Vector3] = []      # por onde anda o que a linha leva
var tipo := ""
var pes: Array[Vector2] = []          # onde os pilares altos encostam no chão
var _cheio := false
var _vaos := []                       # [de, até, metade do largo] do que passa embaixo: ali não vai pilar
var _pes_ate := INF                   # daqui em diante quem segura é a cozinha
var _montes := {}                     # material -> [posições, normais, cores, uv]
var _anda: ShaderMaterial
var _roda: Node3D
var _sombra: MeshInstance3D
var _corpo: MeshInstance3D
var _listas := []                     # [listas da malha, material] de cada parte, até a versão simples ficar pronta
var _tarefa := -1
var _feito := {}
var _andou := 0.0
var _metro := 0.0
var raios: Array[float] = []          # de cada curva da esteira, para os testes


## pontos: do começo para o fim, na altura do meio do cano ou da correia. bocas: se cada ponta encosta em uma máquina.
## rampa: a largura da esteira no último trecho, se ele sobe. cheio: se o leite aparece nas janelas do cano.
static func criar(t: String, pontos: Array[Vector3], bocas := [false, false], rampa := 1.0, cheio := false, vaos := [], pes_ate := INF) -> Linha3D:
	var n := Linha3D.new()
	n.tipo = t
	n._anda = ShaderMaterial.new()
	n._anda.shader = preload("res://prototipo/liquido.gdshader") if t == "cano" else preload("res://prototipo/correia.gdshader")
	if vivo and t == "esteira":
		n._anda.shader = load(CORREIA_VIVA)
		n._anda.set_shader_parameter("detalhe", load(DETALHE))
	n._cheio = cheio
	n._vaos = vaos
	n._pes_ate = pes_ate
	n._montar(_limpo(_em_s(_limpo(pontos)) if t == "esteira" else pontos), bocas, rampa)
	return n


## Faz a correia ou o leite andar, em metros. Parado, é só não chamar.
func andar(m: float) -> void:
	_andou = fposmod(_andou + m, 1000.0)
	_anda.set_shader_parameter("andou", _andou)
	if _roda:
		_roda.rotation.x = -_andou * PI


## O que corre no cano. Sem chamar, é leite.
func pintar(cor: Color, sombra: Color) -> void:
	_anda.set_shader_parameter("cor", Vector3(cor.r, cor.g, cor.b))
	_anda.set_shader_parameter("sombra", Vector3(sombra.r, sombra.g, sombra.b))


## Até que metro o leite já chegou.
func encher_ate(m: float) -> void:
	_anda.set_shader_parameter("frente", m)


## Vira a prévia de uma linha que ainda não existe: tudo de uma cor, transparente.
func virar_previa(cor: Color) -> void:
	_listas = []
	if _sombra:      # o molde não faz sombra
		_sombra.free()
		_sombra = null
	for n: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		previa(n, cor)


static func previa(n: MeshInstance3D, cor: Color) -> void:
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in n.mesh.get_surface_count():
		var de := n.mesh.surface_get_material(i) as ShaderMaterial
		n.set_surface_override_material(i, _da_previa(cor, de != null and de.shader.resource_path.ends_with("/correia.gdshader")))


static func _da_previa(cor: Color, setas: bool) -> ShaderMaterial:
	var k := "%s %s" % [cor.to_html(), setas]
	if not _previas.has(k):
		_previas[k] = ShaderMaterial.new()
		_previas[k].shader = preload("res://prototipo/previa.gdshader")
		_previas[k].set_shader_parameter("cor", Vector3(cor.r, cor.g, cor.b))
		_previas[k].set_shader_parameter("setas", setas)
	return _previas[k]


## Tira os pontos repetidos e os que estão no meio de uma reta.
static func _limpo(pontos: Array[Vector3]) -> Array[Vector3]:
	var l: Array[Vector3] = []
	for p in pontos:
		if not l.is_empty() and l[-1].distance_to(p) < 0.05:
			continue
		if l.size() > 1 and (l[-1] - l[-2]).normalized().dot((p - l[-1]).normalized()) > 0.9995:
			l.pop_back()
		l.append(p)
	return l


static func _plano(p: Array[Vector3], i: int) -> bool:
	return i > 0 and i < p.size() - 1 and absf(p[i].y - p[i - 1].y) < 0.01 and absf(p[i + 1].y - p[i].y) < 0.01


## Dois cantos seguidos, um para cada lado, sem espaço para duas curvas inteiras: a esteira passa de lado em um S suave.
static func _em_s(p: Array[Vector3]) -> Array[Vector3]:
	var r: Array[Vector3] = p.duplicate()
	for i in range(1, r.size() - 2):
		var d := r[i].distance_to(r[i + 1])
		if d >= ESSE * 2.0 or not _plano(r, i) or not _plano(r, i + 1):
			continue
		var vem := (r[i] - r[i - 1]).normalized()
		var meio := (r[i + 1] - r[i]).normalized()
		if vem.dot((r[i + 2] - r[i + 1]).normalized()) < 0.999 or absf(vem.dot(meio)) > 0.02:
			continue
		var ang := acos(1.0 - d / (2.0 * ESSE))
		var t := ESSE * tan(ang / 2.0)
		var anda := t * cos(ang)
		if minf(r[i].distance_to(r[i - 1]), r[i + 1].distance_to(r[i + 2])) < anda + t:
			continue
		r[i] -= vem * anda
		r[i + 1] += vem * anda
	return r


func _montar(p: Array[Vector3], bocas: Array, rampa: float) -> void:
	if p.size() < 2:
		return
	var n := p.size()
	var corta: Array[float] = []      # quanto cada curva tira das retas dela
	var angulo: Array[float] = []
	var chata: Array[bool] = []       # curva da esteira no plano
	for i in n:
		var ang := (p[i] - p[i - 1]).angle_to(p[i + 1] - p[i]) if i > 0 and i < n - 1 else 0.0
		angulo.append(ang)
		chata.append(tipo == "esteira" and _plano(p, i))
		corta.append((CURVA if chata[i] else RAIO[tipo]) * tan(minf(ang, 2.8) / 2.0))
	var quer := corta.duplicate()
	for i in range(1, n - 1):      # as da esteira primeiro: duas vizinhas dividem a reta entre elas
		if chata[i]:
			for o: int in [i - 1, i + 1]:
				var d := p[i].distance_to(p[o])
				corta[i] = minf(corta[i], d - BEIRA if o in [0, n - 1] else maxf(0.1, d - quer[o]) if not chata[o] else d if quer[i] + quer[o] <= d else d * quer[i] / (quer[i] + quer[o]))
			corta[i] = maxf(corta[i], 0.05)
	for i in range(1, n - 1):
		if chata[i]:
			continue
		var antes := p[i].distance_to(p[i - 1]) - (RETO if i == 1 else corta[i - 1])
		var depois := p[i].distance_to(p[i + 1]) - (RETO if i == n - 2 else corta[i + 1])
		var cabe := minf(antes, depois)
		corta[i] = clampf(corta[i], 0.01, maxf(cabe, minf(p[i].distance_to(p[i - 1]), p[i].distance_to(p[i + 1])) / 2.0))
	caminho = [p[0]]
	for i in n - 1:
		var d := (p[i + 1] - p[i]).normalized()
		var largo := _largura(d, rampa if i == n - 2 else 1.0)
		_reta(p[i] + d * corta[i], p[i + 1] - d * corta[i + 1], i == 0, i == n - 2, largo)
		if i < n - 2:
			var vai := (p[i + 2] - p[i + 1]).normalized()
			_curva(p[i + 1], d, vai, corta[i + 1], angulo[i + 1], largo, _largura(vai, rampa if i == n - 3 else 1.0))
	if tipo == "cano":
		if bocas[0]:
			_juntar("cano_flange", _quadro(p[0], (p[0] - p[1]).normalized(), 1.0, 1.0, 0.5))
		if bocas[1]:
			_juntar("cano_flange", _quadro(p[-1], (p[-1] - p[-2]).normalized(), 1.0, 1.0, 0.5))
	_fechar()


static func _largura(d: Vector3, rampa: float) -> float:
	return rampa if absf(d.y) > 0.05 else 1.0


## Os lados de quem anda para d: direita, cima e trás. Em pé, o "cima" do cano é qualquer um.
static func _lados(d: Vector3) -> Basis:
	var x := d.cross(Vector3.UP)
	x = Vector3.RIGHT if x.length() < 0.05 else x.normalized()
	return Basis(x, x.cross(d), -d)


## Onde fica uma peça que termina "volta" metros depois do meio dela em p.
func _quadro(p: Vector3, d: Vector3, largo: float, longo: float, volta := 0.0) -> Transform3D:
	var b := _lados(d)
	return Transform3D(Basis(b.x * largo, b.y, b.z * longo), p - d * volta - b.y * ALTO[tipo])


func _reta(a: Vector3, b: Vector3, primeira: bool, ultima: bool, largo: float) -> void:
	var total := a.distance_to(b)
	caminho.append(b)
	if total < 0.02:
		return
	var d := (b - a) / total
	var q := maxi(1, roundi(total))
	var l := total / q
	for k in q:
		var meio := a + d * l * (k + 0.5)
		var t := _quadro(meio, d, largo, l)
		if tipo == "cano":
			_juntar("cano_reto" if l > 0.7 else "cano_liso", t, l)
			if absf(d.y) < 0.05 and l > 0.4:
				var pe := meio - d * l * 0.34
				if meio.y < 0.5 or meio.y > 1.0 and k % 2 == 0 and _pilar(pe):
					_juntar("cano_pe", _quadro(pe, d, 1.0, 1.0), 1.0, meio.y - ALTO.cano)
		else:
			var c := primeira and k == 0
			var f := ultima and k == q - 1
			_juntar("esteira_reto", t)
			_juntar("correia_" + ("so" if c and f else "comeco" if c else "fim" if f else "meio"), t, l)
			if l > 0.4:      # as pernas ficam em pé, e crescem na rampa
				var plano := Vector3(d.x, 0, d.z).normalized()
				var pe := _lados(plano)
				var alto: float = meio.y - ALTO.esteira
				if alto < 0.3 and _livre(Vector2(meio.x, meio.z)) or alto >= 0.3 and (_metro > _pes_ate or k % 2 == 0 and _pilar(meio)):
					_juntar("esteira_pe", Transform3D(Basis(pe.x * largo, pe.y, pe.z), Vector3(meio.x, alto, meio.z)), 1.0, alto)
			if not _roda and l > 0.4:      # na primeira reta em que o motor cabe
				t = _quadro(meio, d, 1.0, l)
				_juntar("esteira_motor", t, 1.0, meio.y - ALTO.esteira)
				if not _malha_roda:      # abrir o modelo é caro, e toda esteira tem a mesma roda
					var de := Fazenda3D.novo("linhas/esteira_motor")
					_malha_roda = (de.get_node("roda") as MeshInstance3D).mesh
					_lugar_roda = (de.get_node("roda") as Node3D).position
					de.free()
				_roda = MeshInstance3D.new()
				(_roda as MeshInstance3D).mesh = _malha_roda
				if vivo:
					var cena: Node = (load("res://modelos/fazenda/acabamento/linhas/esteira_motor.glb") as PackedScene).instantiate()
					(_roda as MeshInstance3D).mesh = (cena.get_node("roda") as MeshInstance3D).mesh
					(_roda as MeshInstance3D).material_override = material_vivo()
					cena.free()
				var eixo := Node3D.new()
				eixo.transform = Transform3D(t.basis.orthonormalized(), t * _lugar_roda)
				eixo.add_child(_roda)
				add_child(eixo)
		_metro += l


func _curva(p: Vector3, d0: Vector3, d1: Vector3, t: float, ang: float, largo0: float, largo1: float) -> void:
	var a := p - d0 * t
	if ang < 0.02:
		return
	var raio := t / tan(minf(ang, 2.8) / 2.0)
	var eixo := d0.cross(d1).normalized() if ang < 3.1 else Vector3.UP
	var centro := a + eixo.cross(d0) * raio
	var comeca := absf(d0.y) < 0.9      # o lado que manda no "cima" do cano
	var base := _lados(d0) if comeca else _lados(d1)
	var longo := raio * ang
	var chata := tipo == "esteira" and absf(eixo.y) > 0.99
	var dentro := raio - 0.012      # curva mais fechada que meia largura: o lado de dentro para no meio dela, e não vira do avesso
	if chata:
		raios.append(raio)
	var onde := func(s: float) -> Transform3D:
		var gira := Basis(eixo, ang * s)
		var pos := centro + gira * (a - centro)
		if tipo == "cano":
			return Transform3D((gira if comeca else Basis(eixo, ang * (s - 1.0))) * base, pos)
		var b := _lados((gira * d0).normalized())
		b.x *= lerpf(largo0, largo1, s)
		return Transform3D(b, pos)
	var k := "%s %s %s %s %.3f %.2f %.2f" % [vivo, tipo, d0.snappedf(0.001), d1.snappedf(0.001), t, largo0, largo1]
	var de: Dictionary = _peca(tipo + "_dobra")
	if not _dobras.has(k):
		if _dobras.size() > 300:
			_dobras.clear()
		var quadros := {}
		var pronta := {}
		for m: String in de:
			var v: PackedVector3Array = de[m][0].duplicate()
			var n: PackedVector3Array = de[m][1].duplicate()
			for i in v.size():
				var s := 0.5 - v[i].z
				if not quadros.has(s):
					quadros[s] = onde.call(s)
				var q: Transform3D = quadros[s]
				v[i] = q * Vector3(v[i].x if not chata else maxf(v[i].x, -dentro) if eixo.y > 0.0 else minf(v[i].x, dentro), v[i].y - ALTO[tipo], 0) - p
				n[i] = q.basis * n[i]
			pronta[m] = [v, n]
		_dobras[k] = pronta
	for m: String in de:
		_monte(m, Transform3D(Basis(), p) * (_dobras[k][m][0] as PackedVector3Array), _dobras[k][m][1], de[m][2], _uv(m, de[m], longo), de[m][4])
	for i in range(1, 9):
		caminho.append(onde.call(i / 8.0).origin)
	_metro += longo


## Cabe um pilar aqui? Só se não for em cima do que passa embaixo.
func _pilar(p: Vector3) -> bool:
	if _metro > _pes_ate:
		return false
	var q := Vector2(p.x, p.z)
	if not _livre(q):
		return false
	pes.append(q)
	return true


## Não passa nada aqui embaixo?
func _livre(q: Vector2) -> bool:
	return _vaos.all(func(v: Array) -> bool: return Geometry2D.get_closest_point_to_segment(q, v[0], v[1]).distance_to(q) >= v[2] + (0.55 if tipo == "esteira" else 0.2))


## A peça no alto, com os pés no chão.
static func _esticar(v: PackedVector3Array, nome: String, alto: float) -> PackedVector3Array:
	if alto < 0.02 or not PE.has(nome):
		return v
	alto = snappedf(alto, 0.02)
	var k := "%s %s %d %.2f" % [vivo, nome, v.size(), alto]
	if not _esticadas.has(k):
		var r := v.duplicate()
		for i in r.size():
			if r[i].y < PE[nome]:
				r[i].y -= alto
		_esticadas[k] = r
	return _esticadas[k]


static func no_alto(nome: String, alto: float) -> MeshInstance3D:
	var malha := ArrayMesh.new()
	var de := _peca(nome)
	for m: String in de:
		var l := []
		l.resize(Mesh.ARRAY_MAX)
		l[Mesh.ARRAY_VERTEX] = _esticar(de[m][0], nome, alto)
		l[Mesh.ARRAY_NORMAL] = de[m][1]
		l[Mesh.ARRAY_COLOR] = de[m][2]
		if m == "vivo":
			l[Mesh.ARRAY_TEX_UV] = _uv_do_pe(de[m], nome, alto)
			l[Mesh.ARRAY_TEX_UV2] = de[m][4]
		malha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, l)
		malha.surface_set_material(malha.get_surface_count() - 1, material_vivo() if m == "vivo" else Fazenda3D._mat[m])
	var n := MeshInstance3D.new()
	n.mesh = malha
	return n


## O material das peças com acabamento, um só para todas.
static func material_vivo() -> ShaderMaterial:
	if not _do_vivo:
		_do_vivo = ShaderMaterial.new()
		_do_vivo.shader = load("res://prototipo/acabamento/acabamento.gdshader")
		_do_vivo.set_shader_parameter("detalhe", load(DETALHE))
		_do_vivo.set_shader_parameter("nivel", 1.0)
	return _do_vivo


## Onde cai cada desenho: a correia e o leite pelos metros da linha, e o detalhe do acabamento emendado de um metro para o outro.
func _uv(m: String, de: Array, longo: float) -> PackedVector2Array:
	if m == "vivo":
		return Transform2D(Vector2(longo, 0), Vector2(0, 1), Vector2((_metro + longo / 2.0) / 1.1, 0)) * (de[3] as PackedVector2Array)
	return Transform2D(Vector2(1, 0), Vector2(0, longo), Vector2(0, _metro)) * (de[3] as PackedVector2Array)


## O pé que cresceu não estica o desenho da madeira e da ferrugem.
static func _uv_do_pe(de: Array, nome: String, alto: float) -> PackedVector2Array:
	if alto < 0.02 or not PE.has(nome):
		return de[3]
	var r: PackedVector2Array = de[3].duplicate()
	for i in r.size():
		if de[0][i].y < PE[nome]:
			r[i].x -= alto / 1.1
	return r


## Põe uma peça na linha. longo: quantos metros o metro dela virou. alto: quanto ela subiu, para os pés descerem até o chão.
func _juntar(nome: String, t: Transform3D, longo := 1.0, alto := 0.0) -> void:
	var giro := Transform3D(t.basis.orthonormalized(), Vector3.ZERO)
	var de: Dictionary = _peca(nome)
	for m: String in de:
		var uv := _uv_do_pe(de[m], nome, alto) if m == "vivo" and alto >= 0.02 and PE.has(nome) else _uv(m, de[m], t.basis.z.length() if m == "vivo" else longo)
		_monte(m, t * _esticar(de[m][0], nome, alto), giro * (de[m][1] as PackedVector3Array), de[m][2], uv, de[m][4])


func _monte(m: String, v: PackedVector3Array, n: PackedVector3Array, c: PackedColorArray, uv: PackedVector2Array, uv2: PackedVector2Array) -> void:
	if not _montes.has(m):
		_montes[m] = [PackedVector3Array(), PackedVector3Array(), PackedColorArray(), PackedVector2Array(), PackedVector2Array()]
	_montes[m][0].append_array(v)
	_montes[m][1].append_array(n)
	_montes[m][2].append_array(c)
	_montes[m][3].append_array(uv)
	_montes[m][4].append_array(uv2)


func _fechar() -> void:
	var malha := ArrayMesh.new()
	if not _cheio:
		_montes.erase("faz_liquido")
	for m: String in _montes:
		var l := []
		l.resize(Mesh.ARRAY_MAX)
		l[Mesh.ARRAY_VERTEX] = _montes[m][0]
		l[Mesh.ARRAY_NORMAL] = _montes[m][1]
		l[Mesh.ARRAY_COLOR] = _montes[m][2]
		l[Mesh.ARRAY_TEX_UV] = _montes[m][3]
		if m == "vivo":
			l[Mesh.ARRAY_TEX_UV2] = _montes[m][4]
		malha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, l)
		malha.surface_set_material(malha.get_surface_count() - 1, _material(m))
		_listas.append([l, _material(m)])
	_montes.clear()
	var n := MeshInstance3D.new()
	n.mesh = malha
	add_child(n)
	_corpo = n
	if caminho.size() > 1:
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_por_sombra()


## Começa a fazer as versões simples, que o jogo usa de longe sozinho. A conta é pesada (até 0,1 s por linha):
## roda fora do desenho, e simplificou() troca a malha quando ela acaba. É para a linha pronta, e não para o molde.
func simplificar() -> void:
	if not _corpo or _listas.is_empty() or _tarefa >= 0:
		return
	_tarefa = WorkerThreadPool.add_task(_simplificar_fora.bind(_listas, _feito))
	_listas = []


## Já acabou? Na primeira vez que acaba, põe a malha nova no lugar.
func simplificou() -> bool:
	if _tarefa < 0:
		return true
	if not WorkerThreadPool.is_task_completed(_tarefa):
		return false
	WorkerThreadPool.wait_for_task_completion(_tarefa)
	_tarefa = -1
	if _feito.has("malha") and _corpo:
		_corpo.mesh = (_feito.malha as ImporterMesh).get_mesh()
	_feito.clear()
	return true


## Não toca na linha: ela pode ser guardada enquanto isto roda.
static func _simplificar_fora(listas: Array, feito: Dictionary) -> void:
	var im := ImporterMesh.new()
	for x: Array in listas:
		var st := SurfaceTool.new()
		st.create_from_arrays(x[0])
		st.index()      # junta os pontos repetidos
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, st.commit_to_arrays(), [], {}, x[1])
	im.generate_lods(60.0, 25.0, [])
	feito.malha = im


func _notification(o_que: int) -> void:
	if o_que == NOTIFICATION_PREDELETE and _tarefa >= 0:      # tarefa começada tem de ser esperada, mas não aqui: travaria o jogo
		_soltas.append(_tarefa)


## Dá baixa nas tarefas das linhas que foram guardadas antes de a conta acabar. Chamar de vez em quando.
static func recolher() -> void:
	for t: int in _soltas.duplicate():
		if WorkerThreadPool.is_task_completed(t):
			WorkerThreadPool.wait_for_task_completion(t)
			_soltas.erase(t)


## Os lados no ponto i do caminho, no meio do ângulo entre os dois trechos que se encontram ali.
func _quina(i: int) -> Basis:
	var antes := Vector3.ZERO
	var depois := Vector3.ZERO
	for k in range(i - 1, -1, -1):
		if caminho[k].distance_to(caminho[i]) > 0.02:
			antes = (caminho[i] - caminho[k]).normalized()
			break
	for k in range(i + 1, caminho.size()):
		if caminho[k].distance_to(caminho[i]) > 0.02:
			depois = (caminho[k] - caminho[i]).normalized()
			break
	var d := antes + depois
	return _lados(d.normalized() if d.length() > 0.1 else (depois if depois else antes))


## Quem faz a sombra é uma caixa comprida por dentro da linha: a sombra é a mesma, e a placa de vídeo não redesenha cada parafuso.
func _por_sombra() -> void:
	var p := PackedVector3Array()
	var lado: float = SOMBRA[tipo].x * (0.6 if vivo and tipo == "cano" else 1.0)      # mais fina que o cano: na curva ela furava e pintava dentes nele
	var alto: float = SOMBRA[tipo].y * (0.6 if vivo and tipo == "cano" else 1.0)
	for i in caminho.size() - 1:
		if caminho[i].distance_to(caminho[i + 1]) < 0.02:
			continue
		var b := _lados((caminho[i + 1] - caminho[i]).normalized())
		var q: Array[Vector3] = []
		for fim: Vector3 in [caminho[i], caminho[i + 1]]:
			if vivo:      # as caixas vizinhas dividem a mesma quina: soltas, a sombra da curva saía serrilhada
				b = _quina(i if fim == caminho[i] else i + 1)
			for c: Vector2 in [Vector2(-1, 0), Vector2(1, 0), Vector2(1, -1), Vector2(-1, -1)]:
				q.append(fim + b.x * c.x * lado + b.y * (c.y * alto + (0.0 if tipo == "esteira" else alto / 2.0)))
		for f: Array in [[0, 1, 5, 4], [1, 2, 6, 5], [2, 3, 7, 6], [3, 0, 4, 7], [0, 3, 2, 1], [4, 5, 6, 7]]:
			for k: int in [0, 1, 2, 0, 2, 3]:
				p.append(q[f[k]])
	if p.is_empty():
		return
	var l := []
	l.resize(Mesh.ARRAY_MAX)
	l[Mesh.ARRAY_VERTEX] = p
	var malha := ArrayMesh.new()
	malha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, l)
	if not _da_sombra:      # um material que o jogo já usa: um novo faria a placa de vídeo parar para prepará-lo na primeira linha
		_da_sombra = Fazenda3D._mat.get("faz_fosco", StandardMaterial3D.new())
	malha.surface_set_material(0, _da_sombra)
	_sombra = MeshInstance3D.new()
	_sombra.mesh = malha
	_sombra.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	add_child(_sombra)


func _material(m: String) -> Material:
	if m in ["faz_correia", "faz_liquido"]:
		return _anda
	if m == "vivo":
		return material_vivo()
	if m == "faz_vidro":
		if not _vidro:
			_vidro = ShaderMaterial.new()
			_vidro.shader = preload("res://prototipo/vidro.gdshader")
		return _vidro
	return Fazenda3D._mat[m]


## Uma peça aberta em listas, uma vez só: material -> [posições, normais, cores, uv]. O uv sai da cor (ver linhas.py).
static func _peca(nome: String) -> Dictionary:
	var chave := "vivo " + nome if vivo else nome
	if _pecas.has(chave):
		return _pecas[chave]
	var r := {}
	var malha := Fazenda3D.malha("linhas/" + nome)
	for i in malha.get_surface_count():
		var l := malha.surface_get_arrays(i)
		var m := [PackedVector3Array(), PackedVector3Array(), PackedColorArray(), PackedVector2Array(), PackedVector2Array()]
		if vivo and malha.surface_get_material(i).resource_name in ["faz_fosco", "faz_metal"]:
			continue
		for k: int in l[Mesh.ARRAY_INDEX]:
			var c: Color = l[Mesh.ARRAY_COLOR][k]
			m[0].append(l[Mesh.ARRAY_VERTEX][k])
			m[1].append(l[Mesh.ARRAY_NORMAL][k])
			m[2].append(c)
			m[3].append(Vector2(c.g, c.r * 1.6 - 0.3))
		r[malha.surface_get_material(i).resource_name] = m
	if vivo and ResourceLoader.exists("res://modelos/fazenda/acabamento/linhas/%s.glb" % nome):      # o corpo vem do modelo com acabamento. A correia, o leite e o vidro são os de sempre
		var m := [PackedVector3Array(), PackedVector3Array(), PackedColorArray(), PackedVector2Array(), PackedVector2Array()]
		var cena: Node = (load("res://modelos/fazenda/acabamento/linhas/%s.glb" % nome) as PackedScene).instantiate()
		var nova: Mesh = (cena.get_node("corpo") as MeshInstance3D).mesh
		cena.free()
		for i in nova.get_surface_count():
			var l := nova.surface_get_arrays(i)
			for k: int in l[Mesh.ARRAY_INDEX]:
				for q: Array in [[0, Mesh.ARRAY_VERTEX], [1, Mesh.ARRAY_NORMAL], [2, Mesh.ARRAY_COLOR], [3, Mesh.ARRAY_TEX_UV], [4, Mesh.ARRAY_TEX_UV2]]:
					m[q[0]].append(l[q[1]][k])
		r.vivo = m
	_pecas[chave] = r
	return r
