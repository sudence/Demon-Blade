extends Node2D

@export var spawnObject : Resource
@export var start_spawn_timer := 3.0
@onready var spawn_timer := start_spawn_timer

var points : Array[float] = [500, -500, 0]
var rate_per_batch := 1
var spawn_offset := 3

func _physics_process(delta: float) -> void:
	if spawn_timer > 0:
		spawn_timer -= delta
	else : 
		for i in range(0, rate_per_batch):
			spawn()
		spawn_timer = start_spawn_timer
		rate_per_batch *= 1.1
		start_spawn_timer *= 0.98
		if start_spawn_timer < 0.7:
			start_spawn_timer = 1

func spawn() -> void:
	var object : Node2D = spawnObject.instantiate()
	get_tree().root.get_node("World").add_child(object)
	object.global_position = getPoint()

func getPoint() -> Vector2:
	var pos : Vector2
	var i := randi_range(0, points.size() - 1)
	var j := randi_range(0, points.size() - 1)
	while points[i] == 0 and points[j] == 0:
		i = randi_range(0, points.size() - 1)
		j = randi_range(0, points.size() - 1)
		
	pos = global_position + Vector2(points[i] + randf_range(-spawn_offset, spawn_offset), points[j] + randf_range(-spawn_offset, spawn_offset))
	print(pos)
	return pos
