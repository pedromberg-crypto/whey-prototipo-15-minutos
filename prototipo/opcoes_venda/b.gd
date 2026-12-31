extends "res://prototipo/opcoes_venda/base.gd"
## B. Uma prateleira por vez: quatro máquinas grandes, e as outras prateleiras em abas.

const TOPO := 190.0


func _aba() -> int:
	var ts := _tabuas()
	for i in ts.size():
		if sel == "l%d" % i or sel[0] == "c" and sel.substr(1) in ts[i][1]:
			return i
	return 0


func _abas(nomes: Array, esta: int, fechadas: Array, vai: Callable) -> void:
	var w := (size.x - 80 - 12 * (nomes.size() - 1)) / nomes.size()
	for i in nomes.size():
		var r := Rect2(40 + i * (w + 12), TOPO - 12, w, 54)
		_caixa(_cena, r, ROSCA if i == esta else CARTAO.lightened(0.04), 10)
		var cor: Color = Campo.BREU if i == esta else Color(Campo.FRACO, 0.75) if fechadas[i] else Campo.CLARO
		_tx(_cena, nomes[i], 20, r.position + Vector2(0, 12), cor, 700, w, HORIZONTAL_ALIGNMENT_CENTER)
		if fechadas[i]:
			_ico(_cena, "cadeado", r.position + Vector2(18, 17), 20, cor)
		_clica(_cena, r, vai.bind(i))


func _prancha(y: float) -> void:
	var t := Polygon2D.new()
	t.polygon = [Vector2(54, y - 12), Vector2(size.x - 54, y - 12), Vector2(size.x - 40, y), Vector2(40, y)]
	t.color = MADEIRA_CLARA
	_cena.add_child(t)
	_caixa(_cena, Rect2(40, y, size.x - 80, 14), MADEIRA, 0)
	_caixa(_cena, Rect2(40, y + 12, size.x - 80, 5), MADEIRA_ESC, 0)


func _abrir(i: int) -> void:
	var t: Array = _tabuas()[i]
	_escolher("c" + t[1][0] if jogo.livre or _aberta(t) else "l%d" % i, true)


func _maquinas() -> void:
	var ts := _tabuas()
	var i := _aba()
	_abas(ts.map(func(t: Array) -> String: return t[0]), i, ts.map(func(t: Array) -> bool: return not jogo.livre and not _aberta(t)), _abrir)
	var h := Campo.linha(_cena, 8)
	for k: Array in [["E", "construir     "], ["R", "melhorar     "]]:
		Campo.tecla(h, k[0], 14, Campo.FRACO)
		Campo.texto(h, k[1], 17, Campo.FRACO, 600, false)
	Campo.tecla(h, "W", 14, Campo.FRACO)
	Campo.tecla(h, "S", 14, Campo.FRACO)
	Campo.texto(h, "outra prateleira", 17, Campo.FRACO, 600, false)
	h.position = Vector2(size.x - 48 - h.get_combined_minimum_size().x, 120)
	var t: Array = ts[i]
	var w := (size.x - 80) / 4.0
	var x0: float = size.x / 2.0 - w * t[1].size() / 2.0
	_prancha(520)
	if not jogo.livre and not _aberta(t):
		for k in t[1].size():
			_pe(_cena, MAQUINAS[t[1][k]].foto[0], Vector2(x0 + (k + 0.5) * w, 520), Vector2(290, 230), true)
			_tx(_cena, MAQUINAS[t[1][k]].nome, 24, Vector2(x0 + k * w, 566), Campo.FRACO, 700, w, HORIZONTAL_ALIGNMENT_CENTER)
		_ico(_cena, "cadeado", Vector2(size.x / 2 - 20, 640), 40, Campo.OURO_LETRA)
		_tx(_cena, t[2], 26, Vector2(0, 696), Campo.OURO_LETRA, 800, size.x, HORIZONTAL_ALIGNMENT_CENTER)
		_alvo(_cena, "l%d" % i, Rect2(40, 250, size.x - 80, 520))
		return
	for k in t[1].size():
		_grande(t[1][k], x0 + k * w, w)


