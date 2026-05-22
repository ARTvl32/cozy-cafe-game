extends Node

signal day_unlocked(day_index: int)
signal coins_changed(new_total: int)

var current_day: int = 0          # índice em GameConfig.DAYS
var coins: int = 0
var day_results: Array = []       # [{day, stars, coins}]
var unlocked_days: int = 1        # quantos dias estão desbloqueados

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

func get_day_stars(day_index: int) -> int:
	if day_index < day_results.size():
		return int((day_results[day_index] as Dictionary).get("stars", -1))
	return -1

func reset() -> void:
	coins = 0
	day_results.clear()
	unlocked_days = 1
	current_day = 0
