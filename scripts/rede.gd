extends Node
## Ranking mundial e métricas (ficha 05). Conversa com o servidor sem nunca segurar o jogo:
## sem internet, ou com o servidor fora do ar, a partida segue igual.

signal mudou          # nome, lista ou resultado do envio
signal atualizar      # o servidor não aceita mais esta versão do jogo

const MOTIVOS := {
	"voltou": "a partida voltou no tempo",
	"internet": "ficou mais de 10 minutos sem internet",
	"relogio": "o tempo da partida não bate com o relógio do servidor",
	"versao": "o jogo foi atualizado no meio dela",
	"faturamento": "o faturamento não bate com a fábrica",
	"removido": "o tempo foi removido do ranking",
}

var servidor := Dados.SERVIDOR
var compra := ""                         # o cupom do jogo. Só serve para baixar as versões novas
var minima := ""                         # a versão que o servidor exige. Fica guardada: desligar a internet não adianta
var site := ""                           # onde baixar
var arquivo := "user://jogador.cfg"      # fica fora da partida salva: vale para todas
var pasta := "user://enviar"             # partidas terminadas que ainda não chegaram ao servidor
var perdeu := false                      # os dois arquivos do jogador estragaram: o nome só volta com o código
var chave: String                        # só quem tem esta chave usa o nome
var conta_em := OS.get_data_dir().path_join("WheyToAMillion/conta.json")      # o lançador deixa aqui o acesso de quem entrou (ficha 09)
var exige_conta := true                  # só joga quem entrou pelo lançador. Na Steam, desligar
var gaveta := ""                         # a pasta de quem entrou: cada conta tem os seus arquivos, e nenhuma abre os da outra
var achada := {}                         # a fazenda que já estava neste computador quando a conta chegou. Só a pessoa diz se é dela
var recusou := ""                        # o jogador que ela disse que não é dela: a pergunta não volta
var acesso := ""                         # vale no lugar da chave. Não é copiado para o arquivo do jogador
var acesso_de := ""                      # o resumo do acesso que já foi ligado a um jogador
var conta := ""                          # o número do jogador da conta, ou vazio sem conta
var outro := ""                          # o nome que se usava neste computador, se a conta já tinha outro. A pessoa escolhe
var presa := ""                          # por que o servidor não aceita mais este jogador, ou vazio
var nome: String
var metrica: bool                        # aceitou enviar dados de jogo
var mapa := true                         # envia o mapa da fazenda, sem o nome, para o mentor aprender (ficha 08)
var soube_mapa := false                  # já foi avisado disso
var mapa_em := 0.0                       # quando o último chegou: a hora vale mesmo fechando o jogo
var tirar_mapa := false                  # desligou, e o servidor ainda precisa apagar o mapa
var respondeu: bool                      # já escolheu entre jogar com ou sem ranking
var cara := 0                            # o personagem que os outros veem
var porta := 0                           # quem entra na minha fazenda: 0 todos, 1 campainha, 2 senha
var senha_porta := ""
var senha_foi := false                   # o servidor já tem esta senha
var passos := false                      # aceitou o registro das ações
var soube_passos := false                # já respondeu a pergunta
var tirar_passos := false                # desligou: falta o servidor apagar
var sabe_passos := false                 # o servidor já conhece o registro
var _espera_passos := 0.0
var _passos_indo := false
var soube_porta := false                 # já foi avisado de que a fazenda recebe visitas
var batendo := ""                        # a fazenda em que estou tentando entrar
var voz := false                         # conversa por voz nas visitas. Começa desligada até a primeira resposta
var respondeu_voz := false
var microfone := true
var volume_voz := 1.0
var volume_sons := 0.8
var aparelho := ""                       # nome do microfone escolhido. Vazio = o padrão do computador
var mudos := {}                          # jogador -> nome de quem eu silenciei
var visita := {}                         # a fazenda que estou visitando, ou vazio na minha
var vistas := {}                         # jogador -> a fazenda dele como eu a deixei, para a produção não recomeçar a cada visita
var _despedindo := 0
var meu_inicio := 0.0                    # quando a minha partida começou, enquanto visito. 0 = sem corrida: a meta já foi batida
var voltou := false                      # acabou de voltar de uma visita
var resultado := ""                      # o que aconteceu com o último tempo enviado
var relogio := Time.get_unix_time_from_system      # os testes trocam
var desvio := 0.0                        # a hora do servidor menos a deste computador: é com ela que o sol nasce igual para todos
var sem_manutencao := false              # o servidor já conhece as skills sem a Manutenção, que saiu na 0.29
var sabe_ausente := false                # o servidor já aceita, no ranking, a fazenda que andou com o jogo fechado
var sabe_modos := false                  # o servidor já guarda uma fazenda para cada modo (ficha 10)
var com_modos := false                   # e o jogo abriu com isso. Se ele só ficou sabendo agora, os modos entram quando a fazenda abrir de novo
var modo := ""                           # "corrida" ou "livre": a fazenda jogada por último. Vazio: a pessoa ainda não escolheu
var direto := false                      # escolheu o modo: a fazenda abre sem passar de novo pela tela de início
var estreou_modos := false               # a fazenda de antes acaba de ganhar um modo: a tela de início conta a novidade
var foi_ao_livre := false                # a fazenda da corrida acaba de chegar ao Modo livre
var _viu_site := false                   # o servidor já disse, desta vez, o que conhece
var limite := 10.0                       # segundos à espera de uma resposta
var recarregar := func() -> void: get_tree().reload_current_scene()      # os testes trocam
var mundo: Node3D
var nuvem := Nuvem.new()                 # a partida guardada na conta

var _antes := 0.0
var _espera := 0.0         # até o próximo sinal
var _espera_envio := 0.0
var _espera_versao := 0.0
var _salto := true         # o jogo acabou de abrir
var _ocupado := false
var _enviando := false
var _caiu := false
var _metrica_em := 0.0     # quando chegou o último sinal com métricas
var _espera_mapa := Dados.MAPA_PRIMEIRO_S
var _mapa_indo := false
var _sem_mapas := false    # o servidor ainda não conhece os mapas
var _espera_conta := 0.0
var _usuario := ""
var _comum := []           # os arquivos de antes das contas: jogador, partida e pasta de envio
var _estreia := false      # a primeira vez desta conta neste computador
var _ligou_em := 0
var _ligando := false
var _sem_contas := false   # o servidor ainda não conhece as contas
var _quadros := 0
var _quadros_s := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Partida.venceu.connect(_venceu)
	Partida.venceu.connect(func() -> void: Registro.anotar("terminou", {"v": Partida.tempo_final * 1000.0}))
	Partida.missao_feita.connect(func(i: int) -> void: Registro.anotar("missao", {"k": str(i)}))
	Partida.promovido.connect(func(n: int) -> void: Registro.anotar("patente", {"k": str(n)}))
	carregar()
	add_child(nuvem)


func _exit_tree() -> void:
	TelaAberto.soltar()      # o jogo fechou de vez


