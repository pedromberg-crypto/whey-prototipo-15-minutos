class_name Som
extends Node
## Os sons do jogo. Cada um sai do lugar da coisa que o faz, enfraquece com a distância e some no "alcance".
## Poucos ao mesmo tempo: cada som tem o seu limite, e há um limite geral. O que está longe nem é tocado.
## Som.aqui: um som em um ponto. Som.fonte: algo que soa sozinho enquanto existir. Som.tela: botões e avisos, sem lugar.

const PASTA := "res://sons/"
const VOZES := 8               # sons curtos no mundo ao mesmo tempo
const TELAS := 3               # sons de tela ao mesmo tempo
const OLHA := 0.2              # segundos entre uma escolha e outra das fontes mais perto
const FOLGA := 1.1             # quem já toca só para 10% depois do alcance, para não ligar e desligar na beirada
const SOBE := 2.5              # por segundo: a volta contínua entra e sai aos poucos
const PASSADA := 2.0           # metros entre um passo e outro
const FALA_DB := -9.0          # quanto os sons baixam enquanto alguém fala na visita

## arquivos: variações. alcance: metros. db: volume. juntos: quantos iguais ao mesmo tempo. espera: segundos até poder repetir.
## peso: com tudo ocupado, o de peso maior toma o lugar do menor. volta: toca sem parar. acaso: de quanto em quanto tempo uma das fontes perto soa.
const SONS := {
	"vaca": {"arquivos": ["vaca_1.wav", "vaca_2.wav"], "alcance": 22.0, "db": -4.0, "juntos": 1, "espera": 6.0, "peso": 2, "acaso": [18.0, 45.0]},
	"jato": {"arquivos": ["jato_1.wav", "jato_2.wav", "jato_3.wav", "jato_4.wav", "jato_5.wav"], "alcance": 8.0, "db": 0.0, "juntos": 2, "espera": 0.09, "peso": 3},
	"despejar": {"arquivos": ["despejar.wav"], "alcance": 8.0, "db": 0.0, "juntos": 1, "espera": 0.5, "peso": 3},
	"moeda": {"arquivos": ["moeda.wav"], "alcance": 14.0, "db": -2.0, "juntos": 1, "espera": 0.3, "peso": 4},
	"passo": {"arquivos": ["passo_1.wav", "passo_2.wav", "passo_3.wav", "passo_4.wav", "passo_5.wav"], "alcance": 6.0, "db": -8.0, "juntos": 2, "espera": 0.2, "peso": 0},
	"por": {"arquivos": ["por.wav"], "alcance": 14.0, "db": 0.0, "juntos": 2, "espera": 0.08, "peso": 2},
	"tirar": {"arquivos": ["tirar.wav"], "alcance": 14.0, "db": 0.0, "juntos": 2, "espera": 0.08, "peso": 2},
	"partida": {"arquivos": ["partida.wav"], "alcance": 30.0, "db": -2.0, "juntos": 1, "espera": 1.0, "peso": 3},
	"motor": {"arquivos": ["motor.ogg"], "alcance": 30.0, "db": -4.0, "juntos": 2, "volta": true},
	"esteira": {"arquivos": ["esteira.ogg"], "alcance": 9.0, "db": -8.0, "juntos": 1, "volta": true},
	"clique": {"arquivos": ["clique.wav"], "db": -6.0, "espera": 0.05},
	"trocar": {"arquivos": ["trocar.wav"], "db": -4.0, "espera": 0.08},
	"comprar": {"arquivos": ["comprar.wav"], "db": -4.0, "espera": 0.2},
	"conquista": {"arquivos": ["conquista.wav"], "db": -3.0, "espera": 0.5},
	"erro": {"arquivos": ["erro.wav"], "db": -6.0, "espera": 0.4},
}
## O fundo: bem baixo, e no máximo dois de cada vez.
const FUNDO := {"passaros": -16.0, "grilos": -18.0, "vento": -20.0}

static var _eu: Som

var _guardados := {}           # arquivo -> som já aberto
var _vozes: Array[AudioStreamPlayer3D] = []
var _telas: Array[AudioStreamPlayer] = []
var _fundo := {}               # nome -> tocador
var _voltas := {}              # nome -> [[tocador, fonte ou null]]
var _fontes := {}              # nome -> [[o objeto, se está ligado]]
var _ultimo := {}              # nome -> quando tocou, em segundos
var _acaso := {}               # nome -> quanto falta para a próxima fonte soar
var _agora := 0.0
var _andou := 0.0
var _espera := 0.0
var _baixa := 0.0              # dB a menos porque alguém fala
var _hora := 12.0
var _dentro := false
var _fundo_ate := -1.0         # sem ninguém dizer a hora, como no menu, o fundo some


## Quem cuida dos sons. Fica fora da cena, para o clique que troca de tela não ser cortado.
static func eu() -> Som:
	if not is_instance_valid(_eu):
		_eu = Som.new()
		_eu.name = "Som"
		(Engine.get_main_loop() as SceneTree).root.add_child.call_deferred(_eu)
	return _eu


