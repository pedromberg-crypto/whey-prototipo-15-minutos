class_name Etapa2
extends Node3D
## Segunda etapa: a fazenda trabalha sozinha. Pasto, galinheiro, mexedor, segunda vaca e caminhonete.
## Depois dela, o galinheiro 2 e a envasadora. O marco dela é a carga que vai da vaca até a cidade sem ninguém pôr a mão (linhas.gd).

# pasto: o leite da vaca no capim faz um pote mais caro
const CAPIM_DE := 12.0        # metros da venda ou da cozinha: até aqui o chão é batido
const CAPIM_ATE := 36.0       # daqui em diante o capim é o melhor
const CAPIM_BONUS := 0.4      # quanto o pote vale a mais no melhor capim
# ovos
const OVO := 1.6              # o pote com ovo vale tantas vezes o comum
const OVO_S := 5.0            # segundos para cada ovo
const OVO_2 := 2.0            # os mesmos dois números, no galinheiro 2
const OVO_S_2 := 2.5
const OVO_S_3 := 1.5
const OVO_S_4 := 0.95
const CABE_NINHO := 12
const CABE_CESTA := 6         # a melhoria dobra
# mexedor e segunda vaca
const MEXE_CPS := 6.0         # vale por tantos cliques em um segundo
const VACAS_2 := 2.0          # com duas vacas, tantas vezes o leite
# envasadora
const CABE_PALETE := 32       # potes: 8 caixas de 4
const CARREGA_S := 0.5        # segundos para cada pote ir do palete para a caminhonete
const LUGARES_ENVASE := [Vector3(-11.5, 0, -45.6), Vector3(-12.5, 0, -38.0), Vector3(-19, 0, -37.5)]
# caminhonete
const CABE_CAMINHAO := 24
const VEL := 14.0
const VEL_2 := 22.0           # com o motor novo
const FORA_S := 8.0           # segundos na cidade
const FORA_S_2 := 3.0         # com cliente fixo
const VAGA := Vector3(-14, 0, -42)
const RUA := Vector3(82, 0, -9)      # longe, onde ela some
const LADO := -34.0           # o x por onde ela passa do lado da fazenda
const RAIO := 8.0             # das duas curvas
const RAIO_RE := 4.6          # na volta passa da vaga, para e entra de ré
const IDA_E_VOLTA := 326.0    # metros que, divididos por VEL, dão o tempo de rodar
const CIDADE_S := 1.0         # o mínimo que ela some
const DEVAGAR := 0.68         # os caminhões andam a 68% da velocidade de antes. O tempo a mais na estrada sai do tempo de carregar, para a entrega por minuto não cair
const CARREGA_MIN := 2.0      # segundos: carregar nunca leva menos que isto
const ENTRE_EIXOS := 2.82
const RODA := 0.338
const PALETE_EM := Vector3(0, 0, -2.2)      # a partir da envasadora
const LUGARES_GALINHEIRO := [Vector3(-20.5, 0, -28.5), Vector3(-22, 0, -24), Vector3(28, 0, -36)]

var jogo: Prototipo
var ovos_ninho := 0
var ovos_cesta := 0
var ovos_panela := 0
var ovos_usados := 0
var carga: Array[float] = []  # o valor de cada pote na caminhonete
var caminhao := ""            # vazio: não tem. parada, indo, fora ou voltando
var entregas := 0
var _saidas := 0
var no_palete: Array[Dictionary] = []
var carga_auto := 0           # destes potes, quantos ninguém tocou
var _automatica := false      # esta viagem encheu sozinha
var _carrega := 0.0
var _alavanca := 0.0
var _envase: Node3D
var _palete: Node3D
var _choca := 0.0
var _viagem := 0.0            # parte da ida ou da volta que já passou, de 0 a 1
var _fora := 0.0
var _ida: Trajeto
var _volta: Trajeto
var _para := []               # para que carga e que motor os dois foram marcados
var _rodagem: Rodagem
var _galinheiro: Node3D
var _galinheiro_corpo: StaticBody3D
var _envase_corpos: Array[StaticBody3D] = []
var mudou := 0                # quantas vezes o galinheiro trocou de lugar
var _mexedor: Node3D
var _carro: Node3D
var _carro_corpo: StaticBody3D
var _na_cacamba: Array[Node3D] = []
var _ultimo := "whey"        # o produto do último pote que entrou na caminhonete
var _pasto: MultiMeshInstance3D


