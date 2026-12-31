class_name Peca
extends StaticBody3D
## Uma peça da fábrica: cercado, posto, receptor, máquina, embaladora, esteira, tubo, alimentador ou vaga de caminhão.
## A frente da peça aponta para -Z quando giro = 0; é por ela que os produtos saem.

enum Luz { ESPERA, TRABALHA, SOLTA }

const COR_LUZ := [Color("e0a52e"), Color("2e9e63"), Color("8b959a")]
const SIMBOLO := ["II", "OK", "SEM ENCAIXE"]       # símbolo junto da cor, para daltônicos
# Ligados pelo cano, mas as máquinas dele já atendem outros dois:
const SEM_MAQUINA := "mais uma máquina ao cano de leite: cada uma puxa de até 2 receptores"
const SEM_WHEY := "mais uma máquina ao cano de whey: cada uma alimenta até 2 embaladoras"
const ALTURA := {"cercado": 1.2, "posto": 2.0, "receptor": 2.4, "maquina": 2.4, "embaladora": 2.0, "esteira": 0.6, "rapida": 0.6, "tubo": 0.5, "cruzamento": 0.8, "alimentador": 2.1, "vaga": 2.5}
const ALTURA_TUBO := 0.35      # o centro do tubo: passa por baixo da esteira e dá para pular por cima
const RAIO_TUBO := 0.11
const ALTURA_CIMA := 0.68      # no cruzamento, o cano que passa por cima
const DIRECOES: Array[Vector3] = [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD]

var tipo := ""
var celula := Vector2i.ZERO
var giro := 0
var mundo: Node3D

var estoque := 0.0          # receptor: litros; demais: potes
var ciclo := 0.0
var racao := Dados.COCHO_S  # só cercado
var vacas: Array[Vaca] = [] # só cercado
var fontes: Array[Peca] = []   # de onde esta peça puxa
var destinos: Array[Peca] = [] # receptores do posto, cercados do alimentador ou embaladoras da máquina
var falta := ""                # o que falta encaixar. Com algo aqui, a máquina não opera
var caminhao: Caminhao = null  # só vaga
var luz := Luz.ESPERA

var _ativo := 0.0
var _lampada: MeshInstance3D
var _simbolo: Label3D
var _trava: Node3D      # só esteira que termina num caminhão: a barra vermelha enquanto ele não volta
var _cano: Node3D       # só tubo: o desenho, refeito quando a vizinhança muda
var _forma := []
var ramos := -1         # só tubo e cruzamento: com quais vizinhos ele se liga, um bit por lado (+x, −x, +z, −z). −1 = ainda não disse
var lote := 0.0          # só máquina: leite que ela já puxou e ainda está virando whey
var _litros := 0.0       # leite que passou por aqui neste passo
var _vazao := 0.0        # a média disso, em litros por segundo, para a dica na tela
var _racao_malha: MeshInstance3D
var nivel := 1           # aparência: 1 a 5 (esteiras: 1 a 3). Só o desenho muda; a capacidade fica com a regra do jogo
var _modelo: Node3D
var _niveis: Array[MeshInstance3D] = []      # só receptor: as quatro réguas de leite
var _volante: Node3D


static func criar(t: String) -> Peca:
	var p := Peca.new()
	p.tipo = t
	p._montar()
	return p


## Largura x profundidade no terreno, já considerando o giro.
static func tamanho(t: String, g: int) -> Vector2i:
	var s: Vector2i = Dados.PECAS[t].tam
	return Vector2i(s.y, s.x) if g % 2 == 1 else s


func area() -> Rect2i:
	return Rect2i(celula, tamanho(tipo, giro))


func frente() -> Vector3:
	return Vector3(0, 0, -1).rotated(Vector3.UP, -giro * PI / 2.0)


func posicionar(cel: Vector2i, g: int) -> void:
	celula = cel
	giro = g % 4
	var s := tamanho(tipo, giro)
	position = Vector3(cel.x + s.x / 2.0, 0, cel.y + s.y / 2.0)
	rotation = Vector3(0, -giro * PI / 2.0, 0)
	if tipo in Dados.ESTEIRAS:
		constant_linear_velocity = frente() * Dados.ESTEIRAS[tipo]


