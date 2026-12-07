extends Control
## FASE 2 - Livro com quiz. Coloque no nó raiz "Fase2".

enum Estado { ABERTURA, ESCOLHENDO, PERGUNTA, RESPONDENDO, VIRANDO, FIM }

@export_group("Telas")
@export var livro: Control
@export var area_cartas: Control
@export var botao_anterior: BaseButton
@export var botao_proxima: BaseButton
@export var label_pagina: Label

@export_group("Quiz (página direita)")
@export var painel_quiz: Control
@export var carta_destaque: TextureRect
@export var label_nome_mulher: Label
@export var label_pergunta: Label
## Arraste os 4 botões, na ordem de cima para baixo.
@export var botoes_alternativas: Array[Button] = []

@export_group("Placar e mensagens")
@export var linha_placar: HBoxContainer
@export var label_vez: Label
@export var label_mensagem: Label
@export var tamanho_fonte_placar: int = 24

@export_group("Tela final")
@export var tela_final: Control
@export var label_titulo_final: Label
@export var label_vencedor_1: Label
@export var label_vencedor_2: Label
@export var botao_menu: Button
@export_file("*.tscn") var cena_menu: String

@export_group("Animações")
## Cada campo aceita um AnimatedSprite2D ou um VideoStreamPlayer (.ogv).
@export var anim_abertura: CanvasItem
@export var anim_virar_pagina: CanvasItem
@export var anim_acerto: CanvasItem
@export var anim_erro: CanvasItem
## Desligue se a animação de virar página não desenhar o livro inteiro.
@export var esconder_livro_ao_virar: bool = true

@export_group("Efeitos sonoros")
@export var som_clique_carta: AudioStream
@export var som_clique_alternativa: AudioStream
@export var som_clique_pagina: AudioStream
@export var som_clique_menu: AudioStream
@export var som_virar_pagina: AudioStream
@export var som_acerto: AudioStream
@export var som_erro: AudioStream
@export var som_vitoria: AudioStream
@export var canal_de_audio: StringName = &"Master"

@export_group("Cartas na página esquerda")
@export_range(1, 6) var colunas: int = 3
@export_range(1, 6) var linhas: int = 3
@export var tamanho_carta: Vector2 = Vector2(150, 210)
@export_range(0.0, 45.0) var rotacao_maxima: float = 14.0
@export var deslocamento_maximo: float = 14.0

@export_group("Quiz e pontuação")
## Tamanho da carta em destaque em relação às cartas da mesa.
@export_range(1.1, 3.0) var escala_destaque: float = 1.4
@export var mostrar_nome_na_pergunta: bool = true
@export var embaralhar_alternativas: bool = true
@export var pontos_por_acerto: int = 10
## Quanto se PERDE ao errar na fase 2 (0 = não perde nada).
@export var pontos_perdidos_por_erro: int = 0

@export_group("Tempos (segundos)")
@export var tempo_mostrar_resposta: float = 1.0
@export var tempo_mensagem: float = 1.8
## Usado quando uma animação ainda não foi configurada.
@export var tempo_sem_animacao: float = 0.4

@export_group("Teste (rodando a fase 2 sozinha, com F6)")
@export var teste_texturas: Array[Texture2D] = []
@export var teste_pontos_fase1: Array[int] = [30, 10, 20]

var _estado: Estado = Estado.ABERTURA
var _paginas: Array = []          # cada página é uma Array de TextureButton
var _pagina_atual: int = 0
var _pontuacoes: Array[int] = []  # pontuação unificada (começa com os pontos da fase 1)
var _ordem: Array[int] = []       # índices dos jogadores na ordem de jogada
var _posicao_vez: int = 0
var _carta_escolhida: TextureButton
var _dados_pergunta: Dictionary = {}
var _ordem_alternativas: Array = []
var _chave_mensagem: String = ""
var _jogador_mensagem: int = -1


func _ready() -> void:
	randomize()
	if not _configuracao_valida():
		return
	_preparar_nos()
	_carregar_dados()
	_definir_ordem()
	_atualizar_textos()
	await _abrir_fase()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_atualizar_textos()


# ---------- PREPARAÇÃO ----------

