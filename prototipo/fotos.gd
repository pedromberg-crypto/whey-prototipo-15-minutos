extends Node
## Tira fotos das cenas do protótipo, para conferir o visual. Uso: fotos.tscn -- pasta=C:/onde

var j: Prototipo
var pasta := "user://"


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("pasta="):
			pasta = a.trim_prefix("pasta=") + "/"
	j = Prototipo.new()
	j.set_meta("arquivo", "user://foto.txt")
	j.direto = true
	add_child(j)
	await _foto("1_inicio")
	for b: Button in j.telas.find_children("*", "Button", true, false):
		if b.text == "Do começo":
			await _clicar(b.get_global_rect().get_center())
			break
	print("COMECAR ", not j.parado, " mouse preso ", Input.mouse_mode == Input.MOUSE_MODE_CAPTURED)
	var z := j.jogador.position.z
	_tecla(KEY_W, true)
	await get_tree().create_timer(0.5).timeout
	_tecla(KEY_W, false)
	print("ANDAR ", snappedf(j.jogador.position.z - z, 0.1), " m")
	for corre: bool in [false, true]:
		_tecla(KEY_SHIFT, corre)
		_tecla(KEY_W, true)
		await get_tree().create_timer(0.4).timeout
		print("SHIFT ", corre, " velocidade ", snappedf(Vector2(j.jogador.velocity.x, j.jogador.velocity.z).length(), 0.1))
		_tecla(KEY_W, false)
	_tecla(KEY_SHIFT, false)
	await _em(Vector3(1.5, 0.1, -42), Prototipo.VACA + Vector3(0, 1, 0), "2_porta")
	await _em(Prototipo.VACA + Vector3(3.2, 0, 3.4), Prototipo.VACA + Vector3(-0.6, 0.7, -0.4), "3_vaca_estaca")
	j.jogador.position = Prototipo.VACA + Vector3(1.5, 0.1, 0.7)
	_olhar(j.vaca_em(Prototipo.UBERE))
	for i in 12:
		await get_tree().physics_frame
	for i in 6:
		_mouse(1 + i % 2)
		await get_tree().create_timer(0.12).timeout
	print("ORDENHA ", j.apertadas, " cliques, ", j.leite, " L")
	j.apertar(1)
	await get_tree().create_timer(0.08).timeout
	await _foto("4_ordenha", 0)
	await _em(Prototipo.VENDA + Vector3(-0.8, 0.1, 5.4), Prototipo.VENDA + Vector3(0, 1.7, 0), "5_venda")
	j.jogador.position = Prototipo.VENDA + Vector3(0, 0.1, 2.6)
	_olhar(Prototipo.VENDA + Vector3(0, 1.1, 0.6))
	for i in 12:
		await get_tree().physics_frame
	j.leite = 4.0
	j.vendido = 18.0
	_tecla(KEY_E, true)
	await get_tree().process_frame
	await get_tree().process_frame
	print("VENDA ", j.dinheiro, " loja ", j.loja_aberta)
	await _foto("6_presente")
	j.dinheiro = 90.0
	j.comprar("mao")
	j.comprar("balde")
	j.telas.abrir_loja()
	await _foto("7_loja")
	j.telas.fechar()
	j.dinheiro = 5000.0
	for c in ["carrinho", "banco", "panela", "panelao"]:
		j.comprar(c)
	j.cargas.balde = 4.0
	j.pegar("carrinho")
	print("CARRINHO na mão ", j.ferramenta, " com ", j.leite, " L, balde ", j.cargas.balde, " L")
	j.leite = 30.0
	j._mostrar_carga()
	await get_tree().create_timer(3.2).timeout
	await _em(Vector3(-3, 0.1, -30), Prototipo.FOGAO, "8_carrinho")
	j.jogador.position = Prototipo.FOGAO + Vector3(-0.3, 0.1, 1.9)
	_olhar(Prototipo.FOGAO + Vector3(-0.2, 1.0, 0))
	for i in 12:
		await get_tree().physics_frame
	j.usar()
	for i in 14:
		_mouse(1 + i % 2)
		await get_tree().create_timer(0.1).timeout
	print("COLHER ", snappedf(j.mexido, 0.01), " ritmo ", snappedf(j.ritmo, 0.01))
	await _foto("9_cozinha")
	j.mexer(1.0)
	print("BALCAO ", j.potes_balcao, " caixa ", j.potes)
	await _foto("10_whey", 12)
	_tecla(KEY_2, true)
	await get_tree().process_frame
	await get_tree().process_frame
	_tecla(KEY_E, true)
	await get_tree().process_frame
	await get_tree().process_frame
	print("CAIXA ", j.ferramenta, " potes ", j.potes, " balcao ", j.potes_balcao, " carrinho ", j.cargas.carrinho)
	await _foto("10b_caixa", 12)
	await _corda()
	await _em(j.vaca_em(Vector3(3.6, 0.1, 4.0)), j.vaca_em(Vector3(0.6, 0.6, 0.3)), "")
	j.comprar("ordenhadeira")
	await get_tree().create_timer(1.6).timeout
	await _foto("11_ordenhadeira")
	await get_tree().create_timer(1.6).timeout
	await _foto("12_ingrediente")
	j.escolher("ovo")
	j.telas.fechar()
	print("CAPIM perto ", snappedf(j.e2.capim_em(Vector3(8, 0, -40)), 0.01), " antiga ", snappedf(j.e2.capim_em(Prototipo.VACA), 0.01), " longe ", snappedf(j.e2.capim_em(Vector3(0, 0, 10)), 0.01))
	await _em(Vector3(0, 0.1, -20), Vector3(-6, 0.5, 5), "13_pasto")
	j.dinheiro = 50000.0
	for c in ["galinheiro", "mexedor"]:
		print("COMPRA ", c, " ", j.comprar(c))
	j.jogador.position = Prototipo.FOGAO + Vector3(-0.3, 0.1, 1.9)
	_olhar(Prototipo.FOGAO + Vector3(-0.2, 1.0, 0))
	await _fis(6)
	await _foto("26_melhorar", 4)
	_tecla(KEY_T, true)
	await _fis(15)
	print("SEGURAR meio ", j.tem.has("misturador2"), " ", snappedf(j.segurando, 0.1))
	await _fis(40)
	print("SEGURAR fim ", j.tem.has("misturador2"), " vaca2 ", j.tem.has("vaca2"))
	_tecla(KEY_T, false)
	j.telas.abrir_loja()
	await _foto("27_novidades")
	j.telas.abrir_loja("itens")
	await _foto("14_loja")
	for c in ["carrinho2", "cesta2", "caixa2", "vaca2", "caminhonete"]:
		print("COMPRA ", c, " ", j.comprar(c))
	j.telas.fechar()
	await get_tree().create_timer(0.3).timeout
	j.jogador.position = j.e2.frentes()[0] + Vector3(0, 0.1, 0)
	_olhar(j.e2.alvos()[0][1])
	await _fis(6)
	await _apertar(KEY_5)
	await _apertar(KEY_E)
	print("OVOS cesta ", j.e2.ovos_cesta, " alvo ", j.alvo)
	await _foto("15_ovos", 8)
	j.jogador.position = j.e2.frentes()[0] + Vector3(4, 0.1, 5)
	_olhar(j.e2.alvos()[0][1])
	await _foto("16_galinheiro", 8)
	j.jogador.position = Prototipo.FOGAO + Vector3(-0.3, 0.1, 1.9)
	_olhar(Prototipo.FOGAO + Vector3(-0.2, 1.0, 0))
	j.pegar("carrinho")
	j.leite = 30.0
	j.capim.carrinho = 0.4
	await _fis(6)
	j.leite = 60.0
	j.e2.ovos_cesta = 4
	await _foto("28_ambos", 6)
	await _apertar(KEY_F)
	print("SO OVOS panela ", j.na_panela, " L, ovos ", j.e2.ovos_panela)
	j.pegar("cesta")
	await _apertar(KEY_Q)
	print("SO LEITE com a cesta na mão: panela ", j.na_panela, " L, ovos ", j.e2.ovos_panela, " carrinho ", j.cargas.carrinho)
	print("PANELA ", j.na_panela, " L, ovos ", j.e2.ovos_panela)
	await _foto("17_mexedor", 8)
	var t := j.tempo
	while j.na_panela > 0.0 and j.tempo - t < 40.0:
		await get_tree().physics_frame
	print("MEXEU sozinho em ", snappedf(j.tempo - t, 0.1), " s: ", j.no_balcao)
	await _apertar(KEY_E)
	print("POTES na mão ", j.ferramenta, " ", j.potes, " balcao ", j.potes_balcao)
	await _foto("18_potes_ovo", 8)
	j.jogador.position = j.e2.frentes()[1] + Vector3(0, 0.1, 0)
	_olhar(j.e2.alvos()[1][1])
	await _fis(6)
	await _apertar(KEY_E)
	await _foto("19_caminhonete", 8)
	print("CARGA ", j.e2.carga, " alvo ", j.alvo)
	var antes := j.dinheiro
	await _apertar(KEY_E)
	_olhar(Vector3(j.e2.LADO, 0, j.e2.VAGA.z) + Vector3(0, 1, 0))
	await get_tree().create_timer(0.9).timeout
	await _foto("20_saindo", 2)
	t = j.tempo
	Engine.time_scale = 4.0      # a viagem não precisa ser em tempo real
	while j.e2.caminhao != "parada" and j.tempo - t < 60.0:
		_seguir()
		await get_tree().physics_frame
	Engine.time_scale = 1.0
	print("VOLTOU em ", snappedf(j.tempo - t, 0.1), " s com ", j.dinheiro - antes, " fim ", j.fim)
	j.no_balcao = j.e2.fazer_potes(3, 0.0)
	for c in ["galinheiro2", "envasadora"]:
		print("COMPRA ", c, " ", j.comprar(c))
	print("BALCAO vai para o palete: ", j.no_balcao.size(), " / ", j.e2.no_palete.size())
	j.jogador.position = j.e2.frentes()[0] + Vector3(4, 0.1, 4)
	_olhar(j.e2.alvos()[0][1])
	await _foto("23_galinheiro2", 8)
	j.e2.no_palete.append_array(j.e2.fazer_potes(25, 0.0))
	j.e2._mostrar_palete()
	j.jogador.position = Vector3(-8.6, 0.1, -38.5)
	_olhar(Vector3(-13, 0.8, -44.5))
	await _foto("24_envase", 8)
	j.jogador.position = Prototipo.FOGAO + Vector3(1.5, 0.1, 3.5)
	_olhar(Vector3(-11, 1.0, -45.5))
	await _foto("25_da_cozinha", 8)
	t = j.tempo
	antes = j.dinheiro
	Engine.time_scale = 4.0      # a viagem não precisa ser em tempo real
	while not j.fim and j.tempo - t < 70.0:
		_seguir()
		await get_tree().physics_frame
	Engine.time_scale = 1.0
	print("SOZINHA em ", snappedf(j.tempo - t, 0.1), " s com ", j.dinheiro - antes, " fim ", j.fim, " palete ", j.e2.no_palete.size())
	await get_tree().create_timer(2.7).timeout
	await _foto("21_resultado")
	j.telas.fechar()
	j.pegar("corda")
	j.jogador.position = j.vaca_em(Vector3(1.4, 0.1, -1.0))
	_olhar(j.vaca_em(Vector3(0, 0.7, 0.2)))
	await _fis(6)
	j.usar()
	j.jogador.position = Vector3(0, 0.1, 6)
	j.jogador.rotation.y = 0.0
	await _fis(6)
	await _foto("22_duas_vacas", 8)
	print("DUAS VACAS poe ", j.por_vaca(), " capim ", snappedf(j.e2.capim_em(j.vaca_em()), 0.01))
	j.jogador.position = j.e2.frentes()[0] + Vector3(0, 0.1, 0)
	_olhar(j.e2.alvos()[0][1])
	await _fis(6)
	j.pegar("corda")
	await _apertar(KEY_E)
	print("GALINHEIRO na corda ", j.movendo, " ", j.levando)
	j.jogador.position = Vector3(20, 0.1, -20)
	j.jogador.rotation.y = 0.0
	await _fis(6)
	await _foto("29_galinheiro_corda", 6)
	print("GALINHEIRO poe ", j.por_vaca(), " em ", j.e2.casa_das_galinhas().position.snappedf(0.1))
	await _fis(6)
	await _foto("30_galinheiro_novo", 6)
	j.soltar("galinheiro")
	j.jogador.position = Prototipo.VENDA + Vector3(0, 0.1, 7)
	await _fis(6)
	print("GALINHEIRO na venda recusa ", not j.por_vaca())
	j.devolver_vaca()
	print("GALINHEIRO devolve ", j.e2.casa_das_galinhas().position.snappedf(0.1), " corpo ", j.e2.corpo_do_galinheiro().collision_layer)
	get_tree().quit()