func ligada() -> bool:
	return servidor != ""


# ------------------------------------------------------------------ versão

func versao() -> String:
	return ProjectSettings.get_setting("application/config/version")


static func _em_ordem(v: String) -> int:
	var n := 0
	for i in 3:
		n = n * 1000 + v.get_slice(".", i).to_int()
	return n


func velha() -> bool:
	return ligada() and minima != "" and _em_ordem(versao()) < _em_ordem(minima)


## O caminho do lançador que abriu este jogo, ou vazio.
func lancador() -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--lancador=") and FileAccess.file_exists(a.trim_prefix("--lancador=")):
			return a.trim_prefix("--lancador=")
	return ""


## A hora de todos os jogadores: a deste computador, acertada pela do servidor.
func agora() -> float:
	return relogio.call() + desvio


## A fazenda pode andar o tempo em que ninguém jogou? Na corrida do ranking, só depois que o servidor souber conferir isso:
## o de antes tiraria a partida do ranking. Até lá o tempo fica guardado, e a fazenda o anda quando puder.
func pode_ausente() -> bool:
	return not ligada() or sabe_ausente or Partida.fora != "" or Partida.mudou_versao or not Partida.corre()


func _ver_versao() -> void:
	_espera_versao = Dados.VERSAO_S
	var r := await _pedir("/site")
	if r.codigo != 200:
		_espera_versao = Dados.SINAL_S if _viu_site else Dados.SINAL_DE_NOVO_S      # a cópia na conta espera por esta resposta
		return
	if r.dados.get("ausente", false) and not sabe_ausente:
		sabe_ausente = true
		gravar()
	sem_manutencao = r.dados.get("sem_manutencao", false)
	_viu_site = true
	if r.dados.get("passos", false) and not sabe_passos:
		sabe_passos = true
		mudou.emit()
	if r.dados.get("modos", false) and not sabe_modos:
		sabe_modos = true
		gravar()
		if not com_modos and not falta_entrar() and is_instance_valid(mundo) and not mundo.visitando and visita.is_empty() and not Partida.jogando and mundo.hud._tela.visible:
			recarregar.call()      # ainda na tela de início: abre de novo, já com os dois modos
	var s := str(r.dados.get("site", ""))
	if s.begins_with("https://"):
		site = s.trim_suffix("/")
	_exigir(str(r.dados.get("versao", "")))


func _exigir(v: String) -> void:
	if v != minima:
		minima = v
		gravar()
	if velha():
		atualizar.emit()


# ------------------------------------------------------------------ conta

## Ninguém entrou neste computador. Com o acesso guardado, joga até sem internet.
func falta_entrar() -> bool:
	return exige_conta and ligada() and acesso == ""


func na_conta() -> bool:
	return acesso != "" and conta != "" and acesso_de == acesso.sha256_text()


## Entrou ou saiu pelo lançador, e o servidor ainda não respondeu quem é o jogador agora.
func _falta_conta() -> bool:
	return not falta_entrar() and not na_conta() and (conta != "" or acesso != "" and not _sem_contas)


## Enquanto não se sabe quem é o jogador, nada vai em nome dele. A partida segue igual.
func parada() -> bool:
	return presa != "" or falta_entrar() or _falta_conta()


## Primeira vez desta conta neste computador: antes de jogar, espera saber quem é o jogador e se há uma partida na conta.
func chegando() -> bool:
	if not _estreia or not ligada() or not achada.is_empty() or _sem_contas or presa != "":
		return false
	return not na_conta() or not (nuvem._viu and not nuvem._ocupada and nuvem._quem == nuvem.de_agora()) and not nuvem._sem and Time.get_ticks_msec() - _ligou_em < 8000


func _ver_conta() -> void:
	acesso = ""
	_usuario = ""
	presa = ""
	_sem_contas = false
	_espera_conta = 0.0
	var j := JSON.new()
	if FileAccess.file_exists(conta_em) and j.parse(FileAccess.get_file_as_string(conta_em)) == OK and j.data is Dictionary:
		var a := str(j.data.get("acesso", ""))
		if a.length() == 64 and a.is_valid_hex_number():
			acesso = a
			_usuario = str(j.data.get("usuario", ""))


## Os arquivos de quem entrou. Sem o nome de usuário, valem os comuns, como antes das contas.
func _abrir_gaveta() -> void:
	Salvo.arquivo = Salvo.caminho("corrida")
	if gaveta != "":
		arquivo = _comum[0]
		Salvo.arquivo = _comum[1]
		pasta = _comum[2]
	gaveta = ""
	if _usuario == "":
		return
	_comum = [arquivo, Salvo.arquivo, pasta]
	gaveta = arquivo.get_base_dir().path_join("contas").path_join(_usuario.sha256_text().left(24))
	DirAccess.make_dir_recursive_absolute(gaveta)
	arquivo = gaveta.path_join("jogador.cfg")
	Salvo.arquivo = gaveta.path_join("partida.save")
	pasta = gaveta.path_join("enviar")


## O que havia neste computador antes de cada conta ter a sua pasta. O que já era desta conta vem sozinho. O que não se sabe
## de quem é fica onde está, e o jogo pergunta: a conta de uma pessoa nunca leva a fazenda de outra em silêncio.
func _ver_guardada() -> void:
	achada = {}
	if gaveta == "" or not na_conta():
		return
	var c := _lido(_comum[0])[0] as ConfigFile
	var k := str(c.get_value("jogador", "chave", ""))
	var dela := k.sha256_text().left(24) if k != "" else ""
	var ligado := str(c.get_value("jogador", "conta", ""))
	var de_quem := str(Nuvem.ler_anota(_comum[1] + ".nuvem").get("jogador", ""))
	if ligado == conta and dela != conta or ligado == "" and dela == conta:
		_levar()
	elif FileAccess.file_exists(_comum[1] + "." + conta) and not FileAccess.file_exists(Salvo.caminho("corrida")):
		_apagar_o_mundo()
		for fim: String in ["", ".nuvem"]:
			_mover(_comum[1] + "." + conta + fim, Salvo.caminho("corrida") + fim)
		recarregar.call()
	elif dela != recusou and (ligado == "" or ligado == conta):
		var p := Nuvem.resumo(Salvo.do_disco(_comum[1])) if de_quem in ["", dela] else {}
		var n := str(c.get_value("jogador", "nome", ""))
		if n != "" or not p.is_empty():
			achada = {"chave": k, "jogador": dela, "nome": n, "partida": p, "ligada": ligado == conta}


func _mover(de: String, para: String) -> void:
	if not FileAccess.file_exists(de):
		return
	if FileAccess.file_exists(para):
		DirAccess.rename_absolute(para, para + ".antes")
	DirAccess.rename_absolute(de, para)


func _apagar_o_mundo() -> void:
	if is_instance_valid(mundo):
		mundo._apagada = true      # ele não grava mais por cima do que chega
	Salvo.esperar()