func _ready() -> void:
	var desce := RUA.z - VAGA.z - 2.0 * RAIO
	_ida = Trajeto.new().comecar(VAGA, PI / 2.0).reto(VAGA.x - LADO - RAIO).curva(90, RAIO).reto(desce).curva(90, RAIO).reto(RUA.x - LADO - RAIO)
	_volta = Trajeto.new().comecar(RUA, PI / 2.0).reto(RUA.x - LADO - RAIO).curva(-90, RAIO).reto(desce + RAIO + RAIO_RE)
	_volta.curva(90, RAIO_RE, -1).reto(VAGA.x - LADO - RAIO_RE, -1)


# ------------------------------------------------------------------ pasto

## Quanto o capim deste lugar melhora o pote, de 0 a CAPIM_BONUS. Só vale depois da ordenhadeira.
func capim_em(p: Vector3) -> float:
	if not jogo.tem.has("ordenhadeira"):
		return 0.0
	return _capim(p)


static func _capim(p: Vector3) -> float:
	var d := INF
	for q: Vector3 in [Prototipo.VENDA, Prototipo.FOGAO]:
		d = minf(d, Vector2(p.x - q.x, p.z - q.z).length())
	return clampf(inverse_lerp(CAPIM_DE, CAPIM_ATE, d), 0.0, 1.0) * CAPIM_BONUS


## Capim no chão, mais cheio onde vale mais: o jogador vê a regra antes de ler.
func _plantar() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 7
	var ts: Array[Transform3D] = []
	for i in 2600:
		var p := Vector3(r.randf_range(-48, 48), 0, r.randf_range(-46, 48))
		if p.distance_to(Praca.CENTRO) > Praca.RAIOS[0] + 1.0 and r.randf() * CAPIM_BONUS < _capim(p) * 0.8:
			ts.append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(1.9, 3.0)), p))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = Fazenda3D.malha("gramado/media")
	mm.instance_count = ts.size()
	for i in ts.size():
		mm.set_instance_transform(i, ts[i])
	_pasto = MultiMeshInstance3D.new()
	_pasto.multimesh = mm
	_pasto.material_override = jogo.paisagem.gramado.material("planta", {"some": 75.0})
	_pasto.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_pasto)


# ------------------------------------------------------------------ compras

func comprar(id: String) -> void:
	match id:
		"ordenhadeira": _plantar()
		"galinheiro": _montar_galinheiro()
		"mexedor":
			_mexedor = Fazenda3D.por(jogo.fogao(), "inicio/mexedor", Formas.PANELA)
			jogo.telas.anunciar("MEXEDOR", "Ponha o leite e vá embora. Clicar ainda acelera")
		"misturador2":
			_mexedor.scale = Vector3.ONE * 1.22
			jogo.telas.anunciar("MISTURADOR NÍVEL 2", "6 potes de uma vez. Na venda, já dá para carregar mais")
		"vaca2": _montar_vaca()
		"caminhonete": _montar_caminhao()
		"galinheiro2": _trocar_galinheiro(2, "O dobro de ovos, e o pote com ovo vale o dobro")
		"galinheiro3": _trocar_galinheiro(3, "Agora são 40 ovos por minuto")
		"galinheiro4": _trocar_galinheiro(4, "Agora são 63 ovos por minuto")
		"caminhonete2":
			create_tween().tween_property(_carro, "scale", Vector3(1.12, 1.15, 1.12), 0.4).set_trans(Tween.TRANS_BACK)
			_mostrar_palete()
			jogo.telas.anunciar("CAMINHONETE REFORÇADA", "48 potes por viagem, e enche duas vezes mais rápido")
		"caminhonete3":
			create_tween().tween_property(_carro, "scale", Vector3(1.2, 1.28, 1.2), 0.4).set_trans(Tween.TRANS_BACK)
			_mostrar_palete()
			jogo.telas.anunciar("CARROCERIA ALTA", "96 potes por viagem, e enche no dobro da velocidade")
		"motor": jogo.telas.anunciar("MOTOR NOVO", "A viagem fica bem mais curta")
		"cliente": jogo.telas.anunciar("CLIENTE FIXO", "Ela descarrega e volta na hora")
		"envasadora": _montar_envase()


