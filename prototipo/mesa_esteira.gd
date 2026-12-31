class_name MesaEsteira
## A mesa de roletes quando dois ou mais encontros de esteira ficam colados: uma peça só, com o contorno de todos.
## Medidas e cores iguais às de esteira_mesa (junta_a, em producao/3d/blender/terceira.py).

const LADO := 0.53


## Junta os encontros que se encostam, na mesma altura: [[pontos], ...].
static func grupos(pontos: Array) -> Array:
	var l := []
	for p: Vector3 in pontos:
		var meu := [p]
		for g: Array in l.duplicate():
			if g.any(func(o: Vector3) -> bool: return absf(o.y - p.y) < 0.05 and maxf(absf(o.x - p.x), absf(o.z - p.z)) < LADO * 2.0):
				meu.append_array(g)
				l.erase(g)
		l.append(meu)
	return l


static func _contorno(g: Array) -> Array[PackedVector2Array]:
	var l: Array[PackedVector2Array] = []
	for p: Vector3 in g:
		var q := PackedVector2Array([Vector2(p.x - LADO, p.z - LADO), Vector2(p.x + LADO, p.z - LADO), Vector2(p.x + LADO, p.z + LADO), Vector2(p.x - LADO, p.z + LADO)])
		var resto: Array[PackedVector2Array] = []
		for o in l:
			var r := Geometry2D.merge_polygons(q, o)
			var fora := r.filter(func(x: PackedVector2Array) -> bool: return not Geometry2D.is_polygon_clockwise(x))
			if fora.size() == 1:
				q = fora[0]
			else:
				resto.append(o)
		resto.append(q)
		l = resto
	return l


## A malha, com o zero no primeiro encontro do grupo. Os pés descem até o chão.
static func criar(g: Array, de_lado := false) -> MeshInstance3D:
	var zero: Vector3 = g[0]
	var alto := zero.y
	var f := SurfaceTool.new()
	var m := SurfaceTool.new()
	f.begin(Mesh.PRIMITIVE_TRIANGLES)
	m.begin(Mesh.PRIMITIVE_TRIANGLES)
	for c in _contorno(g.map(func(p: Vector3) -> Vector3: return p - zero)):
		_laje(f, c, 0.46, 0.57, Color("2f8580"))
		_laje(f, _cresce(c, 0.0075), 0.519, 0.541, Color("f1e4c4"))
		_laje(f, _cresce(c, -0.04), 0.566, 0.578, Color("20282b"))
		var dentro := _cresce(c, -0.11)
		var r := Rect2(c[0], Vector2.ZERO)
		for p in c:
			r = r.expand(p)
		var ao_longo := Vector2(0, 1) if de_lado else Vector2(1, 0)      # os roletes ficam deitados nesta direção
		var passo := Vector2(1, 0) if de_lado else Vector2(0, 1)
		for i in range(floori(r.position.dot(passo) / 0.115), ceili(r.end.dot(passo) / 0.115) + 1):
			var reta := PackedVector2Array([passo * i * 0.115 + ao_longo * (r.position.dot(ao_longo) - 1.0), passo * i * 0.115 + ao_longo * (r.end.dot(ao_longo) + 1.0)])
			for t: PackedVector2Array in Geometry2D.intersect_polyline_with_polygon(reta, dentro):
				_rolete(m, t[0], t[-1], passo)
		for i in c.size():
			var a := (c[i] - c[i - 1]).normalized()
			var b := (c[(i + 1) % c.size()] - c[i]).normalized()
			if a.cross(b) > 0.5:      # só nos cantos de fora
				var p := c[i] - a * 0.04 + b * 0.04
				_caixa(f, Vector3(p.x, 0.6, p.y), Vector3(0.1, 0.17, 0.1), Color("f2b632"))
				p = c[i] - a * 0.12 + b * 0.12
				_caixa(f, Vector3(p.x, (0.48 - alto) / 2.0, p.y), Vector3(0.09, 0.48 + alto, 0.09), Color("4c5a5c"))
				_caixa(f, Vector3(p.x, 0.045 - alto, p.y), Vector3(0.18, 0.09, 0.18), Color("bdb7a9"))
	var malha := f.commit()
	m.commit(malha)
	Linha3D._peca("esteira_mesa")      # garante os materiais do jogo
	malha.surface_set_material(0, Fazenda3D._mat["faz_fosco"])
	malha.surface_set_material(1, Fazenda3D._mat["faz_metal"])
	if Linha3D.vivo:
		for i in 2:
			malha.surface_set_material(i, Linha3D.material_vivo())
	var n := MeshInstance3D.new()
	n.name = "corpo"
	n.mesh = malha
	return n


