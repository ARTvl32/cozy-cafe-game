class_name ReputationBar
extends Node2D

signal reputation_changed(value: float, max_val: float)
signal game_over

var value: float = GameConfig.REP_INITIAL
var max_value: float = GameConfig.REP_MAX

var _shake := 0.0
var _flash_color := Color.WHITE
var _flash_t := 0.0

func _process(delta: float) -> void:
	if _shake > 0:
		_shake -= delta * 8.0
		_shake = maxf(_shake, 0.0)
	if _flash_t > 0:
		_flash_t -= delta * 4.0
		_flash_t = maxf(_flash_t, 0.0)
	queue_redraw()

func _draw() -> void:
	var bar_w := 340.0
	var bar_h := 22.0
	var sx := sin(_shake * 30.0) * _shake * 5.0
	# Fundo da barra
	draw_rect(Rect2(sx, 0, bar_w, bar_h), Color(0.25, 0.15, 0.10))
	draw_rect(Rect2(sx, 0, bar_w, bar_h), Color(0.4, 0.3, 0.25), false, 1.5)
	# Preenchimento
	var fill := (value / max_value) * bar_w
	var fill_color := _get_fill_color()
	if _flash_t > 0:
		fill_color = fill_color.lerp(_flash_color, _flash_t)
	draw_rect(Rect2(sx, 0, fill, bar_h), fill_color)
	# Corações decorativos
	var hearts := int((value / max_value) * 5)
	for i in 5:
		var hx := sx + 8 + i * 66.0
		var hc := GameConfig.COLOR_TORII if i < hearts else Color(0.4, 0.3, 0.3, 0.5)
		_draw_heart(Vector2(hx + 25, bar_h * 0.5), 8, hc)
	# Linha de vitória (70%)
	var win_x := sx + (0.7 * bar_w)
	draw_line(Vector2(win_x, -4), Vector2(win_x, bar_h + 4),
	          GameConfig.COLOR_GOLD, 2.0)

func _draw_heart(pos: Vector2, size: float, color: Color) -> void:
	# Coração simplificado com dois arcos + triângulo
	draw_circle(pos + Vector2(-size*0.5, -size*0.2), size*0.55, color)
	draw_circle(pos + Vector2(size*0.5, -size*0.2), size*0.55, color)
	var pts := PackedVector2Array([
		pos + Vector2(-size, size*0.2),
		pos + Vector2(size, size*0.2),
		pos + Vector2(0, size*1.1),
	])
	draw_colored_polygon(pts, color)

func _get_fill_color() -> Color:
	var ratio := value / max_value
	if ratio > 0.6:
		return GameConfig.COLOR_MATCHA
	elif ratio > 0.3:
		return GameConfig.COLOR_GOLD
	else:
		return GameConfig.COLOR_TORII

func gain(amount: float) -> void:
	value = minf(value + amount, max_value)
	_flash_color = GameConfig.COLOR_MATCHA
	_flash_t = 1.0
	reputation_changed.emit(value, max_value)

func lose(amount: float) -> void:
	value = maxf(value - amount, 0.0)
	_shake = 1.0
	_flash_color = GameConfig.COLOR_TORII
	_flash_t = 1.0
	reputation_changed.emit(value, max_value)
	if value <= 0.0:
		game_over.emit()

func get_ratio() -> float:
	return value / max_value

func reset() -> void:
	value = GameConfig.REP_INITIAL