static func aqui(nome: String, onde: Vector3) -> bool:
	return eu()._tocar(nome, onde)


static func tela(nome: String) -> void:
	eu()._tocar_tela(nome)


## O objeto passa a soar enquanto existir. "ligada" diz se ele está fazendo barulho agora.
static func fonte(no: Node3D, nome: String, ligada := Callable()) -> void:
	eu()._fontes.get_or_add(nome, []).append([no, ligada])


## Os passos de quem anda no chão: um a cada tantos metros, e não por tempo.
static func passos(quem: CharacterBody3D, dt: float) -> void:
	var s := eu()
	if not quem.is_on_floor():
		return
	s._andou += Vector2(quem.velocity.x, quem.velocity.z).length() * dt
	if s._andou >= PASSADA:
		s._andou = 0.0
		s._tocar("passo", quem.global_position)


## A hora escolhe pássaros ou grilos. Dentro de casa, o lado de fora fica abafado.
static func ambiente(hora: float, dentro := false) -> void:
	var s := eu()
	s._hora = hora
	s._dentro = dentro
	s._fundo_ate = s._agora + 0.5


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for b: String in ["Sons", "Fundo"]:
		if AudioServer.get_bus_index(b) < 0:
			AudioServer.add_bus()
			var i := AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, b)
			if b == "Sons":
				AudioServer.add_bus_effect(i, AudioEffectHardLimiter.new())      # muita coisa junta não estoura
			else:
				AudioServer.set_bus_send(i, "Sons")
	for i in VOZES:
		_vozes.append(_tocador_3d())
	for i in TELAS:
		var t := AudioStreamPlayer.new()
		t.bus = "Sons"
		add_child(t)
		_telas.append(t)
	for n: String in FUNDO:
		var t := AudioStreamPlayer.new()
		t.bus = "Fundo"
		t.volume_linear = 0.0
		t.process_mode = Node.PROCESS_MODE_PAUSABLE
		add_child(t)
		_fundo[n] = t
	for n: String in SONS:
		if SONS[n].get("volta", false):
			_voltas[n] = []
			for i in SONS[n].juntos:
				_voltas[n].append([_tocador_3d(), null])


func _tocador_3d() -> AudioStreamPlayer3D:
	var t := AudioStreamPlayer3D.new()
	t.bus = "Sons"
	t.process_mode = Node.PROCESS_MODE_PAUSABLE      # a pausa do jogo cala o mundo, e não os botões
	add_child(t)
	return t


func _abrir(arquivo: String) -> AudioStream:
	if not _guardados.has(arquivo):
		var s: AudioStream = load(PASTA + arquivo)
		if s is AudioStreamOggVorbis:      # os .ogg são os que repetem sem emenda
			s.loop = true
		_guardados[arquivo] = s
	return _guardados[arquivo]


func _ouvido() -> Vector3:
	var c := get_viewport().get_camera_3d() if is_inside_tree() else null
	return c.global_position if c else Vector3.INF


func _cedo(nome: String) -> bool:
	return _agora - _ultimo.get(nome, -99.0) < SONS[nome].get("espera", 0.0)


func _preparar(t: AudioStreamPlayer3D, nome: String) -> void:
	var d: Dictionary = SONS[nome]
	t.stream = _abrir((d.arquivos as Array).pick_random())
	t.max_distance = d.alcance
	t.unit_size = d.alcance / 4.0      # até um quarto do alcance, volume cheio
	t.volume_db = d.db
	t.set_meta("nome", nome)


func _tocar(nome: String, onde: Vector3) -> bool:
	var d: Dictionary = SONS[nome]
	if not is_inside_tree() or _cedo(nome) or _ouvido().distance_to(onde) >= d.alcance:
		return false
	var iguais := 0
	var livre: AudioStreamPlayer3D = null
	var fraco: AudioStreamPlayer3D = null
	for t in _vozes:
		if not t.playing:
			livre = t
		else:
			iguais += int(t.get_meta("nome") == nome)
			if not fraco or SONS[t.get_meta("nome")].peso < SONS[fraco.get_meta("nome")].peso:
				fraco = t
	if iguais >= d.juntos:
		return false
	if not livre:
		if SONS[fraco.get_meta("nome")].peso >= d.peso:
			return false
		livre = fraco
	_preparar(livre, nome)
	livre.global_position = onde
	livre.pitch_scale = randf_range(0.93, 1.07)      # o mesmo arquivo nunca soa igual duas vezes
	livre.play()
	_ultimo[nome] = _agora
	return true


func _tocar_tela(nome: String) -> void:
	if not is_inside_tree() or _cedo(nome):
		return
	for t in _telas:
		if not t.playing:
			t.stream = _abrir(SONS[nome].arquivos[0])
			t.volume_db = SONS[nome].db
			t.play()
			_ultimo[nome] = _agora
			return


func _process(dt: float) -> void:
	_agora += dt
	_volumes(dt)
	if get_tree().paused:
		return
	_passar_fundo(dt)
	_espera -= dt
	if _espera <= 0.0:
		_espera = OLHA
		_escolher()
		_soar_ao_acaso(OLHA)
	_passar_voltas(dt)