func _configuracao_valida() -> bool:
	var obrigatorios := {
		"livro": livro, "area_cartas": area_cartas,
		"botao_anterior": botao_anterior, "botao_proxima": botao_proxima,
		"label_pagina": label_pagina, "painel_quiz": painel_quiz,
		"carta_destaque": carta_destaque, "label_nome_mulher": label_nome_mulher,
		"label_pergunta": label_pergunta, "linha_placar": linha_placar,
		"label_vez": label_vez, "label_mensagem": label_mensagem,
		"tela_final": tela_final, "label_titulo_final": label_titulo_final,
		"label_vencedor_1": label_vencedor_1, "label_vencedor_2": label_vencedor_2,
		"botao_menu": botao_menu,
	}
	var ok := true
	for nome in obrigatorios:
		if obrigatorios[nome] == null:
			push_error("Fase2: o campo '%s' está vazio no Inspetor." % nome)
			ok = false
	if botoes_alternativas.size() != 4 or botoes_alternativas.has(null):
		push_error("Fase2: 'botoes_alternativas' precisa ter os 4 botões.")
		ok = false
	return ok


func _preparar_nos() -> void:
	livro.hide()
	painel_quiz.hide()
	tela_final.hide()
	label_mensagem.hide()
	for anim in [anim_abertura, anim_virar_pagina, anim_acerto, anim_erro]:
		if anim:
			anim.hide()
	# Elementos que não podem bloquear o clique.
	area_cartas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label_mensagem.mouse_filter = Control.MOUSE_FILTER_IGNORE

	carta_destaque.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	carta_destaque.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	carta_destaque.custom_minimum_size = tamanho_carta * escala_destaque

	# Estilo dos botões de virar página (marrons com texto branco) e label da página (preto)
	_estilizar_botao_marrom(botao_anterior)
	_estilizar_botao_marrom(botao_proxima)
	label_pagina.add_theme_color_override("font_color", Color.BLACK)

	botao_anterior.pressed.connect(_ao_mudar_pagina.bind(-1))
	botao_proxima.pressed.connect(_ao_mudar_pagina.bind(1))
	botao_menu.pressed.connect(_ao_voltar_menu)
	for i in botoes_alternativas.size():
		botoes_alternativas[i].pressed.connect(_ao_responder.bind(i))


func _estilizar_botao_marrom(botao: BaseButton) -> void:
	if not (botao is Button):
		push_warning("Fase2: '%s' não é um nó Button comum (é TextureButton), por isso não tem texto." % botao.name)
		return
	var btn := botao as Button

	# Força a cor do texto para BRANCO em todos os estados
	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_pressed_color", Color.WHITE)
	btn.add_theme_color_override("font_focus_color", Color.WHITE)
	btn.add_theme_color_override("font_hover_pressed_color", Color.WHITE)
	btn.add_theme_color_override("font_disabled_color", Color(1.0, 1.0, 1.0, 0.6))

	# Cria a caixa marrom
	var estilo_normal := StyleBoxFlat.new()
	estilo_normal.bg_color = Color("#5C3A21") # Marrom
	estilo_normal.set_corner_radius_all(8)
	estilo_normal.content_margin_left = 16
	estilo_normal.content_margin_right = 16
	estilo_normal.content_margin_top = 8
	estilo_normal.content_margin_bottom = 8

	var estilo_hover := estilo_normal.duplicate()
	estilo_hover.bg_color = Color("#7A4E2D") # Marrom mais claro ao passar o mouse

	var estilo_pressed := estilo_normal.duplicate()
	estilo_pressed.bg_color = Color("#3D2514") # Marrom mais escuro ao clicar

	var estilo_disabled := estilo_normal.duplicate()
	estilo_disabled.bg_color = Color("#5C3A21", 0.45) # Marrom apagado quando não há mais páginas

	# Aplica o fundo marrom em todos os estados (inclusive focus)
	btn.add_theme_stylebox_override("normal", estilo_normal)
	btn.add_theme_stylebox_override("hover", estilo_hover)
	btn.add_theme_stylebox_override("pressed", estilo_pressed)
	btn.add_theme_stylebox_override("focus", estilo_normal)
	btn.add_theme_stylebox_override("disabled", estilo_disabled)