## Ponto onde o produto sai, no centro de uma célula, para cair certo na esteira.
func saida() -> Vector3:
	var s: Vector2i = Dados.PECAS[tipo].tam
	return to_global(Vector3(coluna(tipo), 0, -s.y / 2.0 - 0.5))


func nome() -> String:
	return Dados.PECAS[tipo].nome


func descricao() -> String:
	if falta != "":
		return "%s sem operar: %s" % [nome(), falta]
	match tipo:
		"cercado":
			return "%s: %s, %s" % [nome(), "vazia" if vacas.is_empty() else _o_que_dao(), "ração automática" if mundo.tem_alimentador(self) else "SEM RAÇÃO" if racao <= 0.0 else "ração para %d min" % ceili(racao / 60.0)]
		"alimentador":
			return "%s: cuida de %d de %d vacas" % [nome(), n_vacas(), Dados.VACAS_ALIMENTADOR]
		"receptor":
			return "%s: %d L de leite   •   %s   •   cada pote usa %d L" % [nome(), floori(estoque + 0.001), "sem leite chegando" if _vazao < 0.05 else "+%s L por segundo" % _numero(_vazao), roundi(Partida.litros_pote())]
		"posto":
			var perto: Array = vacas_ligadas()
			if perto.is_empty():
				return nome() + ": nenhuma vaca nas plataformas ligadas"
			if destinos.all(func(r: Peca) -> bool: return r.falta != ""):
				return nome() + (": o receptor precisa de mais uma máquina de whey" if destinos.any(func(r: Peca) -> bool: return r.falta.ends_with(SEM_MAQUINA)) else ": esperando o receptor, que está sem encaixe")
			if _vazao < 0.05:
				return nome() + (": o receptor está cheio" if destinos.all(func(r: Peca) -> bool: return r.estoque >= Dados.RECEPTOR_L - 0.1) else ": esperando leite")
			return "%s: tirando %s L por segundo de %d %s" % [nome(), _numero(_vazao), perto.size(), "vaca" if perto.size() == 1 else "vacas"]
		"maquina":
			return nome() + (": fazendo whey" if lote > 0.0 else ": esperando %d L no receptor" % roundi(Partida.litros_pote()))
		"embaladora":
			return nome() + (": embalando 1 pote" if ciclo > 0.0 else ": esperando whey da máquina" if estoque < 0.01 else ": próximo pote %d%%" % int(minf(estoque, 1.0) * 100.0))
		"tubo", "cruzamento":
			var nao: String = mundo.por_que_nao(celula)
			return nome() + ": " + (nao if nao != "" else mundo.o_que_liga(self))
	return nome()


## As vacas desta plataforma e quanto elas dão, somadas.
func _o_que_dao() -> String:
	var quem := vacas[0].nome() if vacas.size() == 1 else "%d vacas %s" % [vacas.size(), vacas[0].nome()]
	var soma := vacas.reduce(func(s: float, v: Vaca) -> float: return s + v.ritmo(), 0.0) as float
	if soma < 0.05:
		return quem + (" com o úbere cheio" if vacas[0].produzindo() else " sem dar leite")
	return "%s dando %s L por segundo" % [quem, _numero(soma)]


static func _numero(v: float) -> String:
	return ("%.1f" % v).trim_suffix(".0").replace(".", ",")


## Vacas nas plataformas ligadas a este posto.
func vacas_ligadas() -> Array[Vaca]:
	var l: Array[Vaca] = []
	for c in fontes:
		l.append_array(c.vacas)
	return l


## Vacas nas plataformas que o alimentador abastece.
func n_vacas() -> int:
	return destinos.reduce(func(n: int, c: Peca) -> int: return n + c.vacas.size(), 0)


func vagas_para(raca: String) -> int:
	if tipo != "cercado":
		return 0
	if vacas.is_empty():
		return 1
	if vacas[0].raca != raca:
		return 0
	return Dados.RACAS[raca].por_cercado - vacas.size()