## Os arquivos de antes das contas passam para a pasta desta.
func _levar() -> void:
	var j := conta
	_apagar_o_mundo()
	for fim: String in [".copia", ""]:
		_mover(_comum[0] + fim, arquivo + fim)
	if str(Nuvem.ler_anota(_comum[1] + ".nuvem").get("jogador", j)) == j:
		for fim: String in [".copia", ".nuvem", ""]:
			_mover(_comum[1] + fim, Salvo.caminho("corrida") + fim)
			_mover(_comum[1].get_basename() + "_livre.save" + fim, Salvo.caminho("livre") + fim)
	if DirAccess.dir_exists_absolute(_comum[2]):
		DirAccess.make_dir_recursive_absolute(pasta)
		for f in DirAccess.get_files_at(_comum[2]):
			_mover(_comum[2].path_join(f), pasta.path_join(f))
	carregar()
	conta = j
	acesso_de = acesso.sha256_text()
	outro = ""
	_ligou_em = Time.get_ticks_msec()
	gravar()
	recarregar.call()


## A pessoa disse de quem é a fazenda achada. Texto do erro, ou vazio se deu certo.
func responder(minha: bool) -> String:
	var a := achada
	if minha and a.ligada:
		achada = {}
		_levar()
	elif minha:
		return await _ligar(a.chave)      # ligado, os arquivos vêm sozinhos
	else:
		if a.ligada:      # a versão antiga juntou sem perguntar: esta conta ganha um jogador só dela, e o outro volta a esperar o dono
			var e := await _ligar(chave)
			if e != "":
				return e
			for fim: String in ["", ".copia"]:
				var c := ConfigFile.new()
				if c.load(_comum[0] + fim) == OK:
					c.set_value("jogador", "conta", "")
					c.set_value("jogador", "acesso_de", "")
					c.save(_comum[0] + fim)
		recusou = a.jogador
		achada = {}
		gravar()
	return ""


func _acertar_conta() -> void:
	_espera_conta = Dados.SINAL_DE_NOVO_S
	_ligando = true
	if acesso != "":
		await _ligar()
	else:
		await _sair_da_conta()
	_ligando = false
	mudou.emit()


## Texto do erro, ou vazio se deu certo. com: a chave do jogador que passa a ser o da conta, se a pessoa escolheu.
func _ligar(com := "") -> String:
	var c := {"acesso": acesso, "chave": chave if com == "" else com}
	if com != "":
		c.usar = "este"
	var r := await _pedir("/conta", c)
	if r.codigo == 404:
		_sem_contas = true
	if r.codigo != 200:
		return r.dados.get("erro", "Sem internet: não consegui entrar na conta")
	if conta == "" and gaveta == "" and FileAccess.file_exists(arquivo):      # como era antes da conta, para o caso de algo dar errado
		DirAccess.copy_absolute(arquivo, arquivo + ".sem_conta")
	var mesmo: bool = r.dados.jogador == jogador()
	conta = r.dados.jogador
	acesso_de = acesso.sha256_text()
	outro = r.dados.get("outro", "")
	if not mesmo:
		_vestir(r.dados.nome, int(r.dados.porta))
	elif r.dados.nome != "":
		nome = r.dados.nome
	if nome != "":
		perdeu = false
	_ligou_em = Time.get_ticks_msec()
	gravar()
	_espera_envio = 0.0
	_ver_guardada()
	return ""


## Saiu da conta pelo lançador: volta o jogador deste computador. Se ele é o da conta, começa um novo.
func _sair_da_conta() -> void:
	var r := await _pedir("/recuperar", {"chave": chave})
	if r.codigo == 200:
		conta = ""
		_vestir(r.dados.nome, int(r.dados.porta))
		gravar()
	elif r.codigo == 401 or r.codigo == 404:
		novo_jogador()


## O nome de usuário com que este jogo abriu, ou vazio.
func usuario() -> String:
	return _usuario


## O lançador pode já ter entrado em outra conta com este jogo aberto: a entrada dela fica.
func _esquecer_acesso() -> void:
	var j := JSON.new()
	if FileAccess.file_exists(conta_em) and (j.parse(FileAccess.get_file_as_string(conta_em)) != OK or not j.data is Dictionary or str(j.data.get("acesso", "")) == acesso):
		DirAccess.remove_absolute(conta_em)


## Sair pelo menu do jogo. A partida vai para a conta antes; sem internet, ela continua neste computador e vai quando a pessoa entrar de novo.
func deixar_conta() -> void:
	nuvem._fechando = true
	await get_tree().process_frame
	_apagar_o_mundo()
	await fechar_a_porta()
	await nuvem._ultima()
	await esperar_despedida(nuvem.FECHAR_S)
	await _avisar_site("/api/sair", {"acesso": acesso})      # se não chegar, dá para desligar em Minha conta
	_esquecer_acesso()
	nuvem._fechando = false
	var l := lancador()
	if l != "" and OS.create_process(l, []) > 0:
		get_tree().quit()
		return
	_apagar_o_mundo()      # daqui em diante, os arquivos já não são os desta conta
	TelaAberto.soltar()
	visita = {}
	meu_inicio = 0.0
	voltou = false
	carregar()
	recarregar.call()


func _avisar_site(rota: String, corpo: Dictionary) -> void:
	if site == "":
		return
	var h := HTTPRequest.new()
	h.timeout = 4.0
	h.use_threads = true
	h.max_redirects = 0
	add_child(h)
	if h.request(site + rota, ["Content-Type: application/json"], HTTPClient.METHOD_POST, JSON.stringify(corpo)) == OK:
		await h.request_completed
	h.queue_free()


func _vestir(n: String, p: int) -> void:
	nome = n
	porta = p
	senha_porta = ""
	senha_foi = p == 2      # o servidor continua com ela
	respondeu = n != ""
	mapa_em = 0.0
	outro = "" if conta == "" else outro


## O jogador de antes continua com quem tem a conta dele.
func novo_jogador() -> void:
	chave = Crypto.new().generate_random_bytes(32).hex_encode()
	acesso = ""
	acesso_de = ""
	conta = ""
	presa = ""
	metrica = false
	passos = false
	soube_passos = false
	tirar_passos = false
	Registro.esquecer()
	_vestir("", 0)
	_esquecer_chave()


func _esquecer_chave() -> void:
	gravar()
	gravar()      # nem na cópia fica a chave de antes
	if FileAccess.file_exists(arquivo + ".sem_conta"):
		DirAccess.remove_absolute(arquivo + ".sem_conta")


## A conta já tinha um jogador e este computador, outro.
func ficar_com(este: bool) -> String:
	if este:
		var e := await _ligar(chave)
		if e != "":
			return e
	outro = ""
	gravar()
	return ""


## Quem está na conta não mostra a chave.
func assinar(corpo: Dictionary) -> Dictionary:
	if not na_conta() or corpo.has("acesso") or corpo.get("chave", "") != chave:
		return corpo
	corpo = corpo.merged({"acesso": acesso})
	corpo.erase("chave")
	return corpo


# ------------------------------------------------------------------ os dois modos (ficha 10)

