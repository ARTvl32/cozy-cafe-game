class_name QueueManager
extends Node

signal customer_added(customer: Node2D)
signal customer_served(customer: Node2D, perfect: bool)
signal customer_left_angry(customer: Node2D)

var _customers: Array = []
var _next_id: int = 0
var _spawn_timer: float = 0.0
var _day_config: Dictionary = {}
var _day_index: int = 0
var _order_system: Node
var _parent_node: Node2D
var _total_spawned: int = 0
var _selected_id: int = -1
var is_active: bool = false

const CUSTOMER_SCRIPT = preload("res://scripts/customer.gd")

var _extra_timer: float = 0.0

func setup(day_cfg: Dictionary, order_sys: Node, parent: Node2D, extra_timer: float = 0.0) -> void:
	_day_config = day_cfg
	_day_index = GameState.current_day
	_order_system = order_sys
	_parent_node = parent
	_spawn_timer = 2.0
	_total_spawned = 0
	_extra_timer = extra_timer
	is_active = true

func _process(delta: float) -> void:
	if not is_active:
		return
	_spawn_timer -= delta
	if _spawn_timer <= 0.0 \
			and _total_spawned < int(_day_config.get("max_customers", 3)) \
			and _customers.size() < 6:
		_spawn_customer()
		_spawn_timer = float(_day_config.get("customer_interval", 15.0))

func _spawn_customer() -> void:
	var c: Node2D = Node2D.new()
	c.set_script(CUSTOMER_SCRIPT)
	var data: Dictionary = (GameConfig.CUSTOMERS[randi() % GameConfig.CUSTOMERS.size()] as Dictionary).duplicate()
	var recipe: Dictionary = _order_system.pick_recipe_for_day(_day_index)
	var slot: int = _customers.size()
	c.setup(_next_id, data, recipe, float(_day_config.get("timer_per_customer", 20.0)) + _extra_timer, slot)
	c.timer_expired.connect(_on_timer_expired)
	_parent_node.add_child(c)
	_customers.append(c)
	_order_system.start_order(_next_id, recipe)
	_next_id += 1
	_total_spawned += 1
	customer_added.emit(c)

func _on_timer_expired(id: int) -> void:
	var c: Node2D = _find(id)
	if not c:
		return
	if _selected_id == id:
		_selected_id = -1
	customer_left_angry.emit(c)
	_order_system.cancel_order(id)
	AudioManager.play_sfx("timeout")
	c.play_sad()
	_parent_node.get_tree().create_timer(0.8).timeout.connect(func() -> void:
		if is_instance_valid(c):
			_remove_customer(c)
	)

func _on_customer_clicked(id: int) -> void:
	if _selected_id == id:
		return
	# Deseleciona o anterior
	if _selected_id >= 0:
		var prev: Node2D = _find(_selected_id)
		if prev and is_instance_valid(prev):
			prev.deselect()
	_selected_id = id
	var c: Node2D = _find(id)
	if c and is_instance_valid(c):
		c.select()

func add_ingredient_to_selected(ingredient_key: String) -> bool:
	if _selected_id < 0:
		return false
	var c: Node2D = _find(_selected_id)
	if not c or not is_instance_valid(c):
		return false
	if bool(c.is_served) or bool(c._is_walking):
		return false
	_order_system.add_ingredient(_selected_id, ingredient_key)
	var step: int = _order_system.get_current_step(_selected_id)
	if step >= 0:
		c.set_step(step)
	return true

func complete_selected() -> void:
	if _selected_id < 0:
		return
	var c: Node2D = _find(_selected_id)
	if not c or not is_instance_valid(c):
		return
	var served_id: int = _selected_id
	_selected_id = -1
	c.deselect()
	c.play_happy()
	customer_served.emit(c, true)
	_order_system.cancel_order(served_id)
	var tree: SceneTree = _parent_node.get_tree()
	tree.create_timer(0.5).timeout.connect(func() -> void:
		if is_instance_valid(c):
			c.serve_and_leave()
		tree.create_timer(0.9).timeout.connect(func() -> void:
			if is_instance_valid(c):
				_remove_customer(c)
		)
	)

func _remove_customer(c: Node2D) -> void:
	var idx: int = _customers.find(c)
	if idx >= 0:
		_customers.remove_at(idx)
	var slot: int = 0
	for customer in _customers:
		if is_instance_valid(customer) and not bool(customer.is_served):
			customer.move_to_slot(slot)
			slot += 1

func _find(id: int) -> Node2D:
	for c in _customers:
		if is_instance_valid(c) and int(c.customer_id) == id:
			return c
	return null

func get_count() -> int:
	return _customers.size()

func stop() -> void:
	is_active = false