# ------------------------------------------------------------------ produção

func passo(dt: float) -> void:
	trabalhar(dt)
	if tipo == "receptor":
		for v in _niveis:
			v.scale.y = maxf(0.02, estoque / Dados.RECEPTOR_L)
	elif tipo == "cercado":
		_racao_malha.scale.y = maxf(0.03, racao / Dados.COCHO_S)
	if _volante and _ativo > 0.0:
		_volante.rotate_x(dt * 2.5)
	if _lampada:
		_mudar_luz(Luz.SOLTA if falta != "" else (Luz.TRABALHA if _ativo > 0.0 else Luz.ESPERA))


## Só as contas, sem o desenho: serve também para a fazenda que anda sem ninguém olhando. A embaladora de lá é outra: veja Ausente.
func trabalhar(dt: float, embala := true) -> void:
	var fez := false
	if falta == "":
		match tipo:
			"cercado":
				if not vacas.is_empty():
					racao = maxf(0.0, racao - dt)
				fez = vacas.any(func(v: Vaca) -> bool: return v.produzindo() and v.leite < Dados.UBERE_L)
			"alimentador":
				for c in destinos:
					c.racao = Dados.COCHO_S
					fez = true
			"posto": fez = _passo_posto(dt)
			"maquina": fez = _passo_maquina(dt)
			"embaladora":
				if embala:
					fez = _passo_embaladora(dt)
	_ativo = 1.0 if fez else maxf(0.0, _ativo - dt)
	_vazao = lerpf(_vazao, _litros / dt, minf(1.0, dt * 2.0))
	_litros = 0.0
	if tipo == "receptor":
		_ativo = 1.0 if estoque > 0.0 else 0.0


func _litros_por_s() -> float:
	return Partida.ppm(tipo) * Partida.litros_pote() / 60.0


## Postos ligados às mesmas vacas dividem o leite por igual. O que um não consegue tirar fica para os outros.
func _passo_posto(dt: float) -> bool:
	var resta := _litros_por_s() * dt
	var fez := false
	for v in vacas_ligadas():
		var cota := v.leite / maxi(1, v.postos)
		v.postos -= 1
		for r in destinos:
			if r.falta != "":
				continue
			var l := v.tirar(minf(minf(resta, cota), Dados.RECEPTOR_L - r.estoque))
			if l > 0.0:
				r.estoque += l
				r._litros += l
				_litros += l
				resta -= l
				cota -= l
				Partida.gastar(l / 50.0 * Partida.salario(), "Ordenha")
				fez = true
	return fez


func _passo_maquina(dt: float) -> bool:
	if estoque >= 3.0:
		return false
	var resta := _litros_por_s() * dt
	var fez := false
	while resta > 0.0:
		if lote <= 0.0:
			lote = _puxar_lote()
			if lote <= 0.0:
				break
		var l := minf(resta, lote)
		lote -= l
		resta -= l
		estoque += l / Partida.litros_pote()
		fez = true
	# juntando leite para o próximo lote também é trabalho: a luz segue verde
	return fez or fontes.any(func(r: Peca) -> bool: return r._vazao > 0.05)


## O leite de 1 pote, de uma vez. Assim o receptor enche e esvazia à vista do jogador.
func _puxar_lote() -> float:
	var l := Partida.litros_pote()
	var cheio: Peca = null      # dos receptores dela, o que tem mais leite
	for r in fontes:
		if r.falta == "" and r.estoque >= l - 0.001 and (cheio == null or r.estoque > cheio.estoque):
			cheio = r
	if cheio == null:
		return 0.0
	cheio.estoque = maxf(0.0, cheio.estoque - l)
	return l


func _passo_embaladora(dt: float) -> bool:
	for m in fontes:
		if m.estoque > 0.0:
			m._repartir_whey()
	if ciclo <= 0.0 and estoque >= 0.9999:
		estoque -= 1.0
		ciclo = 60.0 / Partida.ppm(tipo)
	if ciclo <= 0.0:
		return false
	ciclo -= dt
	if ciclo <= 0.0 and not mundo.soltar_produto(self):
		ciclo = 0.0001      # sem espaço: tenta de novo no próximo passo
		return false
	return true


