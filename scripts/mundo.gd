extends Node3D
## Monta a fazenda, guarda o mapa da fábrica e faz tudo andar em ritmo fixo.

const ENTRADA := Vector3(15, 0.2, 44)      # para onde voltam os objetos perdidos
const EMPURRA := 0.25                       # m/s por passo, só na emenda das curvas
const ALTURA_PULO := 3.2                    # o produto que cai cercado de peças passa por cima delas
const VIA := Rect2i(-4, -11, 54, 4)        # rua do caminhão: não dá para construir
const CASA := Rect2i(-17, -50, 34, 5)      # o lugar da casa na maior patente, guardado desde o começo

var pecas: Array[Peca] = []
var vacas: Array[Vaca] = []
var produtos: Array[Produto] = []
var chao := {}        # célula -> peça no chão
var canos := {}       # célula -> tubo
var _redes: Array[Dictionary] = []      # tubos encostados: o que sai e o que entra em cada conjunto
var _rede_de := {}      # célula -> número da rede
var caminhao: Caminhao             # o primeiro, na rua
var caminhoes: Array[Caminhao] = []
var jogador: Jogador
var ceu: Ceu
var hud: Hud
var paisagem: Paisagem
var _alimentados := {}      # cercado -> alimentador que cuida dele
var _sem_salvar := 0.0
var _vai_salvar := false
var no_chao := 0             # objetos fora das esteiras, contados a cada passo
var _com_passo: Array[Peca] = []
var docas := {}              # última esteira de uma linha -> caminhão onde ela entrega
var _avisou_limite := -100.0
var _racao_vista := {}       # plataforma -> 1 se já avisou que a ração está acabando, 2 se já avisou que acabou
var _racao_espera := 0.0
var _missao_espera := 1.0
var _apagada := false       # partida descartada: não salva mais
var visitando := false       # estou na fazenda de outro jogador
var sala: Sala
var voz: Voz
var ausente: Ausente         # a fazenda que anda sem ninguém olhando
var chegada := ""            # na visita com o dono fora: o que a fazenda dele fez desde que ele saiu
var _marca_viva := 0
var _avisou_espera := false  # já disse que o servidor antigo segura o tempo de quem ficou fora
var _abriu_em := -1.0        # o tempo da fazenda quando o jogador começou a jogar desta vez


var _ligacoes = null      # as da última vez, para o registro das ações. Nada ainda: a fazenda está abrindo


func _ready() -> void:
	Partida.reiniciar()
	visitando = not Rede.visita.is_empty()
	Partida.visitando = visitando
	_apagada = visitando       # a fazenda do outro nunca passa por cima da minha partida
	ausente = Ausente.new(self)
	add_child(ausente)
	ceu = Ceu.new()
	add_child(ceu)
	_montar_terreno()
	paisagem = Paisagem.new()
	paisagem.ocupado = func() -> Array: return pecas.map(func(p: Peca) -> Rect2: return Rect2(p.area()))
	paisagem.quem = func() -> Node3D: return jogador
	add_child(paisagem)
	Partida.promovido.connect(func(n: int) -> void:
		paisagem.promover(n)
		_sair_da_casa())
	caminhao = Caminhao.new()
	caminhao.mundo = self
	add_child(caminhao)
	caminhoes.append(caminhao)
	if not visitando:
		Rede.acertar_modo()
		Partida.modo = Rede.modo if Rede.com_modos else ""
	var salvo := {} if visitando else Salvo.ler()
	var prontas := 0
	var mudou: Array[String] = []
	if visitando:
		aplicar_fazenda(Rede.visita)
	elif salvo.is_empty():
		_montar_inicio()
	jogador = Jogador.new()
	jogador.mundo = self
	jogador.position = Vector3(16.5, 0.1, 48.2) if visitando else Vector3(7, 0.1, 17)      # em casa, já ao lado da fábrica
	jogador.rotation.y = 0.0 if visitando else 0.5
	add_child(jogador)
	if visitando:
		_soltar_visita()
	if not salvo.is_empty():
		mudou = Salvo.restaurar(self, salvo)
		paisagem.promover(Partida.patente())
		while not salvo.partida.has("missao") and Partida.missao < Missoes.LISTA.size() and Missoes.cumprida(self, Partida.missao):      # partida de antes das missões
			Partida.missao += 1
			prontas += 1
		paisagem.enfeitar(Partida.missao)
	Partida.mudou.connect(_pedir_salvar)
	sala = Sala.new(self)
	add_child(sala)
	voz = Voz.new(self)
	add_child(voz)
	hud = Hud.new()
	hud.mundo = self
	add_child(hud)
	if Rede.perdeu:
		Rede.perdeu = false
		hud.nota_inicial("O arquivo com o seu nome está com defeito e não abriu. Para ter o nome de volta: Ranking e dados, Tenho um código.")
	if not visitando and salvo.is_empty() and Salvo.existe():
		Salvo.separar_defeituoso()
		hud.nota_inicial("O arquivo da partida salva está com defeito e não abriu. Ele foi guardado à parte.")
	for t in mudou:
		hud.avisar(t)
	if prontas > 0:
		hud.avisar("%d %s já cumprida%s. Aperte M para ver" % [prontas, "missão" if prontas == 1 else "missões", "" if prontas == 1 else "s"])
	ceu.atualizar(Partida.hora())
	Rede.abriu(self, not salvo.is_empty())


func _montar_terreno() -> void:
	var piso := StaticBody3D.new()
	piso.collision_layer = 1
	Malhas.colisao(piso, Vector3(400, 2, 400), Vector3(0, -1, 0))
	add_child(piso)
	# parede invisível: segura o jogador e os objetos dentro da cerca
	var parede := StaticBody3D.new()
	parede.collision_layer = 16
	for g in [1, 2, 3]:      # a do norte fica com a paisagem: a casa está no meio dela
		var d := Vector3(0, 20, -51).rotated(Vector3.UP, g * PI / 2.0)
		Malhas.colisao(parede, Vector3(104, 44, 2) if g % 2 == 0 else Vector3(2, 44, 104), d)
	add_child(parede)


# ------------------------------------------------------------------ casa e loja

## Quantos metros faltam do jogador até a parede da casa.
func ate_a_loja() -> float:
	var r := Paisagem.casa_em(paisagem.patente)
	var p := Vector2(jogador.global_position.x, jogador.global_position.z)
	return p.distance_to(p.clamp(r.position, r.end))


## A loja fica na casa. De longe, diz para onde ir.
func na_loja(avisa := false) -> bool:
	var m := ate_a_loja()
	if m <= Dados.LOJA_M:
		return true
	if avisa:
		Registro.anotar("longe")
		var d: Vector3 = jogador.to_local(Vector3(0, 0, -Dados.LADO / 2.0))
		var lado := "atrás de você" if d.z > absf(d.x) else "à direita" if d.x > absf(d.z) * 0.5 else "à esquerda" if d.x < -absf(d.z) * 0.5 else "à frente"
		Partida.aviso.emit("A loja fica na casa da fazenda, a %d m, %s" % [ceili(m), lado])
	return false


## A casa cresceu: quem estava no lugar dela vai para a frente da porta.
func _sair_da_casa() -> void:
	var r := Paisagem.casa_em(paisagem.patente).grow(0.4)
	for o: Node3D in [jogador] + produtos + vacas:
		if o and r.has_point(Vector2(o.position.x, o.position.z)) and not (o is Vaca and o.cercado):
			o.position.z = r.end.y + 0.5


## Partida de quando a casa ficava longe: o que estava no lugar dela sai, e o preço inteiro volta. Devolve [quantas peças, quanto dinheiro].
func liberar_casa() -> Array:
	var n := 0
	var volta := 0.0
	for p: Peca in pecas.filter(func(q: Peca) -> bool: return CASA.intersects(q.area())):
		for v: Vaca in p.vacas.duplicate():
			soltar_vaca(v)
			v.position = Vector3(v.position.x, 0.1, CASA.end.y + 1.5)
		var valor := Partida.devolver(p.tipo, 1.0)
		if valor <= 0.0 and not p.tipo in Dados.COM_METROS_GRATIS:      # veio de graça no começo: volta o bastante para comprar outra
			valor = Partida.preco(p.tipo)
			Partida.saldo += valor
		volta += valor
		n += 1
		_tirar_do_mapa(p)
		p.queue_free()
	if n > 0:
		recalcular()
	_sair_da_casa()
	return [n, volta]


