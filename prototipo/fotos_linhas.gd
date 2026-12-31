extends Node
## Confere canos e esteiras com o mouse de verdade, e tira fotos. Uso: rodar fotos_linhas.tscn, em janela, com -- pasta=C:/onde/salvar

var j: Prototipo
var pasta := ""
var parte := ""              # parte=cresce: o curral, o segundo misturador e o painel. parte=espera: o que fazer enquanto a caminhonete viaja, e a meta de 120. parte=milho: a lavoura. parte=exporta: as encomendas. parte=junta: linhas coladas, somar, dividir e o número de cada máquina


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("pasta="):
			pasta = a.trim_prefix("pasta=")
		if a.begins_with("parte="):
			parte = a.trim_prefix("parte=")
	j = Prototipo.new()
	j.direto = true
	add_child(j)
	await _fis(10)
	if parte in ["loja", "loja_completa"]:
		j.direto = false      # aqui o que se compra passa pela mão, como no jogo
		if parte == "loja":
			await _loja()
		else:
			await _loja_completa()
		get_tree().quit()
		return
	if parte == "completa":
		await _completa()
		get_tree().quit()
		return
	if parte == "cresce":
		await _cresce()
		get_tree().quit()
		return
	if parte == "espera":
		await _na_espera()
		get_tree().quit()
		return
	if parte == "junta":
		await _junta()
		get_tree().quit()
		return
	if parte == "exporta":
		await _exporta()
		get_tree().quit()
		return
	if parte == "milho":
		await _milho()
		get_tree().quit()
		return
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
	j.pegar("leite")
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


func _cresce() -> void:
	await get_tree().create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(pasta.path_join("c0_inicio.jpg"))
	j.partir_de("fabrica")
	j.telas.fechar()
	await _fis(20)
	var li := j.linhas
	print("PARTIU ligadas ", li.ligadas(), " base ", li.base(), " taxas ", li.taxas(), " gargalo ", li.gargalo(), " proxima ", j.proxima().nome)
	await _ver(Vector3(-2, 0.1, -28), Vector3(-7, 0.6, -42), "c1_partida")
	j.dinheiro = 90000.0
	j.telas.abrir_loja()
	await get_tree().create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(pasta.path_join("c2_loja.jpg"))
	j.telas.fechar()
	print("COMPRA ", j.comprar("curral"), " ", j.comprar("misturador"), " em ", li.pecas.curral.position, " ", li.pecas.misturador.position)
	await _fis(5)
	j.pegar("cano")
	await _ver(Vector3(-8, 0.1, -31), Vector3(-14, 0.8, -37), "c3_misturador")
	print("LIGAR ", li.ligar("cano", "curral", "receptor"), "|", li.ligar("cano", "receptor", "misturador"), "|", li.ligar("cano", "misturador", "envasadora"), "|", li.ligar("esteira", "deposito", "misturador"), "| faltam ", li.faltam())
	j.pegar("leite")
	j.jogador.position = li.pecas.curral.position + Vector3(1.5, 0.1, -4.6)
	await _mira(j.jogador.position, li.pecas.curral.position + Vector3(0.5, 1.0, -2))
	print("MIRA ", j.alvo, " ", j.melhoria_aqui())
	for i in 4:
		j.comprar("mais_vaca")
	await _ver(li.pecas.curral.position + Vector3(4, 0.1, -7), li.pecas.curral.position + Vector3(0, 1.3, 0), "c4_curral")
	await _ver(Vector3(-20, 0.1, -40.5), Vector3(-11, 1.0, -40), "c5_linhas")
	await _ver(Vector3(-5, 0.1, -39), Vector3(-12, 1.0, -41), "c6_segundo")
	print("COMPRA ", j.comprar("galinheiro3"), " ", j.comprar("galinheiro4"), " ", j.comprar("caminhonete2"), " taxas ", li.taxas(), " gargalo '", li.gargalo(), "'")
	await _ver(j.e2.frentes()[0] + Vector3(3, 0.1, -3), j.e2.alvos()[0][1], "c7_galinheiro4")
	await _ver(Vector3(-9.5, 0.1, -38.5), Vector3(-14, 1.2, -42), "c8_caminhonete")
	j.soltar("curral")
	j.jogador.position = Vector3(10, 0.1, 5)
	j.jogador.rotation.y = PI
	await _fis(4)
	print("MUDAR curral ", j.por_vaca(), " faltam ", li.faltam(), " taxa ", li.taxas().Leite, " | ", li.ligar("cano", "curral", "receptor"))
	Engine.time_scale = 4.0
	var t := j.tempo
	while not j.fim and j.tempo - t < 90.0:
		await _fis(1)
	Engine.time_scale = 1.0
	print("FIM ", j.fim, " em ", snappedf(j.tempo - t, 0.1), " s saindo ", li.feitos.size())
	await get_tree().create_timer(3.0).timeout
	await _foto("c9_fim")


