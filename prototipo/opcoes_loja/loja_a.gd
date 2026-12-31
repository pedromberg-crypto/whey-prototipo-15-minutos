class_name LojaA
extends RefCounted
## A. Três balcões: Construir, Melhorar e Ferramentas são páginas separadas. A lista à esquerda, o escolhido grande à direita.

const PAGINAS := ["Construir", "Melhorar", "Ferramentas"]
const X := 700.0
var o: OpcoesLoja


func _init(op: OpcoesLoja) -> void:
	o = op


func desenhar(c: Control) -> void:
	o.paginas(c, [["Construir", "casa"], ["Melhorar", "sobe"], ["Ferramentas", "balde"]])
	[_construir, _melhorar, _ferramentas][o.pagina].call(c)


func _linha(c: Control, chave: String, y: float, alto: float, foto: String, nome: String, e: Callable, dy := 0.0) -> void:
	if o.sel == chave:
		o.caixa(c, Rect2(36, y, 580, alto), Color(1, 1, 1, 0.15))
	var p := o.pe(c, foto, Vector2(70, y), Vector2(48, alto - 4))
	p.position.y = y + (alto - p.size.y) / 2
	o.tx(c, nome, 20, Vector2(108, y + alto / 2 - 13 + dy))
	o.alvo(c, chave, Rect2(36, y, 580, alto), e)


func _direita(c: Control, t: String, y: float, tam: int, cor: Color, peso := 700, x := 602.0) -> void:
	o.tx(c, t, tam, Vector2(x - 260, y), cor, peso, 260, HORIZONTAL_ALIGNMENT_RIGHT)


func _construir(c: Control) -> void:
	var y := 168.0
	for l in range(1, 7):
		var falta := o.faltam_potes(l)
		o.tx(c, "%d. %s" % [l + 1, o.LOTES[l][0]], 14, Vector2(48, y + 3), Color(Campo.FRACO, 0.85), 700)
		if falta:
			y += 24
			if o.sel == "l6":
				o.caixa(c, Rect2(36, y, 580, 42), Color(1, 1, 1, 0.15))
			o.ico(c, "cadeado", Vector2(58, y + 9), 23, Campo.FRACO)
			o.tx(c, "Lote fechado", 20, Vector2(108, y + 8), Campo.FRACO)
			_direita(c, "faltam %s potes" % Dados.milhar(falta), y + 9, 18, Campo.FRACO)
			o.alvo(c, "l%d" % l, Rect2(36, y, 580, 42))
			continue
		y += 23
		for i: int in o.do_lote(l):
			var x: Dictionary = o.cons[i]
			_linha(c, "c%d" % i, y, 38, x.fotos[x.n - 1], x.nome, o.construir.bind(i))
			if x.get("guardado"):
				_direita(c, "guardado", y + 8, 17, Campo.OURO_LETRA, 700, 480)
			else:
				_direita(c, "tem %d" % x.tem, y + 8, 17, Campo.FRACO, 600, 480)
			_direita(c, Dados.dinheiro(x.preco), y + 6, 20, Campo.OURO_LETRA if o.dinheiro >= x.preco else Color(Campo.FRACO, 0.75))
			y += 38
		y += 2
	if o.sel == "l6":
		_fechado(c)
		return
	var i := int(o.sel.substr(1))
	var x: Dictionary = o.cons[i]
	o.pe(c, x.fotos[x.n - 1], Vector2(1150, 560), Vector2(560, 370))
	o.tx(c, x.nome, 42, Vector2(X + 90, 580), Campo.CLARO, 800)
	var tem := "Você tem %d" % x.tem
	if x.get("guardado"):
		tem = "Você tem 1, guardado. Escolha o lugar com o martelo"
	o.tx(c, tem, 20, Vector2(X + 90, 634), Campo.OURO_LETRA, 700)
	o.tx(c, "Cada um, hoje", 15, Vector2(X + 90, 678), Campo.FRACO)
	o.tx(c, x.faz, 22, Vector2(X + 90, 698), Campo.CLARO, 700)
	if x.mel:
		var m: Array = x.mel[0]
		o.ico(c, "sobe", Vector2(X + 402, 681), 15, o.ROSCA)
		o.tx(c, "Se melhorar: %s" % m[1], 15, Vector2(X + 422, 678), Campo.FRACO)
		o.tx(c, o.quanto(m, 3), 22, Vector2(X + 402, 698), Campo.CLARO, 700)
	else:
		o.tx(c, "Já está no nível máximo", 15, Vector2(X + 402, 678), Campo.VERDE)
	_comprar(c, "Construir mais um", "mais", x.preco, o.construir.bind(i), 752)


