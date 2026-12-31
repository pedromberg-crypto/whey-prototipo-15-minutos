extends LojaProto
## O que os três modelos da Venda têm em comum. São só para escolher: o jogo continua com loja.gd.

const CARTAO := Color("12302d")
const VAO := Color("0b2422")


func desenhar() -> void:
	super()
	if _cena:
		var f := ColorRect.new()      # fundo quase liso: a venda desfocada disputava com as máquinas
		f.color = Color(Campo.BREU, 0.78)
		f.mouse_filter = MOUSE_FILTER_IGNORE
		_cena.add_child(f)
		_cena.move_child(f, 0)
		f.size = size


## Uma família de ferramentas: o que já tem e o que vem.
func _familia(f: String) -> Dictionary:
	var pede: String = Prototipo.FERRAMENTAS.filter(func(q: Dictionary) -> bool: return q.id == f)[0].pede
	var x: Dictionary = Prototipo.FAMILIAS[f]
	return {"nome": x.nome, "un": x.un, "v": x.v, "n": jogo.nivel_de(f), "tem": pede == "" or jogo.tem.has(pede) or jogo.livre, "espera": "" if pede == "" else "Chega com: " + Prototipo.compra(pede).nome.to_lower()}


func _foto_da_ferramenta(v: Array) -> String:
	return v[2] if v[2] in ["balde", "carrinho"] else "inicio/" + v[2]


## Botão largo, com a tecla, o que faz e o preço à direita. É a única coisa dourada ou creme da tela.
func _botao(pai: Node, r: Rect2, tipo: String, titulo: String, sub: String, x: Dictionary, faz: Callable, tecla := "") -> void:
	var falta: float = x.preco - jogo.dinheiro
	var da: bool = x.pode and falta <= 0.0
	var fundo: Color = (Campo.OURO if tipo == "mais" else ROSCA) if da else CARTAO.lightened(0.05)
	var cor := Campo.BREU if da else Campo.FRACO
	_caixa(pai, r, fundo, 10, Color(0, 0, 0, 0) if da else Color(Campo.FRACO, 0.35))
	var meio := r.position.y + r.size.y / 2.0
	_ico(pai, tipo if x.pode else "cadeado", Vector2(r.position.x + 16, meio - 12), 24, cor)
	_tx(pai, titulo, 20, Vector2(r.position.x + 52, meio - (26 if sub else 14)), cor, 800)
	if sub:
		_tx(pai, sub, 15, Vector2(r.position.x + 52, meio + 1), cor, 600)
	var preco := "livre" if jogo.livre else Dados.dinheiro(x.preco)
	_tx(pai, preco, 22, Vector2(r.end.x - 176, meio - (26 if not da and x.pode else 15)), cor, 800, 160, HORIZONTAL_ALIGNMENT_RIGHT)
	if x.pode and not da:
		_tx(pai, "faltam " + Dados.dinheiro(ceilf(falta)), 14, Vector2(r.end.x - 176, meio + 3), Campo.FRACO, 600, 160, HORIZONTAL_ALIGNMENT_RIGHT)
	_clica(pai, r, faz)
	if tecla:
		var h := Campo.linha(pai, 0)
		h.position = Vector2(r.position.x - 44, meio - 14)
		Campo.tecla(h, tecla, 16, Campo.CLARO if da else Campo.FRACO)


## Os níveis em traços, com o número.
func _niveis(pai: Node, q: Dictionary, pos: Vector2, larg := 26.0) -> void:
	for k in q.niveis:
		_caixa(pai, Rect2(pos.x + k * (larg + 6), pos.y, larg, 8), ROSCA if k < q.nivel else Color(1, 1, 1, 0.18), 3)
	_tx(pai, "nível %d de %d" % [q.nivel, q.niveis] + (", a menor" if q.menor else ""), 16, Vector2(pos.x + q.niveis * (larg + 6) + 8, pos.y - 9), Campo.FRACO)


func _quantas(q: Dictionary) -> String:
	if not q.tem and not q.guardadas:
		return "você ainda não tem"
	return ("você tem %d" % q.tem if q.tem else "") + (", " if q.tem and q.guardadas else "") + ("%d para pôr no lugar" % q.guardadas if q.guardadas else "")


func _tabua_fina(c: Node, x: float, y: float, w: float) -> void:
	_caixa(c, Rect2(x, y, w, 9), MADEIRA, 2)
	_caixa(c, Rect2(x, y + 7, w, 4), MADEIRA_ESC, 2)


func _compra_agora(x: Dictionary) -> bool:
	return x and x.pode and jogo.dinheiro >= x.preco
