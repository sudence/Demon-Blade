extends Node2D

@onready var anim : AnimationPlayer =  $AnimationPlayer

func _input(event: InputEvent) -> void:
	if name == "Mouse" and event.is_action_released("shoot"):
		anim.play("dissapear") 
		await anim.animation_finished
		queue_free()

	var v = event.is_action_released("up") or event.is_action_released("down") or event.is_action_released("right") or event.is_action_released("left") 
	if name == "WASD" and v:
		anim.play("dissapear")
		await anim.animation_finished
		queue_free()
