@tool
extends Control

@export var text: String = "Jogar":
	set(val):
		text = val
		queue_redraw()

@export var font_size: int = 32:
	set(val):
		font_size = val
		queue_redraw()

# Raio do círculo (distância do centro até ao texto)
@export var radius: float = 120.0:
	set(val):
		radius = val
		queue_redraw()

# Ângulo total da curvatura em graus
@export_range(10.0, 360.0) var arc_degrees: float = 80.0:
	set(val):
		arc_degrees = val
		queue_redraw()

@export var font_color: Color = Color(0.2, 0.1, 0.05, 1.0):
	set(val):
		font_color = val
		queue_redraw()

@export var font: Font:
	set(val):
		font = val
		queue_redraw()

func _draw() -> void:
	if text.is_empty():
		return
		
	var active_font = font if font else ThemeDB.fallback_font
	var total_chars = text.length()
	var arc_rad = deg_to_rad(arc_degrees)
	
	var step_angle = arc_rad / max(total_chars - 1, 1)
	# Arco centrado no topo (-PI / 2)
	var start_angle = -PI / 2.0 - (arc_rad / 2.0)
	
	for i in range(total_chars):
		var char_str = text[i]
		var angle = start_angle + (step_angle * i)
		
		# Coordenadas polares
		var char_pos = Vector2(cos(angle), sin(angle)) * radius
		
		# Aplica a rotação de cada letra
		draw_set_transform(char_pos, angle + PI / 2.0, Vector2.ONE)
		draw_string(active_font, Vector2(-font_size * 0.25, 0), char_str, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size, font_color)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
