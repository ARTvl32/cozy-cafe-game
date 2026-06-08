extends Node2D

var _time := 0.0
var _day_cards: Array = []   # [{rect, day_index, hover}]

const CARD_W := 180.0
const CARD_H := 220.0
const CARD_MARGIN := 30.0

func _ready() -> void:
	_build_cards()
	_build_back_button()
	_build_shop_button()

func _build_cards() -> void:
	var total := GameConfig.DAYS.size()
	var total_w := total * CARD_W + (total - 1) * CARD_MARGIN
	var start_x := (1280.0 - total_w) * 0.5
	for i in total:
		var x := start_x + i * (CARD_W + CARD_MARGIN)
		var y := 260.0
		_day_cards.append({
			"rect": Rect2(x, y, CARD_W, CARD_H),
			"day_index": i,
			"hover": false,
		})

func _build_back_button() -> void:
	var btn := Button.new()
	btn.text = "← Voltar"
	btn.size = Vector2(140, 44)
	btn.position = Vector2(30, 30)
	var style := StyleBoxFlat.new()
	style.bg_color = GameConfig.COLOR_WOOD
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	btn.add_theme_stylebox_override("normal", style)
	btn.add_theme_color_override("font_color", GameConfig.COLOR_WASHI)
	btn.add_theme_font_size_override("font_size", 18)
	add_child(btn)
	btn.pressed.connect(func():
		AudioManager.play_sfx("click")
		get_tree().change_scene_to_file("res://scenes/MenuPrincipal.tscn"))

func _build_shop_button() -> void:
	var btn := Button.new()
	btn.text = "Loja  ¥"
	btn.size = Vector2(140, 44)
	btn.position = Vector2(1110, 30)
	var style := StyleBoxFlat.new()
	style.bg_color = GameConfig.COLOR_GOLD
	style.corner_radius_top_left = 8; style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8; style.corner_radius_bottom_right = 8
	btn.add_theme_stylebox_override("normal", style)
	btn.add_theme_color_override("font_color", GameConfig.COLOR_DARK)
	btn.add_theme_font_size_override("font_size", 18)
	add_child(btn)
	btn.pressed.connect(func():
		AudioManager.play_sfx("click")
		get_tree().change_scene_to_file("res://scenes/Loja.tscn"))

func _process(delta: float) -> void:
	_time += delta
	queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		for card in _day_cards:
			card.hover = card.rect.has_point(event.position)
	elif event is InputEventMouseButton and event.pressed \
		 and event.button_index == MOUSE_BUTTON_LEFT:
		for card in _day_cards:
			if card.rect.has_point(event.position):
				_try_select_day(card.day_index)

func _try_select_day(day_index: int) -> void:
	if day_index >= GameState.unlocked_days:
		return
	AudioManager.play_sfx("click")
	GameState.current_day = day_index
	get_tree().change_scene_to_file("res://scenes/Tutorial.tscn")

func _draw() -> void:
	# Fundo
	draw_rect(Rect2(0, 0, 1280, 720),
			  GameConfig.COLOR_WASHI.lerp(GameConfig.COLOR_SAKURA, 0.2))
	_draw_deco_bg()
	# Título
	draw_string(ThemeDB.fallback_font, Vector2(460, 120),
				"Selecionar Dia", HORIZONTAL_ALIGNMENT_LEFT, -1, 44,
				GameConfig.COLOR_DARK)
	draw_string(ThemeDB.fallback_font, Vector2(430, 165),
				"Moedas: %d" % GameState.coins, HORIZONTAL_ALIGNMENT_LEFT, -1, 22,
				GameConfig.COLOR_WOOD)
	# Cards
	for card in _day_cards:
		_draw_day_card(card)

func _draw_deco_bg() -> void:
	# Decoração leve de fundo
	for i in 6:
		var bx := 150.0 + i * 180.0
		draw_circle(Vector2(bx, 700), 40, GameConfig.COLOR_SAKURA.lerp(Color(1,1,1),0.5))
	DrawUtils.draw_cup(self, Vector2(100, 680), GameConfig.COLOR_MATCHA, 1.0)
	DrawUtils.draw_cup(self, Vector2(1180, 680), GameConfig.COLOR_TORII.lerp(Color(0.8,0.5,0.2),0.5), 1.0)

func _draw_day_card(card: Dictionary) -> void:
	var r: Rect2 = card.rect
	var di: int = card.day_index
	var locked := di >= GameState.unlocked_days
	var stars := GameState.get_day_stars(di)
	var hover: bool = card.hover and not locked

	# Sombra
	draw_rect(Rect2(r.position + Vector2(4, 4), r.size), Color(0, 0, 0, 0.2))
	# Fundo do card
	var bg := Color(0.85, 0.82, 0.78) if locked else GameConfig.COLOR_WASHI
	if hover:
		bg = bg.lightened(0.12)
	draw_rect(r, bg)
	# Borda
	var border_color := Color(0.6, 0.6, 0.6) if locked else GameConfig.COLOR_WOOD
	if hover:
		border_color = GameConfig.COLOR_GOLD
	draw_rect(r, border_color, false, 3)

	# Número do dia
	draw_string(ThemeDB.fallback_font, r.position + Vector2(CARD_W * 0.5 - 18, 52),
				"Dia %d" % (di + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 28,
				Color(0.3, 0.3, 0.3) if locked else GameConfig.COLOR_DARK)

	if locked:
		# Cadeado
		_draw_lock(r.get_center() + Vector2(0, 30))
	else:
		var c_data: Dictionary = GameConfig.CUSTOMERS[di % GameConfig.CUSTOMERS.size()]
		DrawUtils.draw_customer(self, r.get_center() + Vector2(0, 50),
				c_data.get("color", Color.WHITE), c_data.get("hair", Color.BLACK),
				c_data.get("expression", "happy"), 0.7)
		for s in 3:
			var sx: float = r.position.x + CARD_W * 0.5 - 30.0 + float(s) * 30.0
			var sy: float = r.position.y + CARD_H - 40.0
			var filled: bool = s < stars
			_draw_mini_star(Vector2(sx, sy), 12.0,
					GameConfig.COLOR_GOLD if filled else Color(0.7, 0.7, 0.7, 0.4))
		var cfg: Dictionary = GameConfig.DAYS[di]
		draw_string(ThemeDB.fallback_font,
				r.position + Vector2(8, CARD_H - 68),
				"%d clientes" % int(cfg.get("max_customers", 0)),
				HORIZONTAL_ALIGNMENT_LEFT, -1, 13, GameConfig.COLOR_WOOD)

func _draw_lock(pos: Vector2) -> void:
	# Cadeado simples
	draw_rect(Rect2(pos.x - 14, pos.y - 8, 28, 24), Color(0.5, 0.5, 0.5))
	draw_arc(pos + Vector2(0, -14), 14, PI, TAU, 12, Color(0.5, 0.5, 0.5), 5)
	draw_circle(pos + Vector2(0, 4), 5, GameConfig.COLOR_WASHI)

func _draw_mini_star(pos: Vector2, size: float, color: Color) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var angle := TAU * i / 10.0 - PI * 0.5
		var r := size if i % 2 == 0 else size * 0.4
		pts.append(pos + Vector2(cos(angle) * r, sin(angle) * r))
	draw_colored_polygon(pts, color)
