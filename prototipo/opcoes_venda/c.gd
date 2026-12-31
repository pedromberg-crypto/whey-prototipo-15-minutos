extends "res://prototipo/opcoes_venda/base.gd"
## C. Tabela da venda: uma linha por máquina, e cada coisa sempre na mesma coluna.

const COL := {"nome": 150.0, "tem": 480.0, "faz": 620.0, "mais": 930.0, "sobe": 1212.0}
const LINHA := 62.0
const TITULO := 36.0


func _cabeca(nomes: Array) -> void:
	for q: Array in nomes:
		_tx(_cena, q[1], 17, Vector2(COL[q[0]], 172), Campo.FRACO, 700)
	_caixa(_cena, Rect2(40, 202, size.x - 80, 2), Color(1, 1, 1, 0.25), 0)


func _maquinas() -> void:
	_cabeca([["nome", "Máquina"], ["tem", "Você tem"], ["faz", "Cada uma faz"], ["mais", "Construir mais uma"], ["sobe", "Melhorar"]])
	var janela := Control.new()
	janela.clip_contents = true
	_cena.add_child(janela)
	janela.position = Vector2(0, 206)
	janela.size = Vector2(size.x, 612)
	var r := Control.new()
	janela.add_child(r)
	r.mouse_filter = MOUSE_FILTER_PASS
	var y := 0.0
	var ts := _tabuas()
	for i in ts.size():
		_tx(r, ts[i][0], 17, Vector2(44, y + 9), Campo.OURO_LETRA, 800)
		if not jogo.livre and not _aberta(ts[i]):
			_ico(r, "cadeado", Vector2(COL.tem, y + 9), 20, Campo.FRACO)
			_tx(r, ts[i][2], 17, Vector2(COL.tem + 30, y + 8), Campo.FRACO, 700)
			_alvo(r, "l%d" % i, Rect2(40, y, size.x - 80, TITULO))
			if sel == "l%d" % i:
				_mostra(y, TITULO)
			y += TITULO
			continue
		y += TITULO
		for m: String in ts[i][1]:
			_uma_linha(r, m, y)
			if sel == "c" + m:
				_mostra(y, LINHA)
			y += LINHA
	r.size = Vector2(size.x, y)
	var fundo := maxf(0.0, y - janela.size.y)
	_rolo = clampf(_rolo, 0.0, fundo)
	_segue = false
	r.position.y = -_rolo
	if fundo:
		_caixa(_cena, Rect2(size.x - 28, 206, 8, 612), Color(1, 1, 1, 0.1), 4)
		var barra := _caixa(_cena, Rect2(size.x - 28, 206 + 612 * _rolo / y, 8, 612 * 612 / y), Color(1, 1, 1, 0.45), 4)
		janela.gui_input.connect(func(e: InputEvent) -> void:
			if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
				_rolo = clampf(_rolo + (-62 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 62), 0.0, fundo)
				r.position.y = -_rolo
				barra.position.y = 206 + 612 * _rolo / y)


func _mostra(y: float, h: float) -> void:
	if _segue:
		_rolo = clampf(_rolo, y + h - 612 + 20, maxf(0.0, y - TITULO))


func _uma_linha(r: Control, m: String, y: float) -> void:
	var q := maquina(m)
	var esta := sel == "c" + m
	_caixa(r, Rect2(40, y + 2, size.x - 80, LINHA - 4), Color(1, 1, 1, 0.14) if esta else Color(1, 1, 1, 0.035), 8)
	_alvo(r, "c" + m, Rect2(40, y, size.x - 80, LINHA), construir.bind(m), melhorar.bind(m))
	_pe(r, q.foto, Vector2(94, y + LINHA - 6), Vector2(86, 50), q.espera != "")
	_tx(r, q.nome, 20, Vector2(COL.nome, y + 16), Campo.CLARO if q.espera == "" else Campo.FRACO, 700)
	if q.espera:
		_ico(r, "cadeado", Vector2(COL.tem, y + 21), 20, Campo.FRACO)
		_tx(r, q.espera, 17, Vector2(COL.tem + 30, y + 18), Campo.FRACO)
		return
	_tx(r, str(q.tem) if q.tem else "0", 22, Vector2(COL.tem, y + 14), Campo.CLARO, 800)
	if q.guardadas:
		_tx(r, "+%d a pôr" % q.guardadas, 15, Vector2(COL.tem + 40, y + 20), Campo.OURO_LETRA, 700)
	_tx(r, q.faz, 18, Vector2(COL.faz, y + 17))
	if q.mais:
		_celula(r, Rect2(COL.mais, y + 9, 232, 44), "mais", "", q.mais, construir.bind(m), "E" if esta else "")
	if q.sobe:
		_celula(r, Rect2(COL.sobe, y + 9, 376, 44), "sobe", q.sobe.texto, q.sobe, melhorar.bind(m), "R" if esta else "")
	elif q.tem and q.niveis > 1:
		_ico(r, "feito", Vector2(COL.sobe + 14, y + 22), 18, Campo.VERDE)
		_tx(r, "nível máximo", 17, Vector2(COL.sobe + 44, y + 18), Campo.VERDE, 700)
	if q.sobe and q.niveis > 1:
		_tx(r, "nível %d" % (q.nivel + 1), 16, Vector2(COL.sobe + 118, y + 20), Campo.BREU if _compra_agora(q.sobe) else Campo.FRACO, 600)


