class_name Interior
extends Node3D
## A casa por dentro: quarto, sala e cozinha, no mesmo lugar e com as mesmas janelas do modelo de fora.
## Uma versão por patente: sítio, casa reformada, casarão e casarão com escritório. Só existe enquanto alguém está dentro.
## As medidas são as do modelo (modelos/fazenda/lugar/casa_N.glb), a partir do ponto zero dele; a frente é +Z.

const CORPO := [Rect2(-6.8, -3.6, 11.2, 7.2), Rect2(-8.0, -4.1, 13.2, 8.1), Rect2(-10.05, -4.5, 20.1, 9.05), Rect2(-10.05, -4.5, 20.1, 9.05)]
const PORTA := [-1.2, -1.4, 0.0, 0.0]      # o x da porta
const PISO := [0.35, 0.55, 1.1, 1.1]
const ALTO := [2.75, 2.8, 3.3, 3.3]        # do piso ao teto
## Janelas: [meio, largura]. As da frente, em x; as dos lados, em z. A altura é a mesma na casa toda.
const FRENTE := [[-4.6, 2.2], [-6.0, -3.7, 0.9, 3.2], [-8.25, -5.8, -3.2, 3.2, 5.8, 8.25], [-8.25, -5.8, -3.2, 3.2, 5.8, 8.25]]
const LADOS := [[[0.6], []], [[0.5], []], [[-2.25, 1.65], [-2.25, 1.65]], [[-2.25, 1.65], [-2.25, 1.65]]]      # esquerda, direita
const VAO := [[1.03, 2.25], [0.95, 2.15], [0.9, 2.9], [0.9, 2.9]]      # de onde a onde, a partir do piso
const DIVISAS := [[-3.2], [-3.6], [-4.2, 4.2], [-4.2, 4.2]]
const COZINHA := [1.0, 1.3, 4.2, 4.2]      # onde a cozinha começa
const LARGURA := 1.25
const GROSSA := 0.16
const PORTA_L := 1.25
const PORTA_A := 2.15

const PAREDE := [Color("efe2c4"), Color("f4efe2"), Color("f3ead8"), Color("f3ead8")]
const BARRADO := [Color("a8553c"), Color("4d7f9c"), Color("5f7f6a"), Color("3f5a6e")]
const TABUA := [Color("9a6b3f"), Color("a8743f"), Color("7d4e2c"), Color("5f3a22")]
const MOVEL := Color("7a4b28")
const PANO := [Color("b4452f"), Color("4d7f9c"), Color("5f8f5a"), Color("2f4f6f")]
const AZUL := Color("4a7a96")
const OURO := Color("f0b429")
const FERRO := Color("6d7674")

var n := 0
var solidos: Array = []      # [tamanho, centro] do que não se atravessa, na mesma medida
var _y := 0.0                # o piso
var _r: Rect2


static func criar(patente: int, dono: String) -> Interior:
	var i := Interior.new()
	i.n = patente
	i._y = PISO[patente]
	i._r = CORPO[patente]
	i._casco()
	i._quarto()
	i._sala(dono)
	i._cozinha()
	return i


# ------------------------------------------------------------------ paredes

