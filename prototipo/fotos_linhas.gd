extends Node
## Confere canos e esteiras com o mouse de verdade, e tira fotos. Uso: rodar fotos_linhas.tscn, em janela, com -- pasta=C:/onde/salvar

var j: Prototipo
var pasta := ""


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("pasta="):
			pasta = a.trim_prefix("pasta=")
	j = Prototipo.new()
	add_child(j)
	await _fis(10)
	j.partir_de("envasadora")
	j.telas.fechar()
	await _fis(10)
	var li := j.linhas
	j.dinheiro = 20000.0
	print("COMPRA ", j.comprar("receptor"), " ", j.comprar("deposito"), " em ", li.pecas.receptor.position, " ", li.pecas.deposito.position)
	j.pegar("cano")
	await _ver(Vector3(-1, 0.1, -30), Vector3(-4, 0.3, -38), "l1_sinais")
	# arrasta do receptor ate o misturador
	var a: Vector3 = li.porta("cano", "receptor", true).pos
	var b: Vector3 = li.porta("cano", "panela", false).pos
	await _mira(a + Vector3(3, 0, 1), a)
	_mouse(MOUSE_BUTTON_LEFT, true)
	await _fis(3)
	await _mira(b + Vector3(2.5, 0, 2.5), b)
	await _foto("l2_molde")
	var antes := j.dinheiro
	_mouse(MOUSE_BUTTON_LEFT, false)
	await _fis(4)
	print("ARRASTAR ligou ", li.ligada("receptor", "panela"), " custou ", antes - j.dinheiro)
	# guarda e devolve
	_mouse(MOUSE_BUTTON_RIGHT, true)
	await _fis(4)
	print("GUARDAR ligou ", li.ligada("receptor", "panela"), " devolveu tudo ", j.dinheiro == antes)
	# clique a clique, do fim para o comeco, com uma parada no meio
	await _clica()
	await _mira(b + Vector3(3, 0, 5), b + Vector3(0.6, 0, 2.2))
	await _clica()
	print("PARADA linhas ", li.linhas.size(), " solta ", li.linhas[0].para == "")
	await _foto("l3_solta")
	await _mira(a + Vector3(3, 0, 1), a)
	await _clica()
	print("CLICAR ligou ", li.ligada("receptor", "panela"))
	# comecar no nada, e largar um trecho
	await _mira(Vector3(12, 0, -20), Vector3(12, 0, -24))
	await _clica()
	print("NADA traco ", not li._traco.is_empty())
	# da vaca ate o receptor
	a = li.porta("cano", "vaca", true).pos
	b = li.porta("cano", "receptor", false).pos
	await _mira(a + Vector3(0, 0, 3), a)
	_mouse(MOUSE_BUTTON_LEFT, true)
	await _fis(3)
	await _mira(b + Vector3(3, 0, 3), b)
	var c1 := li._trecho()
	_tecla(KEY_R)
	await _fis(3)
	print("VIRAR mudou ", str(c1) != str(li._trecho()))
	_tecla(KEY_R)
	await _fis(3)
	_mouse(MOUSE_BUTTON_LEFT, false)
	await _fis(4)
	print("VACA ligou ", li.ligada("vaca", "receptor"))
	j.pegar("esteira")
	await _ver(Vector3(-7, 0.1, -29), Vector3(-10, 0.3, -38), "l4_esteira")
	print("ESTEIRA ", li.ligar("esteira", "galinheiro", "deposito"), "|", li.ligar("esteira", "deposito", "panela"), " ligadas ", li.ligadas())
	li.leite = 150.0
	li.ovos = 30
	j.pegar("balde")
	await _ver(Vector3(-5, 0.1, -31), Vector3(-7, 0.6, -40), "l5_tudo")
	await _ver(Vector3(-6.8, 0.1, -40.5), Vector3(-6.7, 1.1, -44), "l6_panela")
	await _ver(Vector3(-13, 0.1, -39.5), Vector3(-8, 0.8, -43.5), "l7_lado")
	await _ver(Vector3(3, 0.1, -39), Vector3(-6, 0.8, -42), "l8_direita")
	# passar por cima, e nao por no caminho
	j.soltar("vaca")
	j.jogador.position = Vector3(-4.5, 0.1, -37.5)
	j.jogador.rotation.y = 0.0
	await _fis(4)
	print("VACA em cima do cano recusa ", not j.por_vaca())
	j.devolver_vaca()
	print("DEVOLVEU ligadas ", li.ligadas())
	antes = j.dinheiro
	j.soltar("receptor")
	j.jogador.position = Vector3(3, 0.1, -20)
	await _fis(4)
	print("MUDAR receptor ", j.por_vaca(), " ligadas ", li.ligadas(), " voltou ", j.dinheiro - antes)
	print("RELIGAR ", li.ligar("cano", "vaca", "receptor"), "|", li.ligar("cano", "receptor", "panela"), " ligadas ", li.ligadas())
	# vaca e galinheiro longe
	for p: Array in [["vaca", Vector3(25, 0.1, -5)], ["galinheiro", Vector3(-28, 0.1, -12)]]:
		j.soltar(p[0])
		j.jogador.position = p[1]
		await _fis(4)
		print("LONGE ", p[0], " ", j.por_vaca())
	print("LONGE religar ", li.ligar("cano", "vaca", "receptor"), "|", li.ligar("esteira", "galinheiro", "deposito"), " ligadas ", li.ligadas())
	await _ver(Vector3(3, 0.1, -8), Vector3(-6, 0.5, -36), "l9_longe")
	get_tree().quit()


func _process(_dt: float) -> void:
	if j and j.parado and j.telas._qual == "pausa":      # a janela perdeu o foco
		j.telas.fechar()


func _fis(n: int) -> void:
	for i in n:
		await get_tree().physics_frame
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _mira(de: Vector3, para: Vector3) -> void:
	j.jogador.position = Vector3(de.x, 0.1, de.z)
	await _fis(3)
	var v := para - j.camera.global_position
	j.jogador.rotation.y = atan2(-v.x, -v.z)
	j.camera.rotation.x = atan2(v.y, Vector2(v.x, v.z).length())
	await _fis(3)


func _clica() -> void:
	_mouse(MOUSE_BUTTON_LEFT, true)
	await _fis(3)
	_mouse(MOUSE_BUTTON_LEFT, false)
	await _fis(3)


func _mouse(b: MouseButton, aperta: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = b
	e.pressed = aperta
	Input.parse_input_event(e)


func _tecla(k: Key) -> void:
	for aperta: bool in [true, false]:
		var e := InputEventKey.new()
		e.physical_keycode = k
		e.pressed = aperta
		Input.parse_input_event(e)


func _ver(de: Vector3, para: Vector3, nome: String) -> void:
	await _mira(de, para)
	await _foto(nome)


func _foto(nome: String) -> void:
	await _fis(12)
	await RenderingServer.frame_post_draw
	if pasta:
		get_viewport().get_texture().get_image().save_jpg(pasta.path_join(nome + ".jpg"))