## Monta a fazenda visitada, ou troca nela só o que o dono mudou.
func aplicar_fazenda(d: Dictionary) -> void:
	Partida.skills.assign(d.skills.filter(func(s: String) -> bool: return s != "manutencao"))      # skill que saiu na 0.29
	Partida.faturamento = d.fat
	Partida.modo = str(d.get("modo", ""))
	Partida.missao = d.missao
	paisagem.promover(Partida.patente())
	paisagem.enfeitar(Partida.missao)
	var tem := {}
	for p in pecas:
		tem[[p.tipo, p.celula, p.get_meta("planta", -1 if p.tipo == "cruzamento" else posmod(p.giro, 4))]] = p
	var na_ordem: Array[Peca] = []
	var novas := []
	for i in range(0, d.planta.size(), 4):
		var k := [Dados.PLANTA[d.planta[i]], Vector2i(d.planta[i + 1], d.planta[i + 2]), d.planta[i + 3]]
		na_ordem.append(tem.get(k))
		if tem.has(k):
			tem.erase(k)
		elif Dados.PECAS.has(k[0]):
			novas.append([i / 4, k])
	for p: Peca in tem.values():
		for v in p.vacas:
			vacas.erase(v)
			v.queue_free()
		_tirar_do_mapa(p)
		if p.caminhao:
			p.caminhao.queue_free()
		p.queue_free()
	for n: Array in novas:
		var p := por_peca(n[1][0], n[1][1], n[1][2] if n[1][0] != "cruzamento" else n[1][2] >> 2)
		p.set_meta("planta", n[1][2])
		na_ordem[n[0]] = p
		if p.tipo == "receptor":      # para a visita não achar a fábrica parada
			p.estoque = Partida.litros_pote() * 4.0
	for p: Peca in canos.values():
		var v: int = p.get_meta("planta", posmod(p.giro, 4))
		p.ramos = v & 1 | (v >> 1 & 1) << 2
	casar_ramos()
	_por_vacas(d.vacas, na_ordem)
	recalcular()
	var chegando := jogador == null      # a primeira vez, ao entrar; depois, só o que o dono mudou
	var idade: float = Rede.agora() - float(d.get("vivo_em", Rede.agora()))
	if d.has("vivo"):      # a produção pode ser de outra planta: a de quando eu saí daqui
		var de: Dictionary = d.get("vivo_de", d)
		var ordem := _pecas_da_planta(de.planta)
		Vivo.aplicar(self, d.vivo, ordem, _vacas_da_lista(de.vacas, ordem))
		# o dono saiu há algum tempo: a fazenda dele não parou, e aparece como está agora
		if idade > Dados.EM_DIA_S and not ausente.ativo:
			ausente.andar(minf(idade, Dados.EM_DIA_VISITA_S))
	elif chegando and idade > Dados.EM_DIA_S:
		# fazenda guardada por um jogo de antes da 0.25, que não mandava a produção: em vez de recomeçar do zero a cada
		# visita, ela anda desde que o dono a abriu, com o cocho cheio daquela hora
		for p in pecas:
			if p.tipo == "cercado":
				p.set_meta("racao_do_dono", true)
		ausente.andar(minf(idade, Dados.EM_DIA_VISITA_S))
	if chegando and idade >= Dados.EM_DIA_AVISO_S:
		chegada = ausente.resumo_visita(str(d.get("nome", "O dono")), idade)
	if jogador and not novas.is_empty():
		_soltar_visita()


## A mesma fazenda, direto do dono, duas vezes por segundo. Se só a produção andou, não refaz as ligações.
func aplicar_ao_vivo(d: Dictionary) -> void:
	var marca := hash([d.planta, d.vacas, d.skills, d.missao, d.modo, Partida.patente()])
	var ordem := _pecas_da_planta(d.planta) if marca == _marca_viva else []
	if marca != _marca_viva or null in ordem:
		aplicar_fazenda(d.merged({"vivo_em": Rede.agora()}))
		_marca_viva = hash([d.planta, d.vacas, d.skills, d.missao, d.modo, Partida.patente()])
		return
	Partida.faturamento = d.fat
	Vivo.aplicar(self, d.vivo, ordem, _vacas_da_lista(d.vacas, ordem))


## As vacas que já estão na plataforma certa ficam, com o leite delas.
func _por_vacas(lista: Array, na_ordem: Array[Peca]) -> void:
	var quer := {}
	for i in range(0, lista.size(), 2):
		var c := na_ordem[lista[i]]
		if c:
			quer.get_or_add(c, []).append(Dados.RACAS.keys()[lista[i + 1]])
	for c: Peca in na_ordem:
		if not c or c.tipo != "cercado":
			continue
		var racas: Array = quer.get(c, [])
		for v: Vaca in c.vacas.duplicate():
			if v.raca in racas:
				racas.erase(v.raca)
			else:
				c.vacas.erase(v)
				vacas.erase(v)
				v.queue_free()
		for r: String in racas:
			if c.vagas_para(r) > 0:
				prender_vaca(chegar_vaca(r), c)


static func _chave_na_planta(l: Array, i: int) -> Array:
	return [Dados.PLANTA[l[i]], Vector2i(l[i + 1], l[i + 2])]


## A peça deste mundo em cada lugar de uma planta, ou null se ela já não está aqui.
func _pecas_da_planta(l: Array) -> Array:
	var tem := {}
	for p in pecas:
		tem[[p.tipo, p.celula]] = p
	return range(0, l.size(), 4).map(func(i: int) -> Peca: return tem.get(_chave_na_planta(l, i)))


## A vaca deste mundo em cada lugar de uma lista de vacas, ou null.
func _vacas_da_lista(l: Array, na_ordem: Array) -> Array:
	var usadas := {}
	var r := []
	for i in range(0, l.size(), 2):
		var c: Peca = na_ordem[l[i]]
		var n: int = usadas.get(l[i], 0)
		usadas[l[i]] = n + 1
		r.append(c.vacas[n] if c and n < c.vacas.size() else null)
	return r


## O dono construiu onde a visita está, ou onde ela chega: ela vai para o chão livre mais próximo.
func _soltar_visita() -> void:
	var c := Vector2i(floori(jogador.position.x), floori(jogador.position.z))
	var p: Peca = chao.get(c)
	if not p or p.tipo in Dados.ESTEIRAS or p.tipo == "vaga" or jogador.position.y >= Peca.ALTURA[p.tipo] - 0.1:
		return
	for d in _por_perto():
		if _chao_livre(c + d):
			jogador.position = Vector3(c.x + d.x + 0.5, 0.1, c.y + d.y + 0.5)
			jogador.velocity = Vector3.ZERO
			return


## Começo manual: tudo igual para todos os jogadores. A primeira vaca já está na plataforma.
func _montar_inicio() -> void:
	var c := colocar("cercado", Vector2i(-1, 10), 0)
	colocar("receptor", Vector2i(0, 4), 0)
	colocar("maquina", Vector2i(0, 1), 0)
	colocar("embaladora", Vector2i(0, -1), 0)
	colocar("posto", Vector2i(0, 6), 0)
	for z in [8, 9]:
		colocar("tubo", Vector2i(0, z), 0)
	prender_vaca(chegar_vaca("gir"), c)


func _physics_process(dt: float) -> void:
	if not Partida.jogando or ausente.ativo:
		return
	if not visitando and Partida.em > 0.0:
		# o tempo é um só: o que passou com o jogo fechado, numa visita ou com o computador dormindo, a fazenda anda agora
		var deve := Partida.atraso()
		if deve < -5.0:      # o relógio do computador voltou
			Partida.em = Rede.relogio.call()
		elif deve > Dados.EM_DIA_S and Rede.pode_ausente():
			ausente.por_em_dia()
			if ausente.ativo:
				return
		elif deve > Dados.EM_DIA_AVISO_S and not _avisou_espera and Partida.tempo - _abriu_em > 8.0:      # deu tempo de o servidor responder
			_avisou_espera = true
			Partida.aviso.emit("O servidor do jogo ainda não aceita no ranking a produção feita com o jogo fechado. O tempo que você ficou fora está guardado, e a fazenda o anda assim que ele for atualizado")
	if _abriu_em < 0.0:
		_abriu_em = Partida.tempo
	Partida.passo(dt)
	for v in vacas:
		v.passo(dt)
		v.postos = 0
	for p in _com_passo:
		if p.tipo == "posto" and p.falta == "":
			for v in p.vacas_ligadas():
				v.postos += 1
	for p in _com_passo:
		if visitando and not p.has_meta("racao_do_dono"):      # dono com o jogo antigo, que não diz quanta ração há: o cocho só está vazio se ele o deixou vazio
			p.racao = 0.0 if p.has_meta("cocho_vazio") else Dados.COCHO_S
		p.passo(dt)
	_centralizar_na_esteira()
	for c in caminhoes:
		c.passo(dt)
	for e: Peca in docas:
		e.travar_ponta(docas[e].fora)
	_recolher_perdidos()
	if not visitando:
		_avisar_racao(dt)
		_ver_missao(dt)
	ceu.atualizar(Partida.hora())
	Som.ambiente(Partida.hora(), paisagem.dentro)
	_sem_salvar += dt
	if _sem_salvar >= Dados.SALVAR_A_CADA:
		_pedir_salvar()


## Uma missão por vez, com um respiro entre elas para o jogador ver o prêmio.
func _ver_missao(dt: float) -> void:
	_missao_espera -= dt
	if _missao_espera > 0.0 or Partida.missao >= Missoes.LISTA.size():
		return
	_missao_espera = 0.5
	if Missoes.cumprida(self, Partida.missao):
		_missao_espera = 6.0
		Partida.missao += 1
		paisagem.enfeitar(Partida.missao, true)
		Partida.missao_feita.emit(Partida.missao - 1)
		Som.tela("conquista")
		Partida.mudou.emit()


# ------------------------------------------------------------------ salvamento

