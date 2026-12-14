
extends Node2D
 
 
const BULLET = preload("res://bullet.tscn")
 
@export var fire_rate: float = 5.0  # shots per second
 
@onready var muzzle: Marker2D = $Marker2D
 
var fire_cooldown: float
var time_since_last_shot: float = 0.0
 
 
func _ready() -> void:
	fire_cooldown = 1.0 / fire_rate
	time_since_last_shot = fire_cooldown  # allow firing immediately
 
 
func _process(delta: float) -> void:
	look_at(get_global_mouse_position())
 
	rotation_degrees = wrap(rotation_degrees, 0, 360)
	if rotation_degrees > 90 and rotation_degrees < 270:
		scale.y = -1
	else:
		scale.y = 1
 
	time_since_last_shot += delta
 
	if Input.is_action_just_pressed("fire") and time_since_last_shot >= fire_cooldown:
		fire()
 
 
func fire() -> void:
	time_since_last_shot = 0.0
 
	var bullet_instance = BULLET.instantiate()
	get_tree().root.add_child(bullet_instance)
	bullet_instance.global_position = muzzle.global_position
	bullet_instance.rotation = rotation