const MODOS := {"livre": "Modo livre", "corrida": "Speed run"}

## Antes de a fazenda abrir: qual é a do modo jogado por último. A de quem já jogava ganha o modo dela: quem ainda corre até a meta
## segue no Speed run, com o mesmo cronômetro, e quem já a bateu passa para o Modo livre, com a mesma patente.
func acertar_modo() -> void:
	com_modos = sabe_modos and not falta_entrar()
	if not com_modos:
		return
	var de_antes := Nuvem.resumo(Salvo.do_disco(Salvo.caminho("corrida")))
	var tinha := modo
	if not de_antes.is_empty() and de_antes.modo == "" and (de_antes.fim or de_antes.fat >= Dados.META) and Salvo.do_disco(Salvo.caminho("livre")).is_empty() and Salvo.levar_ao_livre():
		if FileAccess.file_exists(nuvem.anota("corrida")):
			DirAccess.rename_absolute(nuvem.anota("corrida"), nuvem.anota("livre"))      # no servidor ela muda de vaga com o mesmo número
		modo = "livre"
	elif modo == "":
		modo = "corrida" if not de_antes.is_empty() else "livre" if not Salvo.do_disco(Salvo.caminho("livre")).is_empty() else ""
	Salvo.arquivo = Salvo.caminho(modo)
	if modo != tinha:
		estreou_modos = true
		gravar()


## A fazenda de um modo, para mostrar antes de abrir: a que está aberta, a deste computador ou a da conta. Vazio se não há.
func fazenda_em(m: String) -> Dictionary:
	if m == modo and is_instance_valid(mundo) and not mundo.visitando and Partida.tempo > 0.0:
		return {"fat": Partida.faturamento, "tempo": Partida.tempo, "cronometro": Partida.cronometro(), "fim": Partida.tempo_final > 0.0, "fora": Partida.fora != "" or Partida.mudou_versao}
	var d := Nuvem.resumo(Salvo.do_disco(Salvo.caminho(m)))
	if not d.is_empty():
		d.cronometro = d.tempo_final if d.fim else maxf(d.tempo, relogio.call() - d.inicio) if d.inicio > 0.0 else d.tempo
		return d
	return nuvem.na_conta.get(m, {}) if na_conta() else {}


## Guarda a fazenda aberta e abre a do outro modo. Ela continua trabalhando, como com o jogo fechado. Texto do erro, ou vazio.
func trocar_modo(m: String) -> String:
	if Partida.tempo > 0.0 and not mundo._apagada and not mundo.salvar():
		return "Não consegui salvar a sua fazenda. Veja se há espaço no disco"
	mundo._apagada = true      # o que vai para a conta é este arquivo: outro, gravado agora, ficaria à frente dela
	await nuvem._ultima()
	_abrir_modo(m)
	return ""


func _abrir_modo(m: String) -> void:
	var responde := nuvem._viu and nuvem._falhou == ""
	_apagar_o_mundo()
	mundo.sala.sair()
	modo = m
	Salvo.arquivo = Salvo.caminho(m)
	gravar()
	if na_conta() and (responde or Salvo.do_disco(Salvo.arquivo).is_empty()):      # a da conta pode ser mais nova, ou a única: espera a resposta
		_estreia = true
		_ligou_em = Time.get_ticks_msec()
	direto = true
	recarregar.call()


## A fazenda da corrida passa para o Modo livre, sem volta. A que estava lá deixa de aparecer. Texto do erro, ou vazio se deu certo.
func levar_ao_livre() -> String:
	if not mundo.salvar():
		return "Não consegui salvar a sua fazenda. Veja se há espaço no disco"
	await nuvem.desocupar()
	_apagar_o_mundo()
	if not Salvo.levar_ao_livre():
		mundo._apagada = false
		return "Não consegui levar a fazenda. Veja se há espaço no disco. Ela continua aqui"
	nuvem.levou()
	foi_ao_livre = true
	_abrir_modo("livre")
	return ""


## Apaga a fazenda aberta e começa outra no mesmo modo, ou abre a do outro.
func apagar_fazenda(depois := modo) -> void:
	await nuvem.desocupar()
	_apagar_o_mundo()
	Salvo.apagar()
	if com_modos:
		nuvem.apagou(modo)
		_abrir_modo(depois)
	else:
		recarregar.call()


# ------------------------------------------------------------------ jogador

## O arquivo aberto e quanto ele vale: 2 inteiro, 1 de antes da 0.18 ou cortado depois da chave, 0 perdido.
static func _ler_jogador(caminho: String) -> Array:
	var c := ConfigFile.new()
	if not FileAccess.file_exists(caminho) or c.load(caminho) != OK or str(c.get_value("jogador", "chave", "")).length() != 64:
		return [ConfigFile.new(), 0]
	return [c, 2 if c.get_value("jogador", "inteiro", false) else 1]


## Se o arquivo estragou, vale a cópia.
static func _lido(caminho: String) -> Array:
	var lido := _ler_jogador(caminho)
	if lido[1] < 2:
		var copia := _ler_jogador(caminho + ".copia")
		if copia[1] > lido[1]:
			lido = copia
	return lido


func carregar() -> void:
	_ver_conta()
	_abrir_gaveta()
	achada = {}
	var lido := _lido(arquivo)
	if gaveta != "" and lido[1] == 0:      # conta nova aqui: do computador, só o que é do aparelho
		var do_computador := _lido(_comum[0])[0] as ConfigFile
		for k: String in ["aparelho", "volume_voz", "volume_sons", "minima", "site", "sabe_ausente", "sabe_modos"]:
			if do_computador.has_section_key("jogador", k):
				(lido[0] as ConfigFile).set_value("jogador", k, do_computador.get_value("jogador", k))
	perdeu = lido[1] == 0 and (FileAccess.file_exists(arquivo) or FileAccess.file_exists(arquivo + ".copia"))
	if perdeu and FileAccess.file_exists(arquivo):
		DirAccess.copy_absolute(arquivo, arquivo + ".defeito")
	var c: ConfigFile = lido[0]
	chave = c.get_value("jogador", "chave", "")
	nome = c.get_value("jogador", "nome", "")
	metrica = c.get_value("jogador", "metrica", false)
	respondeu = c.get_value("jogador", "respondeu", false)
	mapa = c.get_value("jogador", "mapa", true)
	soube_mapa = c.get_value("jogador", "soube_mapa", false)
	tirar_mapa = c.get_value("jogador", "tirar_mapa", false)
	mapa_em = c.get_value("jogador", "mapa_em", 0.0)
	passos = c.get_value("jogador", "passos", false)
	soube_passos = c.get_value("jogador", "soube_passos", false)
	tirar_passos = c.get_value("jogador", "tirar_passos", false)
	Registro.abrir()
	cara = clampi(c.get_value("jogador", "cara", 0), 0, Dados.PERSONAGENS - 1)
	porta = clampi(c.get_value("jogador", "porta", 0), 0, 2)
	senha_porta = c.get_value("jogador", "senha_porta", "")
	senha_foi = c.get_value("jogador", "senha_foi", false)
	soube_porta = c.get_value("jogador", "soube_porta", false)
	voz = c.get_value("jogador", "voz", false)
	respondeu_voz = c.get_value("jogador", "respondeu_voz", false)
	microfone = c.get_value("jogador", "microfone", true)
	volume_voz = clampf(c.get_value("jogador", "volume_voz", 1.0), 0.0, 2.0)
	volume_sons = clampf(c.get_value("jogador", "volume_sons", 0.8), 0.0, 1.0)
	aparelho = c.get_value("jogador", "aparelho", "")
	mudos = c.get_value("jogador", "mudos", {})
	compra = c.get_value("jogador", "compra", "")
	minima = c.get_value("jogador", "minima", "")
	site = c.get_value("jogador", "site", "")
	sabe_ausente = sabe_ausente or c.get_value("jogador", "sabe_ausente", false)      # é do servidor, e não de quem joga: trocar de conta não apaga
	sabe_modos = sabe_modos or c.get_value("jogador", "sabe_modos", false)
	modo = c.get_value("jogador", "modo", "")
	Salvo.arquivo = Salvo.caminho(modo)
	if chave.length() != 64:
		chave = Crypto.new().generate_random_bytes(32).hex_encode()
	conta = c.get_value("jogador", "conta", "")
	acesso_de = c.get_value("jogador", "acesso_de", "")
	outro = c.get_value("jogador", "outro", "")
	recusou = c.get_value("jogador", "recusou", "")
	_estreia = gaveta != "" and conta == ""
	if gaveta != "" and na_conta():
		_ver_guardada()