func _carregar_dados() -> void:
	# Cópia da lista, para não alterar os dados guardados no Autoload.
	var cartas: Array = DadosJogo.cartas.duplicate()
	if cartas.is_empty():
		for textura in teste_texturas:
			if textura:
				cartas.append({"id": textura.resource_path.get_file().get_basename(), "textura": textura})

	# Inicia o placar da fase 2 com os pontos já conquistados na fase 1
	if DadosJogo.pontos_fase1.is_empty():
		_pontuacoes = teste_pontos_fase1.duplicate()
	else:
		_pontuacoes = DadosJogo.pontos_fase1.duplicate()
	if _pontuacoes.is_empty():
		_pontuacoes = [0]

	cartas.shuffle()
	_criar_cartas(cartas)


func _criar_cartas(cartas: Array) -> void:
	var por_pagina := colunas * linhas
	for i in cartas.size():
		if i % por_pagina == 0:
			_paginas.append([])
		var botao := TextureButton.new()
		botao.texture_normal = cartas[i]["textura"]
		botao.ignore_texture_size = true
		botao.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		botao.size = tamanho_carta
		botao.pivot_offset = tamanho_carta / 2.0
		botao.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		botao.set_meta("id", cartas[i]["id"])
		# A bagunça é sorteada uma vez só: a carta não "pula" ao voltar à página.
		botao.rotation_degrees = randf_range(-rotacao_maxima, rotacao_maxima)
		botao.set_meta("desvio", Vector2(
			randf_range(-deslocamento_maximo, deslocamento_maximo),
			randf_range(-deslocamento_maximo, deslocamento_maximo)))
		botao.pressed.connect(_ao_escolher_carta.bind(botao))
		botao.mouse_entered.connect(func(): botao.modulate = Color(1.2, 1.2, 1.2))
		botao.mouse_exited.connect(func(): botao.modulate = Color.WHITE)
		area_cartas.add_child(botao)
		botao.hide()
		_paginas.back().append(botao)


## Posiciona em formato de tabela. Se a carta for maior que a célula, elas se sobrepõem.
## Não usamos GridContainer porque containers zeram a rotação dos filhos.
func _posicionar_cartas() -> void:
	if _paginas.is_empty():
		return
	var livre := (area_cartas.size - tamanho_carta).max(Vector2.ZERO)
	var pagina: Array = _paginas[_pagina_atual]
	for i in pagina.size():
		var botao: TextureButton = pagina[i]
		if botao == null:
			continue
		var coluna := i % colunas
		var linha := floori(float(i) / colunas)
		var proporcao := Vector2(
			0.5 if colunas == 1 else float(coluna) / (colunas - 1),
			0.5 if linhas == 1 else float(linha) / (linhas - 1))
		botao.position = livre * proporcao + botao.get_meta("desvio")


func _mostrar_pagina() -> void:
	for p in _paginas.size():
		for botao in _paginas[p]:
			if botao != null:
				botao.visible = p == _pagina_atual
				botao.modulate = Color.WHITE
	_posicionar_cartas()
	_atualizar_textos()


func _definir_ordem() -> void:
	_ordem.assign(range(_pontuacoes.size()))
	# Menor pontuação na fase 1 joga primeiro. Em empate, vem o jogador de menor número.
	_ordem.sort_custom(func(a: int, b: int) -> bool:
		if _pontuacoes[a] == _pontuacoes[b]:
			return a < b
		return _pontuacoes[a] < _pontuacoes[b])
	_posicao_vez = 0


func _jogador_atual() -> int:
	return _ordem[_posicao_vez]


# ---------- FLUXO ----------

func _abrir_fase() -> void:
	_estado = Estado.ABERTURA
	_atualizar_botoes_pagina()
	await _tocar_animacao(anim_abertura)
	if not is_inside_tree():
		return
	if _paginas.is_empty():
		push_error("Fase2: nenhuma carta recebida. Registre na fase 1 ou preencha 'teste_texturas'.")
		_mostrar_resultado()
		return
	livro.show()
	await get_tree().process_frame  # garante o tamanho correto de AreaCartas
	if not is_inside_tree():
		return
	_mostrar_pagina()
	await _mostrar_mensagem("MSG_ESCOLHA_CARTA")
	if not is_inside_tree():
		return
	_liberar_escolha()


