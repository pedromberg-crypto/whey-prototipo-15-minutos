class_name Vaca
extends RigidBody3D
## Vaca. Só dá leite em uma plataforma de ordenha com ração e com a saída ligada a um posto.

var raca := "gir"
var leite := 0.0
var cercado: Peca = null
var segurado := false
var postos := 0          # quantos postos ainda vão tirar leite dela neste passo
var _anima: AnimationPlayer
var sem_racao := 0.0     # há quanto tempo o cocho está vazio
var _ritmo := 0.0        # litros por segundo que ela está dando agora


static func criar(r: String) -> Vaca:
	var v := Vaca.new()
	v.raca = r
	v.mass = 60.0
	v.lock_rotation = true
	v.collision_layer = 4
	v.collision_mask = 1 | 4 | 16
	v._anima = Malhas.vaca(v, r)
	Malhas.colisao(v, Vector3(0.7, 1.4, 2.0), Vector3(0, 0.72, -0.05))
	return v


func _ready() -> void:
	Som.fonte(self, "vaca", func() -> bool: return visible)


func nome() -> String:
	return Dados.RACAS[raca].nome


func produzindo() -> bool:
	return cercado != null and cercado.falta == "" and not segurado and (cercado.racao > 0.0 or sem_racao < Dados.RACAS[raca].extra_s)


func passo(dt: float) -> void:
	var gesto := "Armature|Walk" if segurado else "Armature|Idle"
	if _anima.current_animation != gesto:
		_anima.play(gesto, 0.3)
	produzir(dt)


## Só a conta do leite, sem o desenho: serve também para a fazenda que anda sem ninguém olhando.
func produzir(dt: float) -> void:
	if cercado and cercado.racao > 0.0:
		sem_racao = 0.0
	elif cercado and cercado.falta == "":
		sem_racao += dt
	var quer: float = Dados.RACAS[raca].lps * Partida.leite() * dt if produzindo() else 0.0
	var deu := minf(quer, Dados.UBERE_L - leite)
	leite += deu
	# com o úbere cheio, ela só dá o que o posto abre de lugar: aí vale a média
	_ritmo = quer / dt if deu >= quer - 0.00001 else lerpf(_ritmo, deu / dt, minf(1.0, dt * 2.0))


## O que ela dá agora, e não o leite guardado: com o posto ligado, ele sai na hora e o guardado fica sempre em zero.
func ritmo() -> float:
	return _ritmo if produzindo() else 0.0


## Quanto ela está dando, ou por que não está.
func situacao() -> String:
	if cercado == null:
		return "fora da plataforma de ordenha"
	if cercado.falta != "":
		return "parada, " + cercado.falta
	if not produzindo():
		return "parada, sem ração"
	if _ritmo < 0.05:
		return "úbere cheio, esperando o posto"
	return "dando %s L por segundo" % Peca._numero(_ritmo)


## Tira até 'litros' de leite e paga água + ração. Devolve quanto saiu.
func tirar(litros: float) -> float:
	var l := minf(leite, litros)
	leite -= l
	Partida.gastar(l / 50.0 * Dados.RACAS[raca].racao, "Ração")
	return l
