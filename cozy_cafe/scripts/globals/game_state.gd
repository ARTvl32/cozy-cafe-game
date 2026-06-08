extends Node

signal day_unlocked(day_index: int)
signal coins_changed(new_total: int)

const SAVE_PATH := "user://cozy_cafe_save.json"

var current_day: int = 0          # índice em GameConfig.DAYS
var coins: int = 0
var day_results: Array = []       # [{day, stars, coins}]
var unlocked_days: int = 1        # quantos dias estão desbloqueados
var active_boosts: Dictionary = {
	"extra_rep": 0.0,
	"extra_timer": 0.0,
	"extra_duration": 0.0,
}

func _ready() -> void:
	load_game()

func complete_day(stars: int, earned_coins: int) -> void:
	coins += earned_coins
	if current_day >= day_results.size():
		day_results.append({"day": current_day, "stars": stars, "coins": earned_coins})
	else:
		day_results[current_day] = {"day": current_day, "stars": stars, "coins": earned_coins}

	if current_day + 1 >= unlocked_days and current_day + 1 < GameConfig.DAYS.size():
		unlocked_days = current_day + 2
		day_unlocked.emit(current_day + 1)

	coins_changed.emit(coins)
	save_game()

func get_day_stars(day_index: int) -> int:
	if day_index < day_results.size():
		return int((day_results[day_index] as Dictionary).get("stars", -1))
	return -1

func reset() -> void:
	coins = 0
	day_results.clear()
	unlocked_days = 1
	current_day = 0
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)

func purchase_boost(boost_key: String, cost: int) -> bool:
	if coins < cost:
		return false
	coins -= cost
	active_boosts[boost_key] = float(active_boosts.get(boost_key, 0.0)) + _boost_value(boost_key)
	coins_changed.emit(coins)
	save_game()
	return true

func consume_boosts() -> Dictionary:
	var b := active_boosts.duplicate()
	active_boosts = {"extra_rep": 0.0, "extra_timer": 0.0, "extra_duration": 0.0}
	return b

func _boost_value(key: String) -> float:
	match key:
		"extra_rep":      return 10.0
		"extra_timer":    return 6.0
		"extra_duration": return 15.0
	return 0.0

func save_game() -> void:
	var data := {
		"coins": coins,
		"unlocked_days": unlocked_days,
		"day_results": day_results,
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))
		file.close()

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary:
		return
	coins         = int(parsed.get("coins", 0))
	unlocked_days = int(parsed.get("unlocked_days", 1))
	day_results   = parsed.get("day_results", [])
	coins_changed.emit(coins)
