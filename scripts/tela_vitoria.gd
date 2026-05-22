extends Node2D

var _time: float = 0.0
var _stars_shown: int = 0
var _star_timer: float = 0.0
var _coins_earned: int = 0
var _day_num: int = 1
var _particles: Array[Dictionary] = []

func _ready() -> void:
	_day_num = GameState.current_day + 1
	_stars_shown = 0
	_star_timer = 0.6
	if GameState.current_day < GameState.day_results.size():
		var res: Dictionary = GameState.day_results[GameState.current_day]
		_coins_earned = int(res.get("coins", 0))
	for i in 30:
		_particles.append({
			"x": randf_range(100.0, 1180.0),
			"y": randf_range(-20.0, 300.0),
			"vy": randf_range(60.0, 160.0),
			"life": randf_range(1.0, 3.0),
			"color": ([GameConfig.COLOR_SAKURA, GameConfig.COLOR_GOLD,
					   GameConfig.COLOR_MATCHA] as Array[Color])[randi() % 3],
			"size": randf_range(4.0, 10.0),
		})
	_build_buttons()

func _process(delta: float) -> void:
	_time += delta
	_star_timer -= delta
	if _star_timer <= 0.0 and _stars_shown < 3:
		_stars_shown += 1
		_star_timer = 0.4
		AudioManager.play_sfx("coin")
	for p: Dictionary in _particles:
		p["y"] = float(p["y"]) + float(p["vy"]) * delta
		p["life"] = float(p["life"]) - delta
	_particles = _particles.filter(func(p: Dictionary) -> bool: return float(p["life"]) > 0.0)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0,0,1280,720), GameConfig.COLOR_SAKURA.lerp(GameConfig.COLOR_WASHI, 0.5))
	for p: Dictionary in _particles:
		var c: Color = p["color"]
		c.a = clampf(float(p["life"]), 0.0, 1.0)
		draw_circle(Vector2(float(p["x"]), float(p["y"])), float(p["size"]), c)
	draw_rect(Rect2(290,100,700,500), GameConfig.COLOR_WASHI)
	draw_rect(Rect2(290,100,700,500), GameConfig.COLOR_GOLD, false, 4)
	if _day_num == 4:
		draw_string(ThemeDB.fallback_font, Vector2(360,160),
					"Fim do Jogo!", HORIZONTAL_ALIGNMENT_LEFT, -1, 46, GameConfig.COLOR_GOLD)
		draw_string(ThemeDB.fallback_font, Vector2(320,215),
					"Kaito conquistou Shimokitazawa! ☕", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, GameConfig.COLOR_WOOD)
		draw_string(ThemeDB.fallback_font, Vector2(330,248),
					"O café da vovó voltou a brilhar no bairro.", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, GameConfig.COLOR_WOOD.lightened(0.2))
	else:
		draw_string(ThemeDB.fallback_font, Vector2(400,175),
					"Dia %d Concluído!" % _day_num, HORIZONTAL_ALIGNMENT_LEFT, -1, 40, GameConfig.COLOR_DARK)
		draw_string(ThemeDB.fallback_font, Vector2(430,215),
					"Ótimo trabalho, Kaito!", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, GameConfig.COLOR_WOOD)
	for i in 3:
		var sx: float = 520.0 + float(i) * 80.0
		var filled: bool = i < _stars_shown
		_draw_star(Vector2(sx, 270.0), 32.0, GameConfig.COLOR_GOLD if filled else Color(0.7,0.7,0.7,0.4))
	draw_circle(Vector2(440, 342), 16.0, GameConfig.COLOR_GOLD)
	draw_string(ThemeDB.fallback_font, Vector2(433,348), "¥", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, GameConfig.COLOR_DARK)
	draw_string(ThemeDB.fallback_font, Vector2(465,350),
				"Moedas ganhas: %d" % _coins_earned, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, GameConfig.COLOR_DARK)
	draw_string(ThemeDB.fallback_font, Vector2(465,385),
				"Total: %d moedas" % GameState.coins, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, GameConfig.COLOR_WOOD)

func _draw_star(pos: Vector2, size: float, color: Color) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var angle: float = TAU * float(i) / 10.0 - PI * 0.5
		var r: float = size if i % 2 == 0 else size * 0.4
		pts.append(pos + Vector2(cos(angle)*r, sin(angle)*r))
	draw_colored_polygon(pts, color)

func _build_buttons() -> void:
	var has_next: bool = GameState.current_day + 1 < GameConfig.DAYS.size()
	var labels: Array[String] = []
	var colors: Array[Color] = []
	if has_next:
		labels.append("Próximo Dia");  colors.append(GameConfig.COLOR_MATCHA)
	else:
		labels.append("Créditos");     colors.append(GameConfig.COLOR_GOLD)
	labels.append("Selecionar Fase"); colors.append(GameConfig.COLOR_WOOD)
	labels.append("Menu Principal");  colors.append(Color(0.5, 0.5, 0.5))
	for i in labels.size():
		var btn := Button.new()
		btn.text = labels[i]
		btn.size = Vector2(220, 50)
		btn.position = Vector2(530, 490 + i * 64)
		var style := StyleBoxFlat.new()
		style.bg_color = colors[i]
		style.corner_radius_top_left = 10; style.corner_radius_top_right = 10
		style.corner_radius_bottom_left = 10; style.corner_radius_bottom_right = 10
		btn.add_theme_stylebox_override("normal", style)
		btn.add_theme_color_override("font_color", GameConfig.COLOR_WASHI)
		btn.add_theme_font_size_override("font_size", 20)
		add_child(btn)
		btn.pressed.connect(_btn_pressed.bind(labels[i]))

func _btn_pressed(label: String) -> void:
	AudioManager.play_sfx("click")
	match label:
		"Próximo Dia":
			GameState.current_day += 1
			get_tree().change_scene_to_file("res://scenes/Tutorial.tscn")
		"Créditos":
			get_tree().change_scene_to_file("res://scenes/Creditos.tscn")
		"Selecionar Fase":
			get_tree().change_scene_to_file("res://scenes/SelecaoDeFase.tscn")
		"Menu Principal":
			get_tree().change_scene_to_file("res://scenes/MenuPrincipal.tscn")