func _junta() -> void:
	j.partir_de("exporta")
	j.telas.fechar()
	await _fis(20)
	var li := j.linhas
	var fx := li.fluxo
	print("PARTIU faltam ", li.faltam(), " ligadas ", li.ligadas())
	# ninguém corre colado em ninguém
	var ruins := []
	for i in li.linhas.size():
		for k in i:
			if li._colada(li._trilho(li.linhas[i], false), li.linhas[i], li.linhas[k], li._trilho(li.linhas[k])):
				ruins.append([li.linhas[i].de, li.linhas[i].para, li.linhas[k].de, li.linhas[k].para])
	print("COLADAS na partida ", ruins)
	# uma linha nova ao lado de outra, em um lugar vazio
	j.dinheiro = 90000.0
	for tipo: String in ["cano", "esteira"]:
		var de := Vector3(-30, 0, 20) if tipo == "cano" else Vector3(-10, 0, 20)
		var a := {"tipo": tipo, "de": "", "sai": true, "para": "", "pontos": [de], "nos": [], "pago": 0.0, "livres": 0, "ini": 0}
		print("SOLTA ", li.construir(a, {"pos": de + Vector3(0, 0, 8), "q": ""}, false))
		for x: float in [0.0, 0.3, 0.5, 0.7, 1.0, 1.2]:
			var b := {"tipo": tipo, "de": "", "sai": true, "para": "", "pontos": [de + Vector3(x, 0, 2)], "nos": [], "pago": 0.0, "livres": 0, "ini": 0}
			var c := li._rota_ate(b, {"pos": de + Vector3(x, 0, 6), "q": ""}, false, 0.0)
			print("AO LADO ", tipo, " a ", x, " m: '", li._problema(b, {"pos": de + Vector3(x, 0, 6), "q": ""}, c).left(28), "'")
		if a.has("id"):
			li._guardar(a)
	# junções
	var js := fx.juncoes()
	print("JUNÇÕES ", js.map(func(x: Dictionary) -> String: return "%s %s %s" % [x.tipo, "soma" if x.soma else "divide", x.q]))
	for tipo: String in ["cano", "esteira"]:
		for soma: bool in [false, true]:
			var x: Array = js.filter(func(y: Dictionary) -> bool: return y.tipo == tipo and y.soma == soma and (soma or y.q in Fluxo.DIVIDEM))
			if x:
				j.pegar(tipo)
				await _mira(x[0].p + Vector3(1.8, 0, 2.2), x[0].p)
				await _fis(4)
				print("MIRA ", tipo, " ", x[0].q, " ", j.telas._comandos().slice(0, 2))
				if not soma:
					_tecla(KEY_F)
					await _fis(4)
					print("  F ", j.telas._comandos().slice(0, 2))
				await _foto("n_%s_%s" % [tipo, "soma" if soma else "divide"])
	fx.prefere.clear()
	# os números de cada máquina, e o efeito da escolha
	j.pegar("leite")
	for quem: String in ["", "misturador3"]:
		fx.prefere["receptor"] = quem
		for q: String in li.vacas:
			li.vacas[q] = 2      # pouco leite: aí a divisão pesa
		Engine.time_scale = 4.0
		var t := j.tempo
		while j.tempo - t < 80.0:
			await _fis(1)
		Engine.time_scale = 1.0
		print("DIVIDE '", quem, "' ", fx.destinos("receptor").map(func(q: String) -> String: return "%s %d L" % [q, roundi(fx.por_minuto("receptor", q))]))
	for q: String in ["curral", "silo", "granja", "misturador3", "receptor"]:
		await _ver(li.pecas[q].position + Vector3(3.2, 0.1, -5.6), li.pecas[q].position + Vector3(0, 1.4, 0), "n_numero_" + q)
		print("NA TELA ", q, " ", j.telas._placas.keys().filter(func(x: String) -> bool: return j.telas._placas[x].visible).map(func(x: String) -> String: return "%s: %s %s" % [x, j.telas._placas[x].get_child(1).text, j.telas._placas[x].get_child(2).text]))
	print("NÚMEROS ", (li.pecas.keys() + ["panela", "galinheiro", "envasadora", "caminhonete"]).map(func(q: String) -> String: return "%s %d %s %s" % [q, roundi(fx.numeros(q).agora), fx.numeros(q).unidade, fx.numeros(q).falta]))


