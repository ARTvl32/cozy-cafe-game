extends Node2D

# Tutorial interativo exibido antes de cada fase.
# Avança com clique ou tecla SPACE/ENTER. ESC pula tudo.

var _day_index: int = 0
var _slide: int = 0
var _slides: Array[Dictionary] = []
var _time: float = 0.0
var _slide_t: float = 0.0
var _btn_next: Button
var _btn_skip: Button

const TUTORIALS: Array = [
	# Dia 1
	[
		{
			"title": "Bem-vindo ao Cozy Café!",
			"text": "Você é o Kaito, barista do café herdado da sua avó\nem Shimokitazawa, Tóquio.\nSua missão: atender os clientes e manter a reputação!",
			"demo": "barista",
		},
		{
			"title": "Como preparar um pedido",
			"text": "1. Clique no CLIENTE para selecioná-lo (anel dourado)\n2. Clique nos INGREDIENTES da prateleira na ordem certa\n3. Clique em  ▶ SERVIR PEDIDO  no balcão",
			"demo": "steps",
		},
		{
			"title": "Reputação e Timer",
			"text": "Acerto → reputação sobe  ♥\nIngrediente errado → reputação cai\nTimer do cliente esgotado → cliente vai embora!\nChegue a 45% de reputação para vencer o Dia 1.",
			"demo": "rep",
		},
		{
			"title": "Cardápio do Dia 1",
			"text": "Pedidos simples de 1 ingrediente.\nAprenda o básico antes de avançar!",
			"demo": "menu",
		},
	],
	# Dia 2
	[
		{
			"title": "Dia 2 — Movimento crescendo!",
			"text": "Mais clientes chegam e os pedidos têm 2 ingredientes.\nA fila começa a crescer — não deixe o timer zerar!\nPriorize clientes com timer vermelho.",
			"demo": "queue",
		},
		{
			"title": "Cardápio do Dia 2",
			"text": "Novos ingredientes desbloqueados:\nChá Preto e Dorayaki entram no menu.\nAtenção à sequência dos ingredientes!",
			"demo": "menu",
		},
	],
	# Dia 3
	[
		{
			"title": "Dia 3 — Café lotado!",
			"text": "Pedidos com até 3 ingredientes e fila sempre cheia.\nAtenção à sequência — cada receita tem uma ordem específica.\nUse o balão do cliente como guia visual.",
			"demo": "steps",
		},
		{
			"title": "Cardápio do Dia 3",
			"text": "Syrup e Creme entram no cardápio!\nReceitas mais elaboradas e lucrativas.",
			"demo": "menu",
		},
	],
	# Dia 4 — Rush Hour
	[
		{
			"title": "Dia 4 — RUSH HOUR!",
			"text": "Fila cheia o tempo todo, timer curtíssimo.\nEste é o desafio máximo do café!\nMantenha o foco e atenda os mais urgentes primeiro.",
			"demo": "queue",
		},
		{
			"title": "Cardápio do Dia 4",
			"text": "Todas as receitas disponíveis!\nPrecisão e velocidade são essenciais.\nVocê precisa de 70% de reputação para vencer.",
			"demo": "menu",
		},
	],
]

func _ready() -> void:
	_day_index = GameState.current_day
	if _day_index >= TUTORIALS.size() or TUTORIALS[_day_index].is_empty():
		_start_game()
		return
	for d: Dictionary in (TUTORIALS[_day_index] as Array):
		_slides.append(d)
	_build_buttons()
	_show_slide(0)

func _build_buttons() -> void:
	_btn_next = Button.new()
	_btn_next.size = Vector2(200, 52)
	_btn_next.position = Vector2(840, 620)
	var s1 := StyleBoxFlat.new()
	s1.bg_color = GameConfig.COLOR_MATCHA
	s1.corner_radius_top_left = 12; s1.corner_radius_top_right = 12
	s1.corner_radius_bottom_left = 12; s1.corner_radius_bottom_right = 12
	_btn_next.add_theme_stylebox_override("normal", s1)
	_btn_next.add_theme_color_override("font_color", GameConfig.COLOR_WASHI)
	_btn_next.add_theme_font_size_override("font_size", 22)
	_btn_next.pressed.connect(_on_next)
	add_child(_btn_next)

	_btn_skip = Button.new()
	_btn_skip.text = "Pular tutorial"
	_btn_skip.size = Vector2(180, 40)
	_btn_skip.position = Vector2(50, 650)
	var s2 := StyleBoxFlat.new()
	s2.bg_color = Color(0.5, 0.5, 0.5, 0.7)
	s2.corner_radius_top_left = 8; s2.corner_radius_top_right = 8
	s2.corner_radius_bottom_left = 8; s2.corner_radius_bottom_right = 8
	_btn_skip.add_theme_stylebox_override("normal", s2)
	_btn_skip.add_theme_color_override("font_color", GameConfig.COLOR_WASHI)
	_btn_skip.add_theme_font_size_override("font_size", 16)
	_btn_skip.pressed.connect(_start_game)
	add_child(_btn_skip)