## Salva no fim do passo, quando a compra ou a venda já terminou por inteiro.
func _pedir_salvar() -> void:
	if ausente.ativo:      # pondo a fazenda em dia: uma gravação só, no fim
		return
	if not _vai_salvar:
		_vai_salvar = true
		salvar.call_deferred(false)


func salvar(agora := true) -> bool:
	_vai_salvar = false
	if _apagada or Partida.tempo <= 0.0:
		return false
	_sem_salvar = 0.0
	if ausente.ativo:      # fechou no meio: o que estava só na conta vira pote e carga antes de ir para o arquivo
		ausente.arrumar()
	Salvo.esperar()
	if Salvo.tomada:
		hud.outra_janela()
		return false
	elif not Salvo.deu_certo:       # resultado da gravação anterior, feita em segundo plano
		Partida.aviso.emit("Não consegui salvar. Veja se há espaço no disco")
	Salvo.guardar(Salvo.fotografar(self), agora)
	if agora and Salvo.tomada:
		hud.outra_janela()
	return not agora or Salvo.deu_certo


## Apaga a partida atual e volta ao começo.
func nova_partida() -> void:
	Rede.apagar_fazenda()


func _notification(o: int) -> void:
	if o == NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():
		salvar()
		Registro.sair()
	elif o == NOTIFICATION_EXIT_TREE:
		Salvo.esperar()


## A fábrica em uma lista corrida: tipo, x, z e giro de cada peça.
func planta() -> Array:
	var l := []
	for p in pecas:      # no cano, o lugar do giro diz se ele liga com o da direita (1) e com o de baixo (2). No cruzamento, também qual passa por cima (4)
		l.append_array([Dados.PLANTA.find(p.tipo), p.celula.x, p.celula.y, (p.ramos & 1 | (p.ramos >> 2 & 1) << 1 | (posmod(p.giro, 2) << 2 if p.tipo == "cruzamento" else 0)) if p.tipo in Dados.CANOS else posmod(p.giro, 4)])
	return l


# ------------------------------------------------------------------ esteiras e perdidos

## A esteira puxa o produto para o meio dela. Nas curvas, 1 em cada 20 escorrega e cai.
func _centralizar_na_esteira() -> void:
	var fora := 0
	var fila := _fila()
	for p in produtos:
		var pos := p.global_position
		if p.espera and not _espera(p, fila):
			p.espera = false
			p.freeze = false
		if p.collision_mask == 0 and (p.segurado or (p.linear_velocity.y < 0.0 and pos.y < 1.0)):
			p.collision_mask = Produto.BATE      # fim do pulo por cima das peças
		if p.segurado or pos.y < 0.65:
			fora += int(not p.segurado)
			p.giro_esteira = -1
			p.queda = Vector3.ZERO
			p.pulo = Vector3.INF
			if p.segurado and p.caindo:      # recolhido pelo jogador: volta a valer
				p.caindo = false
				p.linear_damp = 0.0
				p.angular_damp = 0.0
			elif p.caindo and p.linear_damp == 0.0:      # no chão, para perto da esteira em vez de rolar
				p.linear_damp = 2.0
				p.angular_damp = 6.0
			continue
		var e: Peca = chao.get(Vector2i(floori(pos.x), floori(pos.z))) if pos.y <= 1.1 else null
		if p.caindo or not e or not e.tipo in Dados.ESTEIRAS:
			fora += 1
			continue
		if p.espera:
			continue
		if _espera(p, fila):
			p.espera = true
			p.linear_velocity = Vector3.ZERO
			p.angular_velocity = Vector3.ZERO
			p.freeze = true
			continue
		if p.sleeping:
			continue
		if p.giro_esteira != e.giro:
			if p.giro_esteira >= 0 and (p.giro_esteira + e.giro) % 2 == 1:
				_passou_na_curva(p, e)
			p.giro_esteira = e.giro
		if p.queda != Vector3.ZERO:
			if (pos - e.global_position).dot(p.queda) > -0.15:      # escorrega ao chegar no meio
				if p.pulo == Vector3.INF:
					p.linear_velocity = p.queda * 2.6 + Vector3(0, 2.2, 0)
				else:
					p.linear_velocity = _salto(pos, p.pulo)
					p.collision_mask = 0
				p.caindo = true
			else:
				p.linear_velocity += p.queda * (1.3 - p.linear_velocity.dot(p.queda))
			continue
		if p.global_basis.y.y > 0.5:      # a guia segura em pé o pote que está em pé
			var giro := p.global_basis.y.cross(Vector3.UP) * 10.0
			p.angular_velocity = Vector3(giro.x, p.angular_velocity.y, giro.z)
		var frente := e.frente()
		var prox: Peca = chao.get(e.celula + Vector2i(roundi(frente.x), roundi(frente.z)))
		if prox and prox.tipo in Dados.ESTEIRAS and (prox.giro + e.giro) % 2 == 1 and (pos - e.global_position).dot(frente) > 0.1:
			# na emenda da curva, as duas esteiras puxam para lados diferentes: esta termina a entrega
			p.linear_velocity += frente * clampf(Dados.ESTEIRAS[e.tipo] - p.linear_velocity.dot(frente), 0.0, EMPURRA)
		var lado := frente.cross(Vector3.UP)
		var falta := (e.global_position - pos).dot(lado)
		p.linear_velocity += lado * (clampf(falta * 5.0, -1.2, 1.2) - p.linear_velocity.dot(lado))
	no_chao = fora


## Célula -> potes parados nela. A fila cresce do caminhão para trás, um pote por passo.
func _fila() -> Dictionary:
	var f := {}
	for p in produtos:
		if p.espera:
			f.get_or_add(Vector2i(floori(p.global_position.x), floori(p.global_position.z)), []).append(p)
	return f


## O pote para na ponta enquanto o caminhão está fora, e atrás de outro parado. Assim a fila não empurra ninguém para o chão.
func _espera(p: Produto, fila: Dictionary) -> bool:
	if p.segurado or p.caindo or p.queda != Vector3.ZERO:
		return false
	var pos := p.global_position
	var e: Peca = chao.get(Vector2i(floori(pos.x), floori(pos.z)))
	if not e or not e.tipo in Dados.ESTEIRAS or pos.y < 0.65 or pos.y > 1.1:
		return false
	var f := e.frente()
	if docas.has(e) and docas[e].fora and (pos - e.position).dot(f) > 0.2:
		return true
	for c: Vector2i in [e.celula, e.celula + Vector2i(roundi(f.x), roundi(f.z))]:
		for q: Produto in fila.get(c, []):
			var d := q.global_position - pos
			d.y = 0.0
			if q != p and d.length() < 0.44 and d.dot(f) > 0.05:
				return true
	return false


## Contagem igual para todos, sem sorteio. Cai para um lado livre da curva.
## Se os dois lados têm peças, pula por cima delas até o chão livre mais próximo.
func _passou_na_curva(p: Produto, e: Peca) -> void:
	Partida.curvas += 1
	if Partida.tem("firme") or Partida.curvas < Dados.QUEDA_A_CADA:
		return
	var vinha := Vector3(0, 0, -1).rotated(Vector3.UP, -p.giro_esteira * PI / 2.0)
	for d: Vector3 in [vinha, -e.frente()]:
		if _chao_livre(e.celula + Vector2i(roundi(d.x), roundi(d.z))):
			p.queda = d
			Partida.curvas = 0
			return
	for d in _por_perto():
		if _chao_livre(e.celula + d):
			p.queda = vinha
			p.pulo = Vector3(e.celula.x + d.x + 0.5, 0, e.celula.y + d.y + 0.5)
			Partida.curvas = 0
			return


func _chao_livre(c: Vector2i) -> bool:
	return not chao.has(c) and Rect2i(-50, -50, 100, 100).has_point(c)


## Células em volta, da mais próxima para a mais distante, sempre na mesma ordem.
static func _por_perto() -> Array[Vector2i]:
	if _perto_ordem.is_empty():
		for x in range(-8, 9):
			for z in range(-8, 9):
				if x != 0 or z != 0:
					_perto_ordem.append(Vector2i(x, z))
		_perto_ordem.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
			return [a.length_squared(), a.x, a.y] < [b.length_squared(), b.x, b.y])
	return _perto_ordem


## Velocidade para sair de um ponto e cair em outro, passando por cima das peças.
static func _salto(de: Vector3, ate: Vector3) -> Vector3:
	var g: float = ProjectSettings.get_setting("physics/3d/default_gravity")
	var freio: float = ProjectSettings.get_setting("physics/3d/default_linear_damp")
	var sobe := sqrt(2.0 * g * (ALTURA_PULO - de.y))
	var t := sobe / g + sqrt(2.0 * (ALTURA_PULO - 0.25) / g)
	var k := freio / (1.0 - exp(-freio * t)) if freio > 0.0 else 1.0 / t
	return Vector3(ate.x - de.x, 0, ate.z - de.z) * k + Vector3(0, sobe, 0)


func _recolher_perdidos() -> void:
	var lim := Dados.LADO / 2.0 + 0.6
	for lista: Array in [produtos, vacas]:
		for o: RigidBody3D in lista:
			if o.position.y < -1.0 or absf(o.position.x) > lim or absf(o.position.z) > lim:
				o.position = ENTRADA + Vector3(0, 1, 0)
				o.linear_velocity = Vector3.ZERO