## Contêiner posto com o martelo, esteira, encomenda e entrega, saindo dos $ 21.000 por minuto.
func _exporta() -> void:
	await get_tree().create_timer(0.5).timeout
	await _foto("x0_inicio")
	j.partir_de("exporta")
	j.telas.fechar()
	await _fis(20)
	var li := j.linhas
	var x := j.exporta
	j.pegar("ovos")
	await get_tree().create_timer(0.6).timeout
	await _foto("y1_nomes")
	await get_tree().create_timer(3.0).timeout
	await _foto("y2_icones")
	print("PARTIU faltam ", li.faltam(), " ração ", Milho.CRIACAO.map(func(q: String) -> bool: return li.ligada("moinho", q)), " taxas ", li.taxas(), " próxima ", j.proxima().nome, " dinheiro ", j.dinheiro)
	await _de_cima("x1_cima")
	j.telas.abrir_loja("extratora")
	await get_tree().create_timer(0.6).timeout
	await _foto("x2_loja_milho")
	j.telas.abrir_loja("conteiner")
	await get_tree().create_timer(0.6).timeout
	await _foto("x3_loja")
	j.direto = false
	print("COMPRA ", j.comprar("conteiner"), " guardado ", j.guardados)
	j.telas.fechar()
	await _fis(4)
	print("MARTELO na mão ", j.ferramenta)
	var pos := false
	for p: Vector3 in Linhas.LUGARES.conteiner:
		j.jogador.position = p + Vector3(0, 0.1, 7.0)
		j.jogador.rotation.y = 0.0
		j.camera.rotation.x = -0.35
		await _fis(3)
		j.puxar()
		await _fis(3)
		if j.cabe_aqui and j.por_vaca():
			pos = true
			break
		j.devolver_vaca()
	await _fis(4)
	print("LUGAR ", pos, " em ", li.pecas.conteiner.position if pos else "nenhum", " ferramenta ", j.ferramenta, " paradas ", li.paradas())
	var c: Node3D = li.pecas.conteiner
	await get_tree().create_timer(3.2).timeout
	await _ver(c.to_global(Vector3(5, 0, 9)), c.global_position + Vector3(0, 1.6, 0), "x4_parada")
	print("ANTES DE LIGAR aceita ", x.aceitar(0), " meta '", j.telas._diz_meta(), "'")
	print("LIGAR ", li.ligar("esteira", "envasadora", "conteiner"))
	j.pegar("leite")
	j.telas.encomendas()
	await get_tree().create_timer(0.3).timeout
	await _foto("x5_encomendas")
	j.telas.fechar()
	j.milho.primeiro = 1
	Engine.time_scale = 4.0
	for i in 3:
		var o := x.ofertas[1 if i == 0 else 0]
		var t := j.tempo
		var antes := j.dinheiro
		print("ACEITOU ", x.aceitar(1 if i == 0 else 0), " ", Exporta.pede(o), " ", o.pressa, " prazo ", o.prazo, " paga ", o.paga)
		if i:      # o ritmo já foi medido na primeira: aqui é só o fim de cada uma
			o.tem_ovo = maxi(0, o.ovo - 12)
			o.tem_hiper = maxi(0, o.hiper - 4)
		if i == 2:
			o.resta = 1.0
		var foto := false
		while x.ativas and j.tempo - t < 260.0:
			await _fis(1)
			if i == 0 and not foto and o.tem_hiper > o.hiper / 2:
				foto = true
				Engine.time_scale = 1.0
				await _ver(c.to_global(Vector3(3.5, 0, 8.5)), c.global_position + Vector3(0, 1.4, 2.0), "x6_enchendo")
				j.telas.encomendas()
				await get_tree().create_timer(0.3).timeout
				await _foto("x7_andamento")
				j.telas.fechar()
				Engine.time_scale = 4.0
		print("ENTREGA em ", int(j.tempo - t), " s, no prazo ", x.no_prazo, " atrasadas ", x.atrasadas, " entrou ", int(j.dinheiro - antes))
	Engine.time_scale = 1.0
	j.dinheiro = 400000.0
	print("MELHORIAS ", j.comprar("prensa2"), " ", j.comprar("doca2"), " vagas ", x.vagas(), " aceita duas ", x.aceitar(0), " ", x.aceitar(0), " ", x.aceitar(0))
	x.desistir(x.ativas[0])
	print("DESISTIU sobram ", x.ativas.size())
	x.no_prazo = Exporta.META - 1
	x.ativas[0].tem_ovo = x.ativas[0].ovo
	x.ativas[0].tem_hiper = x.ativas[0].hiper
	await _fis(3)
	print("PRONTO ", x.pronto)
	await get_tree().create_timer(3.0).timeout
	await _foto("x8_fim")


## Lavoura, silo, ração e hipercalórico, saindo dos 120 por minuto.
func _milho() -> void:
	j.partir_de("cento")
	j.telas.fechar()
	await _fis(20)
	var li := j.linhas
	var m := j.milho
	print("PARTIU faltam ", li.faltam(), " taxas ", li.taxas(), " vale ", m.valor(), " próxima ", j.proxima().nome, " dinheiro ", j.dinheiro)
	await _de_cima("m0_cima")
	j.dinheiro = 200000.0
	print("COMPRA ", j.comprar("lavoura"), " em ", li.pecas.lavoura.position)
	await _fis(2)
	print("FERRAMENTA na mão ", j.ferramenta)
	await _fis(3)
	for id: String in ["silo", "moinho", "extratora"]:
		print("COMPRA ", id, " ", j.comprar(id), " em ", li.pecas[id].position)
		await _fis(3)
	await _ver(li.pecas.curral.position + Vector3(-2, 0, 8), li.pecas.curral.position + Vector3(0, 1.0, 2), "m1_boca_curral")
	for tipo: String in Linhas.LIGA:
		for p: Array in Linhas.LIGA[tipo]:
			if not li.ligada(p[0], p[1]) and li.porta(tipo, p[0], true) and li.porta(tipo, p[1], false):
				print("LIGAR ", p, " ", li.ligar(tipo, p[0], p[1]))
	j.pegar("leite")
	var silo: Vector3 = li.pecas.silo.position
	await _ver(silo + Vector3(2.6, 0, -1.5), silo + Vector3(0, 1.1, 0), "m2_silo")
	var antes := m.primeiro
	_tecla(KEY_E)
	await _fis(4)
	print("SILO alvo ", j.alvo, " de ", antes, " para ", m.primeiro)
	for modo in 3:
		m.primeiro = modo
		Engine.time_scale = 4.0
		var t := j.tempo
		while j.tempo - t < 75.0 and not m.pronto:
			await _fis(1)
		Engine.time_scale = 1.0
		print("MODO ", Milho.PRIMEIRO[modo], ": hipercalóricos por minuto ", m.feitos.size(), " cochos ", m.cocho, " grãos ", int(m.graos), " taxas ", li.taxas(), " vale ", int(m.valor()))
	await _ver(li.pecas.lavoura.position + Vector3(-6, 0, -8), li.pecas.lavoura.position + Vector3(0, 0.8, 0), "m3_lavoura")
	await _ver(li.pecas.moinho.position + Vector3(4, 0, -6), li.pecas.moinho.position + Vector3(0, 1.0, 0), "m4_moinho")
	await _ver(li.pecas.extratora.position + Vector3(4, 0, 6), li.pecas.extratora.position + Vector3(0, 1.0, 0), "m5_extratora")
	print("MELHORIAS ", j.comprar("turbo"), " ", j.comprar("irrigacao"), " ", j.comprar("lavoura2"), " ", li.ligar("esteira", "lavoura2", "silo"), " misturador ", li.taxas().Misturador, " por lavoura ", m.por_lavoura())
	await _de_cima("m6_cima")
	Engine.time_scale = 4.0
	var t2 := j.tempo
	while j.tempo - t2 < 90.0 and not m.pronto:
		await _fis(1)
	Engine.time_scale = 1.0
	print("PRONTO ", m.pronto, " em ", int(j.tempo - t2), " s, vale ", int(m.valor()), " taxas ", li.taxas())
	await get_tree().create_timer(3.0).timeout
	await _foto("m7_fim")