func _volumes(dt: float) -> void:
	var voz := AudioServer.get_bus_index("Voz")
	var fala := voz >= 0 and AudioServer.get_bus_peak_volume_left_db(voz, 0) > -40.0
	_baixa = move_toward(_baixa, FALA_DB if fala else 0.0, dt * (60.0 if fala else 12.0))
	var i := AudioServer.get_bus_index("Sons")
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(Rede.volume_sons, 0.0001)) + _baixa)
	AudioServer.set_bus_mute(i, Rede.volume_sons <= 0.0)


## Pássaros de dia, grilos de noite e o vento por baixo.
func _passar_fundo(dt: float) -> void:
	var noite := Ceu.escuro(_hora)
	var quer := {"passaros": 1.0 - noite, "grilos": noite, "vento": 1.0}
	for n: String in _fundo:
		var t: AudioStreamPlayer = _fundo[n]
		var alvo := db_to_linear(FUNDO[n] - (14.0 if _dentro else 0.0)) * (quer[n] as float) if _agora < _fundo_ate else 0.0
		t.volume_linear = move_toward(t.volume_linear, alvo, dt * 0.12)
		if alvo > 0.0 and not t.playing:
			t.stream = _abrir(n + ".ogg")
			t.play(randf() * t.stream.get_length())
		elif t.playing and t.volume_linear <= 0.0:
			t.stop()


## As fontes ligadas que estão a até "alcance", da mais perto para a mais longe: [[metros, objeto]]
func _perto(nome: String, alcance: float, quantas: int) -> Array:
	var eu_em := _ouvido()
	var r := []
	var lista: Array = _fontes.get(nome, [])
	for i in range(lista.size() - 1, -1, -1):
		var f: Array = lista[i]
		if not is_instance_valid(f[0]):
			lista.remove_at(i)
			continue
		var no: Node3D = f[0]
		if not no.is_inside_tree():
			continue
		var d := eu_em.distance_to(no.global_position)
		if d < alcance and (r.size() < quantas or d < r[-1][0]) and (not (f[1] as Callable).is_valid() or f[1].call()):
			r.append([d, no])
			r.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
			if r.size() > quantas:
				r.pop_back()
	return r


## Dá os tocadores das voltas contínuas às fontes mais perto. As outras ficam mudas, sem gastar nada.
func _escolher() -> void:
	for n: String in _voltas:
		var d: Dictionary = SONS[n]
		var perto := _perto(n, d.alcance * FOLGA, d.juntos).map(func(x: Array) -> Node3D: return x[1])
		for v: Array in _voltas[n]:      # quem já toca e continua perto fica no mesmo tocador
			if is_instance_valid(v[1]) and v[1] in perto:
				perto.erase(v[1])
			else:
				v[1] = null
		for v: Array in _voltas[n]:
			if v[1] == null and not perto.is_empty():
				var no: Node3D = perto[0]
				var t: AudioStreamPlayer3D = v[0]
				if not t.playing and _ouvido().distance_to(no.global_position) >= d.alcance:
					continue
				perto.pop_front()
				v[1] = no
				if not t.playing:
					_preparar(t, n)
					t.volume_linear = 0.0
					t.global_position = no.global_position
					t.play(randf() * t.stream.get_length())


func _passar_voltas(dt: float) -> void:
	for n: String in _voltas:
		var cheio := db_to_linear(SONS[n].db)
		for v: Array in _voltas[n]:
			var t: AudioStreamPlayer3D = v[0]
			if not t.playing:
				continue
			var tem := is_instance_valid(v[1]) and (v[1] as Node3D).is_inside_tree()
			if tem:      # de uma esteira para a vizinha, o som desliza em vez de pular
				t.global_position = t.global_position.lerp(v[1].global_position, minf(1.0, dt * 8.0))
			t.volume_linear = move_toward(t.volume_linear, cheio if tem else 0.0, dt * SOBE * cheio)
			if not tem and t.volume_linear <= 0.0:
				t.stop()


## Uma vaca muge de vez em quando: uma por vez, por mais vacas que haja.
func _soar_ao_acaso(dt: float) -> void:
	for n: String in _fontes:
		var entre: Array = SONS[n].get("acaso", [])
		if entre.is_empty():
			continue
		_acaso[n] = _acaso.get(n, randf_range(4.0, entre[0])) - dt
		if _acaso[n] <= 0.0:
			_acaso[n] = randf_range(entre[0], entre[1])
			var perto := _perto(n, SONS[n].alcance, 6)
			if not perto.is_empty():
				_tocar(n, (perto.pick_random()[1] as Node3D).global_position + Vector3(0, 1.2, 0))


## Quantos sons estão saindo agora, para os testes.
func quantos() -> int:
	var n := 0
	for t in get_children():
		n += int(t.playing)
	return n


## Os nomes dos sons do mundo que estão saindo agora, para os testes.
func tocando() -> Array:
	return get_children().filter(func(t: Node) -> bool: return t is AudioStreamPlayer3D and t.playing).map(func(t: Node) -> String: return t.get_meta("nome"))