## O whey da máquina vai em partes iguais para as embaladoras dela. A que está cheia não tira a parte da outra.
func _repartir_whey() -> void:
	var abertas := destinos.filter(func(e: Peca) -> bool: return e.falta == "" and e.estoque < 3.0)
	for e in abertas:
		e.estoque += estoque / abertas.size()
	if abertas:
		estoque = 0.0


## A barra na ponta da esteira que termina num caminhão. Quem segura os potes é o mundo.
func travar_ponta(fechar: bool) -> void:
	if not _trava:
		if not fechar:
			return
		_trava = Node3D.new()
		Malhas.caixa(_trava, Vector3(0.96, 0.07, 0.05), Vector3(0, 0.85, -0.47), Color("d0392e"))
		for x in [-0.47, 0.47]:
			Malhas.caixa(_trava, Vector3(0.05, 0.3, 0.05), Vector3(x, 0.74, -0.47), Color("26343b"))
		add_child(_trava)
	_trava.visible = fechar


# ------------------------------------------------------------------ aparência

func _mudar_luz(nova: Luz) -> void:
	var texto: String = "FALTA MÁQUINA" if nova == Luz.SOLTA and falta in ["ligue " + SEM_MAQUINA, "ligue " + SEM_WHEY] else SIMBOLO[nova]
	if nova == luz and _simbolo.text == texto:
		return
	luz = nova
	_lampada.material_override = Malhas.material(COR_LUZ[luz], 1.2)
	_simbolo.text = texto


## Esteira, tubo e vaga não fazem nada a cada passo.
func tem_passo() -> bool:
	return not (tipo in Dados.POR_METRO or tipo in Dados.CANOS or tipo == "vaga")


## A vaga e o tubo enterrado ou sob a esteira só servem para mirar: ninguém bate neles.
func camada() -> int:
	return 8 if tipo == "vaga" or (tipo == "tubo" and _forma and (_forma[1] or _forma[2])) else 1


func _montar() -> void:
	collision_layer = camada()
	collision_mask = 0
	var t: Vector2i = Dados.PECAS[tipo].tam
	var a: float = ALTURA[tipo]
	if tipo in Dados.ENCAIXES:
		_montar_encaixes()
	if not tipo in Dados.CANOS:
		_montar_modelo()
	match tipo:
		"cercado":
			_colisao_cercado()
			return
		"tubo", "cruzamento":
			return      # quem desenha é desenhar_tubo() ou desenhar_cruzamento(), que precisam conhecer os vizinhos
		"vaga":
			Malhas.colisao(self, Vector3(3, 0.04, 8), Vector3(0, 0.02, 0))
			return
		"esteira", "rapida":
			# bordas chanfradas: sem isto, o pote bate na quina da esteira seguinte e emperra
			var forma := ConvexPolygonShape3D.new()
			var pts := PackedVector3Array()
			for x in [-1, 1]:
				for z in [-1, 1]:
					pts.append(Vector3(x * 0.5, 0, z * 0.5))
					pts.append(Vector3(x * 0.5, a - 0.05, z * 0.5))
					pts.append(Vector3(x * 0.35, a, z * 0.35))
			forma.points = pts
			var col := CollisionShape3D.new()
			col.shape = forma
			add_child(col)
			physics_material_override = PhysicsMaterial.new()
			physics_material_override.friction = 1.0
			# só a lona puxa: sem esta lateral parada, o pote caído ao lado era levado rente ao chão, por baixo da esteira
			var lateral := StaticBody3D.new()
			lateral.collision_mask = 0
			lateral.collision_layer = Produto.LATERAL
			Malhas.colisao(lateral, Vector3(1.03, a + 0.9, 1.03), Vector3(0, (a - 1.1) / 2.0, 0))      # desce 1 m no chão: quem fica preso sai de lado, e não para baixo
			add_child(lateral)
			visibility_changed.connect(func() -> void: lateral.collision_layer = Produto.LATERAL if visible else 0)      # na mão do jogador, não bate em nada
			return
	Malhas.colisao(self, Vector3(t.x, a, t.y), Vector3(0, a / 2, 0))


