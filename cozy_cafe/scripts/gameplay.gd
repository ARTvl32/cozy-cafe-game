extends Node2D

const _OrderSystemScript = preload("res://scripts/order_system.gd")
const _QueueManagerScript = preload("res://scripts/queue_manager.gd")
const _ReputationBarScript = preload("res://scripts/reputation_bar.gd")
const _BaristaScript = preload("res://scripts/barista_controller.gd")

var _order_system: Node
var _queue_manager: Node
var _rep_bar: Node2D
var _barista: Node2D

var _day_config: Dictionary = {}
var _day_timer: float = 0.0
var _coins: int = 0
var _is_over: bool = false
var _is_paused: bool = false
var _extra_client_timer: float = 0.0

var _shelf_ingredients: Array[Dictionary] = []
const SHELF_Y: float = 295.0
const SHELF_START_X: float = 80.0
const SHELF_SPACING: float = 120.0

var _feedback_msg: String = ""
var _feedback_t: float = 0.0
var _feedback_color: Color = Color.WHITE
var _particles: Array[Dictionary] = []
var _time: float = 0.0
var _show_manual: bool = false
var _pause_buttons: Array[Button] = []

func _ready() -> void:
	var day_idx: int = GameState.current_day
	_day_config = GameConfig.DAYS[day_idx]
	_day_timer = float(_day_config.get("duration", 90.0))
	_build_shelf(day_idx)
	_apply_boosts()
	_setup_subsystems()

func _build_shelf(day_idx: int) -> void:
	_shelf_ingredients.clear()
	var i: int = 0
	for key: String in GameConfig.INGREDIENTS:
		var ing: Dictionary = GameConfig.INGREDIENTS[key]
		if int(ing.get("unlock_day", 1)) <= day_idx + 1:
			var x: float = SHELF_START_X + float(i) * SHELF_SPACING
			_shelf_ingredients.append({
				"key": key,
				"x": x,
				"y": SHELF_Y,
				"rect": Rect2(x - 44, SHELF_Y - 44, 88, 88),
				"hover": false,
			})
			i += 1

func _apply_boosts() -> void:
	var boosts := GameState.consume_boosts()
	_day_timer += float(boosts.get("extra_duration", 0.0))
	_extra_client_timer = float(boosts.get("extra_timer", 0.0))
	var extra_rep: float = float(boosts.get("extra_rep", 0.0))
	if extra_rep > 0.0:
		# rep_bar ainda não existe aqui; guarda para aplicar após criar o nó
		_pending_rep_boost = extra_rep

var _pending_rep_boost: float = 0.0

func _setup_subsystems() -> void:
	_order_system = Node.new()
	_order_system.set_script(_OrderSystemScript)
	add_child(_order_system)
	_order_system.setup(_day_config)
	_order_system.order_completed.connect(_on_order_completed)
	_order_system.step_wrong.connect(_on_step_wrong)

	_rep_bar = Node2D.new()
	_rep_bar.set_script(_ReputationBarScript)
	add_child(_rep_bar)
	_rep_bar.position = Vector2(460, 22)
	_rep_bar.game_over.connect(_on_game_over)
	if _pending_rep_boost > 0.0:
		_rep_bar.gain(_pending_rep_boost)
		_pending_rep_boost = 0.0

	_barista = Node2D.new()
	_barista.set_script(_BaristaScript)
	add_child(_barista)

	_queue_manager = Node.new()
	_queue_manager.set_script(_QueueManagerScript)
	add_child(_queue_manager)
	_queue_manager.setup(_day_config, _order_system, self, _extra_client_timer)
	_queue_manager.customer_served.connect(_on_customer_served)
	_queue_manager.customer_left_angry.connect(_on_customer_angry)

func _process(delta: float) -> void:
	if not _is_paused and not _is_over:
		_time += delta
		_day_timer -= delta
		if _day_timer <= 0.0:
			_day_timer = 0.0
			_is_over = true
			_queue_manager.stop()
			get_tree().create_timer(1.0).timeout.connect(
				func() -> void: _go_to_result(_rep_bar.get_ratio() >= float(_day_config.get("win_reputation", 0.7)))
			)
		if _feedback_t > 0.0:
			_feedback_t -= delta * 1.5
		for p: Dictionary in _particles:
			p["x"] = float(p["x"]) + float(p.get("vx", 0.0)) * delta
			p["y"] = float(p["y"]) + (float(p.get("vy", -80.0)) + 60.0) * delta
			p["life"] = float(p["life"]) - delta
		_particles = _particles.filter(func(p: Dictionary) -> bool: return float(p["life"]) > 0.0)
	queue_redraw()

