extends Node
## Estado da partida: dinheiro, meta, tempo e compras. Não conhece nada do 3D.

signal vendeu(potes: int)
signal venceu
signal promovido(patente: int)
signal missao_feita(i: int)
signal ganhou_ponto
signal aviso(texto: String)
signal mudou          # compra, skill ou venda: hora de salvar

var saldo: float
var faturamento: float
var tempo: float                   # segundos que a fazenda já andou, com o jogo aberto ou fechado: vacas e potes por minuto
var inicio: float                  # a hora do mundo em que a partida começou. O cronômetro sai daqui e nunca para
var tempo_final: float             # o cronômetro ao bater a meta, ou 0
var em: float                      # até que hora do relógio a fazenda já andou. Fechado o jogo, fica para trás; ao voltar, a fazenda é posta em dia
var ausente: float                 # segundos, desde o começo da partida, que a fazenda andou sem o jogador. Vai no sinal, para o ranking
var pondo_em_dia := false          # a fazenda está andando agora o tempo em que ninguém olhou
var jogando: bool
var visitando := false             # fazenda de outro jogador: as máquinas andam, mas nada conta
var compradas: Dictionary          # quantas unidades de cada tipo já foram compradas
var metros_gratis: int
var potes_vendidos: int
var skills: Array[String] = []     # skills aprendidas, na ordem da escolha
var pontos_ganhos: int
var missao: int                    # quantas missões já foram cumpridas: é também o número da atual
var curvas: int                    # passagens por curva desde a última queda
var versao: String                 # versão do jogo em que a partida começou
var mudou_versao: bool             # o jogo foi atualizado no meio: não vale para o ranking
var modo: String                   # "corrida" é o Speed run e "livre", o Modo livre (ficha 10). Vazio: o servidor ainda não conhece os modos, e a partida é as duas coisas, como antes
var numero: String                 # identifica a partida no servidor do ranking
var fora: String                   # motivo por que saiu do ranking, se saiu
const GASTO_S := 5.0               # os custos são somados em blocos deste tamanho
var _gastos: Array[Dictionary] = [{}]
var _gasto_t := 0.0
var _produzidos: Array[float] = [] # instantes dos últimos potes, para o potes/min


func _init() -> void:
	reiniciar()


func reiniciar() -> void:
	saldo = Dados.SALDO_INICIAL
	faturamento = 0.0
	tempo = 0.0
	inicio = 0.0
	tempo_final = 0.0
	em = 0.0
	ausente = 0.0
	pondo_em_dia = false
	jogando = false
	compradas = {"posto": 1, "esteira": 0, "tubo": 0, "rapida": 0}      # o posto do começo conta no aumento de 5%. Dos metros, só os pagos
	metros_gratis = Dados.METROS_GRATIS
	potes_vendidos = 0
	skills.clear()
	pontos_ganhos = 0
	missao = 0
	curvas = 0
	versao = Dados.REGRAS
	mudou_versao = false
	modo = ""
	numero = Crypto.new().generate_random_bytes(16).hex_encode()
	fora = ""
	_produzidos.clear()
	_gastos = [{}]
	_gasto_t = 0.0


## O cronômetro da corrida até a meta: conta também com o jogo fechado. O servidor confere pelo relógio dele.
func cronometro() -> float:
	if visitando:      # na fazenda de outro, o que corre é o da minha partida, que ficou salva
		return maxf(0.0, Rede.relogio.call() - Rede.meu_inicio) if Rede.meu_inicio > 0.0 else 0.0
	if tempo_final > 0.0:
		return tempo_final
	return maxf(tempo, agora() - inicio) if inicio > 0.0 else tempo


## A hora em que a fazenda está. É a do relógio, menos enquanto ela é posta em dia: aí é a do instante que está sendo refeito.
func agora() -> float:
	return em if pondo_em_dia and em > 0.0 else Rede.relogio.call()


## Quantos segundos a fazenda está atrás do relógio.
func atraso() -> float:
	return Rede.relogio.call() - em if em > 0.0 else 0.0


func passo(dt: float) -> void:
	if inicio <= 0.0:
		inicio = agora() - tempo
	if em <= 0.0:
		em = Rede.relogio.call()
	tempo += dt
	em += dt
	if pondo_em_dia:
		ausente += dt
	_gasto_t += dt
	if _gasto_t >= GASTO_S:
		_gasto_t = 0.0
		_gastos.append({})
		if _gastos.size() > 13:
			_gastos.pop_front()
	while _produzidos.size() > 0 and _produzidos[0] < tempo - 60.0:
		_produzidos.pop_front()