func _celula(r: Control, a: Rect2, tipo: String, t: String, x: Dictionary, faz: Callable, tecla: String) -> void:
	var da := _compra_agora(x)
	var cor := Campo.BREU if da else Campo.FRACO
	_caixa(r, a, (Campo.OURO if tipo == "mais" else ROSCA) if da else Color(1, 1, 1, 0.05), 8)
	_ico(r, tipo if x.pode else "cadeado", a.position + Vector2(12, 12), 20, cor)
	if t:
		_tx(r, t, 18, a.position + Vector2(42, 9), cor, 800)
	_tx(r, "livre" if jogo.livre else Dados.dinheiro(x.preco), 19, Vector2(a.end.x - 144, a.position.y + 8), cor, 800, 130, HORIZONTAL_ALIGNMENT_RIGHT)
	if tecla:
		var h := Campo.linha(r, 0)
		h.position = Vector2(a.position.x - 36, a.position.y + 9)
		Campo.tecla(h, tecla, 14)
	_clica(r, a, faz)


func _embaixo(_m: String) -> void:
	pass


func _ferramentas() -> void:
	_cabeca([["nome", "O que você usa hoje"], ["faz", "A próxima"], ["mais", "Leva"], ["sobe", "Comprar"]])
	var l := FAMILIA + VOCE
	for i in l.size():
		var id: String = l[i]
		var y := 216.0 + i * 120
		var chave := ("f" if i < 3 else "v") + id
		_caixa(_cena, Rect2(40, y, size.x - 80, 112), Color(1, 1, 1, 0.14) if sel == chave else Color(1, 1, 1, 0.035), 8)
		_alvo(_cena, chave, Rect2(40, y, size.x - 80, 112), evoluir.bind(id) if i < 3 else aprender.bind(id))
		if i >= 3:
			var c := Prototipo.compra(id)
			_pe(_cena, id, Vector2(96, y + 104), Vector2(90, 94))
			_tx(_cena, c.nome, 21, Vector2(COL.nome + 20, y + 26), Campo.CLARO, 700)
			_tx(_cena, c.diz, 18, Vector2(COL.nome + 20, y + 58))
			if jogo.comprado(id):
				_feito(y, "você já tem")
			else:
				_celula(_cena, Rect2(COL.sobe, y + 32, 376, 48), "mais", "", _compra(id), aprender.bind(id), "E" if sel == chave else "")
			continue
		var q := _familia(id)
		_pe(_cena, _foto_da_ferramenta(q.v[q.n]), Vector2(100, y + 104), Vector2(104, 92), not q.tem)
		_tx(_cena, q.v[q.n][0], 21, Vector2(COL.nome + 20, y + 40), Campo.CLARO if q.tem else Campo.FRACO, 700)
		if not q.tem:
			_tx(_cena, q.espera, 18, Vector2(COL.faz, y + 42), Campo.FRACO)
			continue
		if q.n == 3:
			_tx(_cena, "%d %s" % [q.v[3][1], q.un], 21, Vector2(COL.mais, y + 40), Campo.CLARO, 800)
			_feito(y, "você já tem a maior")
			continue
		_pe(_cena, _foto_da_ferramenta(q.v[q.n + 1]), Vector2(COL.faz + 46, y + 104), Vector2(104, 92))
		_tx(_cena, q.v[q.n + 1][0], 19, Vector2(COL.faz + 108, y + 42), Campo.CLARO, 700)
		_tx(_cena, "%d para %d %s" % [q.v[q.n][1], q.v[q.n + 1][1], q.un], 21, Vector2(COL.mais, y + 40), Campo.CLARO, 800)
		_celula(_cena, Rect2(COL.sobe, y + 32, 376, 48), "mais", "", _proxima_de(id), evoluir.bind(id), "E" if sel == chave else "")


func _feito(y: float, t: String) -> void:
	_ico(_cena, "feito", Vector2(COL.sobe + 14, y + 47), 20, Campo.VERDE)
	_tx(_cena, t, 18, Vector2(COL.sobe + 46, y + 42), Campo.VERDE, 700)