func _liberar_escolha() -> void:
	_estado = Estado.ESCOLHENDO
	_atualizar_botoes_pagina()


func _ao_escolher_carta(botao: TextureButton) -> void:
	if _estado != Estado.ESCOLHENDO:
		return
	_estado = Estado.PERGUNTA
	_atualizar_botoes_pagina()
	_tocar_som(som_clique_carta)

	_carta_escolhida = botao
	botao.hide()  # a carta "sai" da mesa e vai para a página direita
	_dados_pergunta = BancoPerguntas.obter(botao.get_meta("id"))
	_ordem_alternativas = range(4)
	if embaralhar_alternativas:
		_ordem_alternativas.shuffle()

	carta_destaque.texture = botao.texture_normal
	for alternativa in botoes_alternativas:
		alternativa.disabled = false
		alternativa.modulate = Color.WHITE
	_atualizar_textos()
	painel_quiz.show()

	painel_quiz.modulate.a = 0.0
	create_tween().tween_property(painel_quiz, "modulate:a", 1.0, 0.25)


func _ao_responder(indice_botao: int) -> void:
	if _estado != Estado.PERGUNTA:
		return  # impede clique duplo
	_estado = Estado.RESPONDENDO
	_tocar_som(som_clique_alternativa)

	var correta: int = _dados_pergunta["correta"]
	var acertou: bool = _ordem_alternativas[indice_botao] == correta

	for i in botoes_alternativas.size():
		botoes_alternativas[i].disabled = true
	# Pinta apenas a escolhida: não entrega a resposta das outras.
	botoes_alternativas[indice_botao].modulate = Color.GREEN if acertou else Color.RED

	var jogador := _jogador_atual()
	if acertou:
		_pontuacoes[jogador] += pontos_por_acerto
	else:
		_pontuacoes[jogador] = maxi(0, _pontuacoes[jogador] - pontos_perdidos_por_erro)
	_atualizar_textos()
	await _esperar(tempo_mostrar_resposta)
	if not is_inside_tree():
		return

	painel_quiz.hide()
	_remover_carta(_carta_escolhida)  # some acertando OU errando

	_tocar_som(som_acerto if acertou else som_erro)
	await _tocar_animacao(anim_acerto if acertou else anim_erro)
	if not is_inside_tree():
		return

	var acabou := _total_cartas() == 0
	if not acertou and not acabou and _ordem.size() > 1:
		_posicao_vez = (_posicao_vez + 1) % _ordem.size()
		_atualizar_textos()
		await _mostrar_mensagem("MSG_PROXIMO_JOGADOR", _jogador_atual())
		if not is_inside_tree():
			return

	if acabou:
		_mostrar_resultado()
		return

	if not _pagina_tem_cartas(_pagina_atual):
		var destino := _buscar_pagina(1)
		if destino == -1:
			destino = _buscar_pagina(-1)
		await _virar_para(destino)
		if not is_inside_tree():
			return

	await _mostrar_mensagem("MSG_ESCOLHA_CARTA")
	if not is_inside_tree():
		return
	_liberar_escolha()


func _remover_carta(botao: TextureButton) -> void:
	if botao == null:
		return
	for pagina in _paginas:
		var i: int = pagina.find(botao)
		if i != -1:
			pagina[i] = null  # mantém o "buraco" para as outras não saírem do lugar
	botao.queue_free()
	_carta_escolhida = null


func _pagina_tem_cartas(indice: int) -> bool:
	for botao in _paginas[indice]:
		if botao != null:
			return true
	return false


func _total_cartas() -> int:
	var total := 0
	for pagina in _paginas:
		for botao in pagina:
			if botao != null:
				total += 1
	return total


## Próxima página COM cartas na direção pedida (-1 ou 1). Retorna -1 se não houver.
func _buscar_pagina(direcao: int) -> int:
	var i := _pagina_atual + direcao
	while i >= 0 and i < _paginas.size():
		if _pagina_tem_cartas(i):
			return i
		i += direcao
	return -1


func _ao_mudar_pagina(direcao: int) -> void:
	if _estado != Estado.ESCOLHENDO:
		return
	var destino := _buscar_pagina(direcao)
	if destino == -1:
		return
	_tocar_som(som_clique_pagina)
	await _virar_para(destino)
	if not is_inside_tree():
		return
	_liberar_escolha()


