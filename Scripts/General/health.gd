extends Node2D
class_name Health

#healthbar
@export var is_health_bar := false
var health_bar : ProgressBar 
var deathscreen : AnimationPlayer

@export var max_health := 10.0
@onready var health := max_health

@export var experience_drops := 1
const experiece : Resource = preload("res://Scenes/Player/exp.tscn")

var dead : bool
signal died 

func _ready() -> void:
	if is_health_bar :
		health_bar = $"../../CanvasLayer/UI/HealthBar"
		deathscreen = $"../../CanvasLayer/UI/TheCardZone/AnimationPlayer"
		health_bar.max_value = max_health

func _physics_process(delta: float) -> void:
	if is_health_bar:
		health_bar.value = lerpf(health_bar.value, health, 0.2)
		if dead and Input.is_action_just_released("restart"):
			Engine.time_scale = 1
			get_tree().reload_current_scene()

func take_damage(damage : float):
	health -= damage
	if health <= 0:
		call_deferred("death_sequence")

func death_sequence():
	var world = get_tree().root.get_node("World")
	for i in range(0, experience_drops):
		var e : Node2D = experiece.instantiate()
		world.add_child(e)
		e.global_position = global_position + Vector2(randf_range(-5, 5), randf_range(-5, 5))

	if !is_health_bar:
		$"../..".queue_free()
	else: 
		deathscreen.play("death")
		Engine.time_scale = 0.3
		dead = true	
	
	died.emit()