func _show_slide(idx: int) -> void:
	_slide = idx
	_slide_t = 0.0
	var is_last: bool = (_slide >= _slides.size() - 1)
	_btn_next.text = "Jogar!  ▶" if is_last else "Próximo  →"
	queue_redraw()

func _on_next() -> void:
	AudioManager.play_sfx("click")
	if _slide >= _slides.size() - 1:
		_start_game()
	else:
		_show_slide(_slide + 1)

func _start_game() -> void:
	get_tree().change_scene_to_file("res://scenes/Gameplay.tscn")

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_SPACE or event.keycode == KEY_ENTER:
			_on_next()
		elif event.keycode == KEY_ESCAPE:
			_start_game()

func _process(delta: float) -> void:
	_time += delta
	_slide_t += delta
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), GameConfig.COLOR_WASHI.lerp(GameConfig.COLOR_SAKURA, 0.15))
	_draw_deco()
	_draw_panel()
	_draw_demo()
	_draw_progress_dots()

func _draw_deco() -> void:
	for i in 12:
		var t: float = fmod(_time * 0.4 + float(i) * 0.8, 1.0)
		var px: float = float(i) * 107.0 + sin(_time * 0.3 + float(i)) * 30.0
		var py: float = t * 750.0 - 30.0
		var sz: float = 5.0 + float(i % 3) * 3.0
		var pts := PackedVector2Array()
		var rot: float = _time + float(i)
		for j in 5:
			var a: float = rot + TAU * float(j) / 5.0
			pts.append(Vector2(px + cos(a)*sz, py + sin(a)*sz*0.5))
		draw_colored_polygon(pts, GameConfig.COLOR_SAKURA.lerp(Color(1,1,1), 0.3))
	DrawUtils.draw_cup(self, Vector2(80, 660), GameConfig.COLOR_MATCHA, 1.2)
	DrawUtils.draw_cup(self, Vector2(1200, 660), GameConfig.COLOR_TORII.lerp(Color(0.8,0.5,0.2),0.5), 1.2)

func _draw_panel() -> void:
	if _slides.is_empty() or _slide >= _slides.size():
		return
	var slide: Dictionary = _slides[_slide]
	var enter_y: float = clampf(_slide_t * 6.0, 0.0, 1.0)
	var panel_y: float = 60.0 + (1.0 - enter_y) * (-80.0)

	draw_rect(Rect2(80, panel_y, 700, 530), GameConfig.COLOR_WASHI)
	draw_rect(Rect2(80, panel_y, 700, 530), GameConfig.COLOR_WOOD, false, 3)
	draw_rect(Rect2(80, panel_y, 700, 8), GameConfig.COLOR_MATCHA)

	draw_string(ThemeDB.fallback_font, Vector2(100, panel_y + 35),
			"DIA %d  —  TUTORIAL" % (_day_index + 1),
			HORIZONTAL_ALIGNMENT_LEFT, -1, 14, GameConfig.COLOR_WOOD)
	draw_string(ThemeDB.fallback_font, Vector2(100, panel_y + 80),
			slide.get("title", ""), HORIZONTAL_ALIGNMENT_LEFT, -1, 34,
			GameConfig.COLOR_DARK)
	draw_line(Vector2(100, panel_y + 92), Vector2(760, panel_y + 92),
			GameConfig.COLOR_WOOD.lightened(0.3), 1.5)

	var text: String = slide.get("text", "")
	var lines: PackedStringArray = text.split("\n")
	for li in lines.size():
		draw_string(ThemeDB.fallback_font,
				Vector2(100, panel_y + 125 + float(li) * 36),
				lines[li], HORIZONTAL_ALIGNMENT_LEFT, -1, 20, GameConfig.COLOR_DARK)

	draw_string(ThemeDB.fallback_font, Vector2(100, panel_y + 510),
			"ESPAÇO ou ENTER para avançar  •  ESC para pular",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.55, 0.45, 0.35))