func gravar() -> void:
	var c := ConfigFile.new()
	for k: String in ["modo", "sabe_modos", "chave", "nome", "metrica", "respondeu", "mapa", "soube_mapa", "tirar_mapa", "mapa_em", "passos", "soube_passos", "tirar_passos", "cara", "porta", "senha_porta", "senha_foi", "soube_porta", "voz", "respondeu_voz", "microfone", "volume_voz", "volume_sons", "aparelho", "mudos", "compra", "minima", "site", "sabe_ausente", "conta", "acesso_de", "outro", "recusou"]:
		c.set_value("jogador", k, get(k))
	c.set_value("jogador", "inteiro", true)      # o último: se falta, o arquivo foi cortado
	_trocar_arquivo(c.encode_to_text())
	mudou.emit()


## O novo só toma o lugar do anterior depois de pronto, e o anterior fica como cópia. A chave é o que prova de quem é o nome.
func _trocar_arquivo(texto: String) -> bool:
	var f := FileAccess.open(arquivo + ".novo", FileAccess.WRITE)
	if not f:
		return false
	f.store_string(texto)
	f.flush()
	f.close()
	if _ler_jogador(arquivo + ".novo")[1] < 2:
		return false
	var vale: int = _ler_jogador(arquivo)[1]
	if vale > 0 and vale >= _ler_jogador(arquivo + ".copia")[1]:      # um arquivo cortado não toma o lugar da cópia boa
		DirAccess.rename_absolute(arquivo, arquivo + ".copia")
	return DirAccess.rename_absolute(arquivo + ".novo", arquivo) == OK


## O que o jogador guarda para levar o nome a outro computador. Quem tem o código é o dono do nome.
func codigo() -> String:
	return "WHEY-" + chave.to_upper()


## Troca o jogador deste computador pelo dono do código. Texto do erro, ou vazio se deu certo.
func recuperar(texto: String) -> String:
	var limpo := texto.strip_edges().to_lower().trim_prefix("whey-")
	for x in [" ", "-", "\n", "\t", "\r"]:
		limpo = limpo.replace(x, "")
	if limpo.length() != 64 or not limpo.is_valid_hex_number():
		return "Este código está incompleto. Ele começa com WHEY- e tem mais 64 letras e números"
	var r := await _pedir("/recuperar", {"chave": limpo})
	if r.codigo != 200:
		return "O servidor ainda não tem esta função. Tente mais tarde" if r.dados.get("erro", "") == "não existe" else r.dados.get("erro", "Sem internet: não consegui conferir o código")
	if na_conta():      # o dono do código passa a ser o jogador da conta
		var e := await _ligar(limpo)
		if e != "":
			return e
	chave = limpo
	presa = ""
	nome = r.dados.nome
	porta = int(r.dados.porta)
	senha_porta = ""
	senha_foi = porta == 2      # o servidor continua com ela
	respondeu = true
	soube_mapa = true
	soube_porta = true
	perdeu = false
	gravar()
	gravar()      # a cópia também passa a ser deste jogador
	_espera_envio = 0.0
	return ""


func definir_mapa(liga: bool) -> void:
	mapa = liga
	soube_mapa = true
	tirar_mapa = not liga
	mapa_em = 0.0
	_espera_mapa = Dados.MAPA_PRIMEIRO_S if liga else 0.0
	gravar()


func definir_voz(liga: bool) -> void:
	voz = liga
	respondeu_voz = true
	gravar()


## O número público do jogador, que o servidor também calcula a partir da chave.
func jogador() -> String:
	return conta if conta != "" else chave.sha256_text().left(24)


## Texto do erro, ou vazio se deu certo.
func escolher(novo_nome: String, aceita: bool) -> String:
	if novo_nome != nome:
		var r := await _pedir("/nome", {"chave": chave, "nome": novo_nome})
		if r.codigo != 200:
			return r.dados.get("erro", "Sem internet: não consegui guardar o nome")
		nome = r.dados.nome
	metrica = aceita
	respondeu = true
	soube_mapa = true
	gravar()
	_espera_envio = 0.0      # um tempo que esperava pelo nome pode ir agora
	return ""


func sem_ranking(aceita: bool) -> void:
	metrica = aceita
	respondeu = true
	soube_mapa = true
	gravar()


func apagar_dados() -> String:
	while _mapa_indo or _passos_indo:      # senão ele chegaria depois de tudo apagado
		await get_tree().process_frame
	_espera_mapa = INF
	_espera_passos = Dados.PASSOS_S
	var r := await _pedir("/apagar", {"chave": chave})
	if r.codigo != 200:
		_espera_mapa = Dados.MAPA_PRIMEIRO_S
		return r.dados.get("erro", "Sem internet: não consegui apagar")
	for f in DirAccess.get_files_at(pasta) if DirAccess.dir_exists_absolute(pasta) else PackedStringArray():
		DirAccess.remove_absolute(pasta.path_join(f))
	if not na_conta():      # o da conta continua sendo dela, vazio
		chave = Crypto.new().generate_random_bytes(32).hex_encode()
	nome = ""
	metrica = false
	passos = false
	soube_passos = true
	tirar_passos = false
	Registro.esquecer()
	mapa = false
	tirar_mapa = false
	mapa_em = 0.0
	porta = 0
	senha_porta = ""
	senha_foi = false
	_esquecer_chave()
	return ""