## O desenho da peça, no nível dela, e as partes que se mexem.
func _montar_modelo() -> void:
	_modelo = Fazenda3D.por(self, "pecas/%s_%d" % [tipo, mini(nivel, 3) if tipo in Dados.ESTEIRAS else nivel])
	_niveis.clear()
	for i in range(1, 5):
		if _modelo.has_node("nivel_%d" % i):
			_niveis.append(_modelo.get_node("nivel_%d" % i))
	_racao_malha = _modelo.get_node_or_null("racao")
	_volante = _modelo.get_node_or_null("roda")
	_lampada = _modelo.get_node_or_null("lampada")
	if not _lampada:
		return
	_lampada.material_override = Malhas.material(COR_LUZ[luz], 1.2)
	if not _simbolo:
		_simbolo = Malhas.texto(self, "", Vector3.ZERO, 56, Color.WHITE)
		_simbolo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_simbolo.outline_size = 14
		_simbolo.outline_modulate = Color("142b38")
	_simbolo.position = _lampada.position + Vector3(0, 0.6, 0)


## Troca a aparência para outro nível, com a peça já no mapa.
## Os níveis 2 a 5 ainda não vão no jogo pronto: antes de usar, tire-os do exclude_filter em ferramentas/exportar/jogo.cfg.
func mudar_nivel(n: int) -> void:
	nivel = clampi(n, 1, 5)
	if _modelo:
		_modelo.free()
		_montar_modelo()


## O nome de cada bocal: ENTRADA atrás, no anel azul, e SAÍDA na frente, no anel amarelo. O bocal já vem no modelo.
func _montar_encaixes() -> void:
	var t: Vector2i = Dados.PECAS[tipo].tam
	var x := coluna(tipo)
	for lado: String in Dados.ENCAIXES[tipo]:
		var s := 1.0 if lado == "entra" else -1.0
		var face: float = {"posto": 0.76, "receptor": 0.95}.get(tipo, t.y / 2.0 - 0.01)
		var texto := Malhas.texto(self, "ENTRADA" if lado == "entra" else "SAÍDA", Vector3(x, 0.75 if tipo in ["posto", "cercado"] else 0.68, s * face), 20, Color("ffffff"), Vector3(0, 0.0 if s > 0.0 else 180.0, 0))
		texto.outline_size = 8
		texto.outline_modulate = Color("142b38")


## Onde fica o bocal na largura da peça. Com 2 m de largura, no metro da esquerda de quem olha para a frente dela;
## com 1 ou 3 m, no meio.
static func coluna(t: String) -> float:
	return -0.5 if Dados.PECAS[t].tam.x == 2 else 0.0


## Cada bocal, no mapa: a célula da máquina, a célula de fora, o que passa e se sai ou entra.
func encaixes() -> Array[Dictionary]:
	var l: Array[Dictionary] = []
	var t: Vector2i = Dados.PECAS[tipo].tam
	var f := Vector2(0, -1).rotated(giro * PI / 2.0)
	var p := Vector2(celula) + Vector2(tamanho(tipo, giro)) / 2.0 - f.orthogonal() * coluna(tipo)
	for lado: String in Dados.ENCAIXES.get(tipo, {}):
		var s := -1.0 if lado == "entra" else 1.0
		l.append({"dentro": Vector2i((p + f * s * (t.y / 2.0 - 0.5)).floor()), "fora": Vector2i((p + f * s * (t.y / 2.0 + 0.5)).floor()), "sai": lado == "sai", "passa": Dados.ENCAIXES[tipo][lado]})
	return l


