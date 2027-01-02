extends SceneTree
## Monta a fazenda completa sem janela, deixa rodar e confere. Uso: godot --headless --path . --script prototipo/regras_completa.gd -- segundos=90

var ruins := 0


func _confere(nome: String, ok: bool, mais: Variant = "") -> void:
	ruins += int(not ok)
	print("ok    " if ok else "RUIM  ", nome, " ", mais)


## As cinco faixas, a cor de cada máquina no ritmo cheio, e nenhuma piscando.
func _lampadas(j: Node, meio: Dictionary) -> void:
	var la: RefCounted = j.lampadas
	var pl: Node = j.planta
	var faixas := {0.0: "parada", 0.004: "parada", 0.01: "vermelho", 0.19: "vermelho", 0.2: "laranja", 0.49: "laranja", 0.5: "amarelo", 0.89: "amarelo", 0.9: "verde", 1.0: "verde"}
	for p: float in faixas:
		_confere("lâmpada a %.1f%%" % (p * 100.0), la.faixa(p) == faixas[p], la.faixa(p))
	var erradas := []
	var piscam := {}
	for q: String in pl.fichas:
		var p: float = pl.parte(q)
		print("      lâmpada ", q, " ", roundi(p * 100.0), "% ", la.qual(q))
		if la.qual(q) != la.faixa(p):
			erradas.append([q, p, la.qual(q)])
		if la.trocas.get(q, 0) > meio.get(q, 0) + 1:      # uma vez é a fábrica ainda enchendo. Ir e voltar é piscar
			piscam[q] = la.trocas[q] - meio.get(q, 0)
		var l: MeshInstance3D = j.linhas.pecas[q].get_node_or_null("lampada")
		if l and (l.material_override as StandardMaterial3D).albedo_color != la.cor(q):
			erradas.append([q, "o desenho não é da cor", la.qual(q)])
	_confere("lâmpada na faixa da produção", erradas.is_empty(), erradas)
	_confere("lâmpada não pisca com a fábrica firme", piscam.is_empty(), piscam)


## Solta uma linha: aparece o elo aberto. Liga de novo: some.
func _ligacao_solta(j: Node) -> void:
	var li: Node = j.linhas
	var pl: Node = j.planta
	var q: String = pl.faixas[0].pecas[2]
	var elo := func() -> bool: return li.pecas[q].get_node("lampada").get_children().any(func(n: Node) -> bool: return n is Sprite3D and n.visible)
	var l: Dictionary = li.linhas.filter(func(x: Dictionary) -> bool: return x.tipo == "cano" and q in [x.de, x.para] and pl.faixas[0].pecas[0] in [x.de, x.para])[0]
	var de: String = l.de if l.sai else l.para
	pl._acender(0.4)
	_confere("ligada, sem elo aberto", not elo.call())
	li._guardar(l)
	for i in 3:
		await physics_frame
	pl._acender(0.4)
	_confere("solta, elo aberto na lâmpada", elo.call(), pl.falta(q))
	_confere("liga de novo", li.ligar("cano", de, q) == "")
	pl._acender(0.4)
	_confere("e o elo some", not elo.call())


## Nenhuma curva sozinha é quadrada, a correia não vira do avesso e o item não sai dela.
func _curvas(j: Node) -> void:
	var li: Node = j.linhas
	var quinas := []
	var avesso := 0
	var fora := []
	var n := 0
	for i in li.linhas.size():
		var l: Dictionary = li.linhas[i]
		if l.tipo != "esteira":
			continue
		for p: Node3D in l.partes:
			n += p.raios.size()
			for r: float in p.raios:
				if r < 0.8:      # a esteira tem meio metro para cada lado: menos que isto e a beira de dentro parece uma quina
					quinas.append([l.de, l.para, r])
			for k in range(1, p.caminho.size() - 1):
				var a: Vector3 = p.caminho[k] - p.caminho[k - 1]
				var b: Vector3 = p.caminho[k + 1] - p.caminho[k]
				if a.length() > 0.01 and b.length() > 0.01 and a.angle_to(b) > 0.3:
					quinas.append([l.de, l.para, p.caminho[k], rad_to_deg(a.angle_to(b))])
			for m: Node in p.get_children():
				if m is MeshInstance3D:
					for s in m.mesh.get_surface_count():
						if m.mesh.surface_get_material(s) != p._anda:
							continue
						var x: Array = m.mesh.surface_get_arrays(s)
						var v: PackedVector3Array = x[Mesh.ARRAY_VERTEX]
						for t in range(0, v.size(), 3):
							var c := (v[t + 1] - v[t]).cross(v[t + 2] - v[t])
							if absf(c.y) > 0.00001 and x[Mesh.ARRAY_NORMAL][t].y > 0.7 and c.y > 0.0:
								avesso += 1
		var meio: Array = li._plano.trilhos[i]
		for k in 200:
			var onde: Vector3 = li._no_trilho(l.trilho, li._comprido(l.trilho) * k / 199.0)
			if li._ate(onde, meio).d > 0.45:
				fora.append([l.de, l.para, onde])
	_confere("curvas redondas", quinas.is_empty() and n > 0, "%d curvas %s" % [n, quinas])
	_confere("correia do lado certo", avesso == 0, avesso)
	_confere("itens em cima da correia", fora.is_empty(), fora)