# ------------------------------------------------------------------ partida em andamento

func abriu(m: Node3D, salva: bool) -> void:
	mundo = m
	_salto = salva
	_espera = 0.0
	_caiu = false
	_espera_mapa = clampf(mapa_em + Dados.MAPA_S - relogio.call(), Dados.MAPA_PRIMEIRO_S, Dados.MAPA_S)
	_metrica_em = 0.0
	resultado = ""


## Com nome, vale para o ranking. Sem nome, ou em partida de outra versão, só envia algo quem aceitou as métricas.
func _envia() -> bool:
	# ao sair de uma visita, a partida na memória ainda é a do vizinho até a minha fazenda abrir: ela não é minha para mandar
	return ligada() and respondeu and visita.is_empty() and not Partida.visitando and Partida.modo != "livre" and (metrica or (nome != "" and Partida.fora == "" and not Partida.mudou_versao))


## Para o menu.
func estado_metricas() -> String:
	if not ligada():
		return ""
	if not metrica:
		return "Métricas desligadas. Para ligar: Ranking e dados"
	if _caiu:
		return "Métricas: sem internet"
	return "Métricas: ainda não enviadas. Leva até 2 minutos de jogo" if _metrica_em <= 0.0 else "Métricas ligadas. Último envio: %d s atrás" % maxf(0.0, relogio.call() - _metrica_em)


func _process(_dt: float) -> void:
	var agora: float = relogio.call()
	var d := maxf(0.0, agora - _antes) if _antes > 0.0 else 0.0
	_antes = agora
	if not ligada():
		return
	_espera_versao -= d
	if _espera_versao <= 0.0:
		_ver_versao()
	_espera_conta -= d
	if _espera_conta <= 0.0 and not _ligando and _falta_conta():
		_acertar_conta()
	_espera_envio -= d
	if _espera_envio <= 0.0:
		_espera_envio = Dados.SINAL_S
		_enviar_guardados()
	if tirar_mapa and not _mapa_indo:
		_espera_mapa -= d
		if _espera_mapa <= 0.0:
			_tirar_mapa()
	_espera_passos -= d
	if _espera_passos <= 0.0:
		_mandar_passos()
	if not Partida.jogando or d > 5.0 or Partida.pondo_em_dia:       # na tela de início, o computador dormiu, ou a fazenda ainda está alcançando o relógio
		return
	_quadros += 1
	_quadros_s += d
	Registro.olhar()
	_espera -= d
	if Partida.atraso() > Dados.EM_DIA_S and pode_ausente():      # a fazenda vai alcançar o relógio agora: o sinal espera, para ir com a conta certa
		return
	if _espera <= 0.0 and not _ocupado and Partida.tempo_final <= 0.0 and _envia():
		_sinal()
	if mapa and soube_mapa and visita.is_empty() and not Partida.visitando and not _mapa_indo and not _sem_mapas:
		_espera_mapa -= d
		if _espera_mapa <= 0.0:
			_mandar_mapa()


## O mapa da fazenda, para o mentor comparar com as outras. O servidor guarda sem o nome.
func _mandar_mapa() -> void:
	_espera_mapa = Dados.MAPA_PRIMEIRO_S
	if mundo.pecas.is_empty():
		return
	_mapa_indo = true
	var c: Dictionary = mundo.sala._retrato()
	c.merge({"chave": chave, "versao": versao(), "fat": roundi(Partida.faturamento), "ppm": Partida.potes_por_minuto(), "gargalo": mundo.gargalo()})
	var r := await _pedir("/mapa", c)
	_mapa_indo = false
	_sem_mapas = r.codigo == 404
	if r.codigo == 200 and not tirar_mapa:
		_espera_mapa = Dados.MAPA_S
		mapa_em = relogio.call()
		gravar()


func _tirar_mapa() -> void:
	_mapa_indo = true
	_espera_mapa = Dados.MAPA_PRIMEIRO_S
	var r := await _pedir("/mapa", {"chave": chave, "tirar": true})
	_mapa_indo = false
	if (r.codigo == 200 or r.codigo == 404) and tirar_mapa:
		tirar_mapa = false
		gravar()


func _corpo() -> Dictionary:
	var c := {"chave": chave, "partida": Partida.numero, "versao": Partida.versao, "tempo": roundi(Partida.cronometro() * 1000.0), "jogo": roundi(Partida.tempo * 1000.0), "fat": roundi(Partida.faturamento), "salto": true}      # salto: só o servidor de antes da 0.15 lê
	if Partida.ausente > 0.0:      # o quanto disso a fazenda andou sem o jogador, desde o começo da partida
		c.ausente = roundi(Partida.ausente * 1000.0)
	# partida de outra versão: o 1º sinal só apresenta a partida, para não contar pontos antigos como se fossem de agora
	if metrica and not (_salto and Partida.mudou_versao):
		c.metrica = {"gargalo": mundo.gargalo(), "produtos": mundo.produtos.size(), "skills": Partida.skills_na_rede(sem_manutencao)}
		if _quadros_s > 1.0:
			c.metrica.fps = snappedf(_quadros / _quadros_s, 0.1)
	return c


func _sinal() -> void:
	_ocupado = true
	var c := _corpo()
	var r := await _pedir("/sinal", c)
	_ocupado = false
	if c.partida != Partida.numero:
		return
	_espera = Dados.SINAL_S if r.codigo == 200 else Dados.SINAL_DE_NOVO_S
	if r.codigo == 200:
		if r.dados.has("tempo") and Partida.tempo_final <= 0.0:      # quem manda no cronômetro é o relógio do servidor
			Partida.inicio = relogio.call() - r.dados.tempo / 1000.0
		_salto = false
		_quadros = 0
		_quadros_s = 0.0
		_caiu = false
		if c.has("metrica"):
			_metrica_em = relogio.call()
		if not r.dados.get("vale", true) and Partida.fora == "" and not Partida.mudou_versao:
			Partida.fora = r.dados.motivo
			if nome != "":
				Partida.aviso.emit("Esta partida saiu do ranking: " + MOTIVOS.get(Partida.fora, "") + ". Ela continua normalmente")
	elif not _caiu:
		_caiu = true
		if nome != "" and not Partida.mudou_versao:
			Partida.aviso.emit("Sem internet. Até 10 minutos assim ainda valem para o ranking")


# ------------------------------------------------------------------ registro das ações

func definir_passos(liga: bool) -> void:
	passos = liga
	soube_passos = true
	tirar_passos = not liga
	if not liga:
		Registro.esquecer()
	_espera_passos = Dados.PASSOS_S if liga else 0.0
	gravar()


