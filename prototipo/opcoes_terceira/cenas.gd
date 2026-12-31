extends Node
## Terceira rodada: os números e as fotos do jogo de verdade, para montar os modelos do mapa, do card, das vagas e da tela inicial.
## Uso: cenas.tscn -- pasta=C:/onde o_que=dados|rostos|completa|<uma das PARTIDAS>|comeco

var j: Prototipo
var pasta := "user://"
var o_que := "dados"
var c: Camera3D


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("pasta="):
			pasta = a.substr(6)
		if a.begins_with("o_que="):
			o_que = a.substr(6)
	if o_que == "rostos":
		await _rostos()
		get_tree().quit()
		return
	j = Prototipo.new()
	j.set_meta("arquivo", "user://foto_%s.txt" % o_que)
	j.direto = true
	add_child(j)
	for i in 10:
		await get_tree().physics_frame
	j.telas.fechar()
	if o_que in ["dados", "completa"]:
		await j.partir_completa()
	elif o_que != "comeco":
		j.partir_de(o_que)
	if o_que == "dados":
		await _dados()
	else:
		for i in 60 * (24 if o_que == "completa" else 8):
			await get_tree().physics_frame
		c = Camera3D.new()
		add_child(c)
		c.fov = 50
		c.make_current()
		j.telas.visible = false
		for n: Node in j.find_children("*", "Label3D", true, false):
			(n as Label3D).visible = false
		var onde := [[Vector3(17, 5.5, -26), Vector3(0, 1.2, -42)], [Vector3(-26, 7, -24), Vector3(-6, 0.8, -40)], [Vector3(14, 13, -8), Vector3(-4, 0, -36)]]
		if o_que == "completa":
			onde = [[Vector3(52, 24, 52), Vector3(0, 0, 4)], [Vector3(20.6, 1.75, -8.6), Vector3(14.6, 1.5, -3.2)], [Vector3(-48, 26, -40), Vector3(-6, 0, 6)], [Vector3(21.5, 1.75, -4.4), Vector3(13.6, 1.3, -3.4)], [Vector3(10.2, 1.75, -8.2), Vector3(15.8, 1.5, -2.8)]]
		if o_que == "comeco":
			onde = [[Vector3(9.5, 2.3, -10.5), Vector3(1.5, 0.9, -21)], [Vector3(9, 3.0, -30), Vector3(3, 1.4, -44)], [Vector3(-3, 2.4, -9.5), Vector3(4.5, 1.2, -20)]]
		Rede.relogio = func() -> float: return (10.0 if o_que != "completa" else 9.0) * 60.0      # a foto é sempre de dia
		j._seta.scale = Vector3.ZERO
		j.process_mode = Node.PROCESS_MODE_ALWAYS
		for i in 60:
			await get_tree().process_frame
		for i in onde.size():
			for n: Node in j.find_children("*", "Label3D", true, false):
				(n as Label3D).visible = false
			c.look_at_from_position(onde[i][0], onde[i][1])
			j._seta.visible = false
			j.parado = true
			for k in 6:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/cena_%s_%d.png" % [pasta, o_que, i])
	print("CENA pronta ", o_que)
	get_tree().quit()


func _dados() -> void:
	var pl := j.planta
	var li := j.linhas
	for i in 60 * 95:
		await get_tree().physics_frame
	var d := {"linhas": [], "pecas": {}, "liga": [], "vagas": [], "equipe": Maquinas.EQUIPE}
	for i in pl.faixas.size():
		var x: Dictionary = pl.faixas[i]
		var p := pl.previsto(pl.grupo_de(x.pecas[0]))
		d.linhas.append({"nome": x.nome, "diz": x.diz, "potes": p.potes, "valor": p.valor, "segura": p.segura, "pecas": x.pecas})
		for f: String in Maquinas.EQUIPE:
			if pl.posto(i, f) == "":
				continue
			pl.contratar(i, f)
			var n := pl.previsto(pl.grupo_de(x.pecas[0]))
			d.vagas.append({"linha": i, "funcao": f, "cara": Maquinas.EQUIPE[f].cara + i % 3, "ganha": n.valor - p.valor, "paga": n.salario - p.salario, "sobra": n.valor - n.salario - p.valor + p.salario, "posto": pl.fichas[pl.posto(i, f)].tipo})
			pl.contratar(i, f)
	var t := pl.total_previsto()
	d.total = {"potes": t.potes, "valor": t.valor}
	var solta: Array = li.linhas.filter(func(l: Dictionary) -> bool: return (l.de.begins_with("moinho") and l.para.begins_with("misturador")) or (l.para.begins_with("moinho") and l.de.begins_with("misturador")))
	d.solta = [solta[0].de, solta[0].para] if solta else []
	if solta:
		li._guardar(solta[0])
	for i in 60 * 75:
		await get_tree().physics_frame
	for q: String in pl.fichas:
		var f: Dictionary = pl.fichas[q]
		d.pecas[q] = {"tipo": f.tipo, "nome": Maquinas.TIPOS[f.tipo].nome, "nivel": f.nivel, "faixa": f.faixa, "x": li.pecas[q].position.x, "z": li.pecas[q].position.z, "giro": li.pecas[q].rotation.y, "tam": Linhas.tam(q),
			"parte": pl.parte(q), "cor": j.lampadas.qual(q), "falta": pl.falta(q), "grao": f.grao, "taxa": Maquinas.TIPOS[f.tipo].taxa[f.nivel - 1], "un": Maquinas.TIPOS[f.tipo].un, "est": f.est}
	for l: Dictionary in li.linhas:
		var ps := []
		for p: Node3D in l.partes:
			for v: Vector3 in p.caminho:
				ps.append([snappedf(v.x, 0.01), snappedf(v.z, 0.01)])
		var de: String = l.de if l.sai else l.para
		var para: String = l.para if l.sai else l.de
		d.liga.append({"de": de, "para": para, "tipo": l.tipo, "passa": j.linhas.fluxo.por_minuto(de, para) if "fluxo" in j.linhas else -1.0, "pontos": ps})
	var a := FileAccess.open(pasta + "/dados.json", FileAccess.WRITE)
	a.store_string(JSON.stringify(d, " "))
	a.close()


func _rostos() -> void:
	var v := SubViewport.new()
	c = Camera3D.new()
	v.size = Vector2i(520, 520)
	Vitrine.palco(v, c)
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(v)
	for i in range(4, 16):
		var b := Boneco.new()
		b.cara = i
		v.add_child(b)
		for k in 20:
			await get_tree().process_frame
		var t := Vitrine.tamanho(b)
		for m: String in ["rosto", "corpo"]:
			c.size = t.size.y * (0.66 if m == "rosto" else 1.1)
			var alvo := Vector3(0, t.end.y - t.size.y * (0.33 if m == "rosto" else 0.5), 0)
			c.look_at_from_position(alvo + Vector3(0.9, 0.35, 4.0), alvo)
			for k in 3:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			v.get_texture().get_image().save_png("%s/%s_%d.png" % [pasta, m, i])
		b.free()