func _de_cima(nome: String) -> void:
	var c := Camera3D.new()
	add_child(c)
	c.position = Vector3(8, 52, -20)
	c.rotation.x = -PI / 2.0
	c.make_current()
	await _foto(nome)
	c.queue_free()
	j.camera.make_current()


## Palete na mão, vacas no curral, melhorias da caminhonete, guardar a linha certa e as peças da segunda meta.
func _na_espera() -> void:
	j.partir_de("fabrica")
	j.telas.fechar()
	await _fis(20)
	var li := j.linhas
	var e := j.e2
	print("COMEÇO dinheiro ", j.dinheiro, " palete ", e.no_palete.size(), " potes por minuto da caminhonete ", snappedf(e.potes_por_minuto(), 0.1))
	e.envasar(e.potes_de(12, 12, 0.0, true))
	var palete: Vector3 = e.alvos().filter(func(a: Array) -> bool: return a[0] == "palete")[0][1]
	await _ver(palete + Vector3(0.3, 0, 2.6), palete, "e1_palete")
	var alvo := j.alvo
	_tecla(KEY_E)
	await _fis(4)
	print("PALETE alvo ", alvo, " na caixa ", j.potes, " ferramenta ", j.ferramenta, " vale ", j.valor_na_mao())
	await _ver(Prototipo.VENDA + Vector3(0, 0, 2.6), Prototipo.VENDA + Vector3(0, 1.1, 0.6), "e2_vende")
	var antes := j.dinheiro
	_tecla(KEY_E)
	await _fis(4)
	print("VENDA na mão ", j.dinheiro - antes, " sobrou ", j.potes)
	j.dinheiro = 200000.0
	for id: String in ["motor", "cliente", "caminhonete2", "caminhonete3"]:
		print("CAMINHONETE ", id, " ", j.comprar(id), " ", snappedf(e.potes_por_minuto(), 0.1))
	print("CURRAL ", j.comprar("curral"), " ", li.ligar("cano", "curral", "receptor"), "| leite ", li.taxas().Leite)
	# as da ordenhadeira vão para o curral, com a corda e a tecla E
	j.pegar("corda")
	var c: Node3D = li.pecas.curral
	j.soltar("vaca")
	await _mira(c.position + Vector3(0.5, 0, 7.5), c.position + Vector3(0, 1, 0))
	await _foto("e3_levando")
	print("PERTO ", j.curral_na_frente(), " comandos ", j.telas._comandos())
	_tecla(KEY_E)
	await _fis(6)
	print("VACAS ", li.vacas, " movendo ", j.movendo, " base ", li.base(), " leite ", li.taxas().Leite, " faltam ", li.faltam(), " próxima vaca ", li.mais_uma("curral").preco)
	j.pegar("leite")
	await _ver(c.position + Vector3(1.6, 0, -4.6), c.position + Vector3(1.2, 1.0, -2), "e4_curral")
	for i in 6:
		_mouse(MOUSE_BUTTON_LEFT if i % 2 else MOUSE_BUTTON_RIGHT, true)
		await _fis(8)
	print("ORDENHA no curral ", j.alvo, " ", snappedf(j.cargas.leite, 0.1), " L")
	# duas linhas perto uma da outra: sai a que está na mira, e não a mais antiga
	j.pegar("cano")
	for l in li.linhas.duplicate():
		if l.tipo == "cano" and l.para != "":
			var m: Vector3 = (l.pontos[0] + l.pontos[1]) / 2.0
			await _mira(m + Vector3(1.5, 0, 1.5), m)
			print("MIRADA certa ", is_same(li.mirada(), l) or li.mirada(), " diz ", li.comandos()[-1])
			break
	print("MISTURADOR ", j.comprar("misturador"), " galinheiro ", j.comprar("galinheiro3"), " ", j.comprar("galinheiro4"))
	for id: String in ["curral2", "granja", "misturador3"]:
		print("PEÇA ", id, " ", j.comprar(id), " em ", li.pecas[id].position)
		await _fis(3)
	for i in 3:
		for p: Array in li.faltam():
			var erro := li.ligar("cano" if p in Linhas.LIGA.cano else "esteira", p[0], p[1])
			print("LIGAR ", p, " ", erro)
			if erro:      # o mapa, para achar o que fecha o caminho
				for q: String in li.pecas:
					print("  peça ", q, " ", li.pecas[q].position.snappedf(0.1))
				for l in li.linhas:
					print("  linha ", l.tipo, " ", l.de, " > ", l.para, " ", l.pontos.map(func(x: Vector3) -> Vector3: return x.snappedf(0.1)))
	while li.mais_uma("curral"):
		li.comprar_vaca("curral")
	print("PREÇO no segundo curral ", li.mais_uma("curral2").preco, " taxas ", li.taxas())
	j.fim = true
	li.dobrou = false
	print("META ", li.meta(), " gargalo '", li.gargalo(), "'")
	j.pegar("leite")
	await _ver(li.pecas.granja.position + Vector3(6, 0, -5), li.pecas.granja.position + Vector3(0, 1.2, 0), "e5_granja")
	await _ver(li.pecas.misturador3.position + Vector3(4, 0, 6), li.pecas.misturador3.position + Vector3(0, 1.2, 0), "e6_terceiro")
	await _ver(li.pecas.curral2.position + Vector3(5, 0, -8), li.pecas.curral2.position + Vector3(0, 1.2, 0), "e7_curral2")
	Engine.time_scale = 4.0
	var t := j.tempo
	while not li.dobrou and j.tempo - t < 60.0:
		await _fis(1)
	var bateu := snappedf(j.tempo - t, 0.1)
	while j.tempo - t < 100.0:
		await _fis(1)
	Engine.time_scale = 1.0
	print("DOBRO ", li.dobrou, " em ", bateu, " s, saindo ", li.feitos.size(), " por minuto. Leite ", int(li.leite), " ovos ", li.ovos, " palete ", e.no_palete.size())
	await _ver(Vector3(-20, 0.1, -40.5), Vector3(-11, 1.0, -40), "e8_tudo")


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