func _comprar(c: Control, t: String, tipo: String, v: int, faz: Callable, y: float) -> void:
	o.preco(c, Vector2(X + 90, y), tipo, t, v, faz, 22, 0, "E")
	if o.dinheiro < v:
		o.tx(c, "Faltam %s" % Dados.dinheiro(v - o.dinheiro), 20, Vector2(X + 460, y + 6), Campo.FRACO, 700)


func _fechado(c: Control) -> void:
	o.pe(c, "fabrica/conteiner", Vector2(1150, 560), Vector2(520, 340), true)
	o.ico(c, "cadeado", Vector2(1112, 360), 76, Campo.CLARO)
	o.tx(c, "Exportação", 42, Vector2(X + 90, 580), Campo.CLARO, 800)
	o.tx(c, "Traz o contêiner: encomendas que pagam até o dobro", 20, Vector2(X + 90, 636))
	o.barra(c, Rect2(X + 90, 690, 560, 14), o.potes / 4000.0)
	o.tx(c, "Vendidos %s de 4.000 potes. Faltam %s." % [Dados.milhar(o.potes), Dados.milhar(o.faltam_potes(6))], 20, Vector2(X + 90, 716), Campo.OURO_LETRA, 700)


func _melhorar(c: Control) -> void:
	var y := 176.0
	var cheias := []
	for i in o.cons.size():
		var x: Dictionary = o.cons[i]
		if o.faltam_potes(x.lote):
			continue
		if not x.mel:
			cheias.append(x.nome)
			continue
		var m: Array = x.mel[0]
		_linha(c, "m%d" % i, y, 50, x.fotos[m[0] - 1], x.nome, o.melhorar.bind(i, "m%d" % i), -9)
		o.ico(c, "sobe", Vector2(38, y + 2), 19, o.ROSCA)
		o.tx(c, m[1], 14, Vector2(108, y + 27), Campo.FRACO)
		_direita(c, "+%d%%" % m[5], y + 13, 20, Campo.VERDE, 800, 470)
		_direita(c, Dados.dinheiro(m[6]), y + 13, 20, Campo.OURO_LETRA if o.dinheiro >= m[6] else Color(Campo.FRACO, 0.75))
		y += 52
	o.ico(c, "feito", Vector2(60, y + 14), 18, Campo.VERDE)
	o.tx(c, "No máximo: %s" % ", ".join(cheias), 17, Vector2(108, y + 11), Campo.VERDE)
	var i := int(o.sel.substr(1))
	var x: Dictionary = o.cons[i]
	if not x.mel:
		o.pe(c, x.fotos[-1], Vector2(1150, 560), Vector2(560, 370))
		o.tx(c, "%s no nível máximo" % x.nome, 42, Vector2(X + 90, 600), Campo.VERDE, 800)
		return
	var m: Array = x.mel[0]
	o.pe(c, x.fotos[x.n - 1], Vector2(930, 520), Vector2(270, 230)).modulate.a = 0.75
	o.pe(c, x.fotos[m[0] - 1], Vector2(1350, 520), Vector2(430, 340))
	var s := o.ico(c, "sobe", Vector2(1078, 390), 54, o.ROSCA)
	s.pivot_offset = Vector2(27, 27)
	s.rotation = PI / 2
	o.tx(c, "Hoje", 16, Vector2(830, 532), Campo.FRACO, 600, 200, HORIZONTAL_ALIGNMENT_CENTER)
	o.tx(c, "Depois", 16, Vector2(1250, 532), Campo.FRACO, 600, 200, HORIZONTAL_ALIGNMENT_CENTER)
	o.tx(c, "%s: %s" % [x.nome, m[1].to_lower()], 42, Vector2(X + 90, 580), Campo.CLARO, 800)
	o.tx(c, "De %s para %s" % [Dados.milhar(m[2]), o.quanto(m, 3)], 22, Vector2(X + 90, 640), Campo.CLARO, 700)
	o.tx(c, "+%d%%" % m[5], 20, Vector2(X + 90, 674), Campo.VERDE, 700)
	_comprar(c, "Melhorar", "sobe", m[6], o.melhorar.bind(i, "m%d" % i), 730)