func _input(event: InputEvent) -> void:
	if _is_over:
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		if _show_manual:
			_show_manual = false
			queue_redraw()
		else:
			_toggle_pause()
		return
	if _is_paused:
		return
	if event is InputEventMouseButton and event.pressed \
			and event.button_index == MOUSE_BUTTON_LEFT:
		if _show_manual:
			_show_manual = false
			queue_redraw()
			return
		_handle_click(event.position)
	elif event is InputEventMouseButton and event.pressed \
			and event.button_index == MOUSE_BUTTON_RIGHT:
		_show_manual = not _show_manual
		queue_redraw()
	elif event is InputEventMouseMotion:
		_handle_hover(event.position)

func _handle_hover(mpos: Vector2) -> void:
	for ing: Dictionary in _shelf_ingredients:
		ing["hover"] = (ing["rect"] as Rect2).has_point(mpos)

func _handle_click(mpos: Vector2) -> void:
	# 1. Clique em cliente
	if _queue_manager:
		for c in _queue_manager._customers:
			if is_instance_valid(c) and c.is_hit(mpos):
				_queue_manager._on_customer_clicked(c.customer_id)
				AudioManager.play_sfx("click")
				return
	# 2. Clique em ingrediente
	for ing: Dictionary in _shelf_ingredients:
		if (ing["rect"] as Rect2).has_point(mpos):
			AudioManager.play_sfx("click")
			_barista.walk_to_ingredient(ing["key"], float(ing["x"]))
			_queue_manager.add_ingredient_to_selected(ing["key"])
			return
	# 3. Botão manual (HUD)
	if Rect2(1085, 8, 100, 38).has_point(mpos):
		_show_manual = not _show_manual
		queue_redraw()
		return
	# 4. Botão servir
	if Rect2(490, 390, 300, 40).has_point(mpos):
		_try_serve()

func _try_serve() -> void:
	if not _queue_manager or int(_queue_manager._selected_id) < 0:
		return
	var cid: int = int(_queue_manager._selected_id)
	var c: Node2D = _queue_manager._find(cid)
	if not c or bool(c.is_served) or bool(c._is_walking):
		return
	var step: int = int(c.current_step)
	var steps: Array = c.recipe.get("steps", [])
	if step >= steps.size():
		_queue_manager.complete_selected()
	else:
		_show_feedback("Adicione todos os ingredientes!", GameConfig.COLOR_GOLD)

func _on_order_completed(cid: int, _perfect: bool) -> void:
	if not _queue_manager:
		return
	var c: Node2D = _queue_manager._find(cid)
	if c:
		c.set_step((c.recipe.get("steps", []) as Array).size())
		_show_feedback("Pronto!  Clique em 'Servir'", GameConfig.COLOR_MATCHA)

func _on_step_wrong(_cid: int) -> void:
	_rep_bar.lose(GameConfig.REP_LOSS_WRONG)
	_show_feedback("Ingrediente errado! -Rep", GameConfig.COLOR_TORII)

func _on_customer_served(customer: Node2D, _perfect: bool) -> void:
	var coins_earned: int = int(_day_config.get("coins_per_order", 10))
	_coins += coins_earned
	_rep_bar.gain(GameConfig.REP_GAIN_PERFECT)
	_show_feedback("+%d moedas  ★" % coins_earned, GameConfig.COLOR_GOLD)
	var colors: Array[Color] = [GameConfig.COLOR_GOLD, GameConfig.COLOR_SAKURA,
			GameConfig.COLOR_MATCHA, Color(0.7, 0.6, 1.0)]
	for i in 12:
		_particles.append({
			"x": customer.position.x + randf_range(-40.0, 40.0),
			"y": customer.position.y + randf_range(-60.0, 0.0),
			"vx": randf_range(-60.0, 60.0),
			"vy": randf_range(-120.0, -40.0),
			"life": randf_range(0.6, 1.2),
			"color": colors[i % colors.size()],
			"size": randf_range(4.0, 9.0),
		})

