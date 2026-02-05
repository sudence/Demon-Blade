extends Node2D

@export var speed := 3.0
@export var explerience = 3
var pickup := false
var player : Player

func _ready() -> void:
	player = $"../Player"

func _physics_process(delta: float) -> void:
	if pickup:
		var velocity : Vector2 = global_position.direction_to(player.global_position) * speed
		global_position += velocity
		if global_position.distance_to(player.global_position) < 3:
			player.current_exp += explerience
			queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		pickup = true
