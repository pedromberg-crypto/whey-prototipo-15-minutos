class_name Gramado
extends Node3D
## O chão da fazenda: gramado florido, com terra e grama pisada em volta de cada construção, no tamanho dela.
## Quem usa diz o que está no chão, em "construido". Pôr, tirar ou mudar de lugar aparece sozinho.

const LADO := 128           # metros que o campo cobre, com o meio no zero
const PONTOS := 4           # do campo, por metro
const FUNDO := 2.5          # metros: mais longe que isto, a grama não sente a construção
const OLHA := 0.25          # segundos entre uma conferida e outra
const SOME := 42.0
## planta: [quantas por m2, menor, maior, só nas manchas acima de]
const CAMPO := {
	"media": [2.6, 0.7, 1.15, -1.0], "larga": [0.9, 0.7, 1.1, -0.1], "trevo": [0.7, 0.9, 1.4, 0.0],
	"margarida": [0.75, 0.8, 1.2, 0.12], "amarela": [0.6, 0.8, 1.2, 0.18], "lilas": [0.4, 0.8, 1.1, 0.2]}
## planta: [quantas por metro de contorno, de, até quantos metros da construção, menor, maior]
const VOLTA := {"curta": [6.0, 0.25, 1.1, 0.8, 1.3], "torrao": [0.8, 0.05, 0.2, 0.6, 1.0], "pedra": [0.25, 0.3, 0.8, 0.4, 0.8]}

## -> [[Transform2D do centro e do giro, Vector2 do tamanho]]. Tamanho com x negativo: círculo, com -x de raio.
var construido := func() -> Array: return []

var _img := Image.create(LADO * PONTOS, LADO * PONTOS, false, Image.FORMAT_R8)
var _tex: ImageTexture
var _materiais := {}
var _voltas := {}           # construção -> as plantas em volta dela, ou null
var _antes := []
var _espera := 0.0


func _init() -> void:
	_img.fill(Color.RED)
	_tex = ImageTexture.create_from_image(_img)


func _ready() -> void:
	var m := MeshInstance3D.new()
	var p := PlaneMesh.new()
	p.size = Vector2(100, 100)
	m.mesh = p
	m.material_override = material("chao")
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	_semear()
	_antes = construido.call()
	conferir()


func _process(dt: float) -> void:
	_espera -= dt
	if _espera <= 0.0:
		_espera = OLHA
		conferir()


## Abre a terra das construções novas e fecha a das que saíram. Espera a peça parar: na corda, ela muda a toda hora.
func conferir() -> void:
	var agora: Array = construido.call()
	for a: Array in _voltas.keys():
		if a not in agora:
			if _voltas[a]:
				_voltas[a].queue_free()
			_voltas.erase(a)
			_pintar(a)
	for a: Array in agora:
		if a in _antes and not _voltas.has(a):
			_voltas[a] = null
			_pintar(a)
			if a[1].x < 0.0 or minf(a[1].x, a[1].y) > 1.5:      # esteira e cano ficam só com a terra
				_voltas[a] = _em_volta(a)
	_antes = agora


func material(qual: String, com := {}) -> ShaderMaterial:
	var k := qual + str(com)
	if not _materiais.has(k):
		var s := ShaderMaterial.new()
		s.shader = load("res://scripts/%s.gdshader" % qual)
		s.set_shader_parameter("campo", _tex)
		for c: String in com:
			s.set_shader_parameter(c, com[c])
		_materiais[k] = s
	return _materiais[k]


## Metros de um ponto até a construção. Negativo: embaixo dela.
static func distancia(a: Array, p: Vector2) -> float:
	var t: Vector2 = a[1]
	var q: Vector2 = (a[0] as Transform2D).affine_inverse() * p
	if t.x < 0.0:
		return q.length() + t.x
	var v := q.abs() - t / 2.0
	return v.max(Vector2.ZERO).length() + minf(maxf(v.x, v.y), 0.0)


func _caixa(a: Array) -> Rect2:
	var t: Vector2 = a[1] if a[1].x >= 0.0 else Vector2.ONE * -2.0 * a[1].x
	return (a[0] as Transform2D) * Rect2(-t / 2.0, t)


## Refaz o campo em volta de uma construção que entrou ou saiu.
func _pintar(a: Array) -> void:
	var area := _caixa(a).grow(FUNDO + 0.25)
	var perto := _voltas.keys().filter(func(b: Array) -> bool: return _caixa(b).grow(FUNDO).intersects(area))
	var m := Vector2.ONE * LADO / 2.0
	var de := Vector2i(((area.position + m) * PONTOS).floor()).clampi(0, LADO * PONTOS)
	var ate := Vector2i(((area.end + m) * PONTOS).ceil()).clampi(0, LADO * PONTOS)
	for y in range(de.y, ate.y):
		for x in range(de.x, ate.x):
			var p := Vector2(x + 0.5, y + 0.5) / PONTOS - m
			var d := FUNDO
			for b: Array in perto:
				d = minf(d, distancia(b, p))
			_img.set_pixel(x, y, Color((maxf(d, -0.5) + 0.5) / 3.0, 0, 0))
	_tex.update(_img)


func _plantas(pai: Node3D, planta: String, ts: Array[Transform3D]) -> void:
	if ts.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = Fazenda3D.malha("gramado/" + planta)
	mm.instance_count = ts.size()
	for i in ts.size():
		mm.set_instance_transform(i, ts[i])
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = material("planta", {"some": SOME, "dura": planta in ["torrao", "pedra"]})
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.visibility_range_end = SOME + 8.0
	pai.add_child(n)


static func _em(r: RandomNumberGenerator, p: Vector2, menor: float, maior: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(menor, maior)), Vector3(p.x, 0, p.y))


## As plantas do campo, em blocos de 10 m: o bloco longe não é desenhado. O que cair em construção some no shader.
func _semear() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 11
	var manchas := FastNoiseLite.new()
	manchas.frequency = 0.09
	var salto := 0.0
	for planta: String in CAMPO:
		var q: Array = CAMPO[planta]
		salto += 37.0
		for b in 100:
			var canto := Vector2(b % 10, floorf(b / 10.0)) * 10.0 - Vector2(50, 50)
			var ts: Array[Transform3D] = []
			for i in int(q[0] * 100.0):
				var p := canto + Vector2(r.randf(), r.randf()) * 10.0
				if manchas.get_noise_2d(p.x + salto, p.y) > q[3]:
					ts.append(_em(r, p, q[1], q[2]))
			_plantas(self, planta, ts)


func _em_volta(a: Array) -> Node3D:
	var n := Node3D.new()
	add_child(n)
	var r := RandomNumberGenerator.new()
	r.seed = hash(a)
	var c := _contorno(a[1])
	for planta: String in VOLTA:
		var q: Array = VOLTA[planta]
		var ts: Array[Transform3D] = []
		for i in int(q[0] * c.get_baked_length()):
			var t := c.sample_baked_with_rotation(r.randf() * c.get_baked_length())
			ts.append(_em(r, a[0] * (t.origin - t.y * r.randf_range(q[1], q[2])), q[3], q[4]))
		_plantas(n, planta, ts)
	return n


## A linha em volta da construção, no sentido em que o lado de fora é -y.
static func _contorno(t: Vector2) -> Curve2D:
	var c := Curve2D.new()
	if t.x < 0.0:
		for i in 25:
			c.add_point(Vector2.from_angle(i * TAU / 24.0) * -t.x)
	else:
		for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1)]:
			c.add_point(q * t / 2.0)
	return c
