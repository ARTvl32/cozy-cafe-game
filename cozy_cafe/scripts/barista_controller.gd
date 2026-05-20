class_name BaristaController
extends Node2D

var _walk_phase: float = 0.0
var _target_x: float = 640.0
var _base_x: float = 640.0
var _is_walking: bool = false
var _carry_ingredient: String = ""
var _carry_t: float = 0.0

const WALK_SPEED: float = 350.0

func _ready() -> void:
	position = Vector2(_base_x, 420.0)

func _process(delta: float) -> void:
	if _is_walking:
		_walk_phase += delta * 8.0
		position.x = move_toward(position.x, _target_x, WALK_SPEED * delta)
		if abs(position.x - _target_x) < 2.0:
			position.x = _target_x
			_is_walking = false
			_walk_phase = 0.0
			if _carry_ingredient != "":
				_carry_t = 1.0
	else:
		_walk_phase = 0.0
	if _carry_t > 0.0:
		_carry_t -= delta * 2.0
		_carry_t = maxf(_carry_t, 0.0)
		if _carry_t <= 0.0 and position.x != _base_x:
			_walk_to(_base_x)
	queue_redraw()

func _draw() -> void:
	var phase: float = _walk_phase if _is_walking else 0.0
	DrawUtils.draw_barista(self, Vector2(0, 0), phase)
	if _carry_t > 0.0 and _carry_ingredient != "":
		var ing: Dictionary = GameConfig.INGREDIENTS.get(_carry_ingredient, {})
		if not ing.is_empty():
			var ing_color: Color = ing.get("color", Color.WHITE)
			ing_color.a = _carry_t
			DrawUtils.draw_ingredient_icon(self, Vector2(24, -10), ing.get("icon", ""), ing_color, 0.9)
			DrawUtils.draw_cup(self, Vector2(24, 0), ing_color.lerp(Color(1,1,1,_carry_t), 0.3), 0.6)

func walk_to_ingredient(ing_key: String, ing_x: float) -> void:
	_carry_ingredient = ing_key
	_walk_to(ing_x)

func _walk_to(tx: float) -> void:
	_target_x = tx
	_is_walking = true

func return_to_base() -> void:
	_walk_to(_base_x)
