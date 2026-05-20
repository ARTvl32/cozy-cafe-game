extends Node2D

var _sakura_particles: Array[Dictionary] = []
var _windows: Array[Rect2] = []
var _buildings: Array[Rect2] = []
var _buttons: Array[Button] = []
var _time: float = 0.0
var _title_scale: float = 1.0
var _title_dir: float = 1.0

func _ready() -> void:
	_buildings = [
		Rect2(0, 400, 160, 320),   Rect2(140, 450, 120, 270),
		Rect2(240, 380, 180, 340), Rect2(390, 430, 100, 290),
		Rect2(470, 360, 200, 360), Rect2(650, 420, 140, 300),
		Rect2(760, 390, 170, 330), Rect2(900, 440, 110, 280),
		Rect2(980, 370, 200, 350), Rect2(1160, 410, 140, 310),
	]
	for b: Rect2 in _buildings:
		for wy in range(int(b.position.y) + 20, int(b.position.y + b.size.y) - 20, 25):
			for wx in range(int(b.position.x) + 8, int(b.position.x + b.size.x) - 8, 18):
				if randf() > 0.4:
					_windows.append(Rect2(wx, wy, 8, 10))
	for i in 20:
		_sakura_particles.append({
			"x": randf_range(0.0, 1280.0),
			"y": randf_range(-50.0, 720.0),
			"speed": randf_range(40.0, 100.0),
			"drift": randf_range(-20.0, 20.0),
			"size": randf_range(4.0, 10.0),
			"rot": randf_range(0.0, TAU),
			"rot_speed": randf_range(-2.0, 2.0),
		})
	_ready_ui()

func _process(delta: float) -> void:
	_time += delta
	_title_scale += _title_dir * delta * 0.3
	if _title_scale > 1.08: _title_dir = -1.0
	if _title_scale < 0.95: _title_dir = 1.0
	for p: Dictionary in _sakura_particles:
		p["y"] = float(p["y"]) + float(p["speed"]) * delta
		p["x"] = float(p["x"]) + float(p["drift"]) * delta
		p["rot"] = float(p["rot"]) + float(p["rot_speed"]) * delta
		if float(p["y"]) > 780.0:
			p["y"] = -15.0
			p["x"] = randf_range(0.0, 1280.0)
	queue_redraw()

func _draw() -> void:
	_draw_background()
	_draw_sakura()
	_draw_title()
	_draw_deco_cups()

func _draw_background() -> void:
	var sky: Color = GameConfig.COLOR_SKY.lerp(GameConfig.COLOR_SAKURA, 0.4)
	draw_rect(Rect2(0, 0, 1280, 720), sky)
	draw_circle(Vector2(1100, 120), 60.0, Color(1.0, 0.95, 0.70))
	draw_circle(Vector2(1100, 120), 56.0, Color(1.0, 0.98, 0.85))
	var b_color: Color = Color(0.30, 0.28, 0.38, 0.85)
	for b: Rect2 in _buildings:
		draw_rect(b, b_color)
	for w: Rect2 in _windows:
		draw_rect(w, Color(1.0, 0.95, 0.60, 0.7))
	draw_rect(Rect2(0, 600, 1280, 120), Color(0.55, 0.52, 0.50))
	draw_rect(Rect2(0, 598, 1280, 5), Color(0.40, 0.38, 0.36))
	draw_rect(Rect2(440, 300, 400, 310), GameConfig.COLOR_WASHI)
	draw_rect(Rect2(440, 300, 400, 310), GameConfig.COLOR_WOOD, false, 3)
	var awpts := PackedVector2Array([
		Vector2(430, 295), Vector2(850, 295),
		Vector2(870, 330), Vector2(410, 330),
	])
	draw_colored_polygon(awpts, GameConfig.COLOR_TORII)
	for i in range(0, 440, 30):
		draw_line(Vector2(430.0 + i, 295), Vector2(410.0 + i, 330),
				  Color(1, 1, 1, 0.3), 2)
	draw_rect(Rect2(590, 450, 100, 160), Color(0.60, 0.42, 0.22))
	draw_rect(Rect2(590, 450, 100, 160), GameConfig.COLOR_DARK, false, 2)
	draw_circle(Vector2(680, 535), 5.0, Color(0.9, 0.8, 0.2))
	draw_rect(Rect2(460, 370, 110, 100), GameConfig.COLOR_SKY.lerp(Color(1,1,1), 0.4))
	draw_rect(Rect2(460, 370, 110, 100), GameConfig.COLOR_DARK, false, 2)
	draw_rect(Rect2(710, 370, 110, 100), GameConfig.COLOR_SKY.lerp(Color(1,1,1), 0.4))
	draw_rect(Rect2(710, 370, 110, 100), GameConfig.COLOR_DARK, false, 2)
	draw_rect(Rect2(540, 310, 200, 45), GameConfig.COLOR_WOOD)
	draw_rect(Rect2(540, 310, 200, 45), GameConfig.COLOR_DARK, false, 2)
	draw_string(ThemeDB.fallback_font, Vector2(560, 342),
				"Cozy Café", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, GameConfig.COLOR_WASHI)

