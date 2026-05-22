class_name Customer
extends Node2D

signal timer_expired(id: int)
signal clicked(id: int)

var customer_id: int = 0
var customer_data: Dictionary = {}
var recipe: Dictionary = {}
var timer_max: float = 20.0
var timer_current: float = 20.0
var is_served: bool = false
var is_selected: bool = false
var current_step: int = 0

var _walk_phase: float = 0.0
var _target_x: float = 0.0
var _anim_state: String = "walk"
var _anim_t: float = 0.0
var _bounce: float = 0.0
var _is_walking: bool = true
var queue_slot: int = 0
var _select_flash: float = 0.0   # flash ao ser selecionado
var _urgent_pulse: float = 0.0   # pulso quando timer < 25%

func setup(id: int, data: Dictionary, rec: Dictionary, t_max: float, slot: int) -> void:
	customer_id = id
	customer_data = data
	recipe = rec
	timer_max = t_max
	timer_current = t_max
	queue_slot = slot
	_target_x = _slot_to_x(slot)
	position = Vector2(1420.0, 630.0)
	_is_walking = true
	_anim_state = "walk"

func _slot_to_x(slot: int) -> float:
	return 120.0 + float(slot) * 160.0

func _process(delta: float) -> void:
	if is_served:
		return
	_walk_phase += delta * 4.0
	if _is_walking:
		position.x = move_toward(position.x, _target_x, 180.0 * delta)
		if abs(position.x - _target_x) < 2.0:
			position.x = _target_x
			_is_walking = false
			_anim_state = "idle"
	else:
		timer_current -= delta
		if timer_current <= 0.0:
			timer_current = 0.0
			_anim_state = "sad"
			timer_expired.emit(customer_id)
	_anim_t += delta
	var ratio: float = timer_current / timer_max
	# Bounce normal quando idle, mais agitado quando urgente
	if _anim_state == "idle" or _anim_state == "happy":
		var speed: float = 3.0 + (6.0 if ratio < 0.25 else 0.0)
		_bounce = sin(_anim_t * speed) * (3.0 if ratio >= 0.25 else 5.0)
	else:
		_bounce = 0.0
	# Flash de seleção
	if _select_flash > 0.0:
		_select_flash = maxf(_select_flash - delta * 3.0, 0.0)
	# Pulso urgente
	_urgent_pulse = sin(_anim_t * 8.0) * 0.5 + 0.5 if ratio < 0.25 else 0.0
	queue_redraw()

func _draw() -> void:
	if _anim_state == "served":
		return
	var shirt: Color = customer_data.get("color", Color.WHITE)
	var hair: Color = customer_data.get("hair", Color.BLACK)
	var expr: String = customer_data.get("expression", "happy")
	if _anim_state == "happy":
		expr = "happy"
	elif _anim_state == "sad":
		expr = "anxious"
	var draw_pos: Vector2 = Vector2(0.0, _bounce)

	# Sombra no chão
	draw_ellipse_shadow(draw_pos)

	# Anel de seleção com flash
	if is_selected:
		var ring_color: Color = GameConfig.COLOR_GOLD
		if _select_flash > 0.0:
			ring_color = ring_color.lerp(Color.WHITE, _select_flash)
		draw_arc(draw_pos, 36.0, 0.0, TAU, 32, ring_color, 3.5)
		# Pontilhado interno suave
		draw_arc(draw_pos, 32.0, 0.0, TAU, 32, ring_color.lerp(Color.TRANSPARENT, 0.5), 1.5)

	# Urgência: halo vermelho pulsante
	if _urgent_pulse > 0.0 and not _is_walking:
		var uc: Color = GameConfig.COLOR_TORII
		uc.a = _urgent_pulse * 0.6
		draw_arc(draw_pos, 40.0, 0.0, TAU, 32, uc, 4.0)

	DrawUtils.draw_customer(self, draw_pos, shirt, hair, expr, 1.0)

	if not _is_walking and not is_served:
		DrawUtils.draw_order_balloon(self, draw_pos, recipe.get("steps", []),
				current_step, recipe.get("name", ""))
	_draw_timer(draw_pos)

func draw_ellipse_shadow(base: Vector2) -> void:
	var pts := PackedVector2Array()
	for i in 16:
		var a: float = TAU * float(i) / 16.0
		pts.append(base + Vector2(cos(a) * 28.0, sin(a) * 7.0) + Vector2(0, 62.0))
	draw_colored_polygon(pts, Color(0, 0, 0, 0.18))

func _draw_timer(base: Vector2) -> void:
	if _is_walking:
		return
	var ratio: float = timer_current / timer_max
	var timer_color: Color
	if ratio > 0.5:
		timer_color = Color(0.3, 0.8, 0.3)
	elif ratio > 0.25:
		timer_color = Color(0.9, 0.7, 0.1)
	else:
		timer_color = GameConfig.COLOR_TORII
	draw_arc(base + Vector2(0, -55), 13.0, -PI * 0.5, -PI * 0.5 + TAU, 24,
			Color(0.3, 0.3, 0.3, 0.5), 4.0)
	if ratio > 0.0:
		draw_arc(base + Vector2(0, -55), 13.0, -PI * 0.5, -PI * 0.5 + TAU * ratio, 24,
				timer_color, 4.0)

func is_hit(world_pos: Vector2) -> bool:
	var local_p: Vector2 = world_pos - global_position
	return Rect2(-30, -50, 60, 120).has_point(local_p)

func set_step(step: int) -> void:
	current_step = step
	queue_redraw()

func select() -> void:
	is_selected = true
	_select_flash = 1.0
	queue_redraw()

func deselect() -> void:
	is_selected = false
	_select_flash = 0.0
	queue_redraw()

func play_happy() -> void:
	_anim_state = "happy"
	queue_redraw()

func play_sad() -> void:
	_anim_state = "sad"
	queue_redraw()

func serve_and_leave() -> void:
	is_served = true
	_anim_state = "served"
	var tw: Tween = create_tween()
	tw.tween_property(self, "position:x", -100.0, 0.8).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(queue_free)

func move_to_slot(new_slot: int) -> void:
	queue_slot = new_slot
	_target_x = _slot_to_x(new_slot)
	_is_walking = true
	_anim_state = "walk"