## Em segundo plano. Se falhar, tenta de novo mais tarde, e o jogo nem percebe.
func _mandar_passos() -> void:
	if _passos_indo:
		return
	_espera_passos = Dados.PASSOS_S
	Registro.guardar()
	if not sabe_passos or parada() or not (passos or tirar_passos):
		return
	_passos_indo = true
	if tirar_passos:
		var r := await _pedir("/passos", {"chave": chave, "tirar": true})
		if r.codigo == 200 and tirar_passos:
			tirar_passos = false
			gravar()
	while passos and not Registro.proximo().is_empty():
		var indo: Dictionary = Registro.lote
		var r := await _pedir("/passos", indo.merged({"chave": chave}))
		if not is_same(indo, Registro.lote):      # desligou ou trocou de conta no meio
			break
		if not r.codigo in [200, 400, 413]:      # 400 e 413: não vai passar nunca, então não insiste
			break
		Registro.chegou()
	Registro.guardar()
	_passos_indo = false


# ------------------------------------------------------------------ fim da partida

func _venceu() -> void:
	if not _envia() or Partida.mudou_versao:
		return
	var c := _corpo()
	c.merge({"skills": Partida.skills_na_rede(sem_manutencao), "planta": mundo.planta()})
	if conta != "":
		c.conta = conta
	# guardado primeiro, e assinado: se a internet cair agora, segue depois
	DirAccess.make_dir_recursive_absolute(pasta)
	var f := FileAccess.open(pasta.path_join(Partida.numero), FileAccess.WRITE)
	if f:
		f.store_buffer(Salvo.selar(c))
		f.close()
	if Partida.fora == "" and nome != "":
		resultado = "Enviando o seu tempo para o ranking mundial..."
	while _enviando:
		await get_tree().process_frame
	await _enviar(pasta.path_join(Partida.numero), c)


func _enviar_guardados() -> void:
	if _enviando or not DirAccess.dir_exists_absolute(pasta):
		return
	for n in DirAccess.get_files_at(pasta):
		var c := Salvo.abrir_selo(FileAccess.get_file_as_bytes(pasta.path_join(n)))
		if c.is_empty():
			DirAccess.remove_absolute(pasta.path_join(n))
		elif not _enviando:
			await _enviar(pasta.path_join(n), c)


func _enviar(caminho: String, c: Dictionary) -> void:
	var de: String = c.get("conta", "")
	c = c.duplicate()
	c.erase("conta")
	if na_conta() and conta == (de if de != "" else str(c.chave).sha256_text().left(24)):
		c.erase("chave")
		c.acesso = acesso
	elif de != "" or _falta_conta():      # espera o dono dele entrar de novo
		return
	_enviando = true
	var r := await _pedir("/fim", c)
	_enviando = false
	var motivo: String = r.dados.get("motivo", "")
	if (r.codigo == 200 and motivo != "nome") or (r.codigo >= 400 and r.codigo < 429 and r.codigo != 401):
		DirAccess.remove_absolute(caminho)
	if nome != "":
		resultado = _texto_resultado(r, motivo)
	mudou.emit()


func _texto_resultado(r: Dictionary, motivo: String) -> String:
	if r.codigo == 200 and r.dados.vale:
		var lugar: int = r.dados.posicao
		if not r.dados.melhor:
			return "O seu melhor tempo no ranking continua sendo %s" % Dados.relogio(r.dados.tempo / 1000.0)
		return ("Você está em %dº lugar no mundo!" % lugar if lugar > 0 else "Tempo guardado no ranking mundial, fora dos 100 primeiros") + "   Veja com [TAB]"
	if r.codigo == 200:
		return "Este tempo não entrou no ranking: " + MOTIVOS.get(motivo, motivo)
	if r.codigo == 401:
		return "Entre na sua conta pelo lançador para enviar este tempo. Ele está guardado"
	if r.codigo >= 400 and r.codigo < 429:
		return "O servidor não aceitou este tempo"
	return "Sem internet agora. O seu tempo está guardado e será enviado depois"


# ------------------------------------------------------------------ consulta

## Os 100 melhores com as regras de agora. Vazio se não deu para abrir.
func ranking() -> Dictionary:
	var r := await _pedir("/ranking?versao=%s&jogador=%s" % [Dados.REGRAS, jogador()])
	return r.dados if r.codigo == 200 else {}


func registro(reg: String) -> Dictionary:
	var r := await _pedir("/registro?reg=" + reg)
	return r.dados if r.codigo == 200 else {}


# ------------------------------------------------------------------ fazendas dos outros

## As fazendas abertas, com as que têm gente primeiro. Com nome, só a daquele jogador. {"erro": ...} se não deu.
func fazendas(procura := "") -> Dictionary:
	var r := await _pedir("/fazendas" + ("?nome=" + procura.uri_encode() if procura != "" else ""))
	return ou_erro(r, "Sem internet: não consegui abrir a lista")


## Pede para entrar. {"toca": true} enquanto o dono não atende a campainha.
func ver_fazenda(quem: String, senha := "") -> Dictionary:
	var c := {"chave": chave, "dono": quem}
	if senha != "":
		c.senha = senha
	var r := await _pedir("/entrar", c)
	if r.codigo == 404 and r.dados.get("erro", "") == "não existe":      # servidor de antes da 0.15
		r = await _pedir("/fazenda?jogador=" + quem)
	var d := ou_erro(r, "Sem internet: não consegui entrar")
	if d.has("planta"):      # os números chegam como decimais
		for k: String in ["planta", "vacas"]:
			d[k] = d[k].map(func(n: float) -> int: return int(n))
		for k: String in ["fat", "missao", "v"]:
			d[k] = int(d[k])
		d.vivo_em = d.v / 1000.0      # quando o dono mandou esta produção, pelo relógio do servidor
	return d


func ou_erro(r: Dictionary, sem_internet: String) -> Dictionary:
	if r.codigo == 200:
		return r.dados
	# um servidor antigo ainda não conhece as visitas
	return {"erro": "O servidor ainda não tem as visitas. Tente mais tarde" if r.codigo == 404 and r.dados.get("erro", "") == "não existe" else r.dados.get("erro", sem_internet)}


## Guarda a minha partida e entra na fazenda de outro. Texto do erro, ou vazio se deu certo.
func visitar(quem: String, senha := "") -> String:
	if nome == "":
		return "Escolha um nome primeiro"
	batendo = quem
	var d := await ver_fazenda(quem, senha)
	var ate := Time.get_ticks_msec() + int(Dados.CAMPAINHA_S * 1000.0)
	while d.has("toca") and batendo == quem and Time.get_ticks_msec() < ate:
		await get_tree().create_timer(2.0).timeout
		if batendo == quem:
			d = await ver_fazenda(quem)
	var desistiu := batendo != quem
	batendo = ""
	if desistiu:
		return "Você parou de tocar"
	if d.has("toca"):
		return "Ninguém atendeu a campainha"
	if d.has("erro"):
		return d.erro
	if visita.is_empty() and Partida.tempo > 0.0 and not mundo.salvar():
		return "Não consegui salvar a sua partida. Veja se há espaço no disco"
	await mundo.sala.despedir()
	lembrar_visita()
	if visita.is_empty():
		meu_inicio = Partida.inicio if Partida.tempo > 0.0 and Partida.corre() else 0.0
	mundo.sala.sair()
	Registro.anotar("visitou")
	visita = com_o_que_vi(d)
	recarregar.call()
	return ""