## O pote na esteira é o do produto certo, e dois produtos na mesma envasadora aparecem na proporção em que passam.
func _produtos(j: Node) -> void:
	var pl: Node = j.planta
	var li: Node = j.linhas
	var vistos := {}
	for q: String in pl.fichas:
		if pl.fichas[q].tipo != "envase":
			continue
		var mix: Dictionary = pl.mistura(q)
		var soma := 0.0
		for k: String in mix:
			soma += mix[k]
			vistos[k] = true
		var b := 0.0
		for d: String in pl.recebe_de(q + "_b"):
			b += li.fluxo.entre(d, q + "_b")
		var tudo: float = b
		for d: String in pl.recebe_de(q):
			tudo += li.fluxo.entre(d, q)
		var parte := 0.0
		for k: String in ["hiper", "oleo", "amendoim", "omega"]:
			parte += mix.get(k, 0.0)
		_confere("proporção na " + q, absf(soma - 1.0) < 0.01 and absf(parte - b / maxf(tudo, 0.01)) < 0.08, mix)
		# cem voltas de um lugar da esteira dão os mesmos potes
		var l := {"de": q, "sai": true, "para": "", "voltas": {}, "produtos": {}}
		var saiu := {}
		for i in 100:
			var k: String = li._por_produto(l, 0, i)
			saiu[k] = saiu.get(k, 0) + 1
		_confere("potes na esteira da " + q, mix.keys().all(func(k: String) -> bool: return absf(saiu.get(k, 0) - mix[k] * 100.0) < 2.5), saiu)
	# o desenho leve da linha inteira: cada pote no modelo do produto dele, e nenhum a mais
	var errados := []
	var linhas_de_pote := 0
	for l: Dictionary in li.linhas:
		if not l.get("potes", false):
			continue
		linhas_de_pote += 1
		l.andou = l.marcos[-1] * 1.5      # a esteira cheia
		l.posto = -1.0
		l.giros = -1
		j.camera.look_at_from_position(l.trilho[0] + Vector3(0, 60, 0.1), l.trilho[0])
		li._levar(l)
		var tem := 0
		for x: Array in l.leva:
			var deste: int = l.produtos.values().count(x[4])
			tem += x[0].visible_instance_count
			if x[0].visible_instance_count != deste or x[0].mesh != load("res://scripts/fazenda3d.gd").malha("mao/pote_" + x[4]):
				errados.append([l.de, l.para, x[4], x[0].visible_instance_count, deste])
		if tem != l.quantos:
			errados.append([l.de, l.para, tem, l.quantos])
	_confere("pote certo no desenho leve", errados.is_empty() and linhas_de_pote > 0, "%d linhas %s" % [linhas_de_pote, errados])
	_confere("produtos vistos", vistos.size() >= 7, vistos.keys())
	# nada em cima do pátio da vila
	var ruins := []
	for q: String in li.pecas:
		var p: Vector3 = li.pecas[q].position
		if j.PATIO.grow(1.2).has_point(Vector2(p.x, p.z)):
			ruins.append(q)
	for id: String in li.LUGARES:
		for p: Vector3 in li.LUGARES[id]:
			if j.PATIO.grow(1.2).has_point(Vector2(p.x, p.z)):
				ruins.append([id, p])
	_confere("pátio da vila livre", ruins.is_empty(), ruins)


