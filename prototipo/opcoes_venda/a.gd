extends "res://prototipo/opcoes_venda/base.gd"
## A. Prateleira e balcão: na prateleira, só foto e nome. Tudo o mais fica no balcão, e só da escolhida.

const LARGO := 1070.0
const BALCAO := Rect2(1146, 108, 448, 700)


func _maquinas() -> void:
	var ts := _tabuas()
	var alto := 162.0
	var w := LARGO / 4.0
	for i in ts.size():
		var y := 178.0 + i * alto + 104.0
		var aberta: bool = jogo.livre or _aberta(ts[i])
		_tabua_fina(_cena, 40, y, LARGO)
		if not aberta:
			_alvo(_cena, "l%d" % i, Rect2(40, y - 112, LARGO, 150))
			if sel == "l%d" % i:
				_luz(_cena, Rect2(40, y - 112, LARGO, 154))
		for k in ts[i][1].size():
			var m: String = ts[i][1][k]
			var x: float = 40 + k * w
			var q := maquina(m)
			var esta := sel == "c" + m
			if esta:
				_caixa(_cena, Rect2(x + 6, y - 110, w - 12, 150), Color(1, 1, 1, 0.12), 10, Campo.OURO, 3)
			var fechada: bool = not aberta or q.espera != ""
			_pe(_cena, q.foto, Vector2(x + w / 2, y + 1), Vector2(150, 98), fechada)
			_tx(_cena, q.nome, 18, Vector2(x, y + 11), Campo.OURO_LETRA if esta else Color(Campo.FRACO, 0.6) if fechada else Campo.CLARO, 700, w, HORIZONTAL_ALIGNMENT_CENTER)
			if q.tem:
				_caixa(_cena, Rect2(x + w - 58, y - 102, 38, 28), Color(1, 1, 1, 0.14), 14)
				_tx(_cena, str(q.tem), 17, Vector2(x + w - 58, y - 101), Campo.CLARO, 800, 38, HORIZONTAL_ALIGNMENT_CENTER)
			if aberta:
				_alvo(_cena, "c" + m, Rect2(x, y - 116, w, 156), construir.bind(m), melhorar.bind(m))
	_caixa(_cena, BALCAO, CARTAO, 14)
	if sel[0] == "l":
		_balcao_fechado(ts[int(sel.substr(1))])
	else:
		_balcao(sel.substr(1))


func _balcao(m: String) -> void:
	var q := maquina(m)
	var x := BALCAO.position.x
	_pe(_cena, q.foto, Vector2(x + 224, 336), Vector2(330, 200), q.espera != "")
	_tabua_fina(_cena, x + 40, 336, 368)
	_tx(_cena, q.nome, 34, Vector2(x + 40, 364), Campo.CLARO, 800)
	_tx(_cena, q.faz, 20, Vector2(x + 40, 410), Campo.CLARO, 600, 368)
	if q.espera:
		_ico(_cena, "cadeado", Vector2(x + 40, 520), 26, Campo.OURO_LETRA)
		_tx(_cena, q.espera, 20, Vector2(x + 76, 518), Campo.OURO_LETRA, 700, 330)
		return
	_tx(_cena, _quantas(q), 18, Vector2(x + 40, 466), Campo.OURO_LETRA, 700)
	if q.tem and q.niveis > 1:
		_niveis(_cena, q, Vector2(x + 40, 510))
	if q.mais:
		_botao(_cena, Rect2(x + 60, 580, 368, 76), "mais", "Construir", "mais uma" if q.tem else "a primeira", q.mais, construir.bind(m), "E")
	if q.sobe:
		_botao(_cena, Rect2(x + 60, 672, 368, 76), "sobe", "Melhorar", q.sobe.texto, q.sobe, melhorar.bind(m), "R")
	elif q.tem and q.niveis > 1:
		_ico(_cena, "feito", Vector2(x + 62, 698), 22, Campo.VERDE)
		_tx(_cena, "Já está no nível máximo", 19, Vector2(x + 94, 695), Campo.VERDE, 700)


func _balcao_fechado(t: Array) -> void:
	var x := BALCAO.position.x + 40
	_ico(_cena, "cadeado", Vector2(x, 180), 60, Campo.CLARO)
	_tx(_cena, t[0], 34, Vector2(x, 262), Campo.CLARO, 800)
	_tx(_cena, t[2], 21, Vector2(x, 316), Campo.OURO_LETRA, 700, 368)


func _embaixo(_m: String) -> void:
	pass