## Corda: leva a vaca, recusa lugar ocupado, devolve e põe no lugar novo.
func _corda() -> void:
	j.pegar("corda")
	j.jogador.position = j.vaca_em(Vector3(2.4, 0.1, 0.6))
	_olhar(j.vaca_em(Vector3(0, 0.7, 0.2)))
	for i in 12:
		await get_tree().physics_frame
	await _foto("10c_corda", 5)
	var de := j.vaca_em()
	j.usar()
	j.jogador.position = Prototipo.VENDA + Vector3(0, 0.1, 5.0)
	j.jogador.rotation.y = 0.0
	for i in 5:
		await get_tree().physics_frame
	print("NA VENDA recusa ", not j.por_vaca())
	await _foto("10d_nao_cabe", 5)
	_mouse(2)
	await get_tree().process_frame
	await get_tree().process_frame
	print("DEVOLVE ", not j.movendo and j.vaca_em().is_equal_approx(de))
	j.soltar_vaca()
	for p: Vector3 in [Vector3(48, 0.1, 0), Vector3(0, 0.1, -44), Vector3(-6.8, 0.1, -39)]:
		j.jogador.position = p
		j.jogador.rotation.y = -PI / 2.0 if p.x > 40 else 0.0
		for i in 5:
			await get_tree().physics_frame
		print("EM ", p, " recusa ", not j.cabe_aqui)
	j.jogador.position = Vector3(5, 0.1, -25)
	for i in 5:
		await get_tree().physics_frame
	await _foto("10e_cabe", 5)
	_tecla(KEY_E, true)
	await get_tree().process_frame
	await get_tree().process_frame
	print("POE ", not j.movendo, " em ", j.vaca_em().snappedf(0.1), " dinheiro ", j.dinheiro)