func _draw_title() -> void:
	var center: Vector2 = Vector2(640, 180)
	var font_size: int = int(52.0 * _title_scale)
	var text: String = "Cozy Café"
	var offset: Vector2 = Vector2(float(font_size) * float(text.length()) * 0.28, 0.0)
	draw_string(ThemeDB.fallback_font, center + Vector2(3, 3) - offset,
				text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(0, 0, 0, 0.35))
	draw_string(ThemeDB.fallback_font, center - offset,
				text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, GameConfig.COLOR_WASHI)

func _draw_sakura() -> void:
	var petal_color: Color = GameConfig.COLOR_SAKURA.lerp(Color(1, 1, 1), 0.3)
	for p: Dictionary in _sakura_particles:
		var px: float = float(p["x"])
		var py: float = float(p["y"])
		var prot: float = float(p["rot"])
		var psize: float = float(p["size"])
		var pts := PackedVector2Array()
		for i in 5:
			var a: float = prot + TAU * float(i) / 5.0
			pts.append(Vector2(px + cos(a) * psize, py + sin(a) * psize * 0.5))
		draw_colored_polygon(pts, petal_color)

func _draw_deco_cups() -> void:
	DrawUtils.draw_cup(self, Vector2(80, 640), GameConfig.COLOR_MATCHA, 1.3)
	DrawUtils.draw_cup(self, Vector2(1200, 640),
					   GameConfig.COLOR_TORII.lerp(Color(0.8, 0.5, 0.2), 0.5), 1.3)

func _ready_ui() -> void:
	var btn_labels: Array[String] = ["Jogar", "Créditos", "Sair"]
	var btn_colors: Array[Color] = [
		Color(0.45, 0.70, 0.40),
		Color(0.72, 0.52, 0.32),
		Color(0.75, 0.30, 0.25),
	]
	for i in btn_labels.size():
		var btn := Button.new()
		btn.text = btn_labels[i]
		btn.size = Vector2(200, 52)
		btn.position = Vector2(540, 510 + i * 70)
		btn.add_theme_color_override("font_color", GameConfig.COLOR_WASHI)
		btn.add_theme_color_override("font_hover_color", GameConfig.COLOR_GOLD)
		var style := StyleBoxFlat.new()
		style.bg_color = btn_colors[i]
		style.corner_radius_top_left = 12
		style.corner_radius_top_right = 12
		style.corner_radius_bottom_left = 12
		style.corner_radius_bottom_right = 12
		btn.add_theme_stylebox_override("normal", style)
		var style_h: StyleBoxFlat = style.duplicate() as StyleBoxFlat
		style_h.bg_color = btn_colors[i].lightened(0.15)
		btn.add_theme_stylebox_override("hover", style_h)
		btn.add_theme_font_size_override("font_size", 22)
		add_child(btn)
		_buttons.append(btn)
	_buttons[0].pressed.connect(_on_play)
	_buttons[1].pressed.connect(_on_credits)
	_buttons[2].pressed.connect(_on_quit)

func _on_play() -> void:
	AudioManager.play_sfx("click")
	get_tree().change_scene_to_file("res://scenes/SelecaoDeFase.tscn")

func _on_credits() -> void:
	AudioManager.play_sfx("click")
	get_tree().change_scene_to_file("res://scenes/Creditos.tscn")

func _on_quit() -> void:
	get_tree().quit()