func _ferramentas(c: Control) -> void:
	var y := 178.0
	o.tx(c, "O que você leva na mão", 14, Vector2(48, y), Color(Campo.FRACO, 0.85), 700)
	y += 26
	for f in 3:
		var x: Dictionary = o.fams[f]
		_linha(c, "f%d" % f, y, 62, x.v[x.n][2], x.nome, o.evoluir.bind(f))
		o.tx(c, x.v[x.n][0], 17, Vector2(190, y + 20), Campo.FRACO)
		if x.n < 3:
			var v: int = x.v[x.n + 1][4]
			_direita(c, Dados.dinheiro(v), y + 18, 20, Campo.OURO_LETRA if o.dinheiro >= v else Color(Campo.FRACO, 0.75))
		else:
			_direita(c, "No máximo", y + 19, 18, Campo.VERDE)
		y += 64
	y += 30
	o.tx(c, "O seu jeito de ordenhar", 14, Vector2(48, y), Color(Campo.FRACO, 0.85), 700)
	y += 26
	for i in 2:
		var x: Dictionary = o.voce[i]
		_linha(c, "v%d" % i, y, 54, x.foto, x.nome, o.aprender.bind(i))
		if x.tem:
			_direita(c, "Você já tem", y + 15, 18, Campo.VERDE)
		else:
			_direita(c, Dados.dinheiro(x.preco), y + 14, 20, Campo.OURO_LETRA if o.dinheiro >= x.preco else Campo.FRACO)
		y += 56
	var k := int(o.sel.substr(1))
	if o.sel[0] == "v":
		var x: Dictionary = o.voce[k]
		o.pe(c, x.foto, Vector2(1150, 540), Vector2(300, 300))
		o.tx(c, x.nome, 42, Vector2(X + 90, 580), Campo.CLARO, 800)
		o.tx(c, x.diz, 21, Vector2(X + 90, 636))
		if x.tem:
			o.ico(c, "feito", Vector2(X + 90, 688), 24, Campo.VERDE)
			o.tx(c, "Você já tem", 22, Vector2(X + 124, 684), Campo.VERDE, 700)
		else:
			_comprar(c, "Comprar", "mais", x.preco, o.aprender.bind(k), 690)
		return
	var x: Dictionary = o.fams[k]
	for i in 4:
		var q: Array = x.v[i]
		var m := Vector2(778 + i * 214, 500)
		var r := o.pe(c, q[2], m, Vector2(190, 210) * q[3], i > x.n + 1)
		if i < x.n:
			r.modulate.a = 0.55
		if i < 3:
			o.caixa(c, Rect2(m.x + 24, 529, 166, 4), Campo.OURO if i < x.n else Color(1, 1, 1, 0.25), 2)
		o.caixa(c, Rect2(m.x - 13, 518, 26, 26), Campo.OURO if i == x.n else Campo.BREU, 13, Campo.OURO if i <= x.n else Color(1, 1, 1, 0.4), 3)
		if i < x.n:
			o.ico(c, "feito", Vector2(m.x - 7, 524), 14, Campo.OURO)
		o.tx(c, q[0], 17, Vector2(m.x - 104, 552), Campo.CLARO if i <= x.n + 1 else Color(Campo.FRACO, 0.8), 700, 208, HORIZONTAL_ALIGNMENT_CENTER)
		o.tx(c, ["Já teve", "Em uso", "Próxima", "Depois"][0 if i < x.n else 1 if i == x.n else 2 if i == x.n + 1 else 3], 15, Vector2(m.x - 104, 576), Campo.OURO_LETRA if i == x.n else Campo.FRACO, 700, 208, HORIZONTAL_ALIGNMENT_CENTER)
	if x.n < 3:
		var q: Array = x.v[x.n + 1]
		o.tx(c, q[0], 42, Vector2(X + 90, 628), Campo.CLARO, 800)
		o.tx(c, "De %d para %d %s em cada viagem" % [x.v[x.n][1], q[1], x.un], 21, Vector2(X + 90, 684))
		_comprar(c, "Comprar", "mais", q[4], o.evoluir.bind(k), 734)
