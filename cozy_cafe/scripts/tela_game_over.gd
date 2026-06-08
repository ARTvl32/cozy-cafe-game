extends Node2D

var _time: float = 0.0
var _shake: float = 0.0
var _day_num: int = 1

func _ready() -> void:
	_day_num = GameState.current_day + 1
	_shake = 1.0
	_build_buttons()

func _process(delta: float) -> void:
	_time += delta
	_shake = maxf(_shake - delta * 3.0, 0.0)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0,0,1280,720), Color(0.12,0.08,0.06))
	var sx: float = sin(_shake * 20.0) * _shake * 8.0
	draw_rect(Rect2(290+sx,100,700,500), Color(0.18,0.12,0.10))
	draw_rect(Rect2(290+sx,100,700,500), GameConfig.COLOR_TORII, false, 4)
	draw_string(ThemeDB.fallback_font, Vector2(360+sx,185),
				"Expediente encerrado!", HORIZONTAL_ALIGNMENT_LEFT, -1, 36, GameConfig.COLOR_TORII)
	var msgs: Array[String] = [
		"Os clientes ficaram insatisfeitos...",
		"Kaito precisa tentar novamente!",
		"A reputação do café caiu demais.",
	]
	for i in msgs.size():
		draw_string(ThemeDB.fallback_font, Vector2(340+sx, 240+i*34),
					msgs[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 20, GameConfig.COLOR_WASHI.darkened(0.2))
	draw_string(ThemeDB.fallback_font, Vector2(340+sx,400),
				"Dica: clique no cliente antes de adicionar ingredientes!",
				HORIZONTAL_ALIGNMENT_LEFT, -1, 16, GameConfig.COLOR_GOLD.darkened(0.2))
	DrawUtils.draw_customer(self, Vector2(1100,500), Color(0.80,0.75,0.70), Color(0.3,0.25,0.2), "anxious", 1.3)

func _build_buttons() -> void:
	var labels: Array[String] = ["Tentar Novamente", "Selecionar Fase", "Menu Principal", "Sair do Jogo"]
	var colors: Array[Color] = [GameConfig.COLOR_TORII, GameConfig.COLOR_WOOD, Color(0.4,0.4,0.4), Color(0.25,0.25,0.25)]
	for i in labels.size():
		var btn := Button.new()
		btn.text = labels[i]
		btn.size = Vector2(230, 50)
		btn.position = Vector2(525, 470 + i * 64)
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
		"Tentar Novamente":
			get_tree().change_scene_to_file("res://scenes/Gameplay.tscn")
		"Selecionar Fase":
			get_tree().change_scene_to_file("res://scenes/SelecaoDeFase.tscn")
		"Menu Principal":
			get_tree().change_scene_to_file("res://scenes/MenuPrincipal.tscn")
		"Sair do Jogo":
			get_tree().quit()