## Há quantos dias da fazenda esta partida existe. O dia vira à meia-noite, que é a mesma para todos.
func dia() -> int:
	var t: float = Rede.agora()
	return 1 + floori(t / Dados.DIA_S) - floori((t - tempo) / Dados.DIA_S)


## O sol é o mesmo para todos os jogadores: sai do relógio do servidor, e não da partida de cada um.
func hora() -> float:
	return fmod(Rede.agora() / Dados.SEGUNDOS_POR_HORA, 24.0)


func preco(tipo: String, depois := 0) -> float:
	var base: float = Dados.RACAS[tipo].preco if Dados.RACAS.has(tipo) else Dados.PECAS[tipo].preco
	base *= _desconto(tipo)
	if tipo in Dados.PRECO_FIXO:
		return base
	return roundf(base * pow(Dados.AUMENTO, compradas.get(tipo, 0) + depois))


## A vaca já vem na plataforma: o preço é a soma das duas. As raças que dividem a plataforma vêm completas.
func preco_vaca(raca: String, n: int, com_plataforma := true) -> float:
	var total := preco("cercado") if com_plataforma else 0.0
	for i in n:
		total += preco(raca, i)
	return total


func comprar_vaca(raca: String, n: int, com_plataforma := true) -> bool:
	var valor := preco_vaca(raca, n, com_plataforma)
	if not _cobrar(valor):
		Registro.anotar("sem_dinheiro", {"i": raca})
		return false
	Registro.anotar("comprou", {"i": raca, "n": n, "v": valor, "k": "plataforma"} if com_plataforma else {"i": raca, "n": n, "v": valor})
	compradas[raca] = compradas.get(raca, 0) + n
	if com_plataforma:
		compradas["cercado"] = compradas.get("cercado", 0) + 1
	mudou.emit()
	return true


func _cobrar(valor: float) -> bool:
	if not pode_pagar(valor):
		Som.tela("erro")
		aviso.emit("Saldo negativo: compras bloqueadas" if saldo < 0 else "Falta dinheiro: custa " + Dados.dinheiro(valor))
		return false
	saldo -= valor
	return true


## Custo de construir n metros, já descontando os metros grátis do início.
func preco_metros(tipo: String, n: int) -> float:
	return maxi(0, n - _gratis(tipo)) * preco(tipo)


func _gratis(tipo: String) -> int:
	return metros_gratis if tipo in Dados.COM_METROS_GRATIS else 0


## Saldo negativo pode acontecer por causa dos custos, mas bloqueia compras.
func pode_pagar(valor: float) -> bool:
	return valor <= 0.0 or saldo >= valor


func comprar(tipo: String, n := 1) -> bool:
	var metro := tipo in Dados.POR_METRO
	var valor := preco_metros(tipo, n) if metro else preco(tipo)
	if not _cobrar(valor):
		Registro.anotar("sem_dinheiro", {"i": tipo})
		return false
	if n > 0:
		Registro.anotar("comprou", {"i": tipo, "n": n, "v": valor})
	if metro:
		var gratis := mini(n, _gratis(tipo))
		metros_gratis -= gratis
		compradas[tipo] = compradas.get(tipo, 0) + n - gratis      # os pagos: só eles voltam em dinheiro
	else:
		compradas[tipo] = compradas.get(tipo, 0) + 1
	mudou.emit()
	return true


## Quanto volta ao vender uma unidade: uma parte do que custaria a última comprada. O que veio de graça não volta.
func revenda(tipo: String, depois := 0, parte := Dados.REVENDA) -> float:
	var n: int = compradas.get(tipo, 0) - depois
	return floorf(preco(tipo, -1 - depois) * parte) if n > (1 if tipo == "posto" else 0) else 0.0


func devolver(tipo: String, parte := Dados.REVENDA) -> float:
	var valor := revenda(tipo, 0, parte)
	if valor > 0.0:
		compradas[tipo] -= 1
	elif tipo in Dados.COM_METROS_GRATIS:
		metros_gratis = mini(metros_gratis + 1, Dados.METROS_GRATIS)
	saldo += valor
	return valor


func gastar(valor: float, com := "") -> void:
	saldo -= valor
	_gastos[-1][com] = _gastos[-1].get(com, 0.0) + valor


## Quanto cada custo tira do saldo por minuto, pela média do último minuto.
func custo_min(com: String) -> float:
	var total := 0.0
	for g: Dictionary in _gastos:
		total += g.get(com, 0.0)
	return total * 60.0 / maxf(5.0, (_gastos.size() - 1) * GASTO_S + _gasto_t)


func registrar_pote() -> void:
	_produzidos.append(tempo)


func potes_por_minuto() -> int:
	return _produzidos.size()