## Dois canos que não se misturam. O que segue a frente da peça passa por cima do outro.
## vizinhos: como em desenhar_tubo. uteis: se cada cano, o do eixo x e o do eixo z, liga alguma coisa.
func desenhar_cruzamento(vizinhos: Array[int], uteis: Array[bool]) -> void:
	var forma := [vizinhos, false, false, giro, uteis]
	if forma == _forma:
		return
	if _forma.is_empty():
		Malhas.colisao(self, Vector3(1, ALTURA_TUBO + RAIO_TUBO, 0.3), Vector3(0, (ALTURA_TUBO + RAIO_TUBO) / 2.0, 0))
		Malhas.colisao(self, Vector3(0.3, ALTURA_TUBO + RAIO_TUBO, 1), Vector3(0, (ALTURA_TUBO + RAIO_TUBO) / 2.0, 0))
		Malhas.colisao(self, Vector3(0.7, ALTURA_CIMA + RAIO_TUBO, 0.3) if giro % 2 == 1 else Vector3(0.3, ALTURA_CIMA + RAIO_TUBO, 0.7), Vector3(0, (ALTURA_CIMA + RAIO_TUBO) / 2.0, 0))
	_forma = forma
	if _cano:
		_cano.free()
	_cano = Node3D.new()
	add_child(_cano)
	_cano.rotation.y = -rotation.y
	var navy := Color("142b38")
	var baixo := Vector3(0, ALTURA_TUBO, 0)
	var sobe := Vector3(0, ALTURA_CIMA - ALTURA_TUBO, 0)
	for i in 4:
		var d := DIRECOES[i]
		var deitado := Vector3(0, 0, 90) if i < 2 else Vector3(90, 0, 0)
		var cor := Color("4aa3cf") if uteis[i / 2] else Color("9aa5aa")
		var por_cima := (i < 2) == (giro % 2 == 1)
		var de := 0.27 if por_cima else 0.0
		Malhas.cilindro(_cano, RAIO_TUBO, 0.5 - de, d * (0.5 + de) / 2.0 + baixo, cor, deitado)
		if por_cima:
			Malhas.esfera(_cano, RAIO_TUBO, d * de + baixo, cor)
			Malhas.cilindro(_cano, RAIO_TUBO, sobe.y, d * de + baixo + sobe / 2.0, cor)
			Malhas.esfera(_cano, RAIO_TUBO, d * de + baixo + sobe, cor)
			Malhas.cilindro(_cano, RAIO_TUBO, de, d * de / 2.0 + baixo + sobe, cor, deitado)
			Malhas.cilindro(_cano, RAIO_TUBO + 0.025, 0.07, d * de + baixo + sobe / 2.0, navy)
		match vizinhos[i]:
			0:
				Malhas.cilindro(_cano, 0.16, 0.08, d * 0.46 + baixo, Color("f08a24"), deitado)
			2:
				Malhas.cilindro(_cano, 0.2, 0.07, d * 0.47 + baixo, navy, deitado)
			3:
				Malhas.esfera(_cano, RAIO_TUBO, d * 0.5 + baixo, cor)
				Malhas.cilindro(_cano, RAIO_TUBO, ALTURA_TUBO, d * 0.5 + baixo / 2.0, cor)
	Malhas.caixa(_cano, Vector3(0.4, 0.04, 0.4), Vector3(0, 0.02, 0), navy)
	Malhas.caixa(_cano, Vector3(0.1, ALTURA_TUBO, 0.1), baixo / 2.0, navy)
	Malhas.cilindro(_cano, RAIO_TUBO + 0.025, 0.1, baixo, navy, Vector3(90, 0, 0) if giro % 2 == 1 else Vector3(0, 0, 90))