const VISTAS_MAX := 20

## Guarda, só enquanto o jogo está aberto, a produção da fazenda de onde a visita está saindo.
func lembrar_visita() -> void:
	if visita.is_empty() or not is_instance_valid(mundo) or not mundo.visitando:
		return
	vistas.erase(visita.jogador)
	vistas[visita.jogador] = {"v": mundo.sala._v, "de": mundo.sala._retrato(), "vivo": Vivo.fotografar(mundo), "quando": agora()}
	if vistas.size() > VISTAS_MAX:
		vistas.erase(vistas.keys()[0])


## Vale o que o dono mandou. Se ele não mandou nada desde a última visita, vale o que eu já tinha visto depois disso.
func com_o_que_vi(d: Dictionary) -> Dictionary:
	var antes: Dictionary = vistas.get(d.jogador, {})
	if antes.is_empty() or (d.has("vivo") and int(antes.v) != int(d.v)):
		return d
	return d.merged({"vivo": antes.vivo, "vivo_de": antes.de, "vivo_em": antes.quando}, true)


## O jogo vai fechar: as visitas continuam vendo a produção como ela está agora.
func fechar_a_porta() -> void:
	Registro.sair()
	_ultimos_passos()
	if is_instance_valid(mundo) and mundo.sala:
		await mundo.sala.despedir()


## As últimas ações vão junto com a despedida. Se não der tempo, ficam no arquivo e vão da próxima vez.
func _ultimos_passos() -> void:
	_despedindo += 1
	await _mandar_passos()
	_despedindo -= 1


func esperar_despedida(seg: float) -> void:
	var ate := Time.get_ticks_msec() + seg * 1000.0
	while _despedindo > 0 and Time.get_ticks_msec() < ate:
		await get_tree().process_frame


## A última notícia da minha fazenda, quando eu saio dela.
func despedida(c: Dictionary) -> void:
	_despedindo += 1
	var r := await _pedir("/fazenda", c)
	_despedindo -= 1
	if r.codigo == 200 and c.has("senha") and c.senha == senha_porta and c.chave == chave:
		senha_foi = true
		gravar()


func voltar() -> void:
	lembrar_visita()
	mundo.sala.sair()
	visita = {}
	meu_inicio = 0.0
	voltou = true
	Registro.anotar("voltou")
	recarregar.call()


## Quem entra na minha fazenda: 0 qualquer um, 1 quem toca a campainha e eu aceito, 2 quem sabe a senha.
## Texto do erro, ou vazio se deu certo.
func definir_porta(qual: int, senha := "") -> String:
	senha = senha.strip_edges()
	if qual == 2 and senha.length() < 5:
		return "A senha precisa ter de 5 a 20 letras ou números"
	var antes := [porta, senha_porta, senha_foi]
	porta = qual
	if qual == 2:
		senha_porta = senha
		senha_foi = false
	if visita.is_empty():      # numa visita, vale quando o dono voltar
		var e: String = await mundo.sala.publicar_agora()
		if e != "":
			porta = antes[0]
			senha_porta = antes[1]
			senha_foi = antes[2]
			return e
	gravar()
	return ""


## Codigo 0 = não chegou ao servidor.
func _pedir(rota: String, corpo = null) -> Dictionary:
	var nada := {"codigo": 0, "dados": {}}
	if not ligada() or velha() and rota not in ["/site", "/fim", "/apagar"]:
		return nada
	if corpo is Dictionary and rota != "/fim":      # o tempo guardado já vem assinado por quem o fez
		if parada() and not (rota == "/conta" or rota == "/recuperar" and (_ligando or presa != "")):
			return {"codigo": 0, "dados": {"erro": presa if presa != "" else "Entrando na sua conta. Tente de novo em alguns segundos"}}
		corpo = assinar(corpo)
	var h := HTTPRequest.new()
	h.timeout = limite
	h.use_threads = true
	h.max_redirects = 0
	h.body_size_limit = 4_000_000
	add_child(h)
	var cab := cabecalhos()
	if relogio.get_object() != Time:
		cab.append("X-Agora: %.3f" % relogio.call())
	var r := nada
	var saiu: float = relogio.call()
	if h.request(servidor + rota, cab, HTTPClient.METHOD_GET if corpo == null else HTTPClient.METHOD_POST, "" if corpo == null else JSON.stringify(corpo)) == OK:
		var v: Array = await h.request_completed
		if v[0] == HTTPRequest.RESULT_SUCCESS:
			# o que não é resposta do servidor (página de login de um Wi-Fi, por exemplo) vale como sem internet
			var j := JSON.new()
			if j.parse((v[3] as PackedByteArray).get_string_from_utf8()) == OK and j.data is Dictionary:
				r = {"codigo": v[1], "dados": j.data}
				_acertar_relogio(v[2], saiu)
	h.queue_free()
	conferir(r, rota)
	return r


## Toda resposta traz a hora do servidor, com precisão de 1 segundo. Diferença pequena é só o caminho da resposta.
func _acertar_relogio(cab: PackedStringArray, saiu: float) -> void:
	if relogio.get_object() != Time:      # nos testes, o relógio é outro
		return
	for l: String in cab:
		if l.to_lower().begins_with("date:"):
			var p := l.substr(5).strip_edges().split(" ", false)      # Wed, 30 Dec 2026 12:34:56 GMT
			var mes := ["jan", "feb", "mar", "apr", "may", "jun", "jul", "aug", "sep", "oct", "nov", "dec"].find(p[2].to_lower()) + 1 if p.size() >= 5 else 0
			var hms := p[4].split(":") if mes > 0 else PackedStringArray()
			if hms.size() == 3:
				var la := Time.get_unix_time_from_datetime_dict({"year": p[3].to_int(), "month": mes, "day": p[1].to_int(), "hour": hms[0].to_int(), "minute": hms[1].to_int(), "second": hms[2].to_int()})
				var novo: float = la + 0.5 - (saiu + relogio.call()) / 2.0
				if absf(novo - desvio) > 1.5:
					desvio = novo
			return


## Vão em todo pedido: sem a versão, o servidor recusa.
func cabecalhos() -> PackedStringArray:
	return ["Content-Type: application/json", "X-Jogo: " + versao()]


## O servidor não aceita mais esta versão do jogo.
func conferir(r: Dictionary, rota := "") -> void:
	if r.codigo == 401 and rota != "/fim" and presa == "":
		if r.dados.get("acesso", true) == false:
			presa = "Este computador saiu da sua conta. Entre de novo pelo lançador"
			_esquecer_acesso()
		elif r.dados.get("conta", false) and rota != "/recuperar":
			presa = "Este jogador é de uma conta. Entre nela pelo lançador"
		if presa != "":
			Partida.aviso.emit(presa + ". A partida continua normalmente")
	if r.codigo == 426:
		if site == "":
			_espera_versao = 0.0
		_exigir(str(r.dados.get("atualizar", "")))