func _virar_para(destino: int) -> void:
	var voltando := destino < _pagina_atual
	_estado = Estado.VIRANDO
	_atualizar_botoes_pagina()
	_tocar_som(som_virar_pagina)
	area_cartas.hide()
	if esconder_livro_ao_virar and anim_virar_pagina:
		livro.hide()
	# Para voltar, a mesma animação toca de trás para frente.
	await _tocar_animacao(anim_virar_pagina, voltando)
	if not is_inside_tree():
		return
	_pagina_atual = destino
	livro.show()
	area_cartas.show()
	_mostrar_pagina()


func _atualizar_botoes_pagina() -> void:
	var liberado := _estado == Estado.ESCOLHENDO
	botao_anterior.disabled = not liberado or _buscar_pagina(-1) == -1
	botao_proxima.disabled = not liberado or _buscar_pagina(1) == -1


# ---------- RESULTADO ----------

func _vencedores(pontos: Array[int]) -> Array[int]:
	var lista: Array[int] = []
	var maior: int = pontos.max()
	for i in pontos.size():
		if pontos[i] == maior:
			lista.append(i)
	return lista


func _mostrar_resultado() -> void:
	_estado = Estado.FIM
	livro.hide()
	label_mensagem.hide()
	_atualizar_textos()
	tela_final.show()
	tela_final.move_to_front()
	_tocar_som(som_vitoria)


func _nomes(jogadores: Array[int]) -> String:
	var nomes := PackedStringArray()
	for j in jogadores:
		nomes.append(_nome_jogador(j))
	return ", ".join(nomes)


func _atualizar_resultado() -> void:
	label_titulo_final.text = tr("TITULO_FIM_DE_JOGO")
	label_vencedor_2.hide()

	if _pontuacoes.size() == 1:
		label_vencedor_1.text = "%s\n%s" % [tr("MSG_VITORIA"), tr("TEXTO_PONTOS") % _pontuacoes[0]]
		return

	var vencedores := _vencedores(_pontuacoes)
	if vencedores.size() == 1:
		label_vencedor_1.text = tr("MSG_VITORIA_GERAL") % _nomes(vencedores)
	else:
		label_vencedor_1.text = tr("MSG_EMPATE_GERAL") % _nomes(vencedores)

	var linhas_placar := PackedStringArray()
	for i in _pontuacoes.size():
		linhas_placar.append(tr("VITORIA_LINHA_PONTOS") % [i + 1, _pontuacoes[i]])
	label_vencedor_2.text = "\n".join(linhas_placar)
	label_vencedor_2.show()


func _ao_voltar_menu() -> void:
	if cena_menu.is_empty():
		push_error("Fase2: escolha a 'cena_menu' no Inspetor.")
		return
	botao_menu.disabled = true
	_tocar_som(som_clique_menu)
	if som_clique_menu:
		# Pequena espera para o clique ser ouvido antes de trocar de cena.
		await _esperar(minf(som_clique_menu.get_length(), 0.4))
	if not is_inside_tree():
		return
	DadosJogo.limpar()
	get_tree().change_scene_to_file(cena_menu)


# ---------- TEXTOS (tradução) ----------

func _nome_jogador(indice: int) -> String:
	return tr("TEXTO_NOME_JOGADOR") % (indice + 1)


## Redesenha TODOS os textos. Também é chamado quando o idioma muda.
func _atualizar_textos() -> void:
	_atualizar_placar()
	_atualizar_botoes_texto()
	botao_menu.text = tr("BOTAO_VOLTAR_MENU")

	if _paginas.is_empty():
		label_pagina.text = ""
	else:
		label_pagina.text = tr("TEXTO_PAGINA") % [_pagina_atual + 1, _paginas.size()]

	if not _dados_pergunta.is_empty():
		label_nome_mulher.text = _dados_pergunta["nome"]
		label_nome_mulher.visible = mostrar_nome_na_pergunta
		label_pergunta.text = tr(_dados_pergunta["pergunta"])
		for i in botoes_alternativas.size():
			botoes_alternativas[i].text = tr(_dados_pergunta["alternativas"][_ordem_alternativas[i]])

	if not _chave_mensagem.is_empty():
		if _jogador_mensagem >= 0:
			label_mensagem.text = tr(_chave_mensagem) % _nome_jogador(_jogador_mensagem)
		else:
			label_mensagem.text = tr(_chave_mensagem)

	if _estado == Estado.FIM:
		_atualizar_resultado()