# ------------------------------------------------------------------ vacas

## Vaca e plataforma, compradas e postas juntas. Mirando uma plataforma com lugar, vem só a vaca.
func construir_vaca(raca: String, cel: Vector2i, giro: int) -> Peca:
	var c := com_lugar(raca, cel)
	if not c and not pode_colocar("cercado", cel, giro):
		Registro.anotar("sem_espaco", {"i": raca})
		Partida.aviso.emit("Não cabe aqui")
		return null
	var n := faltam_vacas(raca, c)
	if not Partida.comprar_vaca(raca, n, c == null):
		return null
	if not c:
		c = colocar("cercado", cel, giro)
	for i in n:
		prender_vaca(chegar_vaca(raca), c)
	return c


## Há plataforma pronta para esta raça? Então a loja cobra só a vaca.
func plataforma_livre(raca: String) -> Peca:
	for p in pecas:
		if p.tipo == "cercado" and p.vacas.is_empty():
			return p
	for p in pecas:
		if p.vagas_para(raca) > 0:
			return p
	return null


## A plataforma no meio da mira que ainda aceita esta raça.
func com_lugar(raca: String, cel: Vector2i) -> Peca:
	var c: Peca = chao.get(cel + Vector2i.ONE)
	return c if c and c.tipo == "cercado" and (c.vacas.is_empty() or c.vagas_para(raca) > 0) else null


static func faltam_vacas(raca: String, c: Peca) -> int:
	return Dados.RACAS[raca].por_cercado - (c.vacas.size() if c else 0)


## Vaca solta sem plataforma livre: só em partidas antigas, ou se o jogador trocar as vacas de lugar.
func falta_plataforma() -> bool:
	var soltas := vacas.filter(func(v: Vaca) -> bool: return v.cercado == null).size()
	return soltas > pecas.filter(func(p: Peca) -> bool: return p.tipo == "cercado" and p.vacas.is_empty()).size()


func chegar_vaca(raca: String) -> Vaca:
	var v := Vaca.criar(raca)
	v.position = ENTRADA + Vector3([0.0, 1.8, -1.8, 3.6, -3.6][vacas.size() % 5], 0, 0)
	vacas.append(v)
	add_child(v)
	return v


## Cercado embaixo da vaca ou a até 1,5 m dela, de preferência com vaga.
func cercado_em(pos: Vector3, raca: String) -> Peca:
	var melhor: Peca = null
	var nota := 1.5
	for p in pecas:
		if p.tipo == "cercado":
			var a := Rect2(p.area())
			var q := Vector2(pos.x, pos.z)
			var d := q.distance_to(q.clamp(a.position, a.end)) + (0.0 if p.vagas_para(raca) > 0 else 1.4)
			if d < nota:
				nota = d
				melhor = p
	return melhor


func prender_vaca(v: Vaca, c: Peca) -> bool:
	if c.vagas_para(v.raca) <= 0:
		return false
	c.vacas.append(v)
	v.cercado = c
	v.freeze = true
	_arrumar_cercado(c)
	_mudou_vaca()
	return true


func soltar_vaca(v: Vaca) -> void:
	if v.cercado:
		var c := v.cercado
		c.vacas.erase(v)
		v.cercado = null
		_arrumar_cercado(c)
		_mudou_vaca()
	v.freeze = false


func _mudou_vaca() -> void:
	_ligar_alimentadores()


func _arrumar_cercado(c: Peca) -> void:
	for i in c.vacas.size():
		var x := 0.0 if c.vacas.size() == 1 else (-0.6 if i == 0 else 0.6)
		c.vacas[i].global_position = c.to_global(Vector3(x, 0.05, 0.35))
		c.vacas[i].rotation = c.rotation


static var _perto_ordem: Array[Vector2i] = []


## Espaço livre entre dois retângulos do terreno.
static func _distancia(a: Rect2, b: Rect2) -> float:
	var dx := maxf(0.0, maxf(a.position.x - b.end.x, b.position.x - a.end.x))
	var dz := maxf(0.0, maxf(a.position.y - b.end.y, b.position.y - a.end.y))
	return Vector2(dx, dz).length()


## Cada alimentador cuida das vacas mais próximas, até 6. Cada cercado tem no máximo um alimentador.
func _ligar_alimentadores() -> void:
	var pares := []
	for i in pecas.size():
		if pecas[i].tipo == "alimentador":
			pecas[i].destinos.clear()
			for j in pecas.size():
				if pecas[j].tipo == "cercado" and not pecas[j].vacas.is_empty():
					var d := _distancia(Rect2(pecas[i].area()), Rect2(pecas[j].area()))
					if d <= Dados.ALCANCE_ALIMENTADOR:
						pares.append([d, i, j])
	pares.sort()
	_alimentados.clear()
	for p: Array in pares:
		var a := pecas[p[1]]
		var c := pecas[p[2]]
		if not _alimentados.has(c) and a.n_vacas() + c.vacas.size() <= Dados.VACAS_ALIMENTADOR:
			a.destinos.append(c)
			_alimentados[c] = a


func tem_alimentador(c: Peca) -> bool:
	return _alimentados.has(c)


# ------------------------------------------------------------------ construção

## trocar: a esteira rápida pode ocupar o lugar de uma normal.
func pode_colocar(tipo: String, cel: Vector2i, giro: int, trocar := false) -> bool:
	return por_que_nao_cabe(tipo, cel, giro, trocar) == ""


## Vazio se a peça cabe. Senão, o motivo, para a tela dizer.
func por_que_nao_cabe(tipo: String, cel: Vector2i, giro: int, trocar := false) -> String:
	var r := Rect2i(cel, Peca.tamanho(tipo, giro))
	for x in range(r.position.x, r.end.x):
		for z in range(r.position.y, r.end.y):
			var motivo := ocupado(tipo, Vector2i(x, z), trocar)
			if motivo != "":
				return motivo
	return "a vaga precisa encostar na rua" if tipo == "vaga" and not _encosta_na_rua(r, giro) else ""


## O que impede esta peça de usar este quadrado do terreno, ou vazio se ele está livre para ela.
func ocupado(tipo: String, c: Vector2i, trocar := false) -> String:
	var m := Dados.LADO / 2
	if not Rect2i(-m, -m, Dados.LADO, Dados.LADO).has_point(c):
		return "passa da cerca"
	if tipo != "tubo" and VIA.has_point(c):
		return "aqui é a rua do caminhão"
	if CASA.has_point(c):
		return "aqui é o lugar da casa"
	var p: Peca = chao.get(c)
	var cano: Peca = canos.get(c)
	if tipo == "tubo":
		if cano:
			return "já há um cano aqui"
		return _ja_ha(p) if p and p.tipo != "cercado" and not p.tipo in Dados.ESTEIRAS else ""
	if tipo == "cruzamento":      # no chão livre, ou no lugar de um cano que não faça curva ali
		if p:
			return _ja_ha(p)
		if not cano:
			return ""
		return "já há um cruzamento aqui" if cano.tipo == "cruzamento" else "aqui o cano faz uma curva" if _faz_curva(c) else ""
	if cano and cano.tipo == "cruzamento":
		return "há um cruzamento de canos aqui"
	if trocar and tipo == "rapida" and p and p.tipo == "esteira":
		return ""
	if p:
		return _ja_ha(p)
	return "há um cano aqui" if cano and tipo != "cercado" and not tipo in Dados.ESTEIRAS else ""


static func _ja_ha(p: Peca) -> String:
	return "aqui já há: " + p.nome()


## A frente da vaga dá para a rua, de um lado ou do outro.
func _encosta_na_rua(r: Rect2i, giro: int) -> bool:
	if r.position.x < VIA.position.x or r.end.x > VIA.end.x:
		return false
	return (giro == 0 and r.position.y == VIA.end.y) or (giro == 2 and r.end.y == VIA.position.y)


func colocar(tipo: String, cel: Vector2i, giro: int) -> Peca:
	var p := por_peca(tipo, cel, giro)
	_tirar_de_baixo(p)
	recalcular()
	Som.aqui("por", p.global_position)
	return p


## O cruzamento entra no lugar do cano que estava ali e herda as ligações dele.
func _tomar_lugar(cel: Vector2i) -> int:
	var velho: Peca = canos.get(cel)
	if not velho:
		return 0
	_tirar_do_mapa(velho)
	velho.queue_free()
	return maxi(0, velho.ramos)


func _herdar(cel: Vector2i, r: int) -> void:
	canos[cel].ramos = 0
	for i in 4:
		if r >> i & 1 and canos.has(cel + LADOS[i]):
			juntar(cel, cel + LADOS[i])