func _on_customer_angry(_customer: Node2D) -> void:
	_rep_bar.lose(GameConfig.REP_LOSS_TIMEOUT)
	_show_feedback("Cliente foi embora!", GameConfig.COLOR_TORII)

func _on_game_over() -> void:
	if _is_over:
		return
	_is_over = true
	_queue_manager.stop()
	get_tree().create_timer(1.2).timeout.connect(func() -> void: _go_to_result(false))

func _go_to_result(won: bool) -> void:
	var stars: int = _calc_stars()
	GameState.complete_day(stars, _coins)
	if won:
		get_tree().change_scene_to_file("res://scenes/TelaDeVitoria.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/TelaDeGameOver.tscn")

func _calc_stars() -> int:
	var r: float = float(_rep_bar.get_ratio())
	if r >= 0.9: return 3
	if r >= 0.7: return 2
	if r >= 0.5: return 1
	return 0

func _show_feedback(msg: String, color: Color) -> void:
	_feedback_msg = msg
	_feedback_t = 1.0
	_feedback_color = color

func _toggle_pause() -> void:
	_is_paused = !_is_paused
	var show := not _is_paused
	if _barista:
		_barista.visible = show
	if _queue_manager:
		for c in _queue_manager._customers:
			if is_instance_valid(c):
				c.visible = show
	if _is_paused:
		_build_pause_buttons()
	else:
		_remove_pause_buttons()
	queue_redraw()

func _build_pause_buttons() -> void:
	var labels: Array[String] = ["Continuar", "Selecionar Fase", "Menu Principal"]
	var colors: Array[Color] = [GameConfig.COLOR_MATCHA, GameConfig.COLOR_WOOD, Color(0.4, 0.4, 0.4)]
	for i in labels.size():
		var btn := Button.new()
		btn.text = labels[i]
		btn.size = Vector2(250, 52)
		btn.position = Vector2(515, 370 + i * 66)
		var style := StyleBoxFlat.new()
		style.bg_color = colors[i]
		style.corner_radius_top_left = 10; style.corner_radius_top_right = 10
		style.corner_radius_bottom_left = 10; style.corner_radius_bottom_right = 10
		btn.add_theme_stylebox_override("normal", style)
		btn.add_theme_color_override("font_color", GameConfig.COLOR_WASHI)
		btn.add_theme_font_size_override("font_size", 20)
		add_child(btn)
		_pause_buttons.append(btn)
		btn.pressed.connect(_on_pause_btn.bind(labels[i]))

func _remove_pause_buttons() -> void:
	for btn in _pause_buttons:
		if is_instance_valid(btn):
			btn.queue_free()
	_pause_buttons.clear()

func _on_pause_btn(label: String) -> void:
	AudioManager.play_sfx("click")
	match label:
		"Continuar":
			_toggle_pause()
		"Selecionar Fase":
			_remove_pause_buttons()
			get_tree().change_scene_to_file("res://scenes/SelecaoDeFase.tscn")
		"Menu Principal":
			_remove_pause_buttons()
			get_tree().change_scene_to_file("res://scenes/MenuPrincipal.tscn")

# ── DRAW ───────────────────────────────────────────────────────────────────
func _draw() -> void:
	_draw_bg()
	_draw_shelf()
	_draw_counter()
	_draw_hud()
	_draw_feedback()
	_draw_particles()
	if _show_manual:
		_draw_manual_overlay()
	elif _is_paused:
		_draw_pause_overlay()

