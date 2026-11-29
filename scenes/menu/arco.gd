@tool
extends Label

## Marque para fazer o texto cair como uma fita (formato ∪)
@export var invert_curve: bool = true:
	set(val):
		invert_curve = val
		queue_redraw()

## Raio da curva (quanto MAIOR o número, mais suave e aberta fica a curva)
@export_range(30.0, 1000.0, 5.0) var radius: float = 180.0:
	set(val):
		radius = max(val, 10.0)
		queue_redraw()

## Ajuste fino para subir ou descer o texto até encaixar na faixa
@export_range(-150.0, 150.0, 1.0) var vertical_offset: float = 0.0:
	set(val):
		vertical_offset = val
		queue_redraw()

## Espaço extra entre as letras (em píxeis)
@export_range(-10.0, 50.0, 1.0) var letter_spacing: float = 4.0:
	set(val):
		letter_spacing = val
		queue_redraw()

## Cor do texto
@export var text_color: Color = Color.WHITE:
	set(val):
		text_color = val
		queue_redraw()


func _enter_tree() -> void:
	add_theme_color_override("font_color", Color.TRANSPARENT)
	queue_redraw()


func _exit_tree() -> void:
	remove_theme_color_override("font_color")


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		queue_redraw()


func _draw() -> void:
	if text.is_empty():
		return

	# Busca a tradução diretamente no servidor global, ignorando contextos do nó
	var translated_text: String = TranslationServer.translate(text)

	var current_font: Font = get_theme_font("font")
	if not current_font:
		current_font = ThemeDB.fallback_font

	var current_size: int = get_theme_font_size("font_size")
	if current_size <= 0:
		current_size = 16

	# 1. Mede a largura real de cada caractere
	var char_widths: Array[float] = []
	var total_arc_length: float = 0.0

	for i in range(translated_text.length()):
		var ch: String = translated_text[i]
		var w: float = current_font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, current_size).x + letter_spacing
		char_widths.append(w)
		total_arc_length += w

	var total_arc_rad: float = total_arc_length / radius
	var center: Vector2 = (size * 0.5) + Vector2(0.0, vertical_offset)

	var circle_center: Vector2
	var start_angle: float

	if not invert_curve:
		# Curva tradicional para cima (∩)
		circle_center = Vector2(center.x, center.y + radius)
		start_angle = -PI / 2.0 - (total_arc_rad / 2.0)
	else:
		# Curva caída / fita pendurada (∪)
		circle_center = Vector2(center.x, center.y - radius)
		start_angle = PI / 2.0 + (total_arc_rad / 2.0)

	var current_dist: float = 0.0

	# 2. Desenha cada letra acompanhando a inclinação da curva
	for i in range(translated_text.length()):
		var ch: String = translated_text[i]
		var w: float = char_widths[i]
		var char_mid_dist: float = current_dist + (w * 0.5)

		var angle: float
		var char_rot: float

		if not invert_curve:
			angle = start_angle + (char_mid_dist / radius)
			char_rot = angle + PI / 2.0
		else:
			angle = start_angle - (char_mid_dist / radius)
			# Inclinação natural acompanhando a descida e subida da fita
			char_rot = angle - PI / 2.0

		var char_pos: Vector2 = circle_center + Vector2(cos(angle), sin(angle)) * radius

		draw_set_transform(char_pos, char_rot, Vector2.ONE)
		draw_string(
			current_font,
			Vector2(-w * 0.5, current_size * 0.35),
			ch,
			HORIZONTAL_ALIGNMENT_CENTER,
			-1,
			current_size,
			text_color
		)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		current_dist += w
