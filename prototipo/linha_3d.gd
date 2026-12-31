class_name Linha3D
extends Node3D
## O desenho de um cano ou de uma esteira, por qualquer caminho: retas, curvas em qualquer ângulo, subidas e rampas.
## As peças são de modelos/fazenda/linhas. As de cada linha viram uma malha só, com um desenho por material.

const ALTO := {"cano": 0.35, "esteira": 0.6}      # o meio do cano e o alto da correia, no modelo
const RAIO := {"cano": 0.27, "esteira": 0.5}      # das curvas
const RETO := 0.35                                # metros que sobram retos na primeira e na última peça

static var _pecas := {}
static var _vidro: ShaderMaterial
static var _previas := {}

var caminho: Array[Vector3] = []      # por onde anda o que a linha leva
var tipo := ""
var _cheio := false
var _montes := {}                     # material -> [posições, normais, cores, uv]
var _anda: ShaderMaterial
var _roda: Node3D
var _andou := 0.0
var _metro := 0.0


## pontos: do começo para o fim, na altura do meio do cano ou da correia. bocas: se cada ponta encosta em uma máquina.
## rampa: a largura da esteira onde ela sobe. cheio: se o leite aparece nas janelas do cano.
static func criar(t: String, pontos: Array[Vector3], bocas := [false, false], rampa := 1.0, cheio := false) -> Linha3D:
	var n := Linha3D.new()
	n.tipo = t
	n._anda = ShaderMaterial.new()
	n._anda.shader = preload("res://prototipo/liquido.gdshader") if t == "cano" else preload("res://prototipo/correia.gdshader")
	n._cheio = cheio
	n._montar(_limpo(pontos), bocas, rampa)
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
	for n: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		previa(n, cor)


static func previa(n: MeshInstance3D, cor: Color) -> void:
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in n.mesh.get_surface_count():
		var de := n.mesh.surface_get_material(i) as ShaderMaterial
		n.set_surface_override_material(i, _da_previa(cor, de != null and de.shader == preload("res://prototipo/correia.gdshader")))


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


func _montar(p: Array[Vector3], bocas: Array, rampa: float) -> void:
	if p.size() < 2:
		return
	var n := p.size()
	var corta: Array[float] = []      # quanto cada curva tira das retas dela
	var angulo: Array[float] = []
	for i in n:
		angulo.append((p[i] - p[i - 1]).angle_to(p[i + 1] - p[i]) if i > 0 and i < n - 1 else 0.0)
		corta.append(0.0)
	for i in range(1, n - 1):
		var antes := p[i].distance_to(p[i - 1])
		var depois := p[i].distance_to(p[i + 1])
		var cabe := minf(antes - RETO if i == 1 else antes / 2.0, depois - RETO if i == n - 2 else depois / 2.0)
		corta[i] = clampf(RAIO[tipo] * tan(minf(angulo[i], 2.8) / 2.0), 0.01, maxf(cabe, 0.01))
	caminho = [p[0]]
	for i in n - 1:
		var d := (p[i + 1] - p[i]).normalized()
		_reta(p[i] + d * corta[i], p[i + 1] - d * corta[i + 1], i == 0, i == n - 2, _largura(d, rampa))
		if i < n - 2:
			_curva(p[i + 1], d, (p[i + 2] - p[i + 1]).normalized(), corta[i + 1], angulo[i + 1], rampa)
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
			if meio.y < 0.5 and absf(d.y) < 0.05 and l > 0.4:
				_juntar("cano_pe", _quadro(meio - d * l * 0.34, d, 1.0, 1.0))
		else:
			var c := primeira and k == 0
			var f := ultima and k == q - 1
			_juntar("esteira_reto", t)
			_juntar("correia_" + ("so" if c and f else "comeco" if c else "fim" if f else "meio"), t, l)
			if l > 0.4:      # as pernas ficam em pé, e crescem na rampa
				var plano := Vector3(d.x, 0, d.z).normalized()
				var pe := _lados(plano)
				var y: float = (meio.y - 0.12) / 0.48
				_juntar("esteira_pe", Transform3D(Basis(pe.x * largo, pe.y * y, pe.z), Vector3(meio.x, 0, meio.z)))
			if c:
				t = _quadro(meio, d, 1.0, l)
				_juntar("esteira_motor", t)
				var de := (load(Fazenda3D.PASTA % "linhas/esteira_motor") as PackedScene).instantiate()
				_roda = de.get_node("roda")
				de.remove_child(_roda)
				_roda.owner = null
				(_roda as MeshInstance3D).mesh = Fazenda3D.malha("linhas/esteira_motor", "roda")
				var eixo := Node3D.new()
				eixo.transform = Transform3D(t.basis.orthonormalized(), t * _roda.position)
				_roda.position = Vector3.ZERO
				eixo.add_child(_roda)
				add_child(eixo)
				de.free()
		_metro += l