func _grande(m: String, x: float, w: float) -> void:
	var q := maquina(m)
	var esta := sel == "c" + m
	if esta:
		_caixa(_cena, Rect2(x + 6, 246, w - 12, 578), Color(1, 1, 1, 0.09), 14)
	_alvo(_cena, "c" + m, Rect2(x + 6, 246, w - 12, 400), construir.bind(m), melhorar.bind(m))
	_pe(_cena, q.foto, Vector2(x + w / 2, 520), Vector2(300, 236), q.espera != "")
	_tx(_cena, q.nome, 26, Vector2(x + 26, 560), Campo.CLARO, 800)
	if q.espera:
		_ico(_cena, "cadeado", Vector2(x + 26, 604), 22, Campo.OURO_LETRA)
		_tx(_cena, q.espera, 18, Vector2(x + 56, 602), Campo.OURO_LETRA, 700, w - 90)
		return
	_tx(_cena, q.faz, 18, Vector2(x + 26, 596), Campo.CLARO)
	_tx(_cena, _quantas(q) + (", nível %d de %d" % [q.nivel, q.niveis] if q.tem and q.niveis > 1 else ""), 17, Vector2(x + 26, 624), Campo.FRACO)
	if q.mais:
		_botao(_cena, Rect2(x + 22, 668, w - 44, 62), "mais", "Construir", "", q.mais, construir.bind(m))
	if q.sobe:
		_botao(_cena, Rect2(x + 22, 742 if q.mais else 668, w - 44, 62), "sobe", "Melhorar", q.sobe.texto, q.sobe, melhorar.bind(m))
	elif q.tem and q.niveis > 1:
		_ico(_cena, "feito", Vector2(x + 28, 762 if q.mais else 684), 22, Campo.VERDE)
		_tx(_cena, "nível máximo", 18, Vector2(x + 60, 760 if q.mais else 682), Campo.VERDE, 700)


func _embaixo(_m: String) -> void:
	pass


func _ferramentas() -> void:
	var nomes := ["Leite", "Potes", "Ovos", "Você"]
	var i := 3 if sel[0] == "v" else FAMILIA.find(sel.substr(1))
	_abas(nomes, i, [false, not _familia("potes").tem, not _familia("ovos").tem, false], func(k: int) -> void: _escolher("vmao" if k == 3 else "f" + FAMILIA[k], true))
	_prancha(560)
	var w := (size.x - 80) / 4.0
	if i == 3:
		for k in 2:
			var id: String = VOCE[k]
			var c := Prototipo.compra(id)
			var x: float = size.x / 2 - w * 1.2 + k * w * 1.2
			_alvo(_cena, "v" + id, Rect2(x, 260, w * 1.2, 380), aprender.bind(id))
			_pe(_cena, id, Vector2(x + w * 0.6, 556), Vector2(260, 270))
			_tx(_cena, c.nome, 26, Vector2(x + 40, 600), Campo.CLARO, 800)
			_tx(_cena, c.diz, 18, Vector2(x + 40, 638))
			if jogo.comprado(id):
				_tx(_cena, "você já tem", 19, Vector2(x + 40, 690), Campo.VERDE, 700)
			else:
				_botao(_cena, Rect2(x + 36, 690, w, 66), "mais", "Comprar", "", _compra(id), aprender.bind(id))
		return
	var q := _familia(FAMILIA[i])
	for k in 4:
		var x: float = 40 + k * w
		var agora: bool = k == q.n and q.tem
		var r := _pe(_cena, _foto_da_ferramenta(q.v[k]), Vector2(x + w / 2, 560), Vector2(280, 250) * NA_TABUA[FAMILIA[i]][k] * 0.9, k > q.n + 1 or not q.tem)
		if k < q.n:
			r.modulate.a = 0.4
		_tx(_cena, q.v[k][0], 23, Vector2(x + 26, 602), Campo.CLARO if k in [q.n, q.n + 1] else Campo.FRACO, 800)
		_tx(_cena, "leva %d %s" % [q.v[k][1], q.un], 18, Vector2(x + 26, 638), Campo.CLARO if k in [q.n, q.n + 1] else Campo.FRACO)
		if agora:
			_ico(_cena, "feito", Vector2(x + 28, 704), 22, Campo.VERDE)
			_tx(_cena, "em uso", 20, Vector2(x + 60, 700), Campo.VERDE, 700)
		elif k == q.n + 1 and q.tem:
			_botao(_cena, Rect2(x + 22, 688, w - 44, 66), "mais", "Comprar", "", _proxima_de(FAMILIA[i]), evoluir.bind(FAMILIA[i]))
		elif k < q.n:
			_tx(_cena, "já teve", 18, Vector2(x + 26, 700), Campo.FRACO)
	_alvo(_cena, sel, Rect2(40, 260, size.x - 80, 400), evoluir.bind(FAMILIA[i]))


func _andar(d: Vector2) -> void:
	if d.y:
		if pagina == 0:
			_abrir(posmod(_aba() + int(d.y), _tabuas().size()))
		else:
			_escolher(["fleite", "fpotes", "fovos", "vmao"][posmod((3 if sel[0] == "v" else FAMILIA.find(sel.substr(1))) + int(d.y), 4)], true)
	else:
		super(d)