## Põe a peça no mapa sem refazer as ligações: quem chama deve usar recalcular() no fim.
func por_peca(tipo: String, cel: Vector2i, giro: int) -> Peca:
	var herda := _tomar_lugar(cel) if tipo == "cruzamento" else 0
	var p := Peca.criar(tipo)
	p.mundo = self
	add_child(p)
	pecas.append(p)
	p.posicionar(cel, giro)
	_marcar(p, true)
	if tipo == "cruzamento":
		_herdar(cel, herda)
	if p.tem_passo():
		_com_passo.append(p)
	if tipo in Dados.ESTEIRAS:
		Som.fonte(p, "esteira", func() -> bool: return p.visible and not produtos.is_empty())
	if tipo == "vaga":
		p.caminhao = Caminhao.new()
		p.caminhao.mundo = self
		p.caminhao.estacionar(p)
		add_child(p.caminhao)
		caminhoes.append(p.caminhao)
	return p


func fixar(p: Peca, cel: Vector2i, giro: int) -> void:
	var mudou := p.celula != cel
	var herda := _tomar_lugar(cel) if p.tipo == "cruzamento" and mudou else p.ramos
	p.posicionar(cel, giro)
	for v in p.vacas:
		v.segurado = false
		v.visible = true
		v.collision_layer = 4
	_arrumar_cercado(p)
	p.visible = true
	p.collision_layer = p.camada()
	if p.caminhao:
		p.caminhao.visible = true
		p.caminhao.collision_layer = 1
		p.caminhao.estacionar(p)
		caminhoes.append(p.caminhao)
	if not p in pecas:
		pecas.append(p)
	if p.tem_passo() and not p in _com_passo:
		_com_passo.append(p)
	_marcar(p, true)
	_tirar_de_baixo(p)
	Som.aqui("por", p.global_position)
	if p.tipo == "cruzamento":
		p._forma = []
		for c in p.find_children("*", "CollisionShape3D", false, false):
			c.free()
		_herdar(cel, herda)
	elif p.tipo == "tubo":      # no mesmo lugar, liga como antes. Em outro, só com as pontas soltas viradas para ele
		var r := 0 if mudou else p.ramos
		p.ramos = 0
		var juntas := []
		for i in 4:
			var par := [cel, cel + LADOS[i]]
			if canos.has(par[1]) and (r >> i & 1 or (mudou and ponta_solta(par[1], -LADOS[i]) and sem_sentido([cel], cel, juntas + [par]) == "")):
				juntas.append(par)
		for j: Array in juntas:
			juntar(j[0], j[1])
	recalcular()


## O pote solto dentro de uma peça: na esteira, fica em cima dela; em máquina, vai para o chão ao lado.
func desenroscar(o: Produto) -> void:
	var p: Peca = chao.get(Vector2i(floori(o.position.x), floori(o.position.z)))
	if not p or o.position.y > Peca.ALTURA[p.tipo] + 0.2:
		return
	if p.tipo in Dados.ESTEIRAS:
		o.position = Vector3(p.celula.x + 0.5, Peca.ALTURA[p.tipo] + 0.25, p.celula.y + 0.5)
		o.rotation = Vector3.ZERO
		o.linear_velocity = Vector3.ZERO
	else:
		_tirar_de_baixo(p)


## Os potes que estavam no lugar da peça nova vão para o chão livre mais perto. Embaixo dela, ninguém os alcançaria.
func _tirar_de_baixo(p: Peca) -> void:
	if p.tipo in Dados.ESTEIRAS or p.tipo in Dados.CANOS or p.tipo == "vaga":
		return
	var r := Rect2(p.area()).grow(0.1)
	var presos := produtos.filter(func(o: Produto) -> bool: return not o.segurado and o.position.y < Peca.ALTURA[p.tipo] and r.has_point(Vector2(o.position.x, o.position.z)))
	if presos.is_empty():
		return
	var centro := p.celula + p.area().size / 2
	for d in _por_perto():
		var c := centro + d
		if not _chao_livre(c) or canos.has(c) or VIA.has_point(c):
			continue
		for k: Vector2 in [Vector2(0.27, 0.27), Vector2(0.73, 0.27), Vector2(0.27, 0.73), Vector2(0.73, 0.73)]:
			var g := Vector3(c.x + k.x, 0.23, c.y + k.y)
			if not _livre(g, 0.36):
				continue
			var o: Produto = presos.pop_back()
			o.freeze = false
			o.espera = false
			o.caindo = false
			o.queda = Vector3.ZERO
			o.pulo = Vector3.INF
			o.collision_mask = Produto.BATE
			o.position = g
			o.rotation = Vector3.ZERO
			o.linear_velocity = Vector3.ZERO
			o.angular_velocity = Vector3.ZERO
			o.sleeping = false
			if presos.is_empty():
				return


# ------------------------------------------------------------------ venda de peças

## Por que esta peça ou vaca não pode ser vendida, ou nada. A última de cada tipo fica: sem ela a fábrica não anda.
func nao_vende(o: Object) -> String:
	if o is Vaca:
		return "" if vacas.size() > 1 else "É a sua única vaca"
	var p: Peca = o
	if p.tipo in Dados.ENCAIXES and not pecas.any(func(q: Peca) -> bool: return q != p and q.tipo == p.tipo):
		return "É a única que você tem"
	if not p.vacas.is_empty() and vacas.size() <= p.vacas.size():
		return "Nela estão as suas únicas vacas"
	return ""


## Quanto volta pela peça, com as vacas que estão nela.
func valor_de_venda(o: Object, parte := Dados.REVENDA) -> float:
	if o is Vaca:
		return Partida.revenda(o.raca, 0, parte)
	var total := Partida.revenda(o.tipo, 0, parte)
	for i in o.vacas.size():
		total += Partida.revenda(o.vacas[i].raca, i, parte)
	return total


## Vende a peça ou a vaca que está na mão do jogador, ou a peça que o martelo acabou de tirar do lugar.
func vender(o: Object, martelo := false) -> bool:
	var parte := Dados.REVENDA_MARTELO if martelo else Dados.REVENDA
	var motivo := nao_vende(o)
	if motivo != "":
		Partida.aviso.emit(motivo + ": não dá para vender")
		Som.tela("erro")
		return false
	var volta := 0.0
	var nome: String = o.nome()
	Som.aqui("tirar", o.global_position)
	for v: Vaca in ([o] if o is Vaca else o.vacas.duplicate()):
		volta += Partida.devolver(v.raca, parte)
		vacas.erase(v)
		v.queue_free()
	if o is Peca:
		volta += Partida.devolver(o.tipo, parte)
		_racao_vista.erase(o)
		if o.caminhao:
			o.caminhao.queue_free()
		o.queue_free()
	Partida.aviso.emit("Você %s: %s, por %s" % ["demoliu" if martelo else "vendeu", nome, Dados.dinheiro(volta)] if volta > 0.0 else "Você tirou: %s. Veio de graça, então não volta dinheiro" % nome)
	Registro.anotar("demoliu" if martelo else "vendeu", {"i": o.raca if o is Vaca else o.tipo, "v": volta})
	recalcular()
	Partida.mudou.emit()
	return true


## Por que o martelo não derruba esta peça, ou nada.
func nao_demole(p: Peca) -> String:
	if p.caminhao and (p.caminhao.fora or p.caminhao.potes > 0):
		return "Só dá para demolir o caminhão parado e vazio"
	return nao_vende(p)


## O martelo derruba a peça ali mesmo, com as vacas que estão nela.
func demolir(p: Peca) -> bool:
	if nao_demole(p) != "":
		return false
	retirar(p)
	return vender(p, true)


## Tira a peça do mapa enquanto o jogador a carrega. Ela para de produzir, e as vacas vão junto.
func retirar(p: Peca) -> void:
	for v in p.vacas:
		v.segurado = true
		v.visible = false
		v.collision_layer = 0
	_tirar_do_mapa(p)
	recalcular()


func _tirar_do_mapa(p: Peca) -> void:
	if p.tipo in Dados.CANOS and p.ramos > 0:      # os vizinhos soltam; ele lembra, para poder voltar ao mesmo lugar
		var r := p.ramos
		for i in 4:
			if r >> i & 1 and canos.has(p.celula + LADOS[i]):
				_soltar(p.celula, p.celula + LADOS[i])
		p.ramos = r
	_marcar(p, false)
	pecas.erase(p)
	_com_passo.erase(p)
	p.visible = false
	p.collision_layer = 0
	if p.caminhao:
		p.caminhao.visible = false
		p.caminhao.collision_layer = 0
		caminhoes.erase(p.caminhao)


func _marcar(p: Peca, por: bool) -> void:
	var mapa := canos if p.tipo in Dados.CANOS else chao
	var r := p.area()
	for x in range(r.position.x, r.end.x):
		for z in range(r.position.y, r.end.y):
			if por:
				mapa[Vector2i(x, z)] = p
			else:
				mapa.erase(Vector2i(x, z))


func construir(tipo: String, cel: Vector2i, giro: int) -> Peca:
	if not pode_colocar(tipo, cel, giro):
		Registro.anotar("sem_espaco", {"i": tipo})
		Partida.aviso.emit("Aqui o cano faz uma curva: ponha o cruzamento em um trecho reto" if tipo == "cruzamento" and canos.has(cel) and _faz_curva(cel) else "Não cabe aqui")
		return null
	if not Partida.comprar(tipo):
		return null
	return colocar(tipo, cel, giro)


