extends Node2D

const ITEMS := [
	{
		"key":   "extra_rep",
		"nome":  "Café da Sorte",
		"desc":  "+10 de Reputação\nno início do expediente",
		"preco": 30,
		"cor":   Color(0.45, 0.70, 0.40),
	},
	{
		"key":   "extra_timer",
		"nome":  "Clientes Pacientes",
		"desc":  "+6s no timer\nde cada cliente",
		"preco": 25,
		"cor":   Color(1.00, 0.85, 0.30),
	},
	{
		"key":   "extra_duration",
		"nome":  "Expediente Longo",
		"desc":  "+15s no tempo\ntotal do expediente",
		"preco": 20,
		"cor":   Color(0.72, 0.52, 0.32),
	},
]

var _feedback_msg: String = ""
var _feedback_t: float = 0.0
var _buttons: Array[Button] = []

func _ready() -> void:
	_build_back_button()
	_build_item_buttons()

func _build_back_button() -> void:
	var btn := Button.new()
	btn.text = "← Voltar"
	btn.size = Vector2(140, 44)
	btn.position = Vector2(30, 30)
	var style := StyleBoxFlat.new()
	style.bg_color = GameConfig.COLOR_WOOD
	style.corner_radius_top_left = 8; style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8; style.corner_radius_bottom_right = 8
	btn.add_theme_stylebox_override("normal", style)
	btn.add_theme_color_override("font_color", GameConfig.COLOR_WASHI)
	btn.add_theme_font_size_override("font_size", 18)
	add_child(btn)
	btn.pressed.connect(func():
		AudioManager.play_sfx("click")
		get_tree().change_scene_to_file("res://scenes/SelecaoDeFase.tscn"))

func _build_item_buttons() -> void:
	_buttons.clear()
	for i in ITEMS.size():
		var item: Dictionary = ITEMS[i]
		var btn := Button.new()
		btn.text = "Comprar  (%d ¥)" % item["preco"]
		btn.size = Vector2(210, 46)
		btn.position = Vector2(475 + i * 270, 510)
		_update_button_style(btn, item, GameState.coins >= int(item["preco"]))
		add_child(btn)
		_buttons.append(btn)
		btn.pressed.connect(_on_purchase.bind(i))

func _update_button_style(btn: Button, item: Dictionary, can_buy: bool) -> void:
	btn.disabled = not can_buy
	var style := StyleBoxFlat.new()
	style.bg_color = (item["cor"] as Color) if can_buy else Color(0.45, 0.45, 0.45)
	style.corner_radius_top_left = 10; style.corner_radius_top_right = 10
	style.corner_radius_bottom_left = 10; style.corner_radius_bottom_right = 10
	btn.add_theme_stylebox_override("normal", style)
	btn.add_theme_color_override("font_color", GameConfig.COLOR_WASHI)
	btn.add_theme_font_size_override("font_size", 18)

func _on_purchase(index: int) -> void:
	AudioManager.play_sfx("click")
	var item: Dictionary = ITEMS[index]
	if GameState.purchase_boost(item["key"] as String, int(item["preco"])):
		_feedback_msg = "Comprado! Ativo no próximo expediente."
		_feedback_t = 2.5
		_refresh_buttons()
	else:
		_feedback_msg = "Moedas insuficientes!"
		_feedback_t = 1.5

func _refresh_buttons() -> void:
	for i in _buttons.size():
		_update_button_style(_buttons[i], ITEMS[i], GameState.coins >= int(ITEMS[i]["preco"]))

func _process(delta: float) -> void:
	if _feedback_t > 0.0:
		_feedback_t -= delta
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), GameConfig.COLOR_WASHI.lerp(GameConfig.COLOR_SAKURA, 0.15))

	# Título
	draw_string(ThemeDB.fallback_font, Vector2(480, 105),
		"Loja do Café", HORIZONTAL_ALIGNMENT_LEFT, -1, 50, GameConfig.COLOR_DARK)
	draw_line(Vector2(200, 120), Vector2(1080, 120), GameConfig.COLOR_WOOD.lightened(0.3), 2)

	# Contador de moedas
	draw_circle(Vector2(448, 160), 16.0, GameConfig.COLOR_GOLD)
	draw_string(ThemeDB.fallback_font, Vector2(442, 166),
		"¥", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, GameConfig.COLOR_DARK)
	draw_string(ThemeDB.fallback_font, Vector2(472, 168),
		"Moedas: %d" % GameState.coins,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 28, GameConfig.COLOR_WOOD)

	# Cards de itens
	for i in ITEMS.size():
		_draw_card(i)

	# Feedback
	if _feedback_t > 0.0:
		var a: float = clampf(_feedback_t, 0.0, 1.0)
		var fc: Color = GameConfig.COLOR_MATCHA if _feedback_msg.begins_with("Comprado") \
			else GameConfig.COLOR_TORII
		fc.a = a
		draw_string(ThemeDB.fallback_font, Vector2(390, 650),
			_feedback_msg, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, fc)

func _draw_card(i: int) -> void:
	var item: Dictionary = ITEMS[i]
	var cx: float = 475.0 + float(i) * 270.0
	var cor: Color = item["cor"] as Color
	var can_buy: bool = GameState.coins >= int(item["preco"])
	var boost_active: float = float(GameState.active_boosts.get(item["key"], 0.0))

	# Sombra
	draw_rect(Rect2(cx + 4, 204, 220, 290), Color(0, 0, 0, 0.15))
	# Fundo
	var bg: Color = GameConfig.COLOR_WASHI if can_buy else GameConfig.COLOR_WASHI.darkened(0.08)
	draw_rect(Rect2(cx, 200, 220, 290), bg)
	# Borda e tarja topo
	draw_rect(Rect2(cx, 200, 220, 290), cor if can_buy else Color(0.6, 0.6, 0.6), false, 3)
	draw_rect(Rect2(cx, 200, 220, 12), cor if can_buy else Color(0.6, 0.6, 0.6))

	# Nome
	draw_string(ThemeDB.fallback_font, Vector2(cx + 12, 248),
		item["nome"] as String, HORIZONTAL_ALIGNMENT_LEFT, -1, 22,
		GameConfig.COLOR_DARK if can_buy else GameConfig.COLOR_DARK.lightened(0.3))

	# Descrição
	var lines: PackedStringArray = (item["desc"] as String).split("\n")
	for li in lines.size():
		draw_string(ThemeDB.fallback_font, Vector2(cx + 12, 285 + float(li) * 30),
			lines[li], HORIZONTAL_ALIGNMENT_LEFT, -1, 17,
			GameConfig.COLOR_WOOD if can_buy else GameConfig.COLOR_WOOD.lightened(0.3))

	# Preço
	draw_circle(Vector2(cx + 24, 395), 12.0, GameConfig.COLOR_GOLD if can_buy else Color(0.7, 0.7, 0.4))
	draw_string(ThemeDB.fallback_font, Vector2(cx + 18, 400),
		"¥", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, GameConfig.COLOR_DARK)
	draw_string(ThemeDB.fallback_font, Vector2(cx + 40, 400),
		"%d moedas" % item["preco"], HORIZONTAL_ALIGNMENT_LEFT, -1, 16,
		GameConfig.COLOR_WOOD if can_buy else Color(0.6, 0.6, 0.6))

	# Badge "Ativo"
	if boost_active > 0.0:
		draw_rect(Rect2(cx + 10, 425, 120, 28), cor.darkened(0.1))
		draw_string(ThemeDB.fallback_font, Vector2(cx + 18, 444),
			"✓ Ativo no próximo dia", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, GameConfig.COLOR_WASHI)