## A fazenda completa: as cinco linhas, as placas, mudar nível, mudar de lugar com as ligações e a árvore.
func _completa() -> void:
	j.telas.fechar()
	await j.partir_completa()
	var li := j.linhas
	var pl := j.planta
	await _fis(60 * 14)
	await _ver(Vector3(-4, 0.1, -27), Vector3(-4, 3, 0), "f1_frente")
	await _ver(Vector3(29, 0.1, -18), Vector3(33.6, 1.5, -6), "f2_caminhao")
	await _ver(Vector3(28, 0.1, 5), Vector3(33.6, 1.5, 0), "f3_misturador")
	await _ver(Vector3(33, 0.1, 27), Vector3(29, 1.5, 19), "f4_curral5")
	await _ver(Vector3(44, 0.1, 40), Vector3(30, 1, 33), "f5_milho")
	j.jogador.position = Vector3(-4, 26, -34)
	j.camera.rotation.x = -0.75
	j.jogador.rotation.y = PI
	j.set_process(false)
	await _foto("f6_de_cima")
	j.set_process(true)
	await _ver(Vector3(41, 0.1, -3), Vector3(34.6, 1.5, -3.5), "n1_refinadora")
	await _ver(Vector3(28.5, 0.1, -13), Vector3(33.6, 1.2, -15.5), "n2_encaixotadora")
	await _ver(Vector3(19, 0.1, -20), Vector3(14.2, 1.2, -13), "n3_caixas")
	await _ver(Vector3(24, 0.1, -30), Vector3(26, 2, -12), "n4_frente")
	j.telas.visible = false
	var vistos := {}      # a esteira de potes de cada produto, de perto e de longe, onde a versão leve aparece
	for l: Dictionary in li.linhas:
		var quais: Array = l.produtos.values() if l.get("potes", false) else []
		if quais.is_empty() or quais.all(func(x: String) -> bool: return vistos.has(x)):
			continue
		for x: String in quais:
			vistos[x] = true
		var meio: Vector3 = l.trilho[l.trilho.size() / 2]
		for d: float in [4.0, 25.0]:
			j.jogador.position = meio + Vector3(0.35, 0.35, -0.6).normalized() * d
			j.camera.look_at(meio)
			j.set_process(false)
			j.jogador.set_physics_process(false)
			await _foto("l_%s_%s" % [quais[0], "perto" if d < 10.0 else "longe"])
			j.set_process(true)
			j.jogador.set_physics_process(true)
	j.camera.rotation = Vector3.ZERO
	j.telas.visible = true
	var bateu := {}
	for d: String in pl.fichas:      # nenhum caminhão pode passar por dentro de máquina ou da vaga de outro
		var fd: Dictionary = pl.fichas[d]
		if fd.tipo != "doca":
			continue
		var era := [fd.caminhao, fd.s]
		fd.caminhao = "viajando"
		for k in 120:
			fd.s = k * 0.05
			pl._dirigir(d, 0.05)
			if not fd.carro.visible:
				continue
			var p: Vector3 = fd.carro.global_position
			for o: String in li.pecas:
				if o != d and maxf(absf(li.pecas[o].position.x - p.x), absf(li.pecas[o].position.z - p.z)) < Linhas.tam(o) / 2.0 + 0.9:
					bateu[d + " em " + o] = p.round()
				if o != d and "#" in o and pl.fichas[o].tipo == "doca":
					var c: Vector3 = li.pecas[o].to_local(p) + Vector3(0, 0, 5.4)
					if absf(c.x) < 2.4 and absf(c.z) < 4.8:
						bateu[d + " na vaga de " + o] = p.round()
		fd.caminhao = era[0]
		fd.s = era[1]
	print("CAMINHÕES bateram ", bateu)
	await _ver(Vector3(-27, 0.1, 26), Vector3(-25, 1, 33), "p1_soja")
	await _ver(Vector3(-21.5, 0.1, 40), Vector3(-22.5, 0.8, 36.5), "p2_peixe")
	await _ver(Vector3(-22, 0.1, 47), Vector3(-25, 1.2, 43), "p3_amendoim")
	await _ver(Vector3(24, 0.1, 13.5), Vector3(19.2, 1.4, 13.3), "p4_organizador")
	await _ver(Vector3(11, 0.1, -31), Vector3(10, 1.5, -43), "p5_vagas")
	await _mira(Vector3(6.4, 0, -40.3), Vector3(6.4, 1.3, -42.6))
	print("QUADRO ", j.alvo, " ", j.telas._comandos())
	for f: String in Maquinas.EQUIPE:
		pl.contratar(5, f)
		pl.contratar(6, f)
	await _ver(Vector3(-29, 0.1, 27), Vector3(-27, 1, 33), "p6_equipe")
	j.telas.equipe()
	await _foto("p7_quadro")
	j.telas.fechar()
	j.jogador.position = Vector3(-22, 20, 20)
	j.camera.rotation.x = -0.85
	j.jogador.rotation.y = PI
	j.set_process(false)
	await _foto("p8_canto")
	j.set_process(true)
	var q: String = pl.faixas[0].pecas[5]      # a envasadora da linha 1
	await _mira(li.pecas[q].position + Vector3(3, 0, 0.4), li.pecas[q].position + Vector3(0, 1.2, 0))
	print("NA MIRA ", j.alvo, " ", j.melhoria_aqui(), " ", j.telas._comandos())
	await _foto("f7_envasadora")
	j.comprar("nivel")
	await _fis(20)
	print("NÍVEL ", pl.fichas[q].nivel)
	await _foto("f8_subiu")
	# levar o depósito para o lado, com a corda: as esteiras vão junto
	q = pl.faixas[0].pecas[3]
	var antes: Vector3 = li.pecas[q].position
	var quantas := li.linhas.size()
	j.soltar(q)
	await _mira(antes + Vector3(1.0, 0, 4.6), antes + Vector3(1.0, 0, 0))
	await _fis(4)
	print("CABE ", j.cabe_aqui, " em ", li.pecas[q].position)
	j.por_vaca()
	await _fis(20)
	print("MUDOU ", antes, " para ", li.pecas[q].position, " linhas ", quantas, " ", li.linhas.size(), " falta '", pl.falta(q), "' aviso ", j.telas._aviso.text)
	await _ver(li.pecas[q].position + Vector3(4, 0, 6), li.pecas[q].position, "f9_mudou")
	j.pegar("esteira")
	await _ver(Vector3(-28, 0.1, 6), Vector3(-34, 1, 6), "f10_esteira_na_mao")
	var t := Time.get_ticks_usec()
	for i in 60:
		await get_tree().process_frame
	print("COM A ESTEIRA NA MÃO, ms por quadro ", (Time.get_ticks_usec() - t) / 60000.0)
	j.pegar("corda")
	t = Time.get_ticks_usec()
	for i in 60:
		await get_tree().process_frame
	print("SEM, ms por quadro ", (Time.get_ticks_usec() - t) / 60000.0)
	j.telas.arvore()
	pl.trocar_skill("reguladas")
	j.telas.arvore()
	await _foto("f11_arvore")
	pl.trocar_skill("reguladas")
	j.telas.fechar()
	print("COMPLETA pronta")