func _casco() -> void:
	var alto: float = ALTO[n]
	var meio := _r.get_center()
	_bloco(Vector3(_r.size.x, 0.2, _r.size.y), Vector3(meio.x, -0.1, meio.y), TABUA[n], true)
	for i in int(_r.size.y / 0.45):      # as juntas das tábuas
		_bloco(Vector3(_r.size.x, 0.006, 0.02), Vector3(meio.x, 0.002, _r.position.y + 0.45 * (i + 1)), TABUA[n].darkened(0.3))
	_bloco(Vector3(_r.size.x, 0.16, _r.size.y), Vector3(meio.x, alto + 0.08, meio.y), PAREDE[n].darkened(0.12), true)
	for i in 4:      # vigas
		_bloco(Vector3(0.14, 0.14, _r.size.y), Vector3(_r.position.x + _r.size.x * (i + 0.5) / 4.0, alto - 0.07, meio.y), MOVEL)
	var g := GROSSA / 2.0
	_parede(false, _r.position.y + g, _r.position.x, _r.end.x, [])
	var vaos: Array = [[PORTA[n], PORTA_L, 0.0, PORTA_A]]
	for x: float in FRENTE[n]:
		vaos.append([x, LARGURA, VAO[n][0], VAO[n][1]])
	_parede(false, _r.end.y - g, _r.position.x, _r.end.x, vaos)
	for l in 2:
		var js: Array = LADOS[n][l].map(func(z: float) -> Array: return [z, LARGURA, VAO[n][0], VAO[n][1]])
		_parede(true, _r.position.x + g if l == 0 else _r.end.x - g, _r.position.y, _r.end.y, js)
	for x: float in DIVISAS[n]:      # a divisória deixa a passagem do lado da frente
		_parede(true, x, _r.position.y, _r.end.y - 2.7, [])
	_folha_da_porta()
	var luzes := [meio.x] if n < 2 else [-7.1, 0.0, 7.1]
	for x: float in luzes:
		var l := OmniLight3D.new()
		l.light_color = Color("ffe2b0")
		l.light_energy = 1.3
		l.omni_range = 9.0 if n < 2 else 8.0
		l.position = Vector3(x, _y + alto - 0.55, meio.y + 0.6)
		add_child(l)
		Malhas.cilindro(self, 0.015, 0.35, l.position + Vector3(0, 0.36, 0), FERRO)
		Malhas.cilindro(self, 0.2, 0.16, l.position + Vector3(0, 0.12, 0), BARRADO[n], Vector3.ZERO, 0.06)
		Malhas.esfera(self, 0.075, l.position, Color("fff0c4")).material_override = Malhas.material(Color("fff0c4"), 2.0)


## Uma parede com vãos [meio, largura, de, até]. Em z quando deitada é falso para x. O que tem vidro ganha caixilho.
func _parede(em_z: bool, fixo: float, de: float, ate: float, vaos: Array) -> void:
	var alto: float = ALTO[n]
	var pedaco := func(a: float, b: float, y0: float, y1: float, cor: Color, grossa: float, solido: bool) -> void:
		if b - a < 0.01 or y1 - y0 < 0.01:
			return
		var t := Vector3(grossa, y1 - y0, b - a) if em_z else Vector3(b - a, y1 - y0, grossa)
		var p := Vector3(fixo, (y0 + y1) / 2.0, (a + b) / 2.0) if em_z else Vector3((a + b) / 2.0, (y0 + y1) / 2.0, fixo)
		_bloco(t, p, cor, solido)
	vaos = vaos.duplicate()
	vaos.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var x := de
	for v: Array in vaos + [[ate, 0.0, 0.0, 0.0]]:
		var a: float = v[0] - v[1] / 2.0
		var b: float = v[0] + v[1] / 2.0
		pedaco.call(x, a, 0.0, alto, PAREDE[n], GROSSA, true)
		pedaco.call(x, a, 0.0, 0.85, BARRADO[n], GROSSA + 0.03, false)
		if v[1] > 0.0:
			pedaco.call(a, b, 0.0, v[2], PAREDE[n], GROSSA, true)
			pedaco.call(a, b, 0.0, minf(v[2], 0.85), BARRADO[n], GROSSA + 0.03, false)
			pedaco.call(a, b, v[3], alto, PAREDE[n], GROSSA, true)
			if v[2] > 0.0:
				var m := (a + b) / 2.0
				var h: float = (v[2] + v[3]) / 2.0
				for q: Array in [[a, b, v[2], v[2] + 0.07], [a, b, v[3] - 0.07, v[3]], [a, a + 0.07, v[2], v[3]], [b - 0.07, b, v[2], v[3]], [m - 0.025, m + 0.025, v[2], v[3]], [a, b, h - 0.025, h + 0.025]]:
					pedaco.call(q[0], q[1], q[2], q[3], Color("fdfaf0"), GROSSA + 0.06, false)
				pedaco.call(a, b, v[2], v[3], Color(0.75, 0.9, 0.95, 0.16), 0.02, true)
				for lado: Array in [[a - 0.32, a], [b, b + 0.32]]:      # cortina
					pedaco.call(lado[0], lado[1], v[2] - 0.2, v[3] + 0.12, PANO[n].lightened(0.35), GROSSA + 0.12, false)
		x = b


