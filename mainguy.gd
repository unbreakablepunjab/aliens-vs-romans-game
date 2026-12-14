
extends CharacterBody2D

@export var speed: float = 80.0
@export var max_health: int = 100
var health: int

@onready var animated_sprite = $AnimatedSprite2D
@onready var health_bar = $"../ProgressBar"

var last_direction = "idleleft"
var dead = false

signal health_changed(current_health, max_health)
signal died

func _ready() -> void:
	health = max_health
	health_bar.max_value = max_health
	health_bar.value = health
	health_changed.connect(_on_health_changed)

func _on_health_changed(current_health, _max_health) -> void:
	health_bar.value = current_health

func _physics_process(delta: float) -> void:
	if dead:
		return

	velocity = Vector2.ZERO



	if Input.is_action_pressed("right"):
		velocity.x += 1.0
		last_direction = "idleleft"
		animated_sprite.flip_h = true
		animated_sprite.play("walkleft")

	elif Input.is_action_pressed("left"):
		velocity.x -= 1.0
		last_direction = "idleleft"
		animated_sprite.flip_h = false
		animated_sprite.play("walkleft")

	elif Input.is_action_pressed("down"):
		velocity.y += 1.0
		last_direction = "idle_down"
		animated_sprite.flip_h = false
		animated_sprite.play("walkdown")

	elif Input.is_action_pressed("up"):
		velocity.y -= 1.0
		last_direction = "idleup"
		animated_sprite.flip_h = false
		animated_sprite.play("walkup")

	velocity = velocity.normalized() * speed

	if velocity == Vector2.ZERO:
		var mouse_direction = get_global_mouse_position() - global_position

		if abs(mouse_direction.x) > abs(mouse_direction.y):
			if mouse_direction.x > 0:
				last_direction = "idleleft"
				animated_sprite.flip_h = true
			else:
				last_direction = "idleleft"
				animated_sprite.flip_h = false
		else:
			if mouse_direction.y > 0:
				last_direction = "idle_down"
			else:
				last_direction = "idleup"

		animated_sprite.play(last_direction)

	move_and_slide()


func take_damage(amount: int) -> void:
	if dead:
		return

	health -= amount
	health = max(health, 0)
	health_changed.emit(health, max_health)

	if health <= 0:
		die()
		
func gameover():
	get_tree().change_scene_to_file("res://control.tscn")

func die() -> void:
	dead = true
	velocity = Vector2.ZERO
	died.emit()
	gameover()
