class_name LojaB
extends RefCounted
## B. A prateleira: as máquinas ficam nas tábuas da venda. Em cada uma, duas etiquetas: a dourada constrói outra, a creme melhora.

const PAGINAS := ["Máquinas", "Ferramentas"]
const ALTO := 216.0
var o: OpcoesLoja


func _init(op: OpcoesLoja) -> void:
	o = op


## Uma tábua, com a beira clara, e os suportes embaixo.
func _tabua(c: Control, x: float, y: float, w: float) -> void:
	for s: float in [0.02, 0.98]:
		var p := Polygon2D.new()
		var m := x + w * s
		p.polygon = [Vector2(m - 9, y + 16), Vector2(m + 9, y + 16), Vector2(m + 4, y + 50), Vector2(m - 4, y + 50)]
		p.color = o.MADEIRA_ESC
		c.add_child(p)
	var t := Polygon2D.new()
	t.polygon = [Vector2(x + 14, y - 12), Vector2(x + w - 14, y - 12), Vector2(x + w, y), Vector2(x, y)]
	t.color = o.MADEIRA_CLARA
	c.add_child(t)
	o.caixa(c, Rect2(x, y, w, 17), o.MADEIRA, 0)
	o.caixa(c, Rect2(x, y + 14, w, 5), o.MADEIRA_ESC, 0)


func _luz(c: Control, r: Rect2) -> void:
	o.caixa(c, r, Color(1, 1, 1, 0.13), 10)


func _fio(c: Control, x: float, y: float) -> void:
	o.caixa(c, Rect2(x, y + 12, 2, 16), Color(o.ROSCA, 0.7), 0)


func desenhar(c: Control) -> void:
	o.paginas(c, [["Máquinas", "casa"], ["Ferramentas", "balde"]])
	if o.pagina == 0:
		_maquinas(c)
	else:
		_ferramentas(c)


func _maquinas(c: Control) -> void:
	# o que quer dizer cada etiqueta
	var g := Campo.linha(c, 7)
	g.position = Vector2(1070, 116)
	for q: Array in [["mais", Campo.OURO, "construir mais um"], ["sobe", o.ROSCA, "melhorar"]]:
		var p := o.caixa(g, Rect2(0, 0, 26, 24), q[1], 6)
		p.custom_minimum_size = Vector2(26, 24)
		o.ico(p, q[0], Vector2(5, 4), 16, Campo.BREU)
		Campo.texto(g, q[2] + "    ", 17, Campo.FRACO, 600, false)
	var janela := Control.new()
	janela.clip_contents = true
	c.add_child(janela)
	janela.position = Vector2(0, 164)
	janela.size = Vector2(o.size.x, o.size.y - 267)
	var r := Control.new()
	janela.add_child(r)
	r.size = Vector2(o.size.x, ALTO * 4)
	var fila := 0 if o.sel[0] == "c" and int(o.sel.substr(1)) < 4 else 1 if o.sel[0] == "c" and int(o.sel.substr(1)) < 8 else 2
	if o.sel == "l6":
		fila = 3
	o.rolagem = ALTO if fila == 3 else 0.0
	r.position.y = -o.rolagem
	r.mouse_filter = Control.MOUSE_FILTER_PASS
	r.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			r.position.y = clampf(r.position.y + (60 if e.button_index == MOUSE_BUTTON_WHEEL_UP else -60), -ALTO, 0)
			o.rolagem = -r.position.y)
	var W := (o.size.x - 84) / 4
	for l in range(1, 6):
		var y: float = [0, 0, 1, 1, 2][l - 1] * ALTO + 160
		if l in [1, 3, 5]:
			_tabua(r, 36, y, o.size.x - 72)
		var x0: float = 42 + (W * 2 if l in [2, 4] else 0.0)
		var ids := o.do_lote(l)
		for k in ids.size():
			_maquina(r, ids[k], x0 + k * W, y, W)
		o.tx(r, "%d. %s" % [l + 1, o.LOTES[l][0]], 14, Vector2(x0 + 16, y - 157), Color(Campo.FRACO, 0.8), 700)
	_fechado(r, 3 * ALTO + 160)
	if o.sel != "l6":      # o lote que vem, sempre à vista
		var h := Campo.linha(c, 9)
		h.position = Vector2(1070, o.size.y - 66)
		Campo.imagem(h, o.icones.cadeado, Vector2(20, 20)).modulate = Campo.FRACO
		Campo.texto(h, "Próxima prateleira: Exportação, faltam %s potes" % Dados.milhar(o.faltam_potes(6)), 18, Campo.FRACO, 600, false)
	if o.sel[0] == "c":
		_embaixo(c, int(o.sel.substr(1)))


