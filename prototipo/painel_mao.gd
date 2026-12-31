class_name PainelMao
extends VBoxContainer
## Embaixo, à direita: um lugar por família, sempre com a evolução mais alta, e, maior, o que está na mão.
## Com a mão livre o canto de baixo some, e a mira ganha uma mãozinha quando dá para agir (MiraCampo.mao).
## Escolha do Pedro no pente fino 1, item V4, modelo A.

const NOMES_S := 2.5      # quanto os nomes ficam à vista depois de trocar

var _lista: VBoxContainer
var _pe: HBoxContainer
var _nome: Label
var _carga: Label
var _foto: TextureRect
var _nomes: Array[CanvasItem] = []
var _nomes_t := 0.0
var _era := ""


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 16)
	_lista = Campo.coluna(self, 1)
	_pe = Campo.linha(self, 14)
	_pe.alignment = BoxContainer.ALIGNMENT_END
	var t := Campo.coluna(_pe, -3)
	t.size_flags_vertical = SIZE_SHRINK_END
	_nome = Campo.texto(t, "", 28, Campo.CLARO, 700)
	_carga = Campo.texto(t, "", 19)
	for l: Label in [_nome, _carga]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_foto = Campo.imagem(_pe, null, Vector2(72, 72))


func mostrar_nomes() -> void:
	_nomes_t = NOMES_S


## lugares: só os que o jogador já tem, na ordem das teclas:
## {tecla: 1, id: "mao_livre", nome: "Mão livre", icone: "mao_livre", carga: "24 de 60 L"}. na_mao: o id do que está na mão.
func atualizar(lugares: Array, na_mao: String) -> void:
	var chave := "%s %s" % [lugares, na_mao]
	if chave == _era:
		return
	_era = chave
	for n in _lista.get_children():
		_lista.remove_child(n)
		n.queue_free()
	_nomes = [_nome]
	_pe.visible = na_mao != "mao_livre"
	for x: Dictionary in lugares:
		var este: bool = x.id == na_mao
		var cor := Campo.OURO_LETRA if este else Campo.CLARO
		var h := Campo.linha(_lista, 10)
		h.alignment = BoxContainer.ALIGNMENT_END
		var nome := Campo.linha(h, 10)
		_nomes.append(nome)
		if x.get("carga") and not este:
			Campo.texto(nome, x.carga.get_slice(" de ", 0), 16, Campo.FRACO).size_flags_vertical = SIZE_SHRINK_CENTER
		Campo.texto(nome, x.nome, 18, cor, 700 if este else 600).size_flags_vertical = SIZE_SHRINK_CENTER
		Campo.imagem(h, Campo.icone(x.icone), Vector2(38, 36))
		Campo.texto(h, str(x.tecla), 18, cor, 700).custom_minimum_size.x = 13
		if este:
			_nome.text = x.nome
			_carga.text = x.get("carga", "")
			_foto.texture = Campo.icone(x.icone)
	_apagar()


func _process(dt: float) -> void:
	if _nomes_t > 0.0:
		_nomes_t -= dt
		_apagar()


func _apagar() -> void:
	for n in _nomes:
		n.modulate.a = clampf(_nomes_t / 0.5, 0.0, 1.0)