func _draw_demo() -> void:
	if _slides.is_empty() or _slide >= _slides.size():
		return
	var demo: String = _slides[_slide].get("demo", "")
	draw_rect(Rect2(820, 60, 420, 530), GameConfig.COLOR_DARK.lerp(GameConfig.COLOR_WOOD, 0.2))
	draw_rect(Rect2(820, 60, 420, 530), GameConfig.COLOR_WOOD, false, 3)

	match demo:
		"barista":
			_demo_barista()
		"balloon":
			_demo_balloon()
		"steps":
			_demo_steps()
		"rep":
			_demo_rep()
		"queue":
			_demo_queue()
		"timer":
			_demo_timer()
		"menu":
			_demo_menu()

func _demo_barista() -> void:
	var phase: float = _time * 3.0
	DrawUtils.draw_barista(self, Vector2(1030, 430), phase)
	draw_string(ThemeDB.fallback_font, Vector2(900, 500),
			"Kaito — seu barista", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, GameConfig.COLOR_WASHI)
	draw_rect(Rect2(890, 155, 260, 70), Color(1,1,1,0.95))
	draw_rect(Rect2(890, 155, 260, 70), GameConfig.COLOR_WOOD, false, 2)
	var tail2 := PackedVector2Array([Vector2(1020,225), Vector2(1035,225), Vector2(1028,240)])
	draw_colored_polygon(tail2, Color(1,1,1,0.95))
	draw_string(ThemeDB.fallback_font, Vector2(902, 185),
			"Olá! Bem-vindo", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, GameConfig.COLOR_DARK)
	draw_string(ThemeDB.fallback_font, Vector2(902, 210),
			"ao Cozy Café!", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, GameConfig.COLOR_DARK)

func _demo_balloon() -> void:
	var example_steps: Array = ["matcha", "milk"]
	var current: int = 1
	DrawUtils.draw_customer(self, Vector2(1030, 490),
			Color(0.98, 0.70, 0.75), Color(0.20, 0.15, 0.10), "happy", 1.0)
	DrawUtils.draw_order_balloon(self, Vector2(1030, 490), example_steps, current, "Matcha Latte")
	draw_string(ThemeDB.fallback_font, Vector2(835, 310),
			"✓ Feito", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, GameConfig.COLOR_MATCHA)
	draw_string(ThemeDB.fallback_font, Vector2(835, 355),
			"← Próximo", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, GameConfig.COLOR_GOLD)

