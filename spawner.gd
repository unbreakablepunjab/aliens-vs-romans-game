extends Node2D
@export var enemy_scene: PackedScene
@export var spawn_interval = 3.0
@export var max_enemies: int = 10
@export var spawn_on_start: bool = true
@export var min_spawn_interval: float = 0.5
@export var spawn_interval_decay: float = 0.1
@export var ramp_interval_period: float = 10.0

@onready var spawn_points: Array[Node] = $spawnpoints.get_children()
@onready var spawn_timer: Timer = $Spawntimer

var active_enemies: Array[Node] = []
var elapsed_time: float = 0.0
var current_spawn_interval: float = 0.0


func _ready() -> void:
	current_spawn_interval = spawn_interval
	spawn_timer.wait_time = current_spawn_interval
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)

	if spawn_on_start:
		spawn_timer.start()


func _process(delta: float) -> void:
	if spawn_timer.is_stopped():
		return

	elapsed_time += delta
	_update_spawn_interval()


func _update_spawn_interval() -> void:
	var ramp_steps: float = floor(elapsed_time / ramp_interval_period)
	var new_interval: float = max(
		min_spawn_interval,
		spawn_interval - ramp_steps * spawn_interval_decay
	)

	if not is_equal_approx(new_interval, current_spawn_interval):
		current_spawn_interval = new_interval
		spawn_timer.wait_time = current_spawn_interval


func _on_spawn_timer_timeout() -> void:
	_cleanup_dead_enemies()

	if active_enemies.size() >= max_enemies:
		return

	spawn_enemy()


func spawn_enemy() -> void:
	if enemy_scene == null:
		push_warning("Spawner has no enemy_scene assigned.")
		return

	if spawn_points.is_empty():
		push_warning("Spawner has no spawn points under a 'SpawnPoints' node.")
		return

	var point = spawn_points.pick_random()
	var enemy = enemy_scene.instantiate()

	enemy.global_position = point.global_position

	var player = get_tree().get_first_node_in_group("player")
	if player and "target" in enemy:
		enemy.target = player

	get_tree().current_scene.add_child(enemy)
	active_enemies.append(enemy)

	if enemy.has_signal("died"):
		enemy.died.connect(_on_enemy_died.bind(enemy))


func _on_enemy_died(enemy: Node) -> void:
	active_enemies.erase(enemy)


func _cleanup_dead_enemies() -> void:
	active_enemies = active_enemies.filter(func(e): return is_instance_valid(e))


func stop_spawning() -> void:
	spawn_timer.stop()


func start_spawning() -> void:
	spawn_timer.start()
