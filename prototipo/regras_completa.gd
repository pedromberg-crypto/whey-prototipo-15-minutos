extends SceneTree
## Monta a fazenda completa sem janela, deixa rodar e confere. Uso: godot --headless --path . --script prototipo/regras_completa.gd -- segundos=90

var ruins := 0


func _confere(nome: String, ok: bool, mais: Variant = "") -> void:
	ruins += int(not ok)
	print("ok    " if ok else "RUIM  ", nome, " ", mais)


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
	t0 = Time.get_ticks_msec()
	for i in int(seg * 60.0):
		pl.passo(1.0 / 60.0)
		j.tempo += 1.0 / 60.0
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
