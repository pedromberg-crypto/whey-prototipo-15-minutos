extends Node
## Joga sozinho, pelas mesmas regras e com o mesmo passo, para medir o tempo. Uso: rodar robo.tscn com -- ritmo=0.9 pensa=2.0
## ritmo: segundos entre apertadas. pensa: segundos perdidos em cada parada. loja: segundos em cada compra. corre=0 só anda. muda=1 muda a vaca de lugar.

var j: Prototipo
var ritmo := 0.2
var pensa := 1.5
var loja := 6.0
var corre := 1.0      # 0 para só andar
var muda := 0.0       # 1 para levar a vaca para perto da venda no começo
var ate := 60.0       # ate=120: continua depois da primeira meta. ate=21000: vai até o fim do milho
var rota := ""        # rota=racao ou rota=produto: o que fazer com o milho
var feitas := 0.0     # feitas=2: para depois de tantas encomendas
var foto := ""
var de := ""          # de=ordenhadeira ou de=envasadora: começa dali
var _espera := 0.0
var _botao := 1
var _fotos := {}
var _antes := Vector3.ZERO
var _preso := 0.0
var _desvia := 0.0
var _lado := 1.0
var _batidas := 0
var _bateu := -9.0
var _vendido := 0.0
var _vendeu := 0.0
var _pegou := false
var _chegou := false


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if "=" in a:
			set(a.get_slice("=", 0), a.get_slice("=", 1) if a.begins_with("foto") or a.begins_with("de=") or a.begins_with("rota=") else a.get_slice("=", 1).to_float())
	j = Prototipo.new()
	j.robo = true
	add_child(j)
	j.milho.rota = rota
	if de:
		j.partir_de(de)
		_vendido = j.vendido
		_vendeu = j.tempo


func _physics_process(dt: float) -> void:
	j.quer_andar = Vector2.ZERO
	j.quer_correr = corre > 0.0
	_espera -= dt
	if j.vendido != _vendido:
		_vendido = j.vendido
		_vendeu = j.tempo
	var travou := j.tempo - _vendeu > 300.0
	if travou:
		print("TRAVOU em ", j.jogador.position.snappedf(0.1), " com ", j.ferramenta, " alvo ", j.alvo)
	if j.fim and (ate < 100.0 or (((j.exporta.pronto or feitas > 0.0 and j.exporta.no_prazo + j.exporta.atrasadas >= feitas) if de == "exporta" else j.milho.pronto) if ate > 1000.0 else j.linhas.dobrou)) or travou or j.tempo > (5400.0 if de == "exporta" else 3600.0):
		print("ritmo %.2f pensa %.1f loja %.0f" % [ritmo, pensa, loja])
		print(j.relatorio())
		get_tree().quit()
		return
	if _espera > 0.0:
		return
	if muda > 0.0:
		_mudar_vaca()
		return
	if _ligar():
		return
	var leva := "carrinho" if j.tem.has("carrinho") else "balde"
	var tem_leite: float = j.cargas[leva]
	var cheio := tem_leite >= j.cabe_em(leva)
	var e := j.e2
	var onde := "vaca"
	var com := leva
	var sozinha := j.tem.has("mexedor")
	var falta := j.proxima()
	if j.na_panela > 0.0 and e.ovos_para(j.na_panela) > 0:
		onde = "fogao"
		com = "cesta"
	elif j.na_panela > 0.0 and not sozinha:
		onde = "fogao"
	elif j.tem.has("galinheiro") and e.ovos_cesta < roundi(j.cabe_panela() / 10.0) and e.ovos_ninho >= mini(6, e.cabe_cesta() - e.ovos_cesta):
		onde = "galinheiro"
		com = "cesta"
	elif j.tem.has("panela") and tem_leite >= 10.0 and (cheio or j.potes > 0 or j.potes_balcao > 0) and j.por_na_panela() >= minf(tem_leite, 30.0) and j.na_panela <= 0.0:
		onde = "fogao"
	elif j.potes_balcao > 0 and j.potes < j.cabe_caixa() and (not sozinha or j.na_panela <= 0.0 or cheio):
		onde = "fogao"
		com = "caixa"
	elif e.carga.size() >= 6 and e.caminhao == "parada" and not j.tem.has("envasadora"):
		onde = "caminhonete"
		com = "caixa"
	elif j.potes > 0 and (j.potes >= j.cabe_caixa() - 2 or not j.tem.has("ordenhadeira")):
		onde = "caminhonete" if e.caminhao == "parada" else "venda"
		com = "caixa"
	elif cheio and not j.tem.has("panela"):
		onde = "venda"
	elif j.loja_aberta and falta and j.dinheiro >= j.preco(falta):
		if Prototipo.lugar_de(falta) and not _ir(falta.onde):
			return
		j.comprar(falta.id)
		_espera = loja
		return
	elif cheio:
		onde = "fogao"      # espera a panela
	if j.ferramenta != com:
		j.pegar(com)
		_espera = 0.3
		return
	if not _ir(onde):
		return
	match onde:
		"vaca":
			if j.tanque >= j.cabe() - j.leite:
				j.usar()
				_espera = pensa
			elif j.apertar(_botao):
				_botao = 3 - _botao
				_espera = pensa if j.cheio() else ritmo
		"venda", "galinheiro", "caminhonete":
			j.usar()
			_espera = pensa
		"fogao":
			if j.na_panela > 0.0 and com == leva:
				if j.apertar(_botao):
					_botao = 3 - _botao
					_espera = ritmo
			else:
				j.usar()
				_espera = 0.4