func _montar_galinheiro() -> void:
	var onde: Vector3 = LUGARES_GALINHEIRO[-1]
	for p: Vector3 in LUGARES_GALINHEIRO:
		var para := Prototipo.FOGAO + Vector3(0, 0, 4) - p
		if jogo.vago(Transform3D(Basis(), p), Vector3(5.5, 1.4, 5.5)) and jogo.linhas.cerca_cabe(Transform3D(Basis(Vector3.UP, atan2(-para.x, -para.z)), p), ""):
			onde = p
			break
	_galinheiro = Fazenda3D.por(self, "inicio/galinheiro", onde)
	var d := Prototipo.FOGAO + Vector3(0, 0, 4) - onde
	_galinheiro.rotation.y = atan2(-d.x, -d.z)      # os ninhos olham para a cozinha
	_equipar_galinheiro()
	ovos_ninho = 3
	Galinha.soltar(_galinheiro, 4)
	jogo.telas.anunciar("GALINHEIRO", "Pegue os ovos e ponha na panela com o leite. A corda muda ele de lugar")


func _equipar_galinheiro() -> void:
	_galinheiro_corpo = Formas.parede(_galinheiro, Vector3(3.6, 2.6, 2.4), Vector3(0, 1.3, 0.1))


## O galinheiro mudou de lugar. A cerca e as galinhas são dele: vão junto.
func galinhas_em_casa(conta := true) -> void:
	mudou += int(conta)


func casa_das_galinhas() -> Node3D:
	return _galinheiro


func corpo_do_galinheiro() -> StaticBody3D:
	return _galinheiro_corpo


func corpos_do_envase() -> Array[StaticBody3D]:
	return _envase_corpos


## A envasadora e o palete andam juntos.
func por_envase(t: Transform3D) -> void:
	_envase.transform = t
	_palete.transform = t.translated_local(PALETE_EM)


## Onde a caminhonete está, quando dá para ver.
func carro_parado() -> Node3D:
	return _carro if _carro and caminhao != "fora" else null


## O chão ocupado, para a pracinha abrir espaço.
func no_chao() -> Array:
	return [Rect2(_galinheiro.position.x - 2.6, _galinheiro.position.z - 2.6, 5.2, 5.2)] if _galinheiro else []


## As construções desta etapa, no tamanho exato, para o gramado abrir a terra.
func construido() -> Array:
	var cs := []
	for q: Array in [[_galinheiro, Vector2(4.0, 3.5)], [_envase, Vector2(2.0, 2.0)], [_palete, Vector2(1.55, 1.55)]]:
		if q[0]:
			var n: Node3D = q[0]
			cs.append([Transform2D(-n.global_rotation.y, Vector2(n.global_position.x, n.global_position.z)), q[1]])
	if _galinheiro:
		cs.append(chao_do_cercado(_galinheiro))
	return cs


## A terra batida do cercado, para o gramado abrir ali.
static func chao_do_cercado(n: Node3D) -> Array:
	var m := Galinha.CERCADO.get_center()
	var p := n.to_global(Vector3(m.x, 0, m.y))
	return [Transform2D(-n.global_rotation.y, Vector2(p.x, p.z)), Galinha.CERCADO.size - Vector2.ONE * 0.5]