# ------------------------------------------------------------------ a loja, as teclas e a mudança com as linhas junto

func _confere(o_que: String, certo: bool, extra: Variant = "") -> void:
	print("ok    " if certo else "RUIM  ", o_que, " ", extra)


func _aperta(k: Key) -> void:
	_tecla(k)
	await _fis(3)


## Clica com o mouse em um ponto da tela.
func _clica_em(p: Vector2) -> void:
	for aperta: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = aperta
		e.position = get_viewport().get_screen_transform() * p
		e.global_position = e.position
		Input.parse_input_event(e)
		await _fis(2)


## A etiqueta com este texto, na loja aberta.
func _etiqueta(de: String, t: String) -> Vector2:
	var perto := INF
	var achou := Vector2.ZERO
	var c: Vector2 = j.telas.loja._alvos[de].n.get_global_rect().get_center()
	for l: Label in j.telas.loja.find_children("*", "Label", true, false):
		if l.text == t and l.get_global_rect().get_center().distance_to(c) < perto:
			perto = l.get_global_rect().get_center().distance_to(c)
			achou = l.get_global_rect().get_center()
	return achou


## As 8 teclas: cada uma põe na mão o que promete.
func _teclas(prefixo: String) -> void:
	for i in Prototipo.FERRAMENTAS.size():
		var id: String = Prototipo.FERRAMENTAS[i].id
		j.pegar("mao_livre" if id != "mao_livre" else "corda")
		await _aperta((KEY_1 + i) as Key)
		_confere("tecla %d" % (i + 1), j.ferramenta == id, j.nome_de(id))
		if i < 4:
			await _foto("%s_tecla%d" % [prefixo, i + 1])


## Leva a peça na mão até este lugar e espera a conta das linhas.
func _leva_ate(p: Vector3) -> void:
	await _mira(p + Vector3(0, 0, 6.5), p)
	await _fis(30)


## Passa por todas as prateleiras com a tecla S: n máquinas ou prateleiras fechadas, no máximo 5 por tela, todas dentro da tela e nenhuma em cima da outra.
func _pecas_da_loja(n: int) -> void:
	var vistas := []
	var voltas: int = j.telas.loja._tabuas().size()
	for i in voltas:
		var a: Dictionary = j.telas.loja._alvos
		var areas := a.values().map(func(x: Dictionary) -> Rect2: return x.n.get_global_rect())
		_confere("prateleira %d: até 5, e cabem na tela" % (i + 1), a.size() in range(1, 6) and areas.all(func(r: Rect2) -> bool: return Rect2(Vector2.ZERO, j.telas.loja.size).encloses(r)), a.keys())
		_confere("prateleira %d: ninguém em cima de ninguém" % (i + 1), areas.all(func(r: Rect2) -> bool: return areas.filter(func(o: Rect2) -> bool: return o.intersects(r)).size() == 1))
		vistas.append_array(a.keys().filter(func(q: String) -> bool: return q not in vistas))
		await _aperta(KEY_S)
	_confere("quantas máquinas e prateleiras fechadas", vistas.size() == n, vistas)