## Vai até a saída, anda até a entrada e liga, como quem arrasta. Com tudo ligado, só olha.
func _ligar() -> bool:
	var li := j.linhas
	for tipo: String in Linhas.LIGA:
		for par: Array in Linhas.LIGA[tipo]:
			if li.ligada(par[0], par[1]):
				continue
			var a := li.porta(tipo, par[0], true)
			var b := li.porta(tipo, par[1], false)
			if not a or not b or j.dinheiro < (a.pos.distance_to(b.pos) * 1.5 + 8.0) * Linhas.PRECO_METRO:
				continue
			var vai: Vector3 = b.pos if _pegou else a.pos
			var d := vai - j.jogador.position
			d.y = 0.0
			if d.length() > 2.5:
				j.jogador.rotation.y = atan2(-d.x, -d.z)
				j.quer_andar = Vector2(0, -1)
				_contornar()
				return true
			if _pegou:
				var erro := li.ligar(tipo, par[0], par[1])
				print("LIGA ", par, " ", Prototipo.relogio(j.tempo), " ", erro if erro else "ok")
				if erro:
					get_tree().quit()
			_pegou = not _pegou
			_espera = pensa
			return true
	if not j.tem.has("fabrica"):
		return li.base()
	if not _chegou:
		_chegou = true
		print("FABRICA ", Prototipo.relogio(j.tempo), " com ", j.dinheiro)
	if li.pecas.has("conteiner") and not li.faltam() and j.exporta.vagas() > 0 and j.exporta.ofertas:
		if not _ir("conteiner"):
			return true
		var i := 0
		for k in j.exporta.ofertas.size():      # rota=pressa pega a que paga mais; sem rota, a que tem mais folga
			var x: Dictionary = j.exporta.ofertas[k]
			var y: Dictionary = j.exporta.ofertas[i]
			if x.pressa == ("Apertada" if rota.begins_with("pressa") else "Tranquila") and y.pressa != x.pressa:
				i = k
		if not rota.ends_with("parado"):      # rota=pressa_parado: aceita e não mexe no silo
			j.milho.primeiro = 1 if j.exporta.ofertas[i].hiper else 0
		print("CRESCE ", Prototipo.relogio(j.tempo), " aceita ", Exporta.pede(j.exporta.ofertas[i]), " ", j.exporta.ofertas[i].pressa, " ", j.exporta.aceitar(i))
		_espera = loja
		return true
	var falta := j.proxima()
	if falta and not li.faltam() and j.dinheiro >= j.preco(falta):
		if Prototipo.lugar_de(falta) and not _ir(falta.onde):
			return true
		print("CRESCE ", Prototipo.relogio(j.tempo), " ", falta.nome, " ", j.comprar(falta.id), " gargalo era ", li.gargalo(), " saindo ", li.feitos.size())
		_espera = loja
	return true