## O galinheiro 2 entra no lugar do primeiro. Os ovos que estavam no ninho continuam lá.
func _trocar_galinheiro(nivel: int, diz: String) -> void:
	var velho := _galinheiro
	_galinheiro = Fazenda3D.por(self, "fabrica/galinheiro_%d" % nivel, velho.position)
	_galinheiro.rotation = velho.rotation
	Galinha.mudar(velho, _galinheiro)
	velho.queue_free()
	_equipar_galinheiro()
	Galinha.soltar(_galinheiro, 2)
	jogo.telas.anunciar("GALINHEIRO %d" % nivel, diz)


## A envasadora recebe os potes da panela, e o palete abastece a caminhonete.
func _montar_envase() -> void:
	var onde: Vector3 = LUGARES_ENVASE[0]
	var gira := Basis(Vector3.UP, PI / 2.0)      # a entrada olha para a cozinha
	for p: Vector3 in LUGARES_ENVASE:
		if jogo.vago(Transform3D(gira, p + Vector3(-1.1, 0, 0)), Vector3(2.0, 1.4, 4.2)):
			onde = p
			break
	_envase = Fazenda3D.por(self, "fabrica/envasadora_1", onde)
	_envase.basis = gira
	_envase_corpos = [Formas.parede(_envase, Vector3(1.9, 2.6, 1.9), Vector3(0, 1.3, 0))]
	_palete = Fazenda3D.por(self, "fabrica/palete", onde + Vector3(-2.2, 0, 0))
	_envase_corpos.append(Formas.parede(_palete, Vector3(1.5, 1.1, 1.5), Vector3(0, 0.55, 0)))
	por_envase(_envase.transform)
	jogo.no_balcao = envasar(jogo.no_balcao)
	_mostrar_palete()
	jogo.telas.anunciar("ENVASADORA", "Os potes vão sozinhos para a caminhonete. Cuide do leite e dos ovos")


func envase() -> Node3D:
	return _envase


## Quantas vezes o tamanho da primeira. Vale para a carga, o palete e a pressa de encher.
func carroceria() -> int:
	return 4 if jogo.tem.has("caminhonete3") else 2 if jogo.tem.has("caminhonete2") else 1


func vel() -> float:
	return (VEL_2 if jogo.tem.has("motor") else VEL) * DEVAGAR


func fora_s() -> float:
	return FORA_S_2 if jogo.tem.has("cliente") else FORA_S


## Os potes que cabem agora: em cada viagem e no palete. A melhoria dobra os dois.
func cabe_caminhao() -> int:
	return CABE_CAMINHAO * carroceria()


func vaga_no_palete() -> int:
	return CABE_PALETE * carroceria() - no_palete.size()


func carrega_s() -> float:
	var a_mais := IDA_E_VOLTA / vel() * (1.0 - DEVAGAR)      # o que a estrada ganhou com a velocidade menor
	return maxf(CARREGA_MIN, CABE_CAMINHAO * CARREGA_S - a_mais) / cabe_caminhao()


## O que ela aguenta, contando encher, ir e voltar.
func potes_por_minuto() -> float:
	return 60.0 * cabe_caminhao() / (cabe_caminhao() * carrega_s() + ciclo_s())


## Da saída à chegada. O jeito de andar não muda isto: o que ela perde nas curvas, ganha na cidade.
func ciclo_s() -> float:
	return IDA_E_VOLTA / vel() + fora_s()


func cheia() -> float:
	return clampf(carga.size() / float(cabe_caminhao()), 0.0, 1.0)