func _folha_da_porta() -> void:
	var z := _r.end.y - GROSSA / 2.0
	var x: float = PORTA[n]
	_bloco(Vector3(PORTA_L, PORTA_A, 0.08), Vector3(x, PORTA_A / 2.0, z), AZUL, true)
	for i in 4:
		_bloco(Vector3(0.02, PORTA_A, 0.1), Vector3(x - PORTA_L / 2.0 + PORTA_L * (i + 0.5) / 4.0, PORTA_A / 2.0, z), AZUL.darkened(0.25))
	for l: float in [-1.0, 1.0]:
		_bloco(Vector3(0.12, PORTA_A + 0.12, GROSSA + 0.08), Vector3(x + l * (PORTA_L / 2.0 + 0.06), PORTA_A / 2.0 + 0.06, z), Color("fdfaf0"))
	_bloco(Vector3(PORTA_L + 0.24, 0.12, GROSSA + 0.08), Vector3(x, PORTA_A + 0.06, z), Color("fdfaf0"))
	Malhas.esfera(self, 0.045, Vector3(x + 0.45, _y + 1.0, z - 0.09), OURO)
	_bloco(Vector3(1.1, 0.02, 0.6), Vector3(x, 0.012, z - 0.55), Color("8a7a4a"))      # capacho


# ------------------------------------------------------------------ cômodos

func _quarto() -> void:
	var fundo := _r.position.y + GROSSA
	var esq := _r.position.x + GROSSA
	var dir: float = DIVISAS[n][0] - GROSSA / 2.0
	var larg := 1.4 if n < 2 else 1.9
	var x := esq + 0.65 + larg / 2.0
	_tapete(Vector2(x + 0.2, fundo + 2.0), Vector2(larg + 1.0, 1.9), PANO[n])
	# cama, com a colcha de retalhos
	_bloco(Vector3(larg + 0.1, 0.3, 2.05), Vector3(x, 0.2, fundo + 1.08), MOVEL)
	_bloco(Vector3(larg + 0.14, 1.1, 0.08), Vector3(x, 0.55, fundo + 0.05), MOVEL)
	_bloco(Vector3(larg, 0.2, 1.95), Vector3(x, 0.44, fundo + 1.08), Color("fbf7ea"))
	_bloco(Vector3(larg + 0.05, 0.08, 1.35), Vector3(x, 0.54, fundo + 1.4), PANO[n])
	for i in 6:
		_bloco(Vector3(larg / 3.0 - 0.06, 0.02, 0.6), Vector3(x + (i % 3 - 1) * larg / 3.0, 0.585, fundo + 1.08 + 0.66 * floorf(i / 3.0)), PANO[n].lightened(0.25 if i % 2 else 0.55))
	for i in 2 if larg > 1.2 else 1:
		_bloco(Vector3(larg / 2.0 - 0.1, 0.12, 0.38), Vector3(x + (i - 0.5) * larg / 2.0, 0.6, fundo + 0.36), Color.WHITE)
	_solido(Vector3(larg + 0.14, 0.6, 2.1), Vector3(x, 0.3, fundo + 1.08))
	# criado-mudo com abajur
	var c := x + larg / 2.0 + 0.36
	_bloco(Vector3(0.42, 0.5, 0.4), Vector3(c, 0.25, fundo + 0.24), MOVEL, true)
	Malhas.cilindro(self, 0.03, 0.24, Vector3(c, _y + 0.62, fundo + 0.24), OURO)
	Malhas.cilindro(self, 0.14, 0.18, Vector3(c, _y + 0.8, fundo + 0.24), Color("ffe6b0"), Vector3.ZERO, 0.08).material_override = Malhas.material(Color("ffe6b0"), 0.7)
	# guarda-roupa, encostado na divisória
	_bloco(Vector3(0.6, 2.0, 1.3), Vector3(dir - 0.32, 1.0, fundo + 1.75), MOVEL.lightened(0.08), true)
	for l: float in [-0.32, 0.32]:
		_bloco(Vector3(0.03, 1.75, 0.58), Vector3(dir - 0.63, 1.02, fundo + 1.75 + l), MOVEL.lightened(0.2))
		Malhas.esfera(self, 0.03, Vector3(dir - 0.67, _y + 1.0, fundo + 1.75 + l * 0.25), OURO)