func _curva(p: Vector3, d0: Vector3, d1: Vector3, t: float, ang: float, rampa: float) -> void:
	var a := p - d0 * t
	if ang < 0.02:
		return
	var raio := t / tan(minf(ang, 2.8) / 2.0)
	var eixo := d0.cross(d1).normalized() if ang < 3.1 else Vector3.UP
	var centro := a + eixo.cross(d0) * raio
	var comeca := absf(d0.y) < 0.9      # o lado que manda no "cima" do cano
	var base := _lados(d0) if comeca else _lados(d1)
	var longo := raio * ang
	var onde := func(s: float) -> Transform3D:
		var gira := Basis(eixo, ang * s)
		var pos := centro + gira * (a - centro)
		if tipo == "cano":
			return Transform3D((gira if comeca else Basis(eixo, ang * (s - 1.0))) * base, pos)
		var b := _lados((gira * d0).normalized())
		b.x *= lerpf(_largura(d0, rampa), _largura(d1, rampa), s)
		return Transform3D(b, pos)
	var quadros := {}
	var de: Dictionary = _peca(tipo + "_dobra")
	for m: String in de:
		var v: PackedVector3Array = de[m][0].duplicate()
		var n: PackedVector3Array = de[m][1].duplicate()
		for i in v.size():
			var s := 0.5 - v[i].z
			if not quadros.has(s):
				quadros[s] = onde.call(s)
			var q: Transform3D = quadros[s]
			v[i] = q * Vector3(v[i].x, v[i].y - ALTO[tipo], 0)
			n[i] = q.basis * n[i]
		_monte(m, v, n, de[m][2], Transform2D(Vector2(1, 0), Vector2(0, longo), Vector2(0, _metro)) * (de[m][3] as PackedVector2Array))
	for k in range(1, 9):
		caminho.append(onde.call(k / 8.0).origin)
	_metro += longo


## Põe uma peça na linha. longo: quantos metros o metro dela virou.
func _juntar(nome: String, t: Transform3D, longo := 1.0) -> void:
	var giro := Transform3D(t.basis.orthonormalized(), Vector3.ZERO)
	var de: Dictionary = _peca(nome)
	for m: String in de:
		_monte(m, t * (de[m][0] as PackedVector3Array), giro * (de[m][1] as PackedVector3Array), de[m][2],
			Transform2D(Vector2(1, 0), Vector2(0, longo), Vector2(0, _metro)) * (de[m][3] as PackedVector2Array))


func _monte(m: String, v: PackedVector3Array, n: PackedVector3Array, c: PackedColorArray, uv: PackedVector2Array) -> void:
	if not _montes.has(m):
		_montes[m] = [PackedVector3Array(), PackedVector3Array(), PackedColorArray(), PackedVector2Array()]
	_montes[m][0].append_array(v)
	_montes[m][1].append_array(n)
	_montes[m][2].append_array(c)
	_montes[m][3].append_array(uv)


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
		malha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, l)
		malha.surface_set_material(malha.get_surface_count() - 1, _material(m))
	_montes.clear()
	var n := MeshInstance3D.new()
	n.mesh = malha
	add_child(n)


func _material(m: String) -> Material:
	if m in ["faz_correia", "faz_liquido"]:
		return _anda
	if m == "faz_vidro":
		if not _vidro:
			_vidro = ShaderMaterial.new()
			_vidro.shader = preload("res://prototipo/vidro.gdshader")
		return _vidro
	return Fazenda3D._mat[m]


## Uma peça aberta em listas, uma vez só: material -> [posições, normais, cores, uv]. O uv sai da cor (ver linhas.py).
static func _peca(nome: String) -> Dictionary:
	if _pecas.has(nome):
		return _pecas[nome]
	var r := {}
	var malha := Fazenda3D.malha("linhas/" + nome)
	for i in malha.get_surface_count():
		var l := malha.surface_get_arrays(i)
		var m := [PackedVector3Array(), PackedVector3Array(), PackedColorArray(), PackedVector2Array()]
		for k: int in l[Mesh.ARRAY_INDEX]:
			var c: Color = l[Mesh.ARRAY_COLOR][k]
			m[0].append(l[Mesh.ARRAY_VERTEX][k])
			m[1].append(l[Mesh.ARRAY_NORMAL][k])
			m[2].append(c)
			m[3].append(Vector2(c.g, c.r * 1.6 - 0.3))
		r[malha.surface_get_material(i).resource_name] = m
	_pecas[nome] = r
	return r
