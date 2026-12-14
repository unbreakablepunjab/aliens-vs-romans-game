
extends CharacterBody2D

@export var speed: float = 30.0
@export var attack_range: float = 100.0
@export var damage: int = 10
@export var attack_cooldown_time: float = 1.0

@export var max_health: int = 50
var health: int

@export var target: CharacterBody2D

@onready var animated_sprite = $AnimatedSprite2D

var attacking = false
var attack_cooldown = false
var dead = false

signal health_changed(current_health, max_health)
signal died


func _ready():
	health = max_health
	animated_sprite.animation_finished.connect(_on_animation_finished)


func _physics_process(delta):
	if dead or target == null:
		return

	var distance = global_position.distance_to(target.global_position)
	var direction = (target.global_position - global_position).normalized()

	if direction.x != 0:
		animated_sprite.flip_h = direction.x < 0

	if distance <= attack_range:
		velocity = Vector2.ZERO

		if not attacking and not attack_cooldown:
			attack()

		move_and_slide()
		return

	if attacking:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	velocity = direction * speed
	animated_sprite.play("warriorrun")

	move_and_slide()


func attack():
	attacking = true
	attack_cooldown = true

	animated_sprite.play("warriorattack")

	if target.has_method("take_damage"):
		target.take_damage(damage)


func start_cooldown():
	await get_tree().create_timer(attack_cooldown_time).timeout
	attack_cooldown = false


func take_damage(amount: int):
	if dead:
		return

	health -= amount
	health = max(health, 0)
	health_changed.emit(health, max_health)

	if health <= 0:
		die()


func die():
	dead = true
	attacking = false
	velocity = Vector2.ZERO
	died.emit()

	set_physics_process(false)
	if get_node_or_null("CollisionShape2D"):
		$CollisionShape2D.set_deferred("disabled", true)

	if animated_sprite.sprite_frames.has_animation("warriordeath"):
		animated_sprite.play("warriordeath")
	else:
		queue_free()


func _on_animation_finished():
	if animated_sprite.animation == "warriorattack":
		attacking = false
		animated_sprite.play("warrioridle")
		start_cooldown()
	elif animated_sprite.animation == "warriordeath":
		queue_free()