## Clicar em outra janela pausa o jogo. O teste segue mesmo assim.
func _seguir() -> void:
	if j.parado:
		print("PAUSOU: janela sem foco")
		j.telas.fechar()
		j.parado = false


func _apertar(k: Key) -> void:
	_tecla(k, true)
	for i in 3:
		await get_tree().process_frame
	_tecla(k, false)


func _fis(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _tecla(k: Key, ap: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.keycode = k
	e.pressed = ap
	Input.parse_input_event(e)


func _mouse(b: int, onde := Vector2(640, 360)) -> void:
	for ap: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = b as MouseButton
		e.pressed = ap
		e.position = onde
		e.global_position = onde
		Input.parse_input_event(e)


func _clicar(onde: Vector2) -> void:
	var m := InputEventMouseMotion.new()
	m.position = onde
	m.global_position = onde
	Input.parse_input_event(m)
	await get_tree().process_frame
	_mouse(1, onde)
	for i in 3:
		await get_tree().process_frame


func _olhar(p: Vector3) -> void:
	var v := p - (j.jogador.position + Vector3(0, 1.62, 0))
	j.jogador.rotation.y = atan2(-v.x, -v.z)
	j.camera.rotation.x = atan2(v.y, Vector2(v.x, v.z).length())


func _em(p: Vector3, olha: Vector3, nome: String) -> void:
	j.jogador.position = p
	_olhar(olha)
	if nome:
		await _foto(nome)


func _foto(nome: String, espera := 25) -> void:
	for i in espera:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(pasta + nome + ".jpg", 0.85)