func _maquina(r: Control, i: int, x: float, y: float, w: float) -> void:
	var q: Dictionary = o.cons[i]
	var esta := o.sel == "c%d" % i
	if esta:
		_luz(r, Rect2(x + 2, y - 138, w - 8, 190))
	o.alvo(r, "c%d" % i, Rect2(x, y - 160, w, 170), o.construir.bind(i), o.melhorar.bind(i))
	o.pe(r, q.fotos[q.n - 1], Vector2(x + 92, y - 1), Vector2(160, 134) * (1.07 if esta else 1.0))
	o.tx(r, q.nome, 20, Vector2(x + 184, y - 118), Campo.CLARO, 700)
	o.tx(r, q.faz, 16, Vector2(x + 184, y - 90), Campo.CLARO, 600, w - 190)
	if q.get("guardado"):
		o.ico(r, "caixa", Vector2(x + 184, y - 60), 17, Campo.OURO_LETRA)
		o.tx(r, "1 guardado", 16, Vector2(x + 207, y - 62), Campo.OURO_LETRA, 700)
	else:
		o.tx(r, "você tem %d" % q.tem, 16, Vector2(x + 184, y - 63), Campo.OURO_LETRA, 700)
	# os níveis: cheio é o que já tem
	for k in q.max:
		if q.max > 1:
			o.caixa(r, Rect2(x + 185 + k * 20, y - 32, 15, 7), o.ROSCA if k < q.n else Color(1, 1, 1, 0.26), 2)
	_fio(r, x + 40, y)
	o.preco(r, Vector2(x + 14, y + 24), "mais", "", q.preco, o.construir.bind(i), 16)
	if q.mel:
		var m: Array = q.mel[0]
		_fio(r, x + 210, y)
		o.preco(r, Vector2(x + 154, y + 24), "sobe", "+%d%%" % m[5], m[6], o.melhorar.bind(i), 16)
	else:
		o.ico(r, "feito", Vector2(x + 160, y + 31), 16, Campo.VERDE)
		o.tx(r, "nível máximo", 16, Vector2(x + 182, y + 28), Campo.VERDE, 700)


func _embaixo(c: Control, i: int) -> void:
	var q: Dictionary = o.cons[i]
	var v := Campo.coluna(c, 2)
	v.position = Vector2(330, o.size.y - 84)
	for t: Array in [["E", "Construir mais um %s: %s" % [q.nome.to_lower(), "faltam %s" % Dados.dinheiro(q.preco - o.dinheiro) if q.preco > o.dinheiro else "+" + q.faz.trim_prefix("+")]]] + ([["R", "%s: de %s para %s%s" % [q.mel[0][1], Dados.milhar(q.mel[0][2]), o.quanto(q.mel[0], 3), ", faltam %s" % Dados.dinheiro(q.mel[0][6] - o.dinheiro) if q.mel[0][6] > o.dinheiro else ""]]] if q.mel else []):
		var h := Campo.linha(v, 10)
		Campo.tecla(h, t[0], 15)
		Campo.texto(h, t[1], 18, Campo.CLARO, 600, false)


## A prateleira fechada: um pano por cima do que vem.
func _fechado(r: Control, y: float) -> void:
	var w := o.size.x - 72
	if o.sel == "l6":
		_luz(r, Rect2(30, y - 158, w + 12, 212))
	_tabua(r, 36, y, w)
	o.pe(r, "fabrica/conteiner", Vector2(348, y - 1), Vector2(330, 118), true)
	var cores := [Color("a4532f"), Color("efe6d2")]
	var n := 22
	var pw := 600.0 / n
	for k in n:      # o pano listrado da venda, preso na tábua de cima
		var p := Polygon2D.new()
		var x := 48 + k * pw
		var h1 := 44 + 8 * sin(k * 0.9)
		var h2 := 44 + 8 * sin((k + 1) * 0.9)
		p.polygon = [Vector2(x, y - 144), Vector2(x + pw, y - 144), Vector2(x + pw, y - 144 + h2), Vector2(x + pw / 2, y - 136 + (h1 + h2) / 2), Vector2(x, y - 144 + h1)]
		p.color = cores[k % 2].darkened(0.12 * (k % 3))
		r.add_child(p)
	o.ico(r, "cadeado", Vector2(690, y - 122), 38, Campo.CLARO)
	o.tx(r, "7. Exportação", 30, Vector2(744, y - 126), Campo.CLARO, 800)
	o.tx(r, "Traz o contêiner: encomendas que pagam até o dobro", 18, Vector2(690, y - 80))
	o.barra(r, Rect2(690, y - 44, 420, 12), o.potes / 4000.0)
	o.tx(r, "faltam %s potes vendidos" % Dados.milhar(o.faltam_potes(6)), 18, Vector2(1126, y - 51), Campo.OURO_LETRA, 700)
	o.alvo(r, "l6", Rect2(36, y - 160, w, 210))