## vizinhos: 4 lados (+x, −x, +z, −z), 0 = nada, 1 = tubo, 2 = peça ligada, 3 = tubo enterrado. Ponta laranja = solta.
## Enterrado: na rua e dentro do cercado, ele passa por baixo da terra. Sob a esteira, passa entre os pés dela.
func desenhar_tubo(vizinhos: Array[int], enterrado: bool, sob_esteira: bool, util: bool) -> void:
	var forma := [vizinhos, enterrado, sob_esteira, giro, util]
	if forma == _forma:
		return
	_forma = forma
	if _cano:
		_cano.free()
	for c in find_children("*", "CollisionShape3D", false, false):
		c.free()
	_cano = Node3D.new()
	add_child(_cano)
	_cano.rotation.y = -rotation.y
	var azul := Color("4aa3cf") if util else Color("9aa5aa")      # cinza: não liga nada
	var navy := Color("142b38")
	var eixo := Vector3(0, ALTURA_TUBO, 0)
	collision_layer = camada()
	if enterrado:      # só uma tampa no piso, para saber por onde ele passa
		Malhas.colisao(self, Vector3(0.9, 0.1, 0.9), Vector3(0, 0.05, 0))
		for i in 4:
			if vizinhos[i] > 0:
				Malhas.caixa(_cano, Vector3(0.5, 0.03, 0.3) if i < 2 else Vector3(0.3, 0.03, 0.5), DIRECOES[i] * 0.25 + Vector3(0, 0.04, 0), navy)
		return
	var lados: Array[int] = []
	for i in 4:
		if vizinhos[i] > 0:
			lados.append(i)
	var soltos: Array[int] = []
	if lados.is_empty():
		soltos.assign([2, 3] if giro % 2 == 0 else [0, 1])
	elif lados.size() == 1:
		soltos.append(lados[0] ^ 1)
	for i: int in lados + soltos:
		var d := DIRECOES[i]
		var deitado := Vector3(0, 0, 90) if i < 2 else Vector3(90, 0, 0)
		var l := 0.35 if vizinhos[i] == 3 else 0.5
		Malhas.cilindro(_cano, RAIO_TUBO, l, d * l / 2.0 + eixo, azul, deitado)
		match vizinhos[i]:
			0:
				Malhas.cilindro(_cano, 0.16, 0.08, d * 0.46 + eixo, Color("f08a24"), deitado)
			2:      # flange que encosta no bocal da máquina
				Malhas.cilindro(_cano, 0.2, 0.07, d * 0.47 + eixo, navy, deitado)
			3:      # curva e desce para a terra
				Malhas.esfera(_cano, RAIO_TUBO, d * l + eixo, azul)
				Malhas.cilindro(_cano, RAIO_TUBO, ALTURA_TUBO, d * l + eixo / 2.0, azul)
		var b := basis.inverse()
		var caixa := CollisionShape3D.new()
		var forma_caixa := BoxShape3D.new()
		forma_caixa.size = Vector3(0.5, ALTURA_TUBO + RAIO_TUBO, 0.3) if i < 2 else Vector3(0.3, ALTURA_TUBO + RAIO_TUBO, 0.5)
		caixa.shape = forma_caixa
		caixa.transform = Transform3D(b, b * (d * 0.25 + Vector3(0, forma_caixa.size.y / 2.0, 0)))
		add_child(caixa)
	Malhas.esfera(_cano, RAIO_TUBO, eixo, azul)
	if not sob_esteira:      # suporte a cada metro: base, coluna e braçadeira
		var ao_longo_x: bool = (lados + soltos)[0] < 2
		Malhas.caixa(_cano, Vector3(0.36, 0.04, 0.36), Vector3(0, 0.02, 0), navy)
		Malhas.caixa(_cano, Vector3(0.1, ALTURA_TUBO, 0.1), eixo / 2.0, navy)
		Malhas.cilindro(_cano, RAIO_TUBO + 0.025, 0.1, eixo, navy, Vector3(0, 0, 90) if ao_longo_x else Vector3(90, 0, 0))


## Grades e cocho da plataforma de ordenha: onde a vaca e o jogador batem.
func _colisao_cercado() -> void:
	for g in 4:
		for y in [0.5, 1.0]:
			Malhas.colisao(self, Vector3(3, 0.1, 0.1) if g % 2 == 0 else Vector3(0.1, 0.1, 3), Vector3(0, y, -1.42).rotated(Vector3.UP, g * PI / 2.0))
	Malhas.colisao(self, Vector3(1.5, 0.5, 0.5), Vector3(0, 0.25, -1.05))