static func _cresce(c: PackedVector2Array, d: float) -> PackedVector2Array:
	var r := Geometry2D.offset_polygon(c, d, Geometry2D.JOIN_MITER)
	return r[0] if r else c


static func _tri(s: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, n: Vector3, cor: Color) -> void:
	if (b - a).cross(c - a).dot(n) > 0.0:      # o Godot mostra a face no sentido do relógio
		var t := b
		b = c
		c = t
	for p: Vector3 in [a, b, c]:
		s.set_color(cor)
		s.set_normal(n)
		if Linha3D.vivo:      # o que o acabamento lê: o gasto, onde cai o detalhe, a sombra e o tipo (ver acabamento.py)
			var aco := cor.is_equal_approx(Color("c3ccd0"))
			var claro := 0.3 if n.y < -0.5 else 0.72 if aco else 0.55 if cor.is_equal_approx(Color("20282b")) else 1.0
			s.set_color(Color(cor, 0.45))
			s.set_uv(Vector2(p.x if absf(n.x) < 0.7 else p.z, p.z if absf(n.y) > 0.7 else p.y) / Vector2(1.1, 0.62))
			s.set_uv2(Vector2(claro, -1.0 if aco else 1.0))
		s.add_vertex(p)


static func _laje(s: SurfaceTool, c: PackedVector2Array, y0: float, y1: float, cor: Color) -> void:
	var t := Geometry2D.triangulate_polygon(c)
	for i in range(0, t.size(), 3):
		var q := [c[t[i]], c[t[i + 1]], c[t[i + 2]]]
		_tri(s, Vector3(q[0].x, y1, q[0].y), Vector3(q[1].x, y1, q[1].y), Vector3(q[2].x, y1, q[2].y), Vector3.UP, cor)
		_tri(s, Vector3(q[0].x, y0, q[0].y), Vector3(q[1].x, y0, q[1].y), Vector3(q[2].x, y0, q[2].y), Vector3.DOWN, cor)
	var gira := -1.0 if Geometry2D.is_polygon_clockwise(c) else 1.0
	for i in c.size():
		var a := c[i]
		var b := c[(i + 1) % c.size()]
		var d := (b - a).normalized() * gira
		var n := Vector3(d.y, 0, -d.x)
		_tri(s, Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), n, cor)
		_tri(s, Vector3(a.x, y0, a.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y), n, cor)


static func _caixa(s: SurfaceTool, p: Vector3, t: Vector3, cor: Color) -> void:
	var q := Vector2(p.x, p.z)
	var h := Vector2(t.x, t.z) / 2.0
	_laje(s, PackedVector2Array([q - h, q + Vector2(h.x, -h.y), q + h, q + Vector2(-h.x, h.y)]), p.y - t.y / 2.0, p.y + t.y / 2.0, cor)


## A metade de cima de um rolo deitado de a até b.
static func _rolete(s: SurfaceTool, a: Vector2, b: Vector2, de_lado: Vector2) -> void:
	for i in 5:
		var q := []
		for g: float in [i * PI / 5.0, (i + 1) * PI / 5.0]:
			q.append(Vector3(de_lado.x, 0, de_lado.y) * cos(g) * 0.034 + Vector3(0, sin(g) * 0.034, 0))
		var n: Vector3 = (q[0] + q[1]).normalized()
		var de := Vector3(a.x, 0.585, a.y)
		var ate := Vector3(b.x, 0.585, b.y)
		_tri(s, de + q[0], ate + q[0], ate + q[1], n, Color("c3ccd0"))
		_tri(s, de + q[0], ate + q[1], de + q[1], n, Color("c3ccd0"))
