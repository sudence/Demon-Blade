extends Node

@export var spawnObject : Resource
@export var point1 := Vector2(1000.0, 1000.0) 
@export var point2 := Vector2(-1000.0, -1000.0)
@export var n := 80

func getPoint() -> Vector2:
	var position : Vector2
	position.x = randf_range(point1.x, point2.x)
	position.y = randf_range(point1.y, point2.y)
	return position

func spawn() -> void:
	var object : Node2D = spawnObject.instantiate()
	add_child(object)
	object.global_position = getPoint()
	pass

func _ready() -> void:
	for i in range(0, n):
		spawn()