func _ferramentas() -> void:
	var w := 206.0
	for i in 3:
		var f: String = FAMILIA[i]
		var q := _familia(f)
		var y := 282.0 + i * 162
		var esta := sel == "f" + f
		if esta:
			_caixa(_cena, Rect2(46, y - 110, LARGO - 12, 150), Color(1, 1, 1, 0.12), 10, Campo.OURO, 3)
		_tabua_fina(_cena, 40, y, LARGO)
		_tx(_cena, q.nome, 25, Vector2(68, y - 64), Campo.OURO_LETRA if esta else Campo.CLARO, 800)
		for k in 4:
			var meio: float = 350.0 + k * w
			var r := _pe(_cena, _foto_da_ferramenta(q.v[k]), Vector2(meio, y + 1), Vector2(140, 96) * NA_TABUA[f][k] * 0.9, k > q.n + 1 or not q.tem)
			if k < q.n:
				r.modulate.a = 0.4
			var agora: bool = k == q.n and q.tem
			_tx(_cena, ("em uso: " if agora else "") + "%d %s" % [q.v[k][1], q.un], 17, Vector2(meio - w / 2, y + 12), Campo.VERDE if agora else Campo.CLARO if k == q.n + 1 else Color(Campo.FRACO, 0.6), 700, w, HORIZONTAL_ALIGNMENT_CENTER)
		_alvo(_cena, "f" + f, Rect2(40, y - 116, LARGO, 156), evoluir.bind(f))
	var y := 282.0 + 3 * 162
	_tabua_fina(_cena, 40, y, LARGO)
	_tx(_cena, "Você", 25, Vector2(68, y - 64), Campo.CLARO, 800)
	for k in 2:
		var id: String = VOCE[k]
		var meio: float = 350.0 + k * w
		if sel == "v" + id:
			_caixa(_cena, Rect2(meio - w / 2 + 6, y - 110, w - 12, 150), Color(1, 1, 1, 0.12), 10, Campo.OURO, 3)
		_pe(_cena, id, Vector2(meio, y - 4), Vector2(100, 92))
		_tx(_cena, ["Mão firme", "Banquinho"][k], 17, Vector2(meio - w / 2, y + 12), Campo.VERDE if jogo.comprado(id) else Campo.CLARO, 700, w, HORIZONTAL_ALIGNMENT_CENTER)
		_alvo(_cena, "v" + id, Rect2(meio - w / 2, y - 116, w, 156), aprender.bind(id))
	_caixa(_cena, BALCAO, CARTAO, 14)
	_balcao_da_ferramenta()


func _balcao_da_ferramenta() -> void:
	var x := BALCAO.position.x
	var id := sel.substr(1)
	var foto := id
	var nome := ""
	var diz := ""
	var c := {}
	var faz := Callable()
	if sel[0] == "v":
		var d := Prototipo.compra(id)
		nome = d.nome
		diz = d.diz
		if not jogo.comprado(id):
			c = _compra(id)
		faz = aprender.bind(id)
	else:
		var q := _familia(id)
		var k: int = mini(q.n + 1, 3) if q.tem else 0
		foto = _foto_da_ferramenta(q.v[k])
		nome = q.v[k][0]
		diz = "Leva %d %s de uma vez. Hoje você leva %d" % [q.v[k][1], q.un, q.v[q.n][1]] if k > q.n else "Leva %d %s de uma vez" % [q.v[k][1], q.un]
		c = _proxima_de(id) if q.tem else {}
		faz = evoluir.bind(id)
		if not q.tem:
			_ico(_cena, "cadeado", Vector2(x + 40, 520), 26, Campo.OURO_LETRA)
			_tx(_cena, q.espera, 20, Vector2(x + 76, 518), Campo.OURO_LETRA, 700, 330)
	_pe(_cena, foto, Vector2(x + 224, 336), Vector2(300, 200))
	_tabua_fina(_cena, x + 40, 336, 368)
	_tx(_cena, nome, 32, Vector2(x + 40, 364), Campo.CLARO, 800, 380)
	_tx(_cena, diz, 20, Vector2(x + 40, 452), Campo.CLARO, 600, 368)
	if c:
		_botao(_cena, Rect2(x + 60, 672, 368, 76), "mais", "Comprar", "", c, faz, "E")
	elif sel[0] == "v" or _familia(id).tem:
		_ico(_cena, "feito", Vector2(x + 42, 698), 22, Campo.VERDE)
		_tx(_cena, "Você já tem" if sel[0] == "v" else "Você já tem a maior", 19, Vector2(x + 74, 695), Campo.VERDE, 700)