## Marca a ida e a volta para o motor de agora. Cheia, ela arranca mais devagar.
func _tracar() -> void:
	var peso := cheia()
	if _para == [peso, vel(), ciclo_s()]:
		return
	_para = [peso, vel(), ciclo_s()]
	var forca := 1.0
	while true:      # motor novo e cliente fixo: ela ganha tempo na arrancada, na freada e na curva, e não correndo mais na reta
		var maxima := vel() * 1.3 * pow(forca, 0.15)
		_ida.marcar(maxima, 4.0 * forca * lerpf(1.0, 0.7, peso), 6.0 * forca, 6.0 * forca, 5.0, false, true)
		_volta.marcar(maxima, 5.0 * forca, 6.0 * forca, 6.0 * forca, 5.0 * sqrt(forca), true, false)
		var k := (ciclo_s() - CIDADE_S) / (_ida.tempo + _volta.tempo)
		if k >= 1.0:
			return
		if forca > 4.0:      # nunca mais do que o tempo que ela tem
			_ida.durar(_ida.tempo * k)
			_volta.durar(_volta.tempo * k)
			return
		forca *= 1.15


## Leva os potes para o palete e devolve os que não couberam.
func envasar(potes: Array[Dictionary]) -> Array[Dictionary]:
	var n := mini(potes.size(), vaga_no_palete())
	no_palete.append_array(potes.slice(0, n))
	if n > 0:
		_alavanca = 1.2
		_mostrar_palete()
	return potes.slice(n)


func _mostrar_palete() -> void:
	for i in 8:
		(_palete.get_node("caixa_%d" % (i + 1)) as Node3D).visible = i * 4 * carroceria() < no_palete.size()


func ovo_vale() -> float:
	return OVO_2 if jogo.tem.has("galinheiro2") else OVO


func ovo_s() -> float:
	if jogo.tem.has("galinheiro4"):
		return OVO_S_4
	if jogo.tem.has("galinheiro3"):
		return OVO_S_3
	return OVO_S_2 if jogo.tem.has("galinheiro2") else OVO_S


func _montar_vaca() -> void:
	var c := jogo.curral()
	var lado := Vector3(-3.0, 0, 0)
	if not jogo.vago(c.global_transform.translated_local(lado), Vector3(1.6, 1.4, 2.6)):
		lado = Vector3(4.2, 0, 0)
	Malhas.vaca(Formas.grupo(c, lado), "holandesa")
	jogo.crescer_curral(lado)
	jogo.trocar_maquina()
	Formas.corda(c, Vector3(lado.x * 0.9, 0.55, 0.42), Vector3(1.98, 0.76, 0.9), 0.35, Color("2f2b28"))
	jogo.telas.anunciar("SEGUNDA VACA", "Veio com a ordenhadeira dupla: o dobro de leite. As duas mudam de lugar juntas")


func _montar_caminhao() -> void:
	_carro = Fazenda3D.por(self, "inicio/caminhonete")
	_rodagem = Rodagem.por(_carro, [_carro.get_node("corpo"), _carro.get_node("letreiro")], [_carro.get_node("roda_fe"), _carro.get_node("roda_fd")],
		[_carro.get_node("roda_te"), _carro.get_node("roda_td")], RODA, ENTRE_EIXOS, Vector3(0.78, 0.6, 2.32))
	_carro_corpo = Formas.parede(_carro, Vector3(1.9, 2.0, 4.6), Vector3(0, 1.0, 0))
	for i in 12:
		var p := jogo._dois_potes(_carro, Vector3(-0.6 + 0.4 * (i % 4), 1.02, 0.65 + 0.5 * floorf(i / 4.0)), 1.0)
		p.visible = false
		_rodagem.molas.receber(p)
		_na_cacamba.append(p)
	caminhao = "parada"
	Som.fonte(_carro, "motor", func() -> bool: return caminhao in ["indo", "voltando"] and not jogo.parado)
	_carro.position = VAGA
	_carro.rotation.y = PI / 2.0
	jogo.telas.anunciar("CAMINHONETE", "Ao lado da cozinha. Ponha os potes e mande para a cidade")


# ------------------------------------------------------------------ usar