func _sala(dono: String) -> void:
	var fundo := _r.position.y + GROSSA
	var esq: float = DIVISAS[n][0] + GROSSA / 2.0
	var dir: float = COZINHA[n]
	var x: float = PORTA[n]
	_tapete(Vector2(x, fundo + 2.3), Vector2(2.6, 2.2), PANO[n])
	# sofá, de frente para a porta
	_bloco(Vector3(2.1, 0.42, 0.85), Vector3(x, 0.25, fundo + 0.5), PANO[n], true)
	_bloco(Vector3(2.1, 0.55, 0.22), Vector3(x, 0.68, fundo + 0.16), PANO[n].darkened(0.1), true)
	for l: float in [-1.0, 1.0]:
		_bloco(Vector3(0.2, 0.62, 0.85), Vector3(x + l * 1.1, 0.33, fundo + 0.5), PANO[n].darkened(0.15), true)
		_bloco(Vector3(0.4, 0.36, 0.12), Vector3(x + l * 0.72, 0.64, fundo + 0.36), Color("f6e9cd"), false, Vector3(-14, 0, 0))
	# mesinha com um pote de whey
	_bloco(Vector3(1.0, 0.07, 0.5), Vector3(x, 0.38, fundo + 1.75), MOVEL)
	for i in 4:
		_bloco(Vector3(0.06, 0.36, 0.06), Vector3(x + (i % 2 - 0.5) * 0.86, 0.18, fundo + 1.75 + (floorf(i / 2.0) - 0.5) * 0.38), MOVEL)
	_solido(Vector3(1.0, 0.42, 0.5), Vector3(x, 0.21, fundo + 1.75))
	Fazenda3D.por(self, "mao/pote", Vector3(x - 0.25, _y + 0.55, fundo + 1.75))
	# o quadro com o nome da fazenda
	_bloco(Vector3(2.0, 0.62, 0.06), Vector3(x, 1.75, fundo + 0.03), MOVEL)
	_bloco(Vector3(1.86, 0.48, 0.07), Vector3(x, 1.75, fundo + 0.035), Color("fffaf0"))
	var t := Malhas.texto(self, "Fazenda de\n%s" % dono if dono != "" else "Lar\ndoce lar", Vector3(x, _y + 1.75, fundo + 0.08), 36, Color("3b2413"))
	t.width = 340.0
	t.autowrap_mode = TextServer.AUTOWRAP_OFF
	if dono.length() > 14:
		t.font_size = 24
	if n >= 1:      # planta no canto
		_planta(Vector2(esq + 0.4, fundo + 0.4))
	if n >= 2:      # estante de livros e a patente na parede
		_estante(esq + 0.2, fundo + 2.6)
		_planta(Vector2(dir - 0.5, fundo + 0.4))
	if n == 3:
		_escritorio(Vector2(dir - 0.55, fundo + 2.4))