## Um trecho de esteira, já conferido e pago.
func por_esteiras(tipo: String, cels: Array[Vector2i], giros: Array[int]) -> void:
	for i in cels.size():
		var velha: Peca = chao.get(cels[i])
		if velha:      # a rápida toma o lugar da normal
			retirar(velha)
			velha.queue_free()
		por_peca(tipo, cels[i], giros[i])
	recalcular()


## Um trecho de cano, já conferido e pago. Ele se liga por dentro, e com os outros só nas juntas.
func por_canos(caminho: Array[Vector2i], giros: Array[int], cels: Array[Vector2i], juntas: Array[Array]) -> void:
	for i in caminho.size():
		if caminho[i] in cels:      # o giro diz para que lado ficam as tampas de um metro sozinho
			por_peca("tubo", caminho[i], giros[i]).ramos = 0
	for i in caminho.size() - 1:
		juntar(caminho[i], caminho[i + 1])
	for j in juntas:
		juntar(j[0], j[1])
	recalcular()


## Esteiras que terminam num caminhão. Só elas têm a trava na ponta.
func _achar_docas() -> void:
	for e in docas:
		if is_instance_valid(e):
			e.travar_ponta(false)
	docas.clear()
	for p in pecas:
		if p.tipo in Dados.ESTEIRAS:
			var f := p.frente()
			if not chao.get(p.celula + Vector2i(roundi(f.x), roundi(f.z))) is Peca or chao[p.celula + Vector2i(roundi(f.x), roundi(f.z))].tipo == "vaga":
				for c in caminhoes:
					if c.alcanca(p.position + f * 0.8):
						docas[p] = c
						break


# ------------------------------------------------------------------ ligações

## Refaz quem está ligado a quem. Só liga SAÍDA com ENTRADA do mesmo produto: bocal com bocal, ou pelo tubo.
func recalcular() -> void:
	_achar_redes()
	while not visitando and _ligar_uma_ponta():
		_achar_redes()
	_achar_docas()
	var recebe := {}      # máquina -> as que podem alimentá-la
	for p in pecas:
		p.fontes.clear()
		p.destinos.clear()
		p.falta = ""
		if p.tipo in Dados.ENCAIXES:
			recebe[p] = {}
	for p: Peca in recebe:
		for e in p.encaixes():
			if canos.has(e.fora):
				var r := _rede(e.fora, e.dentro - e.fora)
				(r.sai if e.sai else r.entra).get_or_add(e.passa, {})[p] = true
			elif e.sai:
				var f := _encaixe(e.fora, e.dentro)
				if f and not f.sai and f.passa == e.passa:
					recebe[chao[e.fora]][p] = true
	for r in _redes:
		var leva := _leva(r.toca)
		for lado: Dictionary in [r.sai, r.entra]:
			for passa: String in lado.keys():
				if not passa in leva:
					lado.erase(passa)
		for passa: String in r.sai:
			for q: Peca in r.entra.get(passa, {}):
				recebe[q].merge(r.sai[passa])
				r.util = true
	var leites := {}      # máquina -> receptores no cano dela
	var wheys := {}       # máquina -> embaladoras no cano dela
	for p: Peca in recebe:
		if p.tipo == "maquina":
			leites[p] = recebe[p].keys()
		elif p.tipo == "embaladora":
			for q: Peca in recebe[p]:
				wheys.get_or_add(q, []).append(p)
	leites = _repartir(leites, 8)
	wheys = _repartir(wheys, pecas.size())
	var atendidos := {}      # receptores que ficaram com alguma máquina
	for q: Peca in leites:
		for r: Peca in leites[q]:
			atendidos[r] = true
	for q: Peca in wheys:
		q.destinos.assign(wheys[q])
		for e: Peca in wheys[q]:
			e.fontes.append(q)
	var com_saida := {}
	for p: Peca in recebe:
		match p.tipo:
			"posto":
				p.fontes.assign(recebe[p].keys())
				com_saida.merge(recebe[p])
			"receptor":
				for q: Peca in recebe[p]:
					q.destinos.append(p)
			"maquina":
				p.fontes.assign(leites[p])
			"embaladora":
				com_saida.merge(recebe[p])
	for p: Peca in recebe:
		var l: Array[String] = []
		match p.tipo:
			"cercado":
				if not com_saida.has(p):
					l.append("a SAÍDA a um posto de coleta")
			"posto":
				if p.fontes.is_empty():
					l.append("a ENTRADA a uma plataforma de ordenha")
				if p.destinos.is_empty():
					l.append("a SAÍDA a um receptor")
			"receptor":
				if recebe[p].is_empty():
					l.append("a ENTRADA a um posto")
				if not atendidos.has(p):
					l.append(Peca.SEM_MAQUINA if recebe.keys().any(func(q: Peca) -> bool: return q.tipo == "maquina" and recebe[q].has(p)) else "a SAÍDA a uma máquina")
			"maquina":
				if p.fontes.is_empty():
					l.append("a ENTRADA a um receptor" + ("" if recebe[p].is_empty() else " com vaga (cada um atende 8)"))
				if not com_saida.has(p):
					l.append("a SAÍDA a uma embaladora")
			"embaladora":
				if p.fontes.is_empty():
					l.append("a ENTRADA a uma máquina" if recebe[p].is_empty() else Peca.SEM_WHEY)
		if l:
			p.falta = "ligue " + " e ".join(l)
	for c: Vector2i in canos:
		_desenhar_tubo(canos[c])
	_ver_ligacoes.call_deferred()
	_ligar_alimentadores()


## Cada máquina fica com até 2 das peças que alcança, sempre as menos atendidas. O segundo lugar só é dado
## depois que todas têm o primeiro: assim ninguém fica parado por falta de vaga que outra não precisava.
static func _repartir(alcanca: Dictionary, vagas: int) -> Dictionary:
	var uso := {}
	var fica := {}
	for q: Peca in alcanca:
		fica[q] = []
	for volta in Dados.LIGA_MAQUINA:
		for q: Peca in alcanca:
			var menos: Peca = null
			for r: Peca in alcanca[q]:
				if uso.get(r, 0) < vagas and not r in fica[q] and (menos == null or uso.get(r, 0) < uso.get(menos, 0)):
					menos = r
			if menos:
				uso[menos] = uso.get(menos, 0) + 1
				fica[q].append(menos)
	return fica


## Canos ligados um no outro formam uma rede só. Estar lado a lado não basta.
## O que a ação do jogador ligou ou desligou. Com uma peça na mão, espera ela ser posta.
func _ver_ligacoes() -> void:
	if not is_instance_valid(jogador) or jogador.movendo or visitando:
		return
	var agora := {}
	for p in pecas:
		if p.tipo in ["posto", "maquina", "embaladora"]:
			for q in p.fontes:
				agora["%d>%d" % [q.get_instance_id(), p.get_instance_id()]] = [q.tipo, p.tipo]
		if p.tipo == "posto":
			for q in p.destinos:
				agora["%d>%d" % [p.get_instance_id(), q.get_instance_id()]] = [p.tipo, q.tipo]
	if _ligacoes != null:
		for x: Array in [[_ligacoes, agora, "desligou"], [agora, _ligacoes, "ligou"]]:
			for k: String in x[0]:
				if not x[1].has(k):
					Registro.anotar(x[2], {"i": x[0][k][0], "p": x[0][k][1]})
	_ligacoes = agora


func _achar_redes() -> void:
	var novos := canos.values().filter(func(p: Peca) -> bool: return p.ramos < 0)
	for p: Peca in novos:
		p.ramos = 0
	for p: Peca in novos:      # posto sem dizer com quem liga: do começo da partida, ou de uma partida antiga
		for d in LADOS:
			if canos.has(p.celula + d):
				juntar(p.celula, p.celula + d)
	_redes.clear()
	_rede_de.clear()
	for c: Vector2i in canos:
		for lado in [0, 2]:      # no tubo, os dois dão no mesmo nó
			if _rede_de.has(no(c, lado)):
				continue
			var fila: Array[Array] = [[c, lado]]
			while not fila.is_empty():
				var onde: Array = fila.pop_back()
				var n := no(onde[0], onde[1])
				if _rede_de.has(n):
					continue
				_rede_de[n] = _redes.size()
				for i in 4:
					if canos[onde[0]].ramos >> i & 1 and no(onde[0], i) == n:
						fila.append([onde[0] + LADOS[i], i ^ 1])
			_redes.append({"sai": {}, "entra": {}, "util": false, "toca": {"sai": {}, "entra": {}}})
	for p in pecas:
		if p.tipo in Dados.ENCAIXES:
			for e in p.encaixes():
				if canos.has(e.fora):
					_rede(e.fora, e.dentro - e.fora).toca["sai" if e.sai else "entra"][e.passa] = true


## Um tubo é um nó só. O cruzamento são dois: o cano do eixo z fica na célula, e o do eixo x em um andar à parte.
const ANDAR := Vector2i(1000, 0)

func no(c: Vector2i, lado: int) -> Vector2i:
	return c + ANDAR if lado < 2 and canos.has(c) and canos[c].tipo == "cruzamento" else c


## A rede do cano desta célula, vista pelo lado d.
func _rede(c: Vector2i, d: Vector2i) -> Dictionary:
	return _redes[_rede_de[no(c, LADOS.find(d))]]