## Onde olhar para usar cada coisa. Só entra o que já existe.
func alvos() -> Array:
	var a := []
	if _galinheiro:
		a.append(["galinheiro", _galinheiro.to_global(Vector3(0.35, 1.0, -1.3))])
	if _palete:
		a.append(["palete", _palete.to_global(Vector3(0, 0.9, 0))])
	if caminhao == "parada":
		a.append(["caminhonete", _carro.to_global(Vector3(0, 1.1, 1.9))])
	return a


## O que esta etapa põe na bússola.
func no_mapa() -> Array:
	var l := []
	if _galinheiro:
		l.append({"pos": _galinheiro.global_position, "icone": "ovo"})
	if carro_parado():
		l.append({"pos": _carro.global_position, "icone": "caminhao"})
	return l


## Os lugares onde o jogador fica em pé: a vaca não pode tapar.
func frentes(com_galinheiro := true) -> Array:
	var f := []
	if _galinheiro and com_galinheiro:
		f.append(_galinheiro.to_global(Vector3(0.35, 0, -2.9)))
	if caminhao != "":
		f.append(VAGA + Vector3(3.4, 0, 0))
	return f


func usar(alvo: String) -> void:
	if alvo == "galinheiro":
		_pegar_ovos()
	elif alvo == "caminhonete":
		_na_caminhonete()
	elif alvo == "palete":
		_do_palete()


## Os potes que esperam a caminhonete também podem ir na caixa até a venda. É o que fazer enquanto ela viaja.
func _do_palete() -> void:
	if jogo.ferramenta != "potes":
		jogo.pegar("potes")
	var n := mini(no_palete.size(), jogo.cabe_caixa() - jogo.potes)
	if n <= 0:
		jogo.telas.avisar("O palete está vazio" if no_palete.is_empty() else "A caixa está cheia. Leve para a venda")
		return
	jogo.na_caixa.append_array(no_palete.slice(0, n))
	no_palete = no_palete.slice(n)
	Som.aqui("tirar", _palete.global_position)
	jogo.telas.flutuar("+%d potes" % n if n > 1 else "+1 pote", _palete.to_global(Vector3(0, 1.5, 0)), Color("fffdf2"))
	_mostrar_palete()
	jogo._mostrar_carga()


func _pegar_ovos() -> void:
	if jogo.ferramenta != "ovos":
		jogo.pegar("ovos")
	var n := mini(ovos_ninho, cabe_cesta() - ovos_cesta)
	if n <= 0:
		jogo.telas.avisar("A mão está cheia: leve os ovos" if ovos_cesta >= cabe_cesta() else "Ainda não tem ovo. Sai um a cada %d segundos" % ovo_s())
		return
	ovos_ninho -= n
	ovos_cesta += n
	Som.aqui("tirar", _galinheiro.global_position)
	jogo.telas.flutuar("+%d %s" % [n, "ovo" if n == 1 else "ovos"], _galinheiro.to_global(Vector3(0.35, 1.5, -1.4)), Color("fffdf2"))


func cabe_cesta() -> int:
	return Prototipo.FAMILIAS.ovos.v[jogo.nivel_de("ovos")][1]


## Quantos ovos da cesta combinam com esta quantidade de leite: um por pote.
func ovos_para(litros: float) -> int:
	return clampi(roundi(litros / Prototipo.LITROS_POTE) - ovos_panela, 0, ovos_cesta)


## Quantos ainda cabem na panela, mesmo sem leite.
func ovos_que_cabem() -> int:
	return ovos_para(jogo.cabe_panela())


func por_ovos(n: int) -> void:
	ovos_cesta -= n
	ovos_panela += n
	jogo.telas.flutuar("+%d %s na panela" % [n, "ovo" if n == 1 else "ovos"], Prototipo.FOGAO + Vector3(0, 1.7, 0.6), Color("ffd84d"))


## O valor e o tipo de cada pote que acaba de sair da panela.
func fazer_potes(n: int, capim: float) -> Array[Dictionary]:
	var com := mini(ovos_panela, n)
	ovos_panela -= com      # ovo que sobrou espera a próxima panela
	return potes_de(n, com, capim, jogo.linhas.sem_mao())