func _demo_steps() -> void:
	var steps_info: Array[Dictionary] = [
		{"n": "1", "text": "Clique no cliente", "color": GameConfig.COLOR_SAKURA},
		{"n": "2", "text": "Clique no ingrediente", "color": GameConfig.COLOR_MATCHA},
		{"n": "3", "text": "Clique em Servir", "color": GameConfig.COLOR_GOLD},
	]
	for i in steps_info.size():
		var sy: float = 150.0 + float(i) * 130.0
		var info: Dictionary = steps_info[i]
		draw_circle(Vector2(870, sy), 22.0, info["color"])
		draw_string(ThemeDB.fallback_font, Vector2(862, sy + 8),
				info["n"], HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1,1,1))
		draw_string(ThemeDB.fallback_font, Vector2(905, sy + 8),
				info["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, GameConfig.COLOR_WASHI)
		if i < steps_info.size() - 1:
			draw_line(Vector2(870, sy+24), Vector2(870, sy+108), Color(1,1,1,0.3), 2)

func _demo_rep() -> void:
	var bar_w: float = 340.0
	var bar_h: float = 26.0
	var bx: float = 850.0
	var by: float = 180.0
	draw_string(ThemeDB.fallback_font, Vector2(bx, by - 10),
			"Barra de Reputação:", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, GameConfig.COLOR_WASHI)
	draw_rect(Rect2(bx, by, bar_w, bar_h), Color(0.2, 0.1, 0.1))
	var fill_ratio: float = 0.5 + sin(_time * 0.8) * 0.2
	var fc: Color = GameConfig.COLOR_MATCHA if fill_ratio > 0.5 \
			else (GameConfig.COLOR_GOLD if fill_ratio > 0.3 else GameConfig.COLOR_TORII)
	draw_rect(Rect2(bx, by, bar_w * fill_ratio, bar_h), fc)
	draw_rect(Rect2(bx, by, bar_w, bar_h), Color(1,1,1,0.3), false, 2)
	draw_line(Vector2(bx + bar_w*0.45, by-8), Vector2(bx + bar_w*0.45, by+bar_h+8),
			GameConfig.COLOR_GOLD, 2)
	draw_string(ThemeDB.fallback_font, Vector2(bx + bar_w*0.45 - 10, by - 20),
			"Meta", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, GameConfig.COLOR_GOLD)
	for i in 5:
		var hx: float = bx + float(i) * 68.0 + 30.0
		var filled: bool = float(i) < fill_ratio * 5.0
		var hc: Color = GameConfig.COLOR_TORII if filled else Color(0.4,0.3,0.3,0.5)
		draw_circle(Vector2(hx-6, by+50), 9.0, hc)
		draw_circle(Vector2(hx+6, by+50), 9.0, hc)
		draw_colored_polygon(PackedVector2Array([
			Vector2(hx-15,by+54), Vector2(hx+15,by+54), Vector2(hx,by+72)
		]), hc)
	draw_string(ThemeDB.fallback_font, Vector2(bx, by + 95),
			"Acerto = +rep    Erro/Timeout = -rep",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 15, GameConfig.COLOR_WASHI)

func _demo_queue() -> void:
	var customers_data: Array[Dictionary] = [
		{"color": Color(0.98,0.70,0.75), "hair": Color(0.20,0.15,0.10)},
		{"color": Color(0.80,0.85,0.90), "hair": Color(0.85,0.85,0.85)},
		{"color": Color(0.75,0.88,0.98), "hair": Color(0.15,0.12,0.30)},
	]
	for i in customers_data.size():
		var cx: float = 880.0 + float(i) * 120.0
		DrawUtils.draw_customer(self, Vector2(cx, 490),
				customers_data[i]["color"], customers_data[i]["hair"], "happy", 0.85)
		var ratio: float = 1.0 - float(i) * 0.35
		var tc: Color = GameConfig.COLOR_MATCHA if ratio > 0.5 \
				else (GameConfig.COLOR_GOLD if ratio > 0.25 else GameConfig.COLOR_TORII)
		draw_arc(Vector2(cx, 430), 14, -PI*0.5, -PI*0.5+TAU, 20, Color(0.3,0.3,0.3,0.5), 4)
		draw_arc(Vector2(cx, 430), 14, -PI*0.5, -PI*0.5+TAU*ratio, 20, tc, 4)
	draw_string(ThemeDB.fallback_font, Vector2(835, 560),
			"Mais urgente → timer vermelho",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 15, GameConfig.COLOR_WASHI)

func _demo_timer() -> void:
	var pulse: float = 0.5 + sin(_time * 4.0) * 0.5
	var tc: Color = GameConfig.COLOR_TORII.lerp(Color(1,0.3,0.2), pulse)
	draw_arc(Vector2(1030, 300), 55, -PI*0.5, -PI*0.5+TAU*0.2, 30, Color(0.3,0.3,0.3,0.4), 10)
	draw_arc(Vector2(1030, 300), 55, -PI*0.5, -PI*0.5+TAU*0.2, 30, tc, 10)
	draw_string(ThemeDB.fallback_font, Vector2(985, 310), "20%",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 22, tc)
	draw_string(ThemeDB.fallback_font, Vector2(875, 390),
			"Timer quase zerado →\ncliente vai embora!",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 18, GameConfig.COLOR_WASHI)
	DrawUtils.draw_customer(self, Vector2(1030, 490),
			Color(0.90, 0.80, 0.70), Color(0.45, 0.28, 0.10), "anxious", 1.0)

# ── CARDÁPIO DO DIA ────────────────────────────────────────────────────────
func _demo_menu() -> void:
	var max_ing: int = int(GameConfig.DAYS[_day_index].get("max_ingredients", 1))

	# Filtra receitas disponíveis neste dia
	var available: Array = []
	for r: Dictionary in GameConfig.RECIPES:
		if int(r.get("unlock_day", 1)) <= _day_index + 1 \
				and (r.get("steps", []) as Array).size() <= max_ing:
			available.append(r)

	# Título do painel
	draw_string(ThemeDB.fallback_font, Vector2(838, 92),
			"Cardápio do Dia %d" % (_day_index + 1),
			HORIZONTAL_ALIGNMENT_LEFT, -1, 17, GameConfig.COLOR_GOLD)
	draw_line(Vector2(835, 100), Vector2(1232, 100), GameConfig.COLOR_WOOD, 1.5)

	# Mostra até 6 receitas em grade 2 colunas
	var cols: int = 2
	var card_w: float = 190.0
	var card_h: float = 90.0
	var pad_x: float = 835.0
	var pad_y: float = 110.0
	var gap_x: float = 10.0
	var gap_y: float = 8.0

	var shown: int = mini(available.size(), 6)
	for i in shown:
		var col: int = i % cols
		var row: int = i / cols
		var rx: float = pad_x + float(col) * (card_w + gap_x)
		var ry: float = pad_y + float(row) * (card_h + gap_y)

		var recipe: Dictionary = available[i]
		var steps: Array = recipe.get("steps", [])

		# Fundo do card com animação de hover suave
		var card_color: Color = GameConfig.COLOR_WASHI.lerp(
				GameConfig.COLOR_SAKURA, 0.08 + sin(_time * 1.2 + float(i)) * 0.04)
		draw_rect(Rect2(rx, ry, card_w, card_h), card_color)
		draw_rect(Rect2(rx, ry, card_w, card_h), GameConfig.COLOR_WOOD, false, 2.0)
		# Barra de cor no topo do card
		var bar_color: Color = GameConfig.COLOR_MATCHA if steps.size() == 1 \
				else (GameConfig.COLOR_GOLD if steps.size() == 2 else GameConfig.COLOR_TORII)
		draw_rect(Rect2(rx, ry, card_w, 5), bar_color)

		# Nome da receita
		draw_string(ThemeDB.fallback_font, Vector2(rx + 8, ry + 22),
				recipe.get("name", ""), HORIZONTAL_ALIGNMENT_LEFT, -1, 14,
				GameConfig.COLOR_DARK)

		# Ícones dos ingredientes com setas entre eles
		var icon_y: float = ry + 55.0
		var n: int = steps.size()
		var total_icon_w: float = float(n) * 26.0 + float(n - 1) * 14.0
		var icon_start_x: float = rx + card_w * 0.5 - total_icon_w * 0.5

		for j in n:
			var ing_key: String = steps[j]
			var ing: Dictionary = GameConfig.INGREDIENTS.get(ing_key, {})
			var ix: float = icon_start_x + float(j) * 40.0 + 13.0
			DrawUtils.draw_ingredient_icon(self, Vector2(ix, icon_y),
					ing.get("icon", ""), ing.get("color", Color.WHITE), 0.9)
			# Nome do ingrediente abaixo do ícone
			var lbl: String = ing.get("label", "")
			var lbl_w: float = float(lbl.length()) * 5.5
			draw_string(ThemeDB.fallback_font, Vector2(ix - lbl_w * 0.5, icon_y + 18),
					lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 10,
					GameConfig.COLOR_DARK.lerp(Color.WHITE, 0.2))
			# Seta entre ingredientes
			if j < n - 1:
				draw_string(ThemeDB.fallback_font, Vector2(ix + 14, icon_y + 4),
						"→", HORIZONTAL_ALIGNMENT_LEFT, -1, 13,
						GameConfig.COLOR_WOOD)

	# Rodapé: legenda de dificuldade
	var legend_y: float = pad_y + 3.0 * (card_h + gap_y) + 8.0
	draw_string(ThemeDB.fallback_font, Vector2(835, legend_y),
			"Verde = 1 ing.  Dourado = 2  Vermelho = 3",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 12,
			GameConfig.COLOR_WASHI.darkened(0.2))

func _draw_progress_dots() -> void:
	var total: int = _slides.size()
	var dot_start_x: float = 640.0 - float(total) * 14.0
	for i in total:
		var dx: float = dot_start_x + float(i) * 28.0
		var filled: bool = (i == _slide)
		draw_circle(Vector2(dx, 690), 8.0 if filled else 5.0,
				GameConfig.COLOR_MATCHA if filled else Color(0.6, 0.5, 0.45))
