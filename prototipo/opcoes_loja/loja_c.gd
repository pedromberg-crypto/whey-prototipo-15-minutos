class_name LojaC
extends RefCounted
## C. A estrada: os 7 lotes são paradas de um caminho só. A parada escolhida abre embaixo, com cada máquina e os galhos de melhoria.
## As ferramentas são três escadas: o degrau mostra o quanto cabe.

const PAGINAS := ["Fábrica", "Ferramentas"]
const TERRA := Color("a8792c")
var o: OpcoesLoja


func _init(op: OpcoesLoja) -> void:
	o = op


func desenhar(c: Control) -> void:
	o.paginas(c, [["Fábrica", "casa"], ["Ferramentas", "balde"]])
	if o.pagina:
		_escadas(c)
	else:
		_estrada(c)


func _parada(l: int) -> Vector2:
	return Vector2(142 + l * 226, 336 + 24 * sin(l * 1.9 + 0.6))


func _curva(ate: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in int(ate * 40) + 1:
		var l := i / 40.0
		p.append(Vector2(142 + l * 226, 336 + 24 * sin(l * 1.9 + 0.6)))
	return p


func _risco(c: Control, p: PackedVector2Array, w: float, cor: Color) -> void:
	var l := Line2D.new()
	l.points = p
	l.width = w
	l.default_color = cor
	l.joint_mode = Line2D.LINE_JOINT_ROUND
	l.begin_cap_mode = Line2D.LINE_CAP_ROUND
	l.end_cap_mode = Line2D.LINE_CAP_ROUND
	l.antialiased = true
	c.add_child(l)


func _estrada(c: Control) -> void:
	var lote := int(o.sel.substr(1)) if o.sel[0] == "l" else o.cons[int(o.sel.substr(1))].lote as int
	var chegou := 5.0 + (o.potes - 1200) / 2800.0
	_risco(c, _curva(6), 26, Color(o.MADEIRA_ESC, 0.9))
	_risco(c, _curva(chegou), 26, TERRA)
	_risco(c, _curva(chegou), 5, Campo.OURO)
	for l in 7:
		var p := _parada(l)
		var fechado := o.faltam_potes(l) > 0
		var esta := l == lote
		var ids := o.do_lote(l)
		var fs: Array = ["inicio/panela"] if not ids else ids.map(func(i: int) -> String: return o.cons[i].fotos[o.cons[i].n - 1]).slice(0, 2)
		if esta:
			o.caixa(c, Rect2(p.x - 110, 172, 220, 250), Color(1, 1, 1, 0.12), 10)
		if not ids:
			o.pe(c, "balde", p + Vector2(0, -24), Vector2(80, 80))
		for k in fs.size() if ids else 0:
			o.pe(c, fs[k], p + Vector2(0 if fs.size() == 1 else -46 + k * 92, -22), Vector2(150 if fs.size() == 1 else 92, 92), fechado)
		o.caixa(c, Rect2(p - Vector2(19, 19), Vector2(38, 38)), Campo.BREU if fechado else Campo.OURO, 19, Color(Campo.FRACO, 0.7) if fechado else Campo.BREU, 3)
		if fechado:
			o.ico(c, "cadeado", p - Vector2(9, 10), 18, Campo.FRACO)
		else:
			o.tx(c, str(l + 1), 20, p - Vector2(19, 14), Campo.BREU, 800, 38, HORIZONTAL_ALIGNMENT_CENTER)
		o.tx(c, o.LOTES[l][0], 17, Vector2(p.x - 110, p.y + 21), Campo.CLARO if not fechado else Campo.FRACO, 700, 220, HORIZONTAL_ALIGNMENT_CENTER)
		var n := ids.filter(func(i: int) -> bool: return not fechado and (o.dinheiro >= o.cons[i].preco or o.cons[i].mel and o.dinheiro >= o.cons[i].mel[0][6])).size()
		var t := "faltam %s potes" % Dados.milhar(o.faltam_potes(l)) if fechado else "%d para comprar" % n if n else "completo" if not ids else ""
		o.tx(c, t, 15, Vector2(p.x - 110, p.y + 43), Campo.VERDE if t == "completo" else Campo.OURO_LETRA, 700, 220, HORIZONTAL_ALIGNMENT_CENTER)
		o.alvo(c, "l%d" % l, Rect2(p.x - 110, 172, 220, 250))
	var aqui: Vector2 = _curva(chegou)[-1]
	o.ico(c, "aqui", aqui - Vector2(17, 38), 34, Campo.CLARO)
	o.tx(c, "%s potes" % Dados.milhar(o.potes), 15, aqui + Vector2(-60, -60), Campo.CLARO, 700, 120, HORIZONTAL_ALIGNMENT_CENTER)
	# a parada escolhida
	if o.faltam_potes(lote):
		o.pe(c, "fabrica/conteiner", Vector2(330, 760), Vector2(420, 240), true)
		o.ico(c, "cadeado", Vector2(298, 610), 62, Campo.CLARO)
		o.tx(c, "7. Exportação", 42, Vector2(620, 520), Campo.CLARO, 800)
		o.tx(c, "Traz o contêiner: encomendas que pagam até o dobro", 20, Vector2(620, 578))
		o.barra(c, Rect2(620, 632, 620, 14), o.potes / 4000.0)
		o.tx(c, "Vendidos %s de 4.000 potes. Faltam %s." % [Dados.milhar(o.potes), Dados.milhar(o.faltam_potes(6))], 20, Vector2(620, 658), Campo.OURO_LETRA, 700)
		return
	var ids := o.do_lote(lote)
	if not ids:
		o.tx(c, "O quintal: panela e ferramentas. As ferramentas ficam na outra página.", 20, Vector2(60, 480))
		return
	o.ico(c, "casa", Vector2(60, 443), 22, Campo.OURO_LETRA)
	o.tx(c, "Construir", 20, Vector2(90, 440), Campo.OURO_LETRA, 800)
	o.ico(c, "sobe", Vector2(812, 443), 22, o.ROSCA)
	o.tx(c, "Melhorar", 20, Vector2(842, 440), o.ROSCA, 800)
	var alto := 88.0 if ids.size() > 2 else 150.0
	for k in ids.size():
		_galho(c, ids[k], 474 + k * alto, alto)


func _galho(c: Control, i: int, y: float, h: float) -> void:
	var q: Dictionary = o.cons[i]
	var m := y + h / 2
	if o.sel == "c%d" % i:
		o.caixa(c, Rect2(36, y + 2, o.size.x - 72, h - 4), Color(1, 1, 1, 0.12), 10)
	o.alvo(c, "c%d" % i, Rect2(36, y, o.size.x - 72, h), o.construir.bind(i), o.melhorar.bind(i))
	o.pe(c, q.fotos[q.n - 1], Vector2(130, y + h - 6), Vector2(160, h - 12))
	o.tx(c, q.nome, 21, Vector2(232, m - 38), Campo.CLARO, 700)
	o.tx(c, q.faz, 17, Vector2(232, m - 11))
	o.tx(c, "1 guardado" if q.get("guardado") else "você tem %d" % q.tem, 16, Vector2(232, m + 12), Campo.OURO_LETRA, 700)
	var b := o.preco(c, Vector2(500, m - 17), "mais", "", q.preco, o.construir.bind(i), 19, 0, "E" if o.sel == "c%d" % i else "")
	if q.preco > o.dinheiro:
		b.position.y -= 12
		o.tx(c, "faltam %s" % Dados.dinheiro(q.preco - o.dinheiro), 15, Vector2(502, m + 12), Campo.FRACO)
	# o galho dos níveis
	o.caixa(c, Rect2(818, m - 17, 34, 34), o.ROSCA, 17)
	o.tx(c, str(q.n), 18, Vector2(818, m - 13), Campo.BREU, 800, 34, HORIZONTAL_ALIGNMENT_CENTER)
	if not q.mel:
		o.ico(c, "feito", Vector2(866, m - 9), 18, Campo.VERDE)
		o.tx(c, "nível máximo", 18, Vector2(890, m - 13), Campo.VERDE, 700)
	for k: int in mini(q.mel.size(), 2):
		var w: Array = q.mel[k]
		var x := 902.0 + k * 350
		var g := minf(h - 14, 104)
		_risco(c, PackedVector2Array([Vector2(860 if k == 0 else x - 54, m), Vector2(x - 6, m)]), 4, Color(o.ROSCA, 0.8 if k == 0 else 0.35))
		var f := o.pe(c, q.fotos[w[0] - 1], Vector2(x + 42, m + g / 2), Vector2(84, g))
		if k:
			f.modulate.a = 0.45
		o.tx(c, w[1], 18, Vector2(x + 96, m - 38), Campo.CLARO if k == 0 else Campo.FRACO, 700)
		o.tx(c, "%s para %s  +%d%%" % [Dados.milhar(w[2]), Dados.milhar(w[3]), w[5]], 16, Vector2(x + 96, m - 14), Campo.VERDE if k == 0 else Color(Campo.FRACO, 0.85), 700)
		if k == 0:
			o.preco(c, Vector2(x + 94, m + 9), "sobe", "", w[6], o.melhorar.bind(i), 16, 0, "R" if o.sel == "c%d" % i else "")
		else:
			o.tx(c, "depois, %s" % Dados.dinheiro(w[6]), 16, Vector2(x + 96, m + 10), Color(Campo.FRACO, 0.85))


func _escadas(c: Control) -> void:
	for f in 3:
		var x: Dictionary = o.fams[f]
		var x0 := 48.0 + f * 526
		if o.sel == "f%d" % f:
			o.caixa(c, Rect2(x0 - 12, 170, 516, 474), Color(1, 1, 1, 0.12), 10)
		o.tx(c, x.nome, 28, Vector2(x0 + 6, 180), Campo.CLARO, 800)
		o.tx(c, "%s, em uso" % x.v[x.n][0], 17, Vector2(x0 + 6, 214), Campo.OURO_LETRA, 700)
		o.alvo(c, "f%d" % f, Rect2(x0 - 12, 170, 516, 474), o.evoluir.bind(f))
		for i in 4:
			var q: Array = x.v[i]
			var h := 84.0 + i * 48
			var r := Rect2(x0 + i * 122, 560 - h, 122, h)
			o.caixa(c, r, TERRA.darkened(0.1) if i <= x.n else Color(o.MADEIRA_ESC, 0.75), 0)
			o.caixa(c, Rect2(r.position, Vector2(122, 7)), Campo.OURO if i <= x.n else Color(o.MADEIRA_CLARA, 0.7), 0)
			var p := o.pe(c, q[2], r.position + Vector2(61, 1), Vector2(116, 98) * q[3], i > x.n + 1)
			if i < x.n:
				p.modulate.a = 0.55
			o.tx(c, str(q[1]), 26, Vector2(r.position.x, 521), Campo.CLARO, 800, 122, HORIZONTAL_ALIGNMENT_CENTER)
			if i < x.n:
				o.ico(c, "feito", r.position + Vector2(52, 13), 18, Campo.CLARO)
			elif i == x.n:
				o.ico(c, "aqui", r.position + Vector2(49, 12), 24, Campo.CLARO)
		if x.n < 3:
			var q: Array = x.v[x.n + 1]
			var b := o.preco(c, Vector2(x0 + 4, 584), "mais", q[0], q[4], o.evoluir.bind(f), 18, 0, "E" if o.sel == "f%d" % f else "")
			if q[4] > o.dinheiro:
				o.tx(c, "faltam %s" % Dados.dinheiro(q[4] - o.dinheiro), 15, b.position + Vector2(b.size.x + 12, 8), Campo.FRACO)
		else:
			o.tx(c, "No máximo", 18, Vector2(x0 + 6, 590), Campo.VERDE, 700)
	o.tx(c, "Melhora em você", 20, Vector2(54, 668), Campo.CLARO, 800)
	for i in 2:
		var x: Dictionary = o.voce[i]
		var x0 := 48.0 + i * 700
		if o.sel == "v%d" % i:
			o.caixa(c, Rect2(x0 - 12, 700, 680, 92), Color(1, 1, 1, 0.12), 10)
		o.alvo(c, "v%d" % i, Rect2(x0 - 12, 700, 680, 92), o.aprender.bind(i))
		o.pe(c, x.foto, Vector2(x0 + 44, 784), Vector2(78, 76))
		o.tx(c, x.nome, 20, Vector2(x0 + 104, 718), Campo.CLARO, 700)
		o.tx(c, x.diz, 17, Vector2(x0 + 104, 746))
		if x.tem:
			o.ico(c, "feito", Vector2(x0 + 520, 737), 18, Campo.VERDE)
			o.tx(c, "você já tem", 17, Vector2(x0 + 544, 733), Campo.VERDE, 700)
		else:
			o.preco(c, Vector2(x0 + 540, 730), "mais", "", x.preco, o.aprender.bind(i), 18)