func _mudar_vaca() -> void:
	if j.ferramenta != "corda":
		j.pegar("corda")
	elif not j.movendo:
		if _ir("vaca"):
			j.usar()
	else:
		var d := Vector3(8, 0, -30) - j.jogador.position
		j.jogador.rotation.y = atan2(-d.x, -d.z)
		j.quer_andar = Vector2(0, -1)
		if Vector2(d.x, d.z).length() < 0.6 and j.por_vaca():
			print("vaca em ", j.vaca_em().snappedf(0.1), " no minuto ", Prototipo.relogio(j.tempo))
			muda = 0.0


## Bateu em alguma coisa: anda de lado um pouco, cada vez mais, uma vez para cada lado.
func _contornar() -> void:
	var dt := get_physics_process_delta_time()
	if _desvia > 0.0:
		_desvia -= dt
		j.quer_andar = Vector2(_lado, 0.2)
	elif j.jogador.position.distance_to(_antes) < 0.02:
		_preso += dt
		if _preso > 0.2:
			_preso = 0.0
			_lado = -_lado
			_batidas = _batidas + 1 if j.tempo - _bateu < 4.0 else 1
			_bateu = j.tempo
			_desvia = 0.25 * _batidas
	else:
		_preso = 0.0
	_antes = j.jogador.position


## Anda até o lugar, olhando para ele. Verdadeiro quando já dá para usar.
func _ir(onde: String) -> bool:
	if onde in ["misturador", "lavoura", "extratora", "conteiner"]:
		var c: Node3D = j.linhas.pecas[onde]
		var meio := Linhas.tam(onde) / 2.0
		return _chegar(c.to_global(Vector3(1.2, 0, -meio - 1.2)), c.to_global(Vector3(0.6, 1.1, -meio + 0.6)), onde)
	if j.linhas.vacas.has(onde):
		return _ir_ao_curral(j.linhas.pecas[onde], onde)
	var p: Vector3 = {"vaca": j.vaca_em(Vector3(1.4, 0, 0.6)), "venda": Prototipo.VENDA + Vector3(0, 0, 2.6), "fogao": Prototipo.FOGAO + Vector3(-0.3, 0, 1.9), "galinheiro": _frente(0), "caminhonete": _frente(-1)}[onde]
	var olha: Vector3 = {"vaca": j.vaca_em(Prototipo.UBERE), "venda": Prototipo.VENDA + Vector3(0, 1.1, 0.6), "fogao": Prototipo.FOGAO + Vector3(-0.3, 0.9, 0), "galinheiro": _alvo("galinheiro"), "caminhonete": _alvo("caminhonete")}[onde]
	return _chegar(p, olha, onde)


func _ir_ao_curral(c: Node3D, onde: String) -> bool:
	return _chegar(c.to_global(Vector3(1.6, 0, -4.6)), c.to_global(Vector3(1.6, 1.1, -2.4)), onde)


func _chegar(p: Vector3, olha: Vector3, onde: String) -> bool:
	var d := p - j.jogador.position
	d.y = 0.0
	if d.length() > 0.5:
		j.jogador.rotation.y = atan2(-d.x, -d.z)
		j.camera.rotation.x = 0.0
		j.quer_andar = Vector2(0, -1)
		_contornar()
		return false
	var v := olha - j.camera.global_position
	j.jogador.rotation.y = atan2(-v.x, -v.z)
	j.camera.rotation.x = atan2(v.y, Vector2(v.x, v.z).length())
	return j.alvo == onde


func _frente(i: int) -> Vector3:
	var f := j.e2.frentes()
	return f[i] if f else Vector3.ZERO


func _alvo(nome: String) -> Vector3:
	for a: Array in j.e2.alvos():
		if a[0] == nome:
			return a[1]
	return Vector3.ZERO