func vender(potes: int) -> void:
	if visitando:
		return
	var antes := faturamento
	faturamento += potes * Dados.PRECO_POTE
	saldo += potes * Dados.PRECO_POTE - Dados.FRETE
	potes_vendidos += potes
	vendeu.emit(potes)
	while pontos_ganhos < Dados.PONTOS_EM.size() and faturamento >= Dados.PONTOS_EM[pontos_ganhos]:
		pontos_ganhos += 1
		ganhou_ponto.emit()
	if modo != "livre" and antes < Dados.META and faturamento >= Dados.META:
		tempo_final = cronometro()
		venceu.emit()
	for i in range(1, Dados.PATENTES.size() if modo != "corrida" else 1):
		if antes < Dados.PATENTES[i].meta and faturamento >= Dados.PATENTES[i].meta:
			promovido.emit(i)
	mudou.emit()


## 0 = Bronze. Sai direto do faturamento, então não precisa ser salva. O Speed run não tem patentes: a fazenda fica como no começo.
func patente() -> int:
	return patente_de(faturamento) if modo != "corrida" else 0


static func patente_de(fat: float) -> int:
	var n := 0
	while n + 1 < Dados.PATENTES.size() and fat >= Dados.PATENTES[n + 1].meta:
		n += 1
	return n


## O cronômetro da corrida ainda está valendo?
func corre() -> bool:
	return modo != "livre" and tempo_final <= 0.0


## O Speed run acaba na meta: a fazenda para, e a pessoa escolhe o que fazer com ela.
func acabou() -> bool:
	return modo == "corrida" and tempo_final > 0.0 and not visitando


# ------------------------------------------------------------------ skills

func pontos_livres() -> int:
	return pontos_ganhos - skills.size()


func tem(id: String) -> bool:
	return id in skills


## As skills como o servidor as conhece. O de antes da 0.29 ainda exige a Manutenção, que saiu do jogo, antes da última de OPERAÇÃO,
## e não aceita mais de 8: aí falta uma, a última aprendida em outro ramo.
func skills_na_rede(novo: bool) -> Array:
	var l := skills.duplicate()
	var i := l.find("concentrado")
	if novo or i < 0:
		return l
	l.insert(i, "manutencao")
	if l.size() > Dados.PONTOS_EM.size():
		var outras := l.filter(func(s: String) -> bool: return not s in ["coleta", "firme", "manutencao", "concentrado"])
		l.erase(outras[-1])
	return l


## Só libera a próxima skill do ramo, de cima para baixo.
func liberada(id: String) -> bool:
	for ramo: Array in Dados.SKILLS.values():
		for s: Dictionary in ramo:
			if not tem(s.id):
				if s.id == id:
					return true
				break
	return false


func aprender(id: String) -> bool:
	if pontos_livres() <= 0 or not liberada(id):
		return false
	skills.append(id)
	Registro.anotar("skill", {"k": id})
	mudou.emit()
	return true


func leite() -> float:
	return (Dados.SK_LEITE if tem("pasto") else 1.0) * (Dados.SK_LEITE if tem("rebanho") else 1.0)


## Potes por minuto da peça, já com as skills.
func ppm(tipo: String) -> float:
	return Dados.PECAS[tipo].ppm * (Dados.SK_CAPACIDADE if tem("reguladas") else 1.0) * (Dados.SK_CAPACIDADE if tem("maxima") else 1.0)


func litros_pote() -> float:
	return Dados.SK_LITROS if tem("concentrado") else Dados.LITROS_POTE


func salario() -> float:
	return Dados.SK_SALARIO if tem("coleta") else Dados.SALARIO_50L


func _desconto(tipo: String) -> float:
	if Dados.RACAS.has(tipo):
		return Dados.SK_VACAS if tem("negociador") else 1.0
	if tipo == "cercado":
		return Dados.SK_CERCADO if tem("obra") else 1.0
	if tipo in Dados.PRECO_FIXO or tipo == "vaga":
		return Dados.SK_TRANSPORTE if tem("transporte") else 1.0
	return Dados.SK_EQUIPAMENTOS if tipo in Dados.EQUIPAMENTOS and tem("lote") else 1.0


## Texto da loja com a capacidade atual.
func nota(tipo: String) -> String:
	if Dados.RACAS.has(tipo):
		return Dados.RACAS[tipo].nota
	var n: String = Dados.PECAS[tipo].nota
	if tipo in Dados.EQUIPAMENTOS:
		n = n.replace("%d potes/min" % Dados.PECAS[tipo].ppm, str(snappedf(ppm(tipo), 0.1)).trim_suffix(".0").replace(".", ",") + " potes/min")
	return n