func potes_de(n: int, com_ovo: int, capim: float, sem_mao: bool) -> Array[Dictionary]:
	var feitos: Array[Dictionary] = []
	for i in n:
		var com := i < com_ovo
		feitos.append({"ovo": com, "auto": sem_mao, "valor": roundf(Prototipo.WHEY * (1.0 + capim) * (ovo_vale() if com else 1.0))})
		if com:
			jogo.linhas.feitos.append(jogo.tempo)
	ovos_usados += com_ovo
	return feitos


func _na_caminhonete() -> void:
	if jogo.ferramenta == "potes" and jogo.potes > 0 and carga.size() < cabe_caminhao():
		var n := mini(jogo.potes, cabe_caminhao() - carga.size())
		_ultimo = Linhas.qual_pote(jogo.na_caixa[0])
		for p in jogo.tirar_da_caixa(n):
			carga.append(p.valor)
		jogo.telas.flutuar("+%d potes" % n if n > 1 else "+1 pote", _carro.to_global(Vector3(0, 1.9, 1.4)), Color("fffdf2"))
		if carga.size() >= cabe_caminhao():
			_partir()
	elif carga.is_empty() and _envase:
		jogo.telas.avisar("A envasadora vai encher a caminhonete. Falta leite na panela")
	elif carga.is_empty():
		jogo.telas.avisar("Traga os potes na caixa: tecla 3")
	else:
		_partir()
	_mostrar_carga()


func valor_da_carga() -> float:
	var v := 0.0
	for p in carga:
		v += p
	return v


func _partir(sozinha := false) -> void:
	caminhao = "indo"
	Som.aqui("partida", _carro.global_position)
	_automatica = sozinha
	_viagem = 0.0
	_tracar()
	_carro_corpo.collision_layer = 0
	_saidas += 1
	jogo.telas.avisar("A caminhonete foi para a cidade. Ela volta com %s" % Dados.dinheiro(valor_da_carga()) + (". Enquanto isso, dá para vender na mão os potes do palete" if jogo.tem.has("fabrica") and _saidas <= 3 else ""))


func _chegar() -> void:
	caminhao = "parada"
	_carro_corpo.collision_layer = 1
	# quem estiver na vaga sai para o lado da cozinha
	var p := _carro.to_local(jogo.jogador.position)
	if absf(p.x) < 1.4 and absf(p.z) < 2.8:
		jogo.jogador.position = VAGA + Vector3(3.6, 0.1, 0)
	var v := valor_da_carga()
	carga.clear()
	_mostrar_carga()
	entregas += 1
	jogo.receber(v, _carro.global_position + Vector3(0, 2.6, 0))
	if entregas == 1:
		jogo.anotar("entrega", "Primeira entrega")
		jogo.relatorio()
		jogo.telas.anunciar("PRIMEIRA ENTREGA!", "Tem novidade na venda")
	if _automatica and not jogo.tem.has("fabrica"):
		if carga_auto >= CABE_CAMINHAO / 2:      # os do começo ainda podem ser de antes de ligar tudo
			jogo.anotar("fabrica", "A fábrica rodou sozinha")
			jogo.tem["fabrica"] = true
			jogo.relatorio()
			jogo.telas.anunciar("A FÁBRICA RODA SOZINHA!", "Agora faça ela crescer: chegue a 60 potes por minuto")
		elif jogo.diario.all(func(d: Dictionary) -> bool: return d.id != "automatica"):
			jogo.anotar("automatica", "A envasadora encheu a primeira carga")
	carga_auto = 0


# ------------------------------------------------------------------ passo

