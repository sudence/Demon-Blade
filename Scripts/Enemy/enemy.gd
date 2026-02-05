class_name EnemyMovement
extends CharacterBody2D

@export var speed := 50.0
@export var min_distance := 10.0
@export var stun_timer := 0.5

@onready var player : Node2D = $"/root/World/Player"
@onready var hurt_timer : Timer = $"HurtTimer"
@onready var sprite : Sprite2D = $"Sprite2D"
@onready var health : Health = $"HurtBox/CollisionShape2D"

func _physics_process(delta: float) -> void:
	if hurt_timer.time_left > 0:
		velocity = velocity.move_toward(Vector2.ZERO, 25)
		move_and_slide()
		return
	
	var direction := player.global_position - global_position
	sprite.flip_h = direction.x < 0
	if direction.length() > min_distance:
		velocity = direction.normalized() * speed
	else:
		velocity = Vector2.ZERO
	move_and_slide()


func _on_collision_shape_2d_died() -> void:
	player.update_score(1)