func _cozinha() -> void:
	var fundo := _r.position.y + GROSSA
	var esq: float = COZINHA[n] + (GROSSA / 2.0 if n >= 2 else 0.0)
	var dir := _r.end.x - GROSSA
	var z := fundo + 0.32
	# balcão de ponta a ponta, com a pia
	_bloco(Vector3(dir - esq - 1.0, 0.86, 0.6), Vector3((esq + dir - 1.0) / 2.0, 0.43, z), MOVEL.lightened(0.12), true)
	_bloco(Vector3(dir - esq - 0.96, 0.06, 0.66), Vector3((esq + dir - 1.0) / 2.0, 0.89, z), Color("d8d2c4") if n else Color("b98a55"))
	_bloco(Vector3(0.55, 0.03, 0.4), Vector3(esq + 0.7, 0.915, z), FERRO)
	Malhas.cilindro(self, 0.02, 0.28, Vector3(esq + 0.7, _y + 1.05, fundo + 0.1), FERRO)
	_bloco(Vector3(0.03, 0.03, 0.18), Vector3(esq + 0.7, 1.18, fundo + 0.18), FERRO)
	# fogão a lenha no sítio; de ferro, depois
	var f := dir - 0.5
	_bloco(Vector3(0.9, 0.9, 0.7), Vector3(f, 0.45, fundo + 0.36), Color("a8553c") if n == 0 else Color("3a4145"), true)
	_bloco(Vector3(0.42, 0.3, 0.02), Vector3(f, 0.38, fundo + 0.72), Color("ff8a3c"))
	(get_child(-1) as MeshInstance3D).material_override = Malhas.material(Color("ff8a3c"), 1.6)
	_bloco(Vector3(0.34, ALTO[n] - 0.9, 0.34), Vector3(f, 0.9 + (ALTO[n] - 0.9) / 2.0, fundo + 0.2), Color("a8553c") if n == 0 else FERRO)
	Malhas.cilindro(self, 0.15, 0.2, Vector3(f - 0.2, _y + 1.0, fundo + 0.5), FERRO)
	# prateleira com os potes: um a mais de cada lado por patente
	var m := (esq + dir - 1.0) / 2.0
	_bloco(Vector3(1.6, 0.05, 0.28), Vector3(m, 1.6, fundo + 0.14), MOVEL)
	for i in 3 + n:
		Fazenda3D.por(self, "mao/pote", Vector3(m + (i - (2 + n) / 2.0) * 0.25, _y + 1.76, fundo + 0.15))
	# mesa de jantar
	var meio := Vector2((esq + dir) / 2.0 + 0.1, _r.end.y - 2.2)
	Malhas.cilindro(self, 0.62, 0.06, Vector3(meio.x, _y + 0.75, meio.y), MOVEL.lightened(0.15))
	Malhas.cilindro(self, 0.08, 0.72, Vector3(meio.x, _y + 0.36, meio.y), MOVEL)
	Malhas.cilindro(self, 0.11, 0.1, Vector3(meio.x, _y + 0.83, meio.y), Color("fbf7ea"), Vector3.ZERO, 0.17)
	for a in 3:
		Malhas.esfera(self, 0.055, Vector3(meio.x, _y + 0.89, meio.y) + Vector3(0.06, 0, 0).rotated(Vector3.UP, a * TAU / 3.0), [Color("c9402f"), Color("e8b53a"), Color("7fa03f")][a])
	_solido(Vector3(1.0, 0.8, 1.0), Vector3(meio.x, 0.4, meio.y))
	for i in 4 if n else 2:
		var d := Vector3(0.95, 0, 0).rotated(Vector3.UP, i * (PI / 2.0 if n else PI) + PI / 4.0)
		_cadeira(Vector3(meio.x, 0, meio.y) + d, d)


# ------------------------------------------------------------------ móveis

func _cadeira(p: Vector3, para_fora: Vector3) -> void:
	var c := Node3D.new()
	c.position = p + Vector3(0, _y, 0)
	c.rotation.y = atan2(para_fora.x, para_fora.z)
	add_child(c)
	Malhas.caixa(c, Vector3(0.42, 0.05, 0.42), Vector3(0, 0.45, 0), MOVEL)
	Malhas.caixa(c, Vector3(0.42, 0.5, 0.05), Vector3(0, 0.72, 0.2), MOVEL.lightened(0.1))
	for i in 4:
		Malhas.caixa(c, Vector3(0.05, 0.45, 0.05), Vector3((i % 2 - 0.5) * 0.34, 0.22, (floorf(i / 2.0) - 0.5) * 0.34), MOVEL)


func _planta(p: Vector2) -> void:
	Malhas.cilindro(self, 0.15, 0.32, Vector3(p.x, _y + 0.16, p.y), Color("a8553c"), Vector3.ZERO, 0.2)
	for i in 5:
		Malhas.esfera(self, 0.17, Vector3(p.x, _y + 0.55 + 0.1 * (i % 3), p.y) + Vector3(0.14, 0, 0).rotated(Vector3.UP, i * TAU / 5.0), Color("5f8f3f").lightened(0.06 * (i % 2)))
	_solido(Vector3(0.4, 0.9, 0.4), Vector3(p.x, 0.45, p.y))


