extends Node
## Os três modelos da tela da Venda, com a partida de verdade por trás. Uso: fotos.tscn -- pasta=C:/onde/salvar modo=normal (ou completa)

var j: Prototipo
var pasta := ""
var modo := "normal"


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("pasta="):
			pasta = a.trim_prefix("pasta=")
		if a.begins_with("modo="):
			modo = a.trim_prefix("modo=")
	j = Prototipo.new()
	j.direto = true
	add_child(j)
	await _espera(10)
	if modo == "completa":
		j.telas.fechar()
		await j.partir_completa()
	else:
		j.partir_de("cento")
	await _espera(20)
	j.telas.fechar()
	j.dinheiro = 14000.0
	j.tem.erase("turbo")
	await _todas(modo, "misturador" if modo == "normal" else "refinadora", modo == "normal")
	if modo == "normal":
		await _todas("fechada", "l3", false)
	get_tree().quit()


func _todas(nome: String, quer: String, ferramentas: bool) -> void:
	for q: String in ["a", "b", "c"]:
		j.telas.abrir_loja()
		var velha: LojaProto = j.telas.loja
		var nova: LojaProto = load("res://prototipo/opcoes_venda/%s.gd" % q).new()
		nova.jogo = j
		velha.get_parent().add_child(nova)
		velha.free()
		j.telas.loja = nova
		nova.sel = quer if quer.begins_with("l") else "c" + quer
		nova.desenhar()
		await _foto("%s_%s" % [q, nome])
		if ferramentas:
			nova.pagina = 1
			nova._escolher("fpotes", true)
			await _foto("%s_ferramentas" % q)
		j.telas.fechar()


func _espera(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _foto(nome: String) -> void:
	await _espera(8)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(pasta.path_join(nome + ".jpg"), 0.92)