func _draw_bg() -> void:
	var di: int = clampi(int(_day_config.get("day", 1)) - 1, 0, 3)
	var wall_color: Color = GameConfig.DAY_WALL_TINTS[di]
	var floor_color: Color = GameConfig.DAY_FLOOR_TINTS[di]
	# Parede / papel shoji
	draw_rect(Rect2(0, 0, 1280, 370), wall_color)
	var grid_col: Color = wall_color.darkened(0.18)
	grid_col.a = 0.3
	for x in range(0, 1280, 120):
		draw_line(Vector2(x, 0), Vector2(x, 370), grid_col, 1.5)
	for y in range(0, 370, 80):
		draw_line(Vector2(0, y), Vector2(1280, y), grid_col, 1.5)
	# Decoração prateleira de fundo
	draw_rect(Rect2(20, 75, 190, 10), GameConfig.COLOR_WOOD)
	DrawUtils.draw_cup(self, Vector2(55, 68), GameConfig.COLOR_MATCHA, 0.65)
	DrawUtils.draw_cup(self, Vector2(100, 68), GameConfig.COLOR_TORII.lerp(Color(0.7,0.4,0.2),0.5), 0.65)
	DrawUtils.draw_cup(self, Vector2(145, 68), Color(0.5, 0.4, 0.9, 0.8), 0.65)
	# Janela
	var sky_color: Color = GameConfig.DAY_SKY_COLORS[di].lerp(Color(1, 1, 1), 0.3)
	draw_rect(Rect2(990, 25, 240, 180), sky_color)
	draw_rect(Rect2(990, 25, 240, 180), GameConfig.COLOR_WOOD, false, 3)
	draw_line(Vector2(1110, 25), Vector2(1110, 205), GameConfig.COLOR_WOOD, 3)
	draw_line(Vector2(990, 115), Vector2(1230, 115), GameConfig.COLOR_WOOD, 3)
	draw_colored_polygon(PackedVector2Array([
		Vector2(990,25),Vector2(1230,25),Vector2(1200,205),Vector2(1020,205)
	]), Color(1,1,0.9,0.1))
	# Sakura na janela
	for i in 3:
		draw_circle(Vector2(1010.0 + float(i)*75.0, 70), 16.0, GameConfig.COLOR_SAKURA.lerp(Color(1,1,1),0.3))
	# Planta decorativa
	_draw_plant(Vector2(1230, 310))
	# Chão (área de fila dos clientes)
	draw_rect(Rect2(0, 370, 1280, 350), floor_color)
	var floor_grid: Color = floor_color.darkened(0.15)
	for x in range(0, 1280, 160):
		draw_line(Vector2(x, 370), Vector2(x, 720), Color(floor_grid.r, floor_grid.g, floor_grid.b, 0.5), 2)
	for y in range(370, 720, 80):
		draw_line(Vector2(0, y), Vector2(1280, y), Color(floor_grid.r, floor_grid.g, floor_grid.b, 0.4), 1.5)
	# Label da área de fila
	draw_string(ThemeDB.fallback_font, Vector2(20, 710),
			"← Clique no cliente para selecioná-lo",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1,1,1,0.5))

func _draw_plant(pos: Vector2) -> void:
	var vpts := PackedVector2Array([
		pos+Vector2(-12,0), pos+Vector2(12,0),
		pos+Vector2(10,25), pos+Vector2(-10,25),
	])
	draw_colored_polygon(vpts, GameConfig.COLOR_TORII)
	draw_line(pos, pos+Vector2(0,-50), GameConfig.COLOR_MATCHA.darkened(0.2), 3)
	for i in 4:
		var lx: float = (-1.0 if i % 2 == 0 else 1.0) * 20.0
		var ly: float = -15.0 - float(i) * 10.0
		var lpts := PackedVector2Array([
			pos+Vector2(0,ly), pos+Vector2(lx,ly-6), pos+Vector2(lx*0.5,ly-15),
		])
		draw_colored_polygon(lpts, GameConfig.COLOR_MATCHA)