## Os lados em que este cano está ligado, a outro cano ou a uma máquina.
func _ligados(c: Vector2i) -> Array:
	return LADOS.filter(func(d: Vector2i) -> bool: return (canos.has(c + d) and juntos(c, c + d)) or not _encaixe(c + d, c).is_empty())


func _faz_curva(c: Vector2i) -> bool:
	var l := _ligados(c)
	return l.size() == 2 and l[0] != -l[1]


## Os lados em que este cano termina aberto, com a tampa laranja: o oposto da única ligação, ou os dois se não há nenhuma.
func _abertos(c: Vector2i) -> Array[Vector2i]:
	var ligados := _ligados(c)
	var l: Array[Vector2i] = []
	if canos[c].tipo == "cruzamento":      # cada um dos dois canos tem as suas pontas. Um cano vazio espera alguém encostar nele
		l.assign(ligados.map(func(d: Vector2i) -> Vector2i: return -d).filter(func(d: Vector2i) -> bool: return not d in ligados))
	elif ligados.is_empty():
		l.assign([Vector2i.DOWN, Vector2i.UP] if canos[c].giro % 2 == 0 else [Vector2i.RIGHT, Vector2i.LEFT])
	elif ligados.size() == 1:
		l.append(-ligados[0])
	return l


## Uma ponta aberta encostada em outro cano liga nele, se faz sentido. Falso = não há mais o que ligar.
## Canos lado a lado só se ligam se os dois terminam ali e isso leva o produto a uma ENTRADA que ainda não o recebia.
func _ligar_uma_ponta() -> bool:
	for c: Vector2i in canos:
		var abertos := _abertos(c)
		if abertos.is_empty():
			continue
		for d in LADOS:
			var v := c + d
			if canos.has(v) and not juntos(c, v) and (d in abertos or (canos[c].tipo == "tubo" and canos[v].tipo == "tubo" and _abertos(v) and _completa(c, v))) and _pode_juntar(c, v) == "":
				juntar(c, v)
				return true
	return false


## Por que estes dois canos vizinhos não podem se ligar, ou nada.
func _pode_juntar(a: Vector2i, b: Vector2i) -> String:
	return sem_sentido([], no(a, LADOS.find(b - a)), [[a, b]])


func _completa(a: Vector2i, b: Vector2i) -> bool:
	var x: Dictionary = _redes[_rede_de[a]].toca
	var y: Dictionary = _redes[_rede_de[b]].toca
	return QUEM_SAI.keys().any(func(t: String) -> bool:
		return (x.sai.has(t) and y.entra.has(t) and not y.sai.has(t)) or (y.sai.has(t) and x.entra.has(t) and not x.sai.has(t)))


## Este cano encosta em outro e não ligou, seja a ponta aberta dele ou a do vizinho: por quê.
func por_que_nao(c: Vector2i) -> String:
	var abertos := _abertos(c)
	for d in LADOS:
		if canos.has(c + d) and not juntos(c, c + d) and (d in abertos or -d in _abertos(c + d)):
			var m := _pode_juntar(c, c + d)
			if m != "":
				return m
	return ""


func juntar(a: Vector2i, b: Vector2i) -> void:
	var i := LADOS.find(b - a)
	canos[a].ramos |= 1 << i
	canos[b].ramos |= 1 << (i ^ 1)


func _soltar(a: Vector2i, b: Vector2i) -> void:
	var i := LADOS.find(b - a)
	canos[a].ramos &= ~(1 << i)
	canos[b].ramos &= ~(1 << (i ^ 1))


func juntos(a: Vector2i, b: Vector2i) -> bool:
	return canos[a].ramos >> LADOS.find(b - a) & 1 == 1


## O cano desta célula termina aqui, virado para o lado d?
func ponta_solta(c: Vector2i, d: Vector2i) -> bool:
	if not canos.has(c) or _encaixe(c + d, c):
		return false
	return canos[c].ramos >> LADOS.find(d) & 1 == 0 if canos[c].tipo == "cruzamento" else canos[c].ramos in [0, 1 << LADOS.find(-d)]


## Depois de abrir uma partida ou uma fazenda: a ligação vale para os dois lados, e só com cano que existe.
func casar_ramos() -> void:
	for c: Vector2i in canos:
		for i in 4:
			if canos[c].ramos > 0 and canos[c].ramos >> i & 1:
				if canos.has(c + LADOS[i]):
					juntar(c, c + LADOS[i])
				else:
					canos[c].ramos &= ~(1 << i)


## Partida de antes do 0.16.7, quando canos lado a lado se juntavam sozinhos: solta os que só passam em paralelo.
## Se alguma máquina perder uma ligação por causa disso, a rede dela fica como estava.
func separar_canos() -> void:
	recalcular()
	var faltava := {}
	for p in pecas:
		faltava[p] = p.falta
	var antes := {}
	for c: Vector2i in canos:
		antes[c] = canos[c].ramos
	var rede := _rede_de.duplicate()
	var soltar := []
	for c: Vector2i in canos:
		for d: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN]:
			if canos.has(c + d) and juntos(c, c + d) and _paralelo(c, d) and _paralelo(c + d, d):
				soltar.append([c, c + d])
	for s: Array in soltar:
		_soltar(s[0], s[1])
	recalcular()
	var voltam := {}
	for p: Peca in faltava:
		if p.falta != faltava[p]:
			for e in p.encaixes():
				if rede.has(e.fora):
					voltam[rede[e.fora]] = true
	if voltam:
		for c: Vector2i in canos:
			if voltam.has(rede[c]):
				canos[c].ramos = antes[c]
		recalcular()


## Este cano foi construído na outra direção e continua nela?
func _paralelo(c: Vector2i, d: Vector2i) -> bool:
	var ao_longo := Vector2i(d.y, d.x)
	return (canos[c].giro % 2 == 1) == (d.x == 0) and [ao_longo, -ao_longo].any(func(l: Vector2i) -> bool:
		return canos.has(c + l) and canos[c + l].giro % 2 == canos[c].giro % 2)


## O bocal da peça na célula "dentro" virado para a célula "fora", ou nada.
func _encaixe(dentro: Vector2i, fora: Vector2i) -> Dictionary:
	var q: Peca = chao.get(dentro)
	if q and q.tipo in Dados.ENCAIXES:
		for e in q.encaixes():
			if e.dentro == dentro and e.fora == fora:
				return e
	return {}


func tem_bocal(c: Vector2i) -> bool:
	return LADOS.any(func(d: Vector2i) -> bool: return not _encaixe(c + d, c).is_empty())


## A quantas coisas de fora da obra este cano está ligado.
func encaixes_do_cano(c: Vector2i, obra: Array[Vector2i]) -> int:
	var n := 0
	for i in 4:
		if canos[c]._forma[0][i] == 2 or (canos[c].ramos >> i & 1 and not c + LADOS[i] in obra):
			n += 1
	return n


# Um cano leva um produto só. Do que ele toca, vale o que já vai de uma SAÍDA a uma ENTRADA; senão, o que sai; senão, o que entra.
static func _leva(toca: Dictionary) -> Array:
	var completos: Array = toca.sai.keys().filter(func(t: String) -> bool: return toca.entra.has(t))
	return completos if completos else toca.sai.keys() if toca.sai else toca.entra.keys()


static func _completos(toca: Dictionary) -> int:
	return toca.sai.keys().filter(func(t: String) -> bool: return toca.entra.has(t)).size()


const LEITES := {"ordenha": "leite da ordenha", "leite cru": "leite do posto", "leite": "leite do receptor", "whey": "whey"}


## Por que este trecho de cano não pode ser feito, ou nada. juntas: onde ele se liga a canos que já existem.
## inicio: o nó de onde o trecho sai. no_bocal: o jogador mirou na máquina, então o último metro tem de servir no bocal dela.
func sem_sentido(cels: Array[Vector2i], inicio: Vector2i, juntas: Array, no_bocal := false) -> String:
	var meu := {"sai": {}, "entra": {}}
	var ja := 0
	if _rede_de.has(inicio):
		var r: Dictionary = _redes[_rede_de[inicio]].toca
		ja = _completos(r)
		meu.sai.merge(r.sai)
		meu.entra.merge(r.entra)
	for c in cels:
		if no_bocal and c == cels[-1]:
			var a := _leva(meu)
			var b := LADOS.map(func(d: Vector2i) -> String: return _encaixe(c + d, c).get("passa", "")).filter(func(t: String) -> bool: return t != "")
			if a and not b.any(func(t: String) -> bool: return t in a):
				return "Não dá para ligar: o cano leva %s, e o bocal é de %s" % [LEITES[a[0]], LEITES[b[0]]]
		for d in LADOS:
			var e := _encaixe(c + d, c)
			if e:
				meu["sai" if e.sai else "entra"][e.passa] = true
	for j in juntas:
		var r: Dictionary = _rede(j[1], j[0] - j[1]).toca
		var a := _leva(meu)
		var b := _leva(r)
		if a and b and not a.any(func(t: String) -> bool: return t in b):
			return "Não dá para ligar: um cano leva %s e o outro leva %s" % [LEITES[a[0]], LEITES[b[0]]]
		ja = maxi(ja, _completos(r))
		meu.sai.merge(r.sai)
		meu.entra.merge(r.entra)
	if _completos(meu) > maxi(1, ja):
		var t := _leva(meu)
		return "Esse cano misturaria %s com %s: faça um para cada" % [LEITES[t[0]], LEITES[t[1]]]
	return ""


