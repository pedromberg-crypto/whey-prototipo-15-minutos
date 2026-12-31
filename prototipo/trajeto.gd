class_name Trajeto
extends RefCounted
## Um caminho com hora marcada: arranca, freia antes da curva e chega no tempo pedido.
## Não usa a física do motor: o veículo nunca bate, tomba nem se atrasa, e a entrega rende sempre o mesmo.
## Monte com comecar(), reto() e curva(), feche com marcar() e pergunte por em().

const PASSO := 0.5            # metros entre um ponto e outro

var tempo := 0.0              # segundos do começo ao fim
var _p := PackedVector3Array()
var _giro := PackedFloat32Array()      # para onde a frente aponta
var _curvo := PackedFloat32Array()     # quanto a frente gira por metro, do ponto até o próximo. Positivo: para a esquerda
var _sentido := PackedInt32Array()     # 1 para a frente, -1 de ré
var _v := PackedFloat32Array()
var _t := PackedFloat32Array()
var _s := PackedFloat32Array()


func comecar(onde: Vector3, giro: float) -> Trajeto:
	_p.append(onde)
	_giro.append(giro)
	_s.append(0.0)
	return self


func reto(metros: float, sentido := 1) -> Trajeto:
	return _andar(metros, 0.0, sentido)


## Gira a frente em tantos graus, com este raio. Positivo: para a esquerda.
func curva(graus: float, raio: float, sentido := 1) -> Trajeto:
	return _andar(absf(deg_to_rad(graus)) * raio, signf(graus) / raio, sentido)


func _andar(metros: float, curvo: float, sentido: int) -> Trajeto:
	var n := maxi(1, ceili(metros / PASSO))
	var d := metros / n
	for i in n:
		var g := _giro[-1] + curvo * d / 2.0
		_p.append(_p[-1] + Vector3(-sin(g), 0, -cos(g)) * d * sentido)
		_giro.append(_giro[-1] + curvo * d)
		_s.append(_s[-1] + d)
		_curvo.append(curvo)
		_sentido.append(sentido)
	return self


## Marca a hora de cada ponto. maxima: m/s. arranca, freia e lado: m/s². re: a maior velocidade de ré.
## entra e sai: já vem andando, ou continua andando depois do fim.
func marcar(maxima: float, arranca: float, freia: float, lado: float, re: float, entra := false, sai := false) -> Trajeto:
	var n := _p.size()
	_v.resize(n)
	for i in n:
		var v := maxima
		for j: int in [maxi(0, i - 1), mini(i, n - 2)]:
			if _curvo[j]:
				v = minf(v, sqrt(lado / absf(_curvo[j])))
			if _sentido[j] < 0:
				v = minf(v, re)
		if i > 0 and i < n - 1 and _sentido[i] != _sentido[i - 1]:      # para antes de mudar de sentido
			v = 0.0
		_v[i] = v
	if not entra:
		_v[0] = 0.0
	if not sai:
		_v[n - 1] = 0.0
	for i in range(1, n):
		_v[i] = minf(_v[i], sqrt(_v[i - 1] ** 2 + 2.0 * arranca * (_s[i] - _s[i - 1])))
	for i in range(n - 2, -1, -1):
		_v[i] = minf(_v[i], sqrt(_v[i + 1] ** 2 + 2.0 * freia * (_s[i + 1] - _s[i])))
	_t.resize(n)
	_t[0] = 0.0
	for i in range(1, n):
		_t[i] = _t[i - 1] + 2.0 * (_s[i] - _s[i - 1]) / (_v[i] + _v[i - 1])
	tempo = _t[n - 1]
	return self


## O mesmo jeito de andar, em outro tempo.
func durar(segundos: float) -> Trajeto:
	var k := segundos / tempo
	for i in _t.size():
		_t[i] *= k
		_v[i] /= k
	tempo = segundos
	return self


## Onde está, de 0 a 1 do tempo. acelera e lado são o que o corpo sente: positivo empurra para a frente e para a esquerda.
func em(parte: float) -> Dictionary:
	var t := clampf(parte, 0.0, 1.0) * tempo
	var i := clampi(_t.bsearch(t, false) - 1, 0, _t.size() - 2)
	var dt := _t[i + 1] - _t[i]
	var a := (_v[i + 1] - _v[i]) / dt
	var u := t - _t[i]
	var andou := _v[i] * u + a * u * u / 2.0
	var k := clampf(andou / (_s[i + 1] - _s[i]), 0.0, 1.0)
	var v := _v[i] + a * u
	return {"pos": _p[i].lerp(_p[i + 1], k), "giro": lerpf(_giro[i], _giro[i + 1], k), "metros": _s[i] + andou,
		"vel": v, "sentido": _sentido[i], "curvo": _curvo[i] * _sentido[i],
		"acelera": a * _sentido[i], "lado": v * v * _curvo[i] * _sentido[i]}