func _draw_shelf() -> void:
	# Prateleira de ingredientes (zona clicável)
	draw_rect(Rect2(50, 325, 1180, 12), GameConfig.COLOR_WOOD)
	draw_rect(Rect2(50, 325, 1180, 12), GameConfig.COLOR_DARK, false, 1.5)
	# Suportes
	var sup_positions: Array[int] = [60, 200, 340, 480, 620, 760, 900, 1040, 1200]
	for sx: int in sup_positions:
		draw_rect(Rect2(sx - 4, 325, 8, 50), GameConfig.COLOR_WOOD.darkened(0.15))

	for ing: Dictionary in _shelf_ingredients:
		var r: Rect2 = ing["rect"]
		var bg: Color = GameConfig.COLOR_WASHI
		if bool(ing["hover"]):
			bg = GameConfig.COLOR_GOLD.lerp(GameConfig.COLOR_WASHI, 0.25)
		draw_rect(r, bg)
		draw_rect(r, GameConfig.COLOR_WOOD, false, 2.0)
		var ing_data: Dictionary = GameConfig.INGREDIENTS[ing["key"]]
		var ix: float = float(ing["x"])
		DrawUtils.draw_ingredient_icon(self, Vector2(ix, SHELF_Y - 12),
				ing_data.get("icon", ""), ing_data.get("color", Color.WHITE), 1.0)
		draw_string(ThemeDB.fallback_font, Vector2(ix - 32, SHELF_Y + 32),
				ing_data.get("label", ""), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, GameConfig.COLOR_DARK)

func _draw_counter() -> void:
	# Balcão
	draw_rect(Rect2(80, 375, 1100, 55), GameConfig.COLOR_WOOD)
	draw_rect(Rect2(80, 375, 1100, 55), GameConfig.COLOR_DARK, false, 2)
	draw_rect(Rect2(80, 375, 1100, 18), GameConfig.COLOR_WOOD.lightened(0.2))

	var has_selected: bool = _queue_manager != null and int(_queue_manager._selected_id) >= 0

	if not has_selected:
		# Indicador pulsante para guiar o jogador
		var pulse: float = 0.55 + sin(_time * 3.5) * 0.45
		var hint_color: Color = GameConfig.COLOR_GOLD
		hint_color.a = pulse
		draw_string(ThemeDB.fallback_font, Vector2(430, 414),
				"↓  Clique em um cliente para selecionar  ↓",
				HORIZONTAL_ALIGNMENT_LEFT, -1, 15, hint_color)
	else:
		# Botão servir ativo
		var btn_rect: Rect2 = Rect2(490, 390, 300, 34)
		var btn_pulse: float = 0.85 + sin(_time * 4.0) * 0.15
		var btn_color: Color = GameConfig.COLOR_MATCHA.lightened(btn_pulse * 0.1)
		draw_rect(btn_rect, btn_color)
		draw_rect(btn_rect, GameConfig.COLOR_DARK, false, 2)
		draw_string(ThemeDB.fallback_font, Vector2(530, 414),
				"▶  Servir Pedido", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, GameConfig.COLOR_WASHI)

	# Xícara em preparo
	if has_selected:
		var cid: int = int(_queue_manager._selected_id)
		var c: Node2D = _queue_manager._find(cid)
		if c and is_instance_valid(c) and int(c.current_step) > 0:
			var steps: Array = c.recipe.get("steps", [])
			var last_ing: String = steps[int(c.current_step) - 1]
			var ing: Dictionary = GameConfig.INGREDIENTS.get(last_ing, {})
			if not ing.is_empty():
				DrawUtils.draw_cup(self, Vector2(870, 368),
						ing.get("color", Color.WHITE), 1.0)