func _ferramentas(c: Control) -> void:
	var w := 1130.0
	for f in 3:
		var x: Dictionary = o.fams[f]
		var y := 336.0 + f * 222
		var esta := o.sel == "f%d" % f
		if esta:
			_luz(c, Rect2(30, y - 160, w + 12, 212))
		_tabua(c, 36, y, w)
		o.tx(c, x.nome, 24, Vector2(56, y - 92), Campo.CLARO, 800)
		o.tx(c, "leva %d %s" % [x.v[x.n][1], x.un], 16, Vector2(56, y - 60), Campo.OURO_LETRA, 700)
		o.alvo(c, "f%d" % f, Rect2(36, y - 160, w, 212), o.evoluir.bind(f))
		for i in 4:
			var q: Array = x.v[i]
			var m := 310.0 + i * 236
			var r := o.pe(c, q[2], Vector2(m, y - 1), Vector2(150, 124) * q[3], i > x.n + 1)
			if i < x.n:
				r.modulate.a = 0.5
			if i:
				var s := o.ico(c, "sobe", Vector2(m - 130, y - 62), 20, o.ROSCA if i <= x.n + 1 else Color(1, 1, 1, 0.3))
				s.pivot_offset = Vector2(10, 10)
				s.rotation = PI / 2
			if i == x.n:
				_fio(c, m - 1, y)
				var e := Campo.texto(c, "em uso", 16, Campo.BREU, 800, false)
				var b := StyleBoxFlat.new()
				b.bg_color = Campo.VERDE
				b.set_corner_radius_all(7)
				b.content_margin_left = 12
				b.content_margin_right = 12
				b.content_margin_top = 3
				b.content_margin_bottom = 4
				e.add_theme_stylebox_override("normal", b)
				e.position = Vector2(m - 38, y + 24)
			elif i == x.n + 1:
				_fio(c, m - 1, y)
				var b := o.preco(c, Vector2(m, y + 24), "mais", "leva %d" % q[1], q[4], o.evoluir.bind(f), 16)
				b.position.x = m - b.size.x / 2
			else:
				o.tx(c, "já teve" if i < x.n else "%d %s" % [q[1], x.un], 15, Vector2(m - 100, y + 26), Color(Campo.FRACO, 0.8), 600, 200, HORIZONTAL_ALIGNMENT_CENTER)
	# o que melhora em você fica em um quadro, fora das prateleiras
	o.caixa(c, Rect2(1216, 178, 386, 594), Color(o.MADEIRA_ESC, 0.55), 4, o.MADEIRA, 9)
	o.tx(c, "Melhora em você", 22, Vector2(1246, 200), Campo.CLARO, 800)
	for i in 2:
		var x: Dictionary = o.voce[i]
		var y := 244.0 + i * 262
		if o.sel == "v%d" % i:
			_luz(c, Rect2(1230, y - 2, 358, 254))
		o.alvo(c, "v%d" % i, Rect2(1230, y, 358, 250), o.aprender.bind(i))
		o.pe(c, x.foto, Vector2(1310, y + 128), Vector2(116, 116))
		o.tx(c, x.nome, 20, Vector2(1392, y + 54), Campo.CLARO, 700)
		o.tx(c, x.diz, 16, Vector2(1250, y + 144), Campo.CLARO, 600, 320)
		if x.tem:
			o.ico(c, "feito", Vector2(1250, y + 207), 18, Campo.VERDE)
			o.tx(c, "você já tem", 17, Vector2(1274, y + 203), Campo.VERDE, 700)
		else:
			o.preco(c, Vector2(1250, y + 200), "mais", "", x.preco, o.aprender.bind(i), 17)
