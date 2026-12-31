extends SceneTree
## Confere as regras das linhas nas partidas prontas, sem janela. Uso: godot --headless --path . --script prototipo/regras.gd -- de=exporta

var ruins := 0


func _confere(nome: String, ok: bool, mais: Variant = "") -> void:
	ruins += int(not ok)
	print("ok    " if ok else "RUIM  ", nome, " ", mais)


func _solta(tipo: String, p: Vector3) -> Dictionary:
	return {"tipo": tipo, "de": "", "sai": true, "para": "", "pontos": [p], "nos": [], "pago": 0.0, "livres": 0}


func _initialize() -> void:
	var de := "exporta"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("de="):
			de = a.trim_prefix("de=")
	var j: Node = load("res://prototipo/jogo.gd").new()
	j.direto = true
	root.add_child(j)
	for i in 10:
		await physics_frame
	var t0 := Time.get_ticks_msec()
	j.partir_de(de)
	print("partida ", de, " em ", Time.get_ticks_msec() - t0, " ms")
	j.telas.fechar()
	for i in 20:
		await physics_frame
	var li: Node = j.linhas
	_confere("tudo ligado", li.faltam().is_empty(), li.faltam())
	var quinas := []
	for l: Dictionary in li.linhas:
		if l.tipo == "esteira":
			for p: Node3D in l.partes:
				for r: float in p.raios:
					if r < 0.8:
						quinas.append([l.de, l.para, snappedf(r, 0.01)])
	_confere("nenhuma curva quadrada, nem na boca", quinas.is_empty(), quinas)
	# o desenho final: cano livre das esteiras
	var pl: Dictionary = li._plano
	var prontos := []
	for i in li.linhas.size():
		prontos.append(li._pronto(pl, li.linhas, i))
	var bate := []
	for i in li.linhas.size():
		for k in li.linhas.size():
			if li.linhas[i].tipo == "cano" and li.linhas[k].tipo == "esteira" and not li._passa_livre(prontos[i], prontos[k]):
				bate.append([li.linhas[i].de, li.linhas[i].para, li.linhas[k].de, li.linhas[k].para])
	_confere("cano livre das esteiras", bate.is_empty(), bate)
	# as cercas
	var casas := [j.e2.casa_das_galinhas()]
	if li.pecas.has("granja"):
		casas.append(li.pecas.granja)
	for c: Node3D in casas:
		var dentro := []
		for l: Dictionary in li.linhas:
			for i in l.pontos.size() - 1:
				for s in 41:
					var p: Vector3 = c.to_local((l.pontos[i] as Vector3).lerp(l.pontos[i + 1], s / 40.0))
					if Galinha.CERCADO.has_point(Vector2(p.x, p.z)) and [l.de, l.para] not in dentro:
						dentro.append([l.de, l.para])
		_confere("cerca vazia", dentro.is_empty(), dentro)
		for q: String in li.pecas:
			var p: Vector3 = c.to_local(li.pecas[q].global_position)
			if Galinha.CERCADO.grow(li.tam(q) / 2.0 - 0.3).has_point(Vector2(p.x, p.z)) and li.pecas[q] != c:
				_confere("peça na cerca", false, q)
	# as recusas, em um campo vazio
	j.dinheiro = 99999.0
	var g: Node3D = casas[-1]
	var antes := g.position
	g.position = Vector3(-34, 0, 30)
	for i in 3:
		await physics_frame
	var m: Vector3 = g.to_global(Galinha.meio())
	for tipo: String in ["cano", "esteira"]:
		for h: float in li.ALTURAS:
			var f := {"pos": m + Vector3(6, h, 0), "q": ""}
			var l := _solta(tipo, m + Vector3(-6, h, 0))
			_confere("%s a %.1f m não passa na cerca" % [tipo, h], li._problema(l, f, li._rota_ate(l, f, false, h)).begins_with("Tem alguma"))
			for x: Dictionary in [l, f]:
				if x.has("pos"):
					x.pos.z -= 3.2
				else:
					x.pontos[0].z -= 3.2
			_confere("%s a %.1f m passa ao lado" % [tipo, h], li._problema(l, f, li._rota_ate(l, f, false, h)) == "")
	_confere("construção não cabe na cerca", not j.vago(Transform3D(Basis(), m), Vector3(1, 1.4, 1)))
	j.levando = "granja" if li.pecas.has("granja") else "galinheiro"
	_confere("a cerca do que se leva é procurada", not li.cerca_cabe(g.global_transform, j.levando))      # ela mesma ainda está no chão
	j.levando = "vaca"
	g.position = antes
	for i in 3:
		await physics_frame
	# cano por cima de uma esteira: longe da rampa pode, em cima da rampa não
	var o := Vector3(-34, 0, 30)
	var e := _solta("esteira", o)
	_confere("esteira de teste", li.construir(e, {"pos": o + Vector3(0, 0, 12), "q": ""}, false) == "")
	for longe: float in [4.0, 3.0, 2.0, 1.6, 1.2]:      # a que distância do cruzamento o cano começa, no chão, para subir a 0,8
		var l := _solta("cano", o + Vector3(-longe, 0, 6))
		var f := {"pos": o + Vector3(longe, 0.8, 6), "q": ""}
		var erro: String = li._problema(l, f, li._rota_ate(l, f, false, 0.8))
		_confere("cano sobe a %.1f m da esteira" % longe, (erro == "") == (longe >= 1.3), erro)      # 0,68 de folga, mais a rampa em pé e um trecho reto
	var l0 := _solta("cano", o + Vector3(-4, 0, 6))
	var f0 := {"pos": o + Vector3(4, 0, 6), "q": ""}
	_confere("cano por baixo", li._problema(l0, f0, li._rota_ate(l0, f0, false, 0.0)) == "")
	# sinais
	print("junções ", li._juncoes.map(func(x: Dictionary) -> String: return "%s %s %s" % [x.tipo, "soma" if x.soma else "divide", x.q]))
	print("RUINS ", ruins)
	quit(mini(ruins, 1))