func _draw_hud() -> void:
	draw_rect(Rect2(0, 0, 1280, 55), GameConfig.COLOR_DARK.lerp(GameConfig.COLOR_WOOD, 0.3))
	draw_rect(Rect2(0, 53, 1280, 3), GameConfig.COLOR_GOLD)
	# Timer
	var timer_ratio: float = _day_timer / float(_day_config.get("duration", 90.0))
	var t_color: Color = GameConfig.COLOR_MATCHA if timer_ratio > 0.4 \
			else (GameConfig.COLOR_GOLD if timer_ratio > 0.2 else GameConfig.COLOR_TORII)
	draw_rect(Rect2(8, 8, 200.0 * timer_ratio, 38), t_color)
	draw_rect(Rect2(8, 8, 200, 38), GameConfig.COLOR_WASHI, false, 2)
	var mins: int = int(_day_timer / 60.0)
	var secs: int = int(_day_timer) % 60
	draw_string(ThemeDB.fallback_font, Vector2(12, 36),
			"%02d:%02d" % [mins, secs], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, GameConfig.COLOR_WASHI)
	# Moedas
	draw_circle(Vector2(230, 27), 13.0, GameConfig.COLOR_GOLD)
	draw_string(ThemeDB.fallback_font, Vector2(225, 33),
			"¥", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, GameConfig.COLOR_DARK)
	draw_string(ThemeDB.fallback_font, Vector2(248, 38),
			str(GameState.coins + _coins), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, GameConfig.COLOR_WASHI)
	# Dia + período
	var di_hud: int = clampi(int(_day_config.get("day", 1)) - 1, 0, 3)
	draw_string(ThemeDB.fallback_font, Vector2(330, 30),
			"Dia %d" % (GameState.current_day + 1),
			HORIZONTAL_ALIGNMENT_LEFT, -1, 16, GameConfig.COLOR_WASHI)
	draw_string(ThemeDB.fallback_font, Vector2(328, 48),
			GameConfig.DAY_PERIODS[di_hud],
			HORIZONTAL_ALIGNMENT_LEFT, -1, 13, GameConfig.COLOR_GOLD.darkened(0.1))
	# Botão Manual
	var manual_active: bool = _show_manual
	var manual_bg: Color = GameConfig.COLOR_GOLD if manual_active else GameConfig.COLOR_WOOD.lightened(0.1)
	draw_rect(Rect2(1085, 8, 100, 38), manual_bg)
	draw_rect(Rect2(1085, 8, 100, 38), GameConfig.COLOR_DARK, false, 1.5)
	draw_string(ThemeDB.fallback_font, Vector2(1097, 33),
			"📋 Manual", HORIZONTAL_ALIGNMENT_LEFT, -1, 15,
			GameConfig.COLOR_DARK if manual_active else GameConfig.COLOR_WASHI)
	# ESC hint
	draw_string(ThemeDB.fallback_font, Vector2(1215, 36),
			"ESC", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, GameConfig.COLOR_WASHI.darkened(0.35))

func _draw_feedback() -> void:
	if _feedback_t <= 0.0:
		return
	var col: Color = _feedback_color
	col.a = _feedback_t
	var y: float = 220.0 - (1.0 - _feedback_t) * 30.0
	draw_string(ThemeDB.fallback_font, Vector2(500, y),
			_feedback_msg, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, col)

func _draw_particles() -> void:
	for p: Dictionary in _particles:
		var col: Color = p["color"]
		col.a = clampf(float(p["life"]), 0.0, 1.0)
		var sz: float = float(p.get("size", 6.0))
		draw_circle(Vector2(float(p["x"]), float(p["y"])), sz, col)

func _draw_pause_overlay() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, 0.55))
	# Painel central
	draw_rect(Rect2(430, 240, 420, 320), GameConfig.COLOR_WASHI)
	draw_rect(Rect2(430, 240, 420, 320), GameConfig.COLOR_WOOD, false, 3)
	draw_rect(Rect2(430, 240, 420, 10), GameConfig.COLOR_MATCHA)
	# Título
	draw_string(ThemeDB.fallback_font, Vector2(555, 300),
			"— PAUSA —", HORIZONTAL_ALIGNMENT_LEFT, -1, 32, GameConfig.COLOR_DARK)
	draw_string(ThemeDB.fallback_font, Vector2(493, 335),
			"Dia %d  •  ESC para continuar" % (GameState.current_day + 1),
			HORIZONTAL_ALIGNMENT_LEFT, -1, 15, GameConfig.COLOR_WOOD)

