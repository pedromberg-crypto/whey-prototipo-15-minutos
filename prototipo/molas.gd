class_name Molas
extends Node3D
## A suspensão: o que está aqui dentro balança em cima das rodas. Levanta a frente na arrancada, mergulha na freada,
## deita para fora na curva e abaixa com a carga.

const EIXO := 0.35            # altura em volta da qual o corpo balança
const DUREZA := 9.0           # vazio
const DUREZA_CHEIO := 6.5
const FREIO := 0.32           # quanto do balanço se perde. 1 não balança
const EMPINA := 0.013         # radianos para cada m/s²
const DEITA := 0.013
const ABAIXA := 0.07          # metros, com a carga cheia
const NO_MAXIMO := 0.085      # radianos: força grande só chega perto disto

var _x := Vector3.ZERO        # empina, deita, sobe
var _v := Vector3.ZERO


func _init() -> void:
	position.y = EIXO


## Põe dentro da suspensão, sem sair do lugar.
func receber(n: Node3D) -> void:
	var p := n.position
	if n.get_parent():
		n.get_parent().remove_child(n)
	add_child(n)
	n.position = p - Vector3(0, EIXO, 0)


## acelera e lado em m/s², carga de 0 a 1. metros e vel fazem o tremido do chão.
func passo(dt: float, acelera := 0.0, lado := 0.0, carga := 0.0, metros := 0.0, vel := 0.0) -> void:
	var pesa := 1.0 + 0.35 * carga
	var chao := minf(vel / 10.0, 1.0) * 0.014 * (1.0 - 0.4 * carga)
	var alvo := Vector3(_macio(acelera * EMPINA * pesa) + sin(metros * 0.83) * chao * 0.7,
		_macio(-lado * DEITA * pesa) + sin(metros * 0.57 + 1.0) * chao * 0.7,
		-ABAIXA * carga + sin(metros * 1.1 + 2.0) * chao)
	var w := lerpf(DUREZA, DUREZA_CHEIO, carga)
	var resta := minf(dt, 0.1)
	while resta > 0.0:      # em pedaços: com poucas imagens por segundo a mola não dispara
		var h := minf(resta, 1.0 / 120.0)
		_v += ((alvo - _x) * w * w - _v * 2.0 * FREIO * w) * h
		_x += _v * h
		resta -= h
	rotation = Vector3(_x.x, 0, _x.y)
	position.y = EIXO + _x.z


static func _macio(x: float) -> float:
	return NO_MAXIMO * tanh(x / NO_MAXIMO)
