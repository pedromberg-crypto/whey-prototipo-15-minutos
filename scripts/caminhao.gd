class_name Caminhao
extends AnimatableBody3D
## Empilha os potes que chegam pela esteira ou pela mão, sai para vender com 100 e volta em 30 segundos.
## O primeiro fica na rua; os extras, cada um na sua vaga encostada nela.

const VAGA := Vector3(1, 0, -9)
const FORA := Vector3(120, 0, -9)
const VIAGEM := 5.0          # segundos visíveis na ida e na volta

var potes := 0
var fora := false
var relogio := 0.0
var mundo: Node3D
var vaga: Peca = null       # só nos extras
var _rota: Curve3D = null    # só nos extras: da vaga até a rua e dela para fora

var _bau: Area3D
var _carga: Node3D
var _placa: Label3D


func _init() -> void:
	position = VAGA
	sync_to_physics = false
	collision_layer = 1
	collision_mask = 0
	Fazenda3D.por(self, "pecas/caminhao_1")
	Malhas.colisao(self, Vector3(5.6, 0.85, 2.6), Vector3(-1.1, 0.42, 0))
	Malhas.colisao(self, Vector3(2.0, 2.45, 2.6), Vector3(2.75, 1.22, 0))
	_bau = Area3D.new()
	_bau.collision_layer = 0
	_bau.collision_mask = 4
	Malhas.colisao(_bau, Vector3(6.2, 2.2, 3.6), Vector3(-1.2, 1.7, 0))
	add_child(_bau)
	_carga = Node3D.new()
	add_child(_carga)
	_placa = Malhas.texto(self, "", Vector3(-1.1, 2.9, 0), 72)
	_placa.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_placa.outline_size = 18
	_placa.outline_modulate = Color("142b38")


## Estaciona o caminhão extra na vaga, de frente para a rua.
func estacionar(p: Peca) -> void:
	vaga = p
	var f := p.frente()
	position = p.position
	rotation = Vector3(0, atan2(-f.z, f.x), 0)
	_rota = Curve3D.new()
	_rota.add_point(p.position, Vector3.ZERO, f * 6.0)
	_rota.add_point(Vector3(p.position.x + 7.0, 0, VAGA.z), Vector3(-5, 0, 0), Vector3(5, 0, 0))
	_rota.add_point(FORA)


func _ready() -> void:
	Som.fonte(self, "motor", rodando)


## Na estrada, indo ou voltando. No meio da viagem ele está longe e quieto.
func rodando() -> bool:
	return fora and (relogio < VIAGEM or relogio > Dados.VOLTA_CAMINHAO - VIAGEM)


## Lugar no caminho: 0 é a vaga, 1 é fora da fazenda. Na volta, o caminhão vem de ré.
func _andar(k: float) -> void:
	if not _rota:
		position = VAGA.lerp(FORA, k)
		return
	var d := k * _rota.get_baked_length()
	position = _rota.sample_baked(d)
	var rumo := _rota.sample_baked(d + 0.3) - _rota.sample_baked(maxf(0.0, d - 0.3))
	if rumo.length() > 0.01:
		rotation.y = atan2(-rumo.z, rumo.x)


func cheio() -> bool:
	return potes >= Dados.POTES_CAMINHAO


func descricao() -> String:
	if potes == 0:
		return "Caminhão vazio: traga os potes pela esteira ou à mão"
	return "Caminhão com %d de %d potes: [E] despachar (frete %s)" % [potes, Dados.POTES_CAMINHAO, Dados.dinheiro(Dados.FRETE)]


func passo(dt: float) -> void:
	if fora:
		relogio += dt
		var volta := Dados.VOLTA_CAMINHAO - VIAGEM
		if relogio < VIAGEM:
			_andar(ease(relogio / VIAGEM, 1.8))
		elif relogio < volta:
			_andar(1.0)
		elif relogio < Dados.VOLTA_CAMINHAO:
			_andar(1.0 - ease((relogio - volta) / VIAGEM, 0.55))
		else:
			if vaga:
				estacionar(vaga)
			else:
				position = VAGA
			fora = false
			collision_layer = 1
	else:
		for c in _bau.get_overlapping_bodies():
			if c is Produto and aceita(c):
				_carregar(c)
				if cheio():
					despachar()
					break
	_placa.text = "volta em %d s" % ceili(Dados.VOLTA_CAMINHAO - relogio) if fora else ("%d de %d potes" % [potes, Dados.POTES_CAMINHAO] if potes > 0 else "")


func aceita(p: Produto) -> bool:
	return not fora and not p.segurado and not p.is_queued_for_deletion() and potes < Dados.POTES_CAMINHAO


func _carregar(p: Produto) -> void:
	_empilhar()
	mundo.produtos.erase(p)
	p.queue_free()


## Duas camadas de 50: 10 no comprimento, 5 na largura.
func _empilhar() -> void:
	var lugar := Vector3(-3.6 + (potes % 10) * 0.52, 1.06 + (potes / 50) * 0.42, -0.9 + (potes / 10 % 5) * 0.45)
	Fazenda3D.por(_carga, "mao/pote", lugar)
	potes += 1


## Refaz a carga de uma partida salva.
func recarregar(n: int) -> void:
	for i in n:
		_empilhar()


## Depois de contas feitas sem desenhar (a fazenda que andou sem ninguém olhando): a carga e o lugar voltam a mostrar o que ele tem.
func refazer() -> void:
	var n := potes
	for c in _carga.get_children():
		c.queue_free()
	potes = 0
	recarregar(n)
	collision_layer = 0 if fora else 1
	if not fora:
		if vaga:
			estacionar(vaga)
		else:
			position = VAGA


## Na visita: a carga e a viagem que o dono tem agora. Diferença pequena é só o caminho da notícia, e fica como está.
func acertar(n: int, viajando: bool, t: float) -> void:
	if viajando == fora and (absf(relogio - t) < 3.0 if fora else potes == n):
		return
	if viajando or potes > n:
		for c in _carga.get_children():
			c.queue_free()
		potes = 0
	if not viajando:
		recarregar(n - potes)
		if vaga:
			estacionar(vaga)
		else:
			position = VAGA
	fora = viajando
	relogio = t
	collision_layer = 0 if fora else 1


## Uma esteira que termina neste ponto entrega aqui? Vale para o lugar dele parado, mesmo na estrada.
func alcanca(ponto: Vector3) -> bool:
	var casa := Transform3D(Basis.IDENTITY, VAGA)
	if vaga:
		var f := vaga.frente()
		casa = Transform3D(Basis(Vector3.UP, atan2(-f.z, f.x)), vaga.position)
	var d := casa.affine_inverse() * ponto
	return absf(d.x + 1.2) < 3.1 and absf(d.z) < 1.8


## O que entra no saldo se ele sair agora.
func rende() -> float:
	return potes * Dados.PRECO_POTE - Dados.FRETE if potes > 0 else 0.0


func despachar() -> bool:
	if fora or potes == 0:
		return false
	Partida.vender(potes)
	potes = 0
	for c in _carga.get_children():
		c.queue_free()
	fora = true
	relogio = 0.0
	collision_layer = 0      # não empurra ninguém no caminho
	if not Partida.pondo_em_dia:
		Som.aqui("partida", global_position)
		Som.aqui("moeda", global_position)
	return true