const LADOS: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]


func _desenhar_tubo(p: Peca) -> void:
	var viz: Array[int] = []
	for i in 4:
		var r := _rede(p.celula, LADOS[i])
		var c := p.celula + LADOS[i]
		var e := _encaixe(c, p.celula)
		viz.append((3 if _enterra(c) else 1) if p.ramos >> i & 1 else 2 if e and r["sai" if e.sai else "entra"].has(e.passa) else 0)
	if p.tipo == "cruzamento":
		p.desenhar_cruzamento(viz, [_rede(p.celula, LADOS[0]).util, _rede(p.celula, LADOS[2]).util] as Array[bool])
	else:
		p.desenhar_tubo(viz, _enterra(p.celula), chao.has(p.celula), _rede(p.celula, LADOS[0]).util)


## Onde passam caminhão e vacas, o tubo vai por baixo da terra.
func _enterra(c: Vector2i) -> bool:
	return VIA.has_point(c) or (chao.has(c) and chao[c].tipo == "cercado")


const QUEM_SAI := {"ordenha": "da plataforma de ordenha", "leite cru": "do posto", "leite": "do receptor", "whey": "da máquina"}
const QUEM_ENTRA := {"ordenha": "o posto", "leite cru": "o receptor", "leite": "a máquina", "whey": "a embaladora"}


## O que o encanamento deste tubo está ligando, para a dica na tela.
func o_que_liga(tubo: Peca) -> String:
	if tubo.tipo == "tubo":
		return _liga(_rede(tubo.celula, LADOS[0]))
	var cima := 0 if tubo.giro % 2 == 1 else 2
	return "por cima, %s   •   por baixo, %s" % [_liga(_rede(tubo.celula, LADOS[cima])), _liga(_rede(tubo.celula, LADOS[2 - cima]))]


func _liga(r: Dictionary) -> String:
	var l: Array[String] = []
	var solto: Array[String] = []
	for passa: String in QUEM_SAI:
		if r.sai.has(passa) and r.entra.has(passa):
			var t := "%s %s para %s" % ["whey" if passa == "whey" else "leite", QUEM_SAI[passa], QUEM_ENTRA[passa]]
			if passa in ["ordenha", "leite cru"]:      # nos dois, quem mede é o posto
				var vazao := 0.0
				for q: Peca in (r.entra if passa == "ordenha" else r.sai)[passa]:
					vazao += q._vazao
				t += " (%s)" % ("%s L por segundo" % Peca._numero(vazao) if vazao >= 0.05 else "parado agora")
			l.append(t)
		elif r.sai.has(passa):
			solto.append("falta chegar à ENTRADA d" + QUEM_ENTRA[passa])
		elif r.entra.has(passa):
			solto.append("falta vir da SAÍDA " + QUEM_SAI[passa])
	if l:
		return "leva " + " e ".join(l)
	return "não liga nada: " + (" e ".join(solto) if solto else "leve de uma SAÍDA até uma ENTRADA")


# ------------------------------------------------------------------ produtos

func criar_produto(pos: Vector3) -> Produto:
	var o := Produto.criar()
	o.position = pos
	produtos.append(o)
	add_child(o)
	return o


## Sai na esteira, se houver uma na saída; senão, empilha no chão. Falso = sem espaço.
## Com objetos demais no chão, as embaladoras param.
func soltar_produto(p: Peca) -> bool:
	if no_chao >= Dados.LIMITE_SOLTOS or produtos.size() >= Dados.LIMITE_TOTAL:
		if Partida.tempo - _avisou_limite >= 15.0:
			_avisou_limite = Partida.tempo
			Partida.aviso.emit("%d objetos no chão: recolha para as embaladoras voltarem" % Dados.LIMITE_SOLTOS if no_chao >= Dados.LIMITE_SOLTOS else "%d potes nas esteiras: as embaladoras esperam. Encurte as esteiras ou ponha outro caminhão" % Dados.LIMITE_TOTAL)
		return false
	if Partida.pondo_em_dia:      # sem ninguém olhando, o pote vai direto para onde a esteira o levaria
		return ausente.soltar(p)
	return por_na_saida(p)


func por_na_saida(p: Peca) -> bool:
	var s := p.saida()
	var cel := Vector2i(floori(s.x), floori(s.z))
	var q: Peca = chao.get(cel)
	var alt := 0.42
	var pos := Vector3.INF
	var vel := Vector3.ZERO
	if q and q.tipo in Dados.ESTEIRAS:
		vel = q.constant_linear_velocity      # já sai na velocidade da esteira
		var a := Vector3(s.x, 0.62 + alt / 2.0, s.z)
		if _livre(a, Dados.VAO_POTE):
			pos = a
	else:
		pos = _vaga_na_pilha(p, alt)
		no_chao += int(pos != Vector3.INF)
	if pos == Vector3.INF:
		return false
	var o := criar_produto(pos)
	o.rotation.y = p.rotation.y
	o.linear_velocity = vel
	Partida.registrar_pote()
	return true


func _vaga_na_pilha(p: Peca, alt: float) -> Vector3:
	var fundo: float = -Dados.PECAS[p.tipo].tam.y / 2.0
	var passo := 0.42
	for k in 5:
		for j in 5:
			for i in 4:
				var g := p.to_global(Vector3((i - 1.5) * passo, 0.01 + alt * (k + 0.5), fundo - 0.45 - j * passo))
				var c := Vector2i(floori(g.x), floori(g.z))
				if chao.has(c) or canos.has(c) or VIA.has_point(c):
					continue
				if _livre(g, 0.3):
					return g
	return Vector3.INF


func _livre(pos: Vector3, raio: float) -> bool:
	for o in produtos:
		if o.global_position.distance_squared_to(pos) < raio * raio:
			return false
	return true


# ------------------------------------------------------------------ avisos e leitura

## Um aviso só por vez para todas as plataformas, para não encher a tela.
func _avisar_racao(dt: float) -> void:
	_racao_espera -= dt
	if _racao_espera > 0.0:
		return
	_racao_espera = 1.0
	var vazias := 0
	var quase := 0
	var nova := false
	for p in pecas:
		if p.tipo != "cercado":
			continue
		var nivel := 0 if p.vacas.is_empty() or p.falta != "" or tem_alimentador(p) or p.racao > Dados.COCHO_AVISO_S else 2 if p.racao <= 0.0 else 1
		nova = nova or nivel > _racao_vista.get(p, 0)
		_racao_vista[p] = nivel
		vazias += int(nivel == 2)
		quase += int(nivel == 1)
	if nova:
		var n := vazias if vazias > 0 else quase
		Partida.aviso.emit("%s em %d %s de ordenha: aperte [E] nela%s" % ["A ração acabou" if vazias > 0 else "A ração está acabando", n, "plataforma" if n == 1 else "plataformas", "" if n == 1 else "s"])
		_racao_espera = 10.0      # junta as outras que acabarem logo depois


func quantas(tipo: String) -> int:
	return pecas.reduce(func(n: int, p: Peca) -> int: return n + int(p.tipo == tipo and p.falta == ""), 0)


## Etapa que mais limita a produção agora.
func gargalo() -> String:
	var leite := 0.0
	for v in vacas:
		if v.produzindo():
			leite += Dados.RACAS[v.raca].lps * Partida.leite() * 60.0 / Partida.litros_pote()
	if leite <= 0.0:
		if vacas.any(func(v: Vaca) -> bool: return v.cercado and v.cercado.falta != ""):
			return "encaixe"
		if vacas.any(func(v: Vaca) -> bool: return v.cercado and v.cercado.racao <= 0.0):
			return "ração"
		return "vacas"
	if no_chao >= Dados.LIMITE_SOLTOS:
		return "chão cheio"
	if produtos.size() >= Dados.LIMITE_TOTAL * 0.98:      # um pote sai e outro entra: perto do limite já é o limite
		return "esteiras cheias"
	if quantas("posto") == 0:
		return "coleta"
	var caps := {"leite": leite, "coleta": quantas("posto") * Partida.ppm("posto"), "máquinas": quantas("maquina") * Partida.ppm("maquina"), "embaladoras": quantas("embaladora") * Partida.ppm("embaladora")}
	if not docas.is_empty():      # por viagem: o tempo de encher pelas esteiras que chegam a cada caminhão, mais a volta
		var chega := {}
		for e: Peca in docas:
			chega[docas[e]] = chega.get(docas[e], 0.0) + Dados.PECAS[e.tipo].ppm
		var leva := 0.0
		for c: Caminhao in chega:
			leva += Dados.POTES_CAMINHAO * 60.0 / (Dados.VOLTA_CAMINHAO + Dados.POTES_CAMINHAO * 60.0 / chega[c])
		caps["caminhões"] = leva
	var menor := "leite"
	for k: String in caps:
		if caps[k] < caps[menor]:
			menor = k
	return menor