## Partida normal.
func _loja() -> void:
	var li := j.linhas
	j.loja_aberta = true
	j.telas.fechar()
	j.dinheiro = 30.0
	j.telas.abrir_loja()
	_confere("abre na próxima compra", j.telas.loja.pagina == 1 and j.telas.loja.sel == "v" + j.proxima().id, j.telas.loja.sel)
	await _foto("q0_comeco_ferramentas")
	await _aperta(KEY_TAB)
	await _foto("q0_comeco")
	await _pecas_da_loja(7)
	j.telas.loja._escolher("l1")
	await _foto("q0_fechada")
	j.telas.fechar()
	j.partir_de("cento")
	await _fis(20)
	j.telas.fechar()
	j.dinheiro = 60000.0
	j.telas.abrir_loja()
	await _foto("q1_maquinas")
	await _pecas_da_loja(13)
	j.telas.loja._escolher("clavoura")
	await _foto("q1b_milho")
	j.telas.loja._escolher("creceptor")
	await _foto("q1c_fabrica")
	# constrói pelo teclado
	j.telas.loja._escolher("clavoura")
	var antes := j.dinheiro
	await _aperta(KEY_E)
	_confere("E constrói a lavoura", j.guardados == ["lavoura"] and antes - j.dinheiro == 8000.0, antes - j.dinheiro)
	await _foto("q2_guardada")
	# melhora com o mouse, na etiqueta creme
	j.telas.loja._escolher("cmisturador")
	await _fis(2)
	antes = j.dinheiro
	await _clica_em(_etiqueta("cmisturador", Dados.dinheiro(12000.0)))
	_confere("a etiqueta creme melhora", j.tem.has("turbo") and antes - j.dinheiro == 12000.0, antes - j.dinheiro)
	await _foto("q3_melhorou")
	_confere("sem mais unidades, a dourada some", j.telas.loja.maquina("misturador").mais.is_empty() and j.telas.loja.maquina("curral").mais.is_empty() and j.telas.loja.maquina("galinheiro").mais.is_empty())
	await _aperta(KEY_TAB)
	await _foto("q4_ferramentas")
	for id: String in ["caixa3", "caixa4", "cesta3", "cesta4"]:
		antes = j.dinheiro
		j.telas.loja._escolher("fpotes" if id.begins_with("caixa") else "fovos")
		await _aperta(KEY_E)
		_confere("ferramenta " + id, j.tem.has(id) and antes - j.dinheiro == Prototipo.compra(id).preco, antes - j.dinheiro)
	await _foto("q5_ferramentas_cheias")
	_confere("cabem 48 e 48", j.cabe_caixa() == 48 and j.e2.cabe_cesta() == 48)
	await _aperta(KEY_ESCAPE)
	_confere("Esc fecha", not j.parado)
	await _fis(4)
	_confere("martelo na mão", j.ferramenta == "martelo", j.ferramenta)
	# põe no lugar
	await _mira(Vector3(26, 0, -10), Vector3(26, 0, -17))
	await _clica()
	await _fis(6)
	await _foto("q6_construindo")
	await _clica()
	await _fis(4)
	_confere("lavoura no lugar", li.pecas.has("lavoura") and j.guardados.is_empty(), li.pecas.lavoura.position if li.pecas.has("lavoura") else "")
	# as teclas, com a mão cheia
	j.cargas.leite = 45.0
	j.na_caixa.append_array(j.e2.potes_de(40, 20, 0.0, false))
	j.e2.ovos_cesta = 41
	j._mostrar_carga()
	await _mira(Vector3(2, 0, -12), Vector3(-2, 1.2, -30))
	await _teclas("q7")
	await _sem_caminho("deposito", Vector3(-10, 0, -22), "q9d")
	await _muda("receptor", [Vector3(-2, 0, -20), Vector3(2, 0, -28)], "q8")
	await _muda("deposito", [Vector3(-7, 0, -30), Vector3(-6, 0, -26), Vector3(-12, 0, -30), Vector3(-9, 0, -34)], "q9")


## Muda uma peça ligada: a prévia, sem dinheiro, com dinheiro, e de volta.
func _muda(q: String, lugares: Array, nome: String) -> void:
	var li := j.linhas
	var ligadas := li.ligadas()
	var era: Transform3D = li.pecas[q].transform
	j.pegar("martelo")
	j.soltar(q)
	j._giro = era.basis.get_euler().y
	var pior := 0
	var r := {}
	var antes := j.dinheiro - j.vendido
	for p: Vector3 in lugares:
		await _leva_ate(p)
		var t := Time.get_ticks_usec()
		j._mudanca_de = ""
		r = j.mudanca()
		pior = maxi(pior, Time.get_ticks_usec() - t)
		print("PRÉVIA ", q, " em ", li.pecas[q].position, " cabe ", j.cabe_aqui, " custo ", r.custo, " ", r.linhas.map(func(x: Dictionary) -> String: return "%s %+d m $ %d %s" % [x.nome, roundi(x.metros), x.preco, x.motivo]))
		if j.cabe_aqui and r.erro == "" and r.custo > 0.0:
			break
	_confere("andar com a peça na mão não mexe no dinheiro", is_equal_approx(j.dinheiro - j.vendido, antes), j.dinheiro - j.vendido - antes)
	print("a conta da prévia levou até ", pior / 1000.0, " ms")
	_confere("achou lugar com caminho", j.cabe_aqui and r.erro == "" and r.linhas.size() > 0, li.pecas[q].position)
	_confere("as linhas continuam no jogo enquanto a peça anda", li.ligadas() == ligadas)
	await _foto(nome + "a_previa")
	var tinha := j.dinheiro
	var vendeu := j.vendido      # os potes continuam sendo vendidos enquanto isso
	if r.custo > 0.0 and not j.livre:
		j.dinheiro = r.custo - 1.0
		await _fis(12)
		await _foto(nome + "b_sem_dinheiro")
		_confere("sem dinheiro não solta", not j.por_vaca() and j.movendo)
		j.dinheiro = tinha
		vendeu = j.vendido
		await _fis(12)
	j._mudanca_de = ""      # manda soltar com a conta ainda no começo: solta sozinho quando ela acaba
	await _aperta(KEY_E)
	for i in 120:
		if not j.movendo:
			break
		await get_tree().process_frame
	_confere("soltou com as linhas junto", not j.movendo and li.ligadas() == ligadas and li.pecas[q].position != era.origin, li.pecas[q].position)
	_confere("pagou só a diferença", j.livre or is_equal_approx(tinha + j.vendido - vendeu - j.dinheiro, r.custo), "%s, e vendeu %s" % [tinha + j.vendido - vendeu - j.dinheiro, j.vendido - vendeu])
	await _ver(li.pecas[q].position + Vector3(5, 0, 7), li.pecas[q].position, nome + "c_mudou")
	j.soltar(q)      # e desistir não muda nada
	await _leva_ate(li.pecas[q].position + Vector3(2, 0, 2))
	j.devolver_vaca()
	await _fis(3)
	_confere("desistir devolve tudo", li.ligadas() == ligadas and li.linhas.all(func(l: Dictionary) -> bool: return l.nos.all(func(n: Node3D) -> bool: return is_instance_valid(n) and n.visible)))