func _draw_manual_overlay() -> void:
	# Fundo escurecido
	draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, 0.65))

	# Painel central
	var px: float = 90.0
	var py: float = 55.0
	var pw: float = 1100.0
	var ph: float = 610.0
	draw_rect(Rect2(px, py, pw, ph), GameConfig.COLOR_WASHI)
	draw_rect(Rect2(px, py, pw, ph), GameConfig.COLOR_WOOD, false, 3.0)
	draw_rect(Rect2(px, py, pw, 8), GameConfig.COLOR_MATCHA)

	# Título
	draw_string(ThemeDB.fallback_font, Vector2(px + 20, py + 42),
			"Cardápio — Dia %d" % (GameState.current_day + 1),
			HORIZONTAL_ALIGNMENT_LEFT, -1, 30, GameConfig.COLOR_DARK)
	draw_string(ThemeDB.fallback_font, Vector2(px + 20, py + 68),
			"Clique em qualquer lugar ou ESC para fechar",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 14, GameConfig.COLOR_WOOD)
	draw_line(Vector2(px + 16, py + 76), Vector2(px + pw - 16, py + 76),
			GameConfig.COLOR_WOOD, 1.5)

	# Filtra receitas disponíveis e que cabem no dia
	var day_idx: int = GameState.current_day
	var max_ing: int = int(_day_config.get("max_ingredients", 1))
	var recipes: Array = []
	for r: Dictionary in GameConfig.RECIPES:
		if int(r.get("unlock_day", 1)) <= day_idx + 1 \
				and (r.get("steps", []) as Array).size() <= max_ing:
			recipes.append(r)

	# Grade: 3 colunas
	var cols: int = 3
	var card_w: float = 330.0
	var card_h: float = 110.0
	var gap_x: float = 18.0
	var gap_y: float = 12.0
	var grid_start_x: float = px + 20.0
	var grid_start_y: float = py + 88.0

	for i in recipes.size():
		var col: int = i % cols
		var row: int = i / cols
		var rx: float = grid_start_x + float(col) * (card_w + gap_x)
		var ry: float = grid_start_y + float(row) * (card_h + gap_y)

		var recipe: Dictionary = recipes[i]
		var steps: Array = recipe.get("steps", [])

		# Cor da borda por dificuldade
		var diff_color: Color = GameConfig.COLOR_MATCHA if steps.size() == 1 \
				else (GameConfig.COLOR_GOLD if steps.size() == 2 else GameConfig.COLOR_TORII)

		# Card
		draw_rect(Rect2(rx, ry, card_w, card_h), Color(1.0, 0.98, 0.93))
		draw_rect(Rect2(rx, ry, card_w, card_h), diff_color, false, 2.5)
		draw_rect(Rect2(rx, ry, card_w, 5), diff_color)

		# Nome da receita
		draw_string(ThemeDB.fallback_font, Vector2(rx + 10, ry + 26),
				recipe.get("name", ""), HORIZONTAL_ALIGNMENT_LEFT, -1, 17,
				GameConfig.COLOR_DARK)

		# Ingredientes: ícone + nome em linha
		var icon_x: float = rx + 12.0
		var icon_y: float = ry + 62.0
		for j in steps.size():
			var ing_key: String = steps[j]
			var ing: Dictionary = GameConfig.INGREDIENTS.get(ing_key, {})
			var ing_color: Color = ing.get("color", Color.WHITE)

			# Número de ordem
			draw_circle(Vector2(icon_x + 9, icon_y), 9.0, diff_color)
			draw_string(ThemeDB.fallback_font, Vector2(icon_x + 5, icon_y + 5),
					str(j + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1,1,1))

			# Ícone
			DrawUtils.draw_ingredient_icon(self, Vector2(icon_x + 30, icon_y),
					ing.get("icon", ""), ing_color, 0.75)

			# Nome do ingrediente
			draw_string(ThemeDB.fallback_font, Vector2(icon_x + 46, icon_y + 5),
					ing.get("label", ""), HORIZONTAL_ALIGNMENT_LEFT, -1, 13,
					GameConfig.COLOR_DARK)

			# Seta
			if j < steps.size() - 1:
				draw_string(ThemeDB.fallback_font, Vector2(icon_x + 46 + float(ing.get("label","").length()) * 7 + 4, icon_y + 5),
						"→", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, GameConfig.COLOR_WOOD)
				icon_x += 95.0

	# Legenda de dificuldade no rodapé
	var legend_y: float = py + ph - 28.0
	var legend_items: Array[Dictionary] = [
		{"color": GameConfig.COLOR_MATCHA, "text": "  1 ingrediente"},
		{"color": GameConfig.COLOR_GOLD,   "text": "  2 ingredientes"},
		{"color": GameConfig.COLOR_TORII,  "text": "  3 ingredientes"},
	]
	var lx: float = px + 20.0
	for item: Dictionary in legend_items:
		draw_rect(Rect2(lx, legend_y - 12, 14, 14), item["color"])
		draw_string(ThemeDB.fallback_font, Vector2(lx, legend_y),
				item["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, GameConfig.COLOR_DARK)
		lx += 180.0