## Estante encostada na divisória, virada para a sala.
func _estante(x: float, z: float) -> void:
	_bloco(Vector3(0.05, 2.1, 1.6), Vector3(x - 0.1, 1.05, z), MOVEL)
	_solido(Vector3(0.36, 2.1, 1.6), Vector3(x + 0.04, 1.05, z))
	for a in 5:
		_bloco(Vector3(0.34, 0.05, 1.6), Vector3(x + 0.05, 0.05 + a * 0.5, z), MOVEL)
	for l: float in [-0.8, 0.8]:
		_bloco(Vector3(0.34, 2.1, 0.05), Vector3(x + 0.05, 1.05, z + l), MOVEL)
	var cores := [Color("b4452f"), Color("4d7f9c"), Color("e8b53a"), Color("5f8f5a"), Color("f6e9cd")]
	for a in 4:
		for i in 9:
			var h := 0.26 + 0.05 * ((i * 7 + a * 3) % 4)
			_bloco(Vector3(0.22, h, 0.11), Vector3(x + 0.05, 0.08 + a * 0.5 + h / 2.0, z - 0.66 + i * 0.16), cores[(i * 3 + a) % 5])


## O escritório do Diamante: mesa, computador e o pote de ouro.
func _escritorio(p: Vector2) -> void:
	_bloco(Vector3(0.75, 0.06, 1.7), Vector3(p.x, 0.76, p.y), MOVEL.darkened(0.2))
	for l: float in [-0.65, 0.65]:
		_bloco(Vector3(0.65, 0.74, 0.35), Vector3(p.x, 0.37, p.y + l), MOVEL.darkened(0.1))
	_solido(Vector3(0.75, 0.8, 1.7), Vector3(p.x, 0.4, p.y))
	_bloco(Vector3(0.05, 0.42, 0.7), Vector3(p.x + 0.15, 1.12, p.y), Color("22292d"))
	_bloco(Vector3(0.01, 0.36, 0.64), Vector3(p.x + 0.12, 1.12, p.y), Color("7fd0e2"))
	(get_child(-1) as MeshInstance3D).material_override = Malhas.material(Color("7fd0e2"), 0.8)
	_bloco(Vector3(0.12, 0.14, 0.12), Vector3(p.x + 0.17, 0.85, p.y), Color("22292d"))
	_bloco(Vector3(0.18, 0.02, 0.46), Vector3(p.x - 0.15, 0.8, p.y), Color("e8eef0"))
	_cadeira(Vector3(p.x - 0.75, 0, p.y), Vector3(-1, 0, 0))
	Malhas.cilindro(self, 0.12, 0.05, Vector3(p.x, _y + 0.815, p.y + 0.62), MOVEL)
	Malhas.cilindro(self, 0.085, 0.2, Vector3(p.x, _y + 0.94, p.y + 0.62), OURO).material_override = Malhas.material(OURO, 0.35)
	Malhas.cilindro(self, 0.09, 0.05, Vector3(p.x, _y + 1.06, p.y + 0.62), OURO.darkened(0.2))


# ------------------------------------------------------------------ peças

## Uma caixa com a altura contada do piso.
func _bloco(tam: Vector3, centro: Vector3, cor: Color, solido := false, rot := Vector3.ZERO) -> void:
	Malhas.caixa(self, tam, centro + Vector3(0, _y, 0), cor, rot)
	if solido:
		_solido(tam, centro)


func _solido(tam: Vector3, centro: Vector3) -> void:
	solidos.append([tam, centro + Vector3(0, _y, 0)])


func _tapete(p: Vector2, t: Vector2, cor: Color) -> void:
	_bloco(Vector3(t.x, 0.02, t.y), Vector3(p.x, 0.014, p.y), cor.darkened(0.15))
	_bloco(Vector3(t.x - 0.3, 0.022, t.y - 0.3), Vector3(p.x, 0.016, p.y), cor.lightened(0.45))