func _atualizar_botoes_texto() -> void:
	# Só escreve se for um Button comum (TextureButton não tem texto).
	if botao_anterior is Button:
		botao_anterior.text = tr("BOTAO_PAGINA_ANTERIOR")
	if botao_proxima is Button:
		botao_proxima.text = tr("BOTAO_PROXIMA_PAGINA")


func _atualizar_placar() -> void:
	if _ordem.is_empty():
		return
	while linha_placar.get_child_count() < _pontuacoes.size():
		var novo := Label.new()
		novo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		novo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		linha_placar.add_child(novo)
	for i in _pontuacoes.size():
		var label: Label = linha_placar.get_child(i)
		label.add_theme_font_size_override("font_size", tamanho_fonte_placar)
		if _pontuacoes.size() == 1:
			label.text = tr("TEXTO_PONTOS") % _pontuacoes[0]
		else:
			label.text = tr("PLACAR_JOGADOR") % [i + 1, _pontuacoes[i]]
		var da_vez := i == _jogador_atual() and _estado != Estado.FIM
		label.modulate = Color(1.0, 0.85, 0.2) if da_vez else Color.WHITE
	label_vez.text = tr("TEXTO_VEZ") % _nome_jogador(_jogador_atual())
	label_vez.visible = _estado != Estado.FIM


# ---------- UTILIDADES ----------

func _mostrar_mensagem(chave: String, jogador: int = -1) -> void:
	_chave_mensagem = chave
	_jogador_mensagem = jogador
	_atualizar_textos()
	label_mensagem.show()
	await _esperar(tempo_mensagem)
	if not is_inside_tree():
		return
	label_mensagem.hide()
	_chave_mensagem = ""


func _esperar(segundos: float) -> void:
	if not is_inside_tree():
		return
	await get_tree().create_timer(segundos).timeout


## Escolhe como tocar, conforme o tipo de nó colocado no campo.
func _tocar_animacao(anim: CanvasItem, ao_contrario: bool = false) -> void:
	if anim is VideoStreamPlayer:
		await _tocar_video(anim)  # vídeo não toca ao contrário
	else:
		await _tocar_sprite(anim as AnimatedSprite2D, ao_contrario)


func _tocar_video(video: VideoStreamPlayer) -> void:
	if video.stream == null:
		await _esperar(tempo_sem_animacao)
		return
	# Com loop ligado o sinal "finished" não seria emitido.
	video.loop = false
	video.show()
	video.play()
	if video.is_playing():
		await video.finished
	else:
		push_warning("Fase2: o vídeo de '%s' não tocou." % video.name)
		await _esperar(tempo_sem_animacao)
	if not is_inside_tree():
		return
	video.stop()
	video.hide()


## Toca a animação UMA vez e espera terminar. Usa a animação selecionada
## no campo "Animation" do AnimatedSprite2D.
func _tocar_sprite(anim: AnimatedSprite2D, ao_contrario: bool) -> void:
	if anim == null or anim.sprite_frames == null \
			or not anim.sprite_frames.has_animation(anim.animation) \
			or anim.sprite_frames.get_frame_count(anim.animation) == 0 \
			or anim.sprite_frames.get_animation_speed(anim.animation) <= 0.0 \
			or is_zero_approx(anim.speed_scale):
		await _esperar(tempo_sem_animacao)
		return
	# Com loop ligado o sinal "animation_finished" nunca seria emitido.
	anim.sprite_frames.set_animation_loop(anim.animation, false)
	anim.show()
	anim.stop()
	if ao_contrario:
		anim.play_backwards(anim.animation)
	else:
		anim.play(anim.animation)
	await anim.animation_finished
	if not is_inside_tree():
		return
	anim.hide()


func _tocar_som(som: AudioStream) -> void:
	if som == null or not is_inside_tree():
		return
	var player := AudioStreamPlayer.new()
	player.stream = som
	player.bus = canal_de_audio
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()
