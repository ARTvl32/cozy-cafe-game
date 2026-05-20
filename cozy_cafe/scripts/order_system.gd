class_name OrderSystem
extends Node

signal order_completed(customer_id: int, perfect: bool)
signal order_failed(customer_id: int)
signal step_added(customer_id: int, ingredient: String)
signal step_wrong(customer_id: int)

var _active_order: Dictionary = {}
var _day_config: Dictionary = {}

func setup(day_cfg: Dictionary) -> void:
	_day_config = day_cfg
	_active_order = {}

func start_order(customer_id: int, recipe: Dictionary) -> void:
	_active_order[customer_id] = {"recipe": recipe, "steps_done": 0}

func cancel_order(customer_id: int) -> void:
	_active_order.erase(customer_id)

func add_ingredient(customer_id: int, ingredient_key: String) -> void:
	if not _active_order.has(customer_id):
		return
	var order: Dictionary = _active_order[customer_id]
	var recipe: Dictionary = order["recipe"]
	var step: int = int(order["steps_done"])
	var steps: Array = recipe.get("steps", [])
	if step >= steps.size():
		return
	var expected: String = steps[step]
	if ingredient_key == expected:
		order["steps_done"] = step + 1
		step_added.emit(customer_id, ingredient_key)
		AudioManager.play_sfx("correct")
		if step + 1 >= steps.size():
			_complete_order(customer_id)
	else:
		step_wrong.emit(customer_id)
		AudioManager.play_sfx("wrong")

func _complete_order(customer_id: int) -> void:
	_active_order.erase(customer_id)
	order_completed.emit(customer_id, true)
	AudioManager.play_sfx("serve")
	AudioManager.play_sfx("coin")

func get_current_step(customer_id: int) -> int:
	if _active_order.has(customer_id):
		return int(_active_order[customer_id]["steps_done"])
	return -1

func has_active(customer_id: int) -> bool:
	return _active_order.has(customer_id)

func get_available_recipes(day_index: int) -> Array:
	var result: Array = []
	for r: Dictionary in GameConfig.RECIPES:
		if int(r.get("unlock_day", 1)) <= day_index + 1:
			result.append(r)
	return result

var _last_recipe_name: String = ""

func pick_recipe_for_day(day_index: int) -> Dictionary:
	var available: Array = get_available_recipes(day_index)
	var max_ing: int = int(GameConfig.DAYS[day_index].get("max_ingredients", 1))
	var filtered: Array = available.filter(
		func(r: Dictionary) -> bool: return (r.get("steps", []) as Array).size() <= max_ing)
	if filtered.is_empty():
		filtered = available
	if filtered.is_empty():
		return {}
	# Evita repetir a mesma receita consecutivamente
	var no_repeat: Array = filtered.filter(
		func(r: Dictionary) -> bool: return r.get("name", "") != _last_recipe_name)
	var pool: Array = no_repeat if no_repeat.size() > 0 else filtered
	var chosen: Dictionary = pool[randi() % pool.size()]
	_last_recipe_name = chosen.get("name", "")
	return chosen