## Onde uma linha não passa: avisa, e não solta.
func _sem_caminho(q: String, p: Vector3, nome: String) -> void:
	j.pegar("martelo")
	j.soltar(q)
	await _leva_ate(p)
	j._mudanca_de = ""      # quanto a conta toma de cada imagem
	var pior := 0
	var imagens := 0
	while imagens < 400 and (imagens == 0 or not j._mudanca.fim):
		await get_tree().process_frame
		j._conta_em = -1
		var t := Time.get_ticks_usec()
		j.mudanca(true)
		pior = maxi(pior, Time.get_ticks_usec() - t)
		imagens += 1
	print("a conta da prévia aos poucos: ", imagens, " imagens, no máximo ", pior / 1000.0, " ms em cada uma")
	var r := j.mudanca()
	print("PRÉVIA ", q, " em ", j.linhas.pecas[q].position, " cabe ", j.cabe_aqui, " ", r.erro)
	await _foto(nome + "_sem_caminho")
	_confere("cabe, mas falta caminho", j.cabe_aqui)
	_confere("sem caminho não solta", r.erro != "" and not j.por_vaca() and j.movendo, r.erro)
	j.devolver_vaca()
	await _fis(3)


## A fazenda completa: todas as máquinas, quantas quiser, sem preço.
func _loja_completa() -> void:
	j.telas.fechar()
	await j.partir_completa()
	await _fis(20)
	var li := j.linhas
	var pl := j.planta
	j.telas.abrir_loja()
	await _foto("r1_maquinas")
	await _pecas_da_loja(16)
	for m: String in ["misturador", "lavoura"]:
		j.telas.loja._escolher("c" + m)
		await _foto("r1_" + m)
	for tipo: String in Maquinas.TIPOS:
		var x: Dictionary = j.telas.loja.maquina(tipo)
		_confere("%s: conta as montadas" % x.nome, x.tem == pl.quantas(tipo) and x.tem > 0 and x.mais.pode, "%d, nível %d, %s" % [x.tem, x.nivel, x.faz])
	j.telas.loja._escolher("ctanque")
	await _foto("r2_baixo")
	for tipo: String in ["refinadora", "doca", "curral"]:
		var n := pl.quantas(tipo)
		j.telas.loja._escolher("c" + tipo)
		await _aperta(KEY_E)
		await _aperta(KEY_E)
		_confere("duas de " + tipo, j.guardados.count(tipo + "#") == 2, j.guardados.size())
	var q := pl.a_menor("misturador")
	var era: int = pl.fichas[q].nivel
	j.telas.loja._escolher("cmisturador")
	await _aperta(KEY_R)
	_confere("R sobe a de menor nível", pl.fichas[q].nivel == era + 1, q)
	q = pl.a_menor("curral")
	era = pl.fichas[q].nivel
	j.telas.loja._escolher("ccurral")
	await _aperta(KEY_R)
	await _fis(20)
	_confere("curral cresce", pl.fichas[q].nivel == era + 1 or j.telas.loja.recado != "", j.telas.loja.recado)
	await _foto("r3_depois")
	await _aperta(KEY_TAB)
	await _foto("r4_ferramentas")
	for f: String in ["leite", "potes", "ovos"]:
		j.telas.loja._escolher("f" + f)
		for i in 3:
			await _aperta(KEY_E)
		_confere("tudo aberto: " + f, j.nivel_de(f) == 3, j.nome_de(f))
	await _aperta(KEY_ESCAPE)
	await _fis(4)
	var lugares := [Vector3(-44, 0, 6), Vector3(-44, 0, 12), Vector3(-44, 0, -4), Vector3(-44, 0, -20), Vector3(-27, 0, -24), Vector3(-10, 0, -24)]
	for i in 6:
		var id := j.escolhido()
		var tipo := id.trim_suffix("#")
		var n := pl.quantas(tipo)
		j.pegar("martelo")
		var pos := false
		for p: Vector3 in lugares + [Vector3(4, 0, 2), Vector3(4, 0, 12), Vector3(4, 0, -6), Vector3(5, 0, 24), Vector3(24, 0, 2), Vector3(24, 0, -4), Vector3(44, 0, 6), Vector3(44, 0, -4), Vector3(2, 0, 36), Vector3(-28, 0, -20), Vector3(24, 0, 40), Vector3(24, 0, 12), Vector3(-38, 0, 24), Vector3(-6, 0, -30)]:
			await _mira(p + Vector3(0, 0, 9 if tipo == "curral" else 5), p)
			j.puxar()
			await _fis(3)
			if j.cabe_aqui:
				if i == 0:
					await _foto("r5_construindo")
				await _clica()
				await _fis(3)
				pos = true
				break
			j.devolver_vaca()
		_confere("construiu " + id, pos and pl.quantas(tipo) == n + 1, pl.fichas.keys()[-1])
	await _teclas("r6")
	var m: String = pl.faixas[0].pecas[4]      # o misturador da linha 1
	await _muda(m, [li.pecas[m].position + Vector3(2, 0, 0), li.pecas[m].position + Vector3(-2, 0, 0), li.pecas[m].position + Vector3(1, 0, -1)], "r7")