func passo(dt: float) -> void:
	if _galinheiro and ovos_ninho < CABE_NINHO and not (jogo.movendo and jogo.levando == "galinheiro"):
		_choca += dt * jogo.linhas_rende()
		if _choca >= ovo_s():
			_choca = 0.0
			ovos_ninho += 1
	if _mexedor and jogo.na_panela > 0.0:
		jogo.mexer(MEXE_CPS * dt / jogo.cliques_da_panela())
	if _envase and jogo.no_balcao and vaga_no_palete() > 0:      # o que ficou no balcão com o palete cheio
		jogo.no_balcao = envasar(jogo.no_balcao)
		jogo._mostrar_carga()
	if _envase and caminhao == "parada" and no_palete:
		_carrega += dt
		var vai := jogo.exporta.livre(no_palete) if _carrega >= carrega_s() else -1
		if vai >= 0:
			_carrega = 0.0
			var p: Dictionary = no_palete.pop_at(vai)
			_ultimo = Linhas.qual_pote(p)
			carga.append(p.valor)
			carga_auto += int(p.auto)
			jogo.linhas.fluxo.conta("envasadora", "caminhonete", 1)
			_mostrar_palete()
			_mostrar_carga()
			if carga.size() >= cabe_caminhao():
				_partir(true)
	match caminhao:
		"indo":
			_viagem += dt / _ida.tempo
			if _viagem >= 1.0:
				caminhao = "fora"
				_fora = ciclo_s() - _ida.tempo - _volta.tempo
		"fora":
			_fora -= dt
			if _fora <= 0.0:
				caminhao = "voltando"
				_viagem = 0.0
				_mostrar_carga()      # volta vazia
		"voltando":
			_viagem += dt / _volta.tempo
			if _viagem >= 1.0:
				_carro.position = VAGA
				_carro.rotation.y = PI / 2.0
				_chegar()


## O chão da caminhonete parada. Nenhuma linha passa por aqui.
func vaga() -> PackedVector2Array:
	return PackedVector2Array([Vector2(VAGA.x - 2.2, VAGA.z - 1.05), Vector2(VAGA.x + 2.2, VAGA.z - 1.05), Vector2(VAGA.x + 2.2, VAGA.z + 1.05), Vector2(VAGA.x - 2.2, VAGA.z + 1.05)])


## Põe a caminhonete no lugar desta hora, com as rodas e o balanço.
func _rodar(dt: float) -> void:
	if caminhao not in ["indo", "voltando"]:
		_rodagem.parar(dt, cheia())
		return
	var t := _ida if caminhao == "indo" else _volta
	var e := t.em(_viagem + Engine.get_physics_interpolation_fraction() / Engine.physics_ticks_per_second / t.tempo)      # tela mais rápida que a conta não vê degrau
	_carro.position = e.pos
	_carro.rotation.y = e.giro
	_rodagem.andar(dt, e, cheia() if caminhao == "indo" else 0.0)


func _process(dt: float) -> void:
	if jogo.ferramenta == "ovos":
		for i in jogo._ovos_mao.size():
			jogo._ovos_mao[i].visible = i < ovos_cesta
	if _galinheiro:
		for i in 6:      # cada ovo à vista vale por dois
			(_galinheiro.get_node("ovo_%d" % (i + 1)) as Node3D).visible = i * 2 < ovos_ninho
	if jogo.parado:
		return
	if _mexedor and jogo.na_panela > 0.0:
		_mexedor.get_node("pa").rotation.y += dt * 5.0
		_mexedor.get_node("roda").rotation.z -= dt * 3.0
	if _envase:
		_alavanca = maxf(0.0, _alavanca - dt)
		_envase.get_node("alavanca").rotation.x = absf(sin(_alavanca * 8.0)) * 0.5
	if _carro:
		_carro.visible = caminhao != "fora"
		_rodar(dt)


func _mostrar_carga() -> void:
	for i in _na_cacamba.size():      # cada pote à vista vale por dois
		var era := _na_cacamba[i].visible
		_na_cacamba[i].visible = caminhao != "voltando" and i * cabe_caminhao() / 12 < carga.size()
		if _na_cacamba[i].visible and not era:
			for q: Node3D in _na_cacamba[i].get_children():
				q.visible = q.name == _ultimo