func _initialize() -> void:
	var seg := 90.0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("segundos="):
			seg = a.trim_prefix("segundos=").to_float()
	var j: Node = load("res://prototipo/jogo.gd").new()
	j.direto = true
	j.robo = true
	root.add_child(j)
	for i in 10:
		await physics_frame
	var t0 := Time.get_ticks_msec()
	await j.partir_completa()
	print("montada em ", Time.get_ticks_msec() - t0, " ms, ", j.linhas.linhas.size(), " linhas")
	j.parado = false
	var pl: Node = j.planta
	for q: String in pl.fichas:
		if pl.falta(q):
			_confere("ligada", false, [q, pl.falta(q)])
	var meio := {}
	t0 = Time.get_ticks_msec()
	for i in int(seg * 60.0):
		pl.passo(1.0 / 60.0)
		j.linhas.fluxo.passo(1.0 / 60.0)
		j.tempo += 1.0 / 60.0
		if i == int(seg * 39.0):      # daqui em diante a fábrica já encheu
			meio = j.lampadas.trocas.duplicate()
	print("%d s de fábrica em %d ms" % [int(seg), Time.get_ticks_msec() - t0])
	for x: Dictionary in pl.faixas:
		var g: Array = pl.grupo_de(x.pecas[0])
		var p: Dictionary = pl.previsto(g)
		var saiu := 0.0
		for q: String in g:
			if pl.fichas[q].tipo == "envase":
				saiu += pl.agora(q)
		_confere(x.nome, absf(saiu - p.potes) < maxf(3.0, p.potes * 0.06) and g.size() == x.pecas.size(), "saiu %.0f, previsto %.0f, %s por minuto, segura %s" % [saiu, p.potes, Dados.dinheiro(p.valor), p.segura])
		for q: String in g:
			print("      ", q, " nível ", pl.fichas[q].nivel, ": ", roundi(pl.agora(q)), " de ", roundi(pl.limite(q)), " ", pl._diz_motivo(q))
	_produtos(j)
	_lampadas(j, meio)
	await _ligacao_solta(j)
	_curvas(j)
	# o dinheiro que entrou confere com a conta
	for x: Dictionary in pl.faixas:
		var doca: Dictionary = pl.fichas[x.doca]
		var soma := 0.0
		var potes := 0.0
		for v: Array in doca.get("vales", []).slice(-1):      # a última carga: as do começo ainda são de fábrica enchendo
			soma += v[1]
			potes += v[2]
		var p: Dictionary = pl.previsto(pl.grupo_de(x.pecas[0]))
		_confere(x.nome + ", valor do pote", absf(soma / maxf(potes, 1.0) - p.valor / p.potes) < p.valor / p.potes * 0.06, "entrou %.0f, previsto %.0f" % [soma / maxf(potes, 1.0), p.valor / p.potes])
	# mudar de lugar e de nível: as linhas vão junto
	var q: String = pl.faixas[0].pecas[4]
	var quantas: int = j.linhas.linhas.size()
	var era: Vector3 = j.linhas.pecas[q].position
	j.linhas.pecas[q].position += Vector3(1.0, 0, -0.5)
	_confere("misturador anda com as linhas", await j.linhas.acompanhar(q) == "" and j.linhas.linhas.size() == quantas and pl.falta(q) == "", j.linhas.custo_da_mudanca)
	j.linhas.pecas[q].position = Vector3(46, 0, 46)
	var erro: String = await j.linhas.acompanhar(q)
	print("      longe demais: ", erro, " ", j.linhas.linhas.size(), " linhas")
	if erro:
		j.linhas.pecas[q].position = era
	var c: String = pl.faixas[1].pecas[0]
	await pl.mudar_nivel(c, 1)
	_confere("curral menor continua ligado", pl.fichas[c].nivel == 1 and pl.falta(c) == "" and j.linhas.linhas.size() == quantas)
	await pl.mudar_nivel(c, 2)
	_confere("curral volta", pl.fichas[c].nivel == 2 and j.linhas.linhas.size() == quantas)
	var antes: float = pl.total_previsto().valor
	for s: String in ["pasto", "rebanho", "reguladas", "maxima", "concentrado"]:
		pl.trocar_skill(s)
	_confere("habilidades aumentam", pl.total_previsto().valor > antes, [roundi(antes), roundi(pl.total_previsto().valor)])
	pl.skill.clear()
	# trocar o grão muda o produto até o fim da linha
	var lav: String = pl.faixas[7].pecas[0]
	pl.trocar_grao(lav, "milho")
	_confere("amendoim vira milho", pl.produto(pl.faixas[7].pecas[1]) == "hipercalórico" and absf(pl.previsto(pl.grupo_de(lav)).valor - 30.0 * 300.0) < 1.0, pl.previsto(pl.grupo_de(lav)))
	var lav6: String = pl.faixas[5].pecas[0]
	pl.trocar_grao(lav6, "milho")
	_confere("misturador recusa farinha de milho", "soja" in pl.falta(pl.faixas[5].pecas[3]), pl.falta(pl.faixas[5].pecas[3]))
	pl.trocar_grao(lav6, "soja")
	_confere("e volta com a soja", pl.falta(pl.faixas[5].pecas[3]) == "")
	# a equipe: cada função que serve na linha entra na conta e sai dela
	for i in pl.faixas.size():
		for f: String in pl.EQUIPE:
			var era_valor: float = pl.previsto(pl.grupo_de(pl.faixas[i].pecas[0])).valor
			pl.contratar(i, f)
			var p: Dictionary = pl.previsto(pl.grupo_de(pl.faixas[i].pecas[0]))
			var serve: bool = pl.posto(i, f) != ""
			if p.valor < era_valor - 0.1 or p.salario != (pl.EQUIPE[f].paga if serve else 0.0):
				_confere("equipe", false, [i, f, era_valor, p])
			print("      %s, %s: %+.0f por minuto, salário %.0f" % [pl.faixas[i].nome, f, p.valor - era_valor, p.salario])
			if serve:
				pl.contratar(i, f)
	_confere("equipe dispensada", pl.equipe.is_empty() and pl.salarios() == 0.0)
	print("RUINS ", ruins)
	quit(int(ruins > 0))
