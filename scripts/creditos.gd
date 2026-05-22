extends Node2D

var _scroll_y := 800.0
const SCROLL_SPEED := 55.0
var _time := 0.0

const TEAM := [
	["Cozy Café", "", true],
	["", "", false],
	["ICEV — Desenvolvimento de Jogos", "", false],
	["Versão 1.0 — Março 2026", "", false],
	["", "", false],
	["── Equipe ──", "", true],
	["", "", false],
	["José Arthur Vieira Lima", "Lógica de gameplay (pedidos e fila)", false],
	["Sean Victor Machado de Moraes", "Transições, HUD e reputação", false],
	["Guilherme Dantas", "Arte: sprites e cenário", false],
	["Charles Lucas", "Narrativa e design de personagens", false],
	["João Pedro Félix", "Level design, balanceamento e build", false],
	["", "", false],
	["── Agradecimentos ──", "", true],
	["", "", false],
	["freesound.org", "Assets de áudio (CC)", false],
	["OpenGameArt", "Assets livres (CC)", false],
	["Godot Engine", "Engine open-source", false],
	["", "", false],
	["── Inspirações ──", "", true],
	["Coffee Talk", "Toge Productions", false],
	["Spiritfarer", "Thunder Lotus Games", false],
	["", "", false],
	["Obrigado por jogar!", "", true],
]

func _ready() -> void:
	_build_back()

func _build_back() -> void:
	var btn := Button.new()
	btn.text = "← Menu"
	btn.size = Vector2(120, 40)
	btn.position = Vector2(20, 20)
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
		get_tree().change_scene_to_file("res://scenes/MenuPrincipal.tscn"))

func _process(delta: float) -> void:
	_time += delta
	_scroll_y -= SCROLL_SPEED * delta
	if _scroll_y < -TEAM.size() * 60 - 200:
		_scroll_y = 800.0
	queue_redraw()

func _draw() -> void:
	# Fundo estilo café
	draw_rect(Rect2(0, 0, 1280, 720), GameConfig.COLOR_DARK)
	for i in 10:
		var x := float(i) * 130.0 + fmod(_time * 20.0, 130.0)
		draw_line(Vector2(x, 0), Vector2(x - 200, 720),
		          Color(0.20, 0.15, 0.12, 0.5), 40)
	# Decorações
	DrawUtils.draw_cup(self, Vector2(200, 600), GameConfig.COLOR_MATCHA, 1.5)
	DrawUtils.draw_cup(self, Vector2(1080, 600), GameConfig.COLOR_SAKURA, 1.5)
	# Créditos rolando
	var y := _scroll_y
	for entry in TEAM:
		var text: String = entry[0]
		var sub: String = entry[1]
		var is_title: bool = entry[2]
		if is_title and text != "":
			draw_string(ThemeDB.fallback_font, Vector2(640 - text.length() * 12, y),
			            text, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, GameConfig.COLOR_GOLD)
		elif text != "":
			draw_string(ThemeDB.fallback_font, Vector2(400, y),
			            text, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, GameConfig.COLOR_WASHI)
			if sub != "":
				draw_string(ThemeDB.fallback_font, Vector2(400, y + 26),
				            sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 16,
				            GameConfig.COLOR_WASHI.darkened(0.3))
		y += 58 if is_title else 46
