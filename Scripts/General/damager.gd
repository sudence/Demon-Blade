class_name Damager
extends Area2D

@export var damage := 5.0
@export var knockback := 500.0
@onready var collider : CollisionShape2D = $CollisionShape2D

@export var is_player := false
var player : Player

func _ready() -> void:
	connect("area_entered", _on_area_entered)

	if is_player:
		collider.disabled = true

		player = $"../.."

		player.attack_start.connect(_on_attack_start)

func _on_area_entered(area: Area2D) -> void:
	var body_position = area.global_position

	#Player slash damage
	if player and area.is_in_group("Enemy"):
		var body_radius = area.get_child(0).shape.radius
		var mouse_position = get_global_mouse_position()

		var enemydistance = (global_position - body_position).length()
		var attack_center = global_position + global_position.direction_to(mouse_position) * enemydistance

		var closest_distance_to_attack = body_position + body_position.direction_to(attack_center) * body_radius

		var point_direction = global_position.direction_to(mouse_position)
		var body_hit_direction = global_position.direction_to(closest_distance_to_attack)

		var angle_to_body = abs(point_direction.angle_to(body_hit_direction))
		#print(rad_to_deg(angle_to_body))

		if angle_to_body <= deg_to_rad(player.holder_offset):
			# Health
			for item in area.get_children():
				if item is Health:
					item.take_damage(damage)

			# Knockback
			var enemy_body : EnemyMovement = area.get_parent()
			enemy_body.hurt_timer.start(enemy_body.stun_timer)
			enemy_body.velocity = global_position.direction_to(body_position) * knockback

	#Enemy damaging	
	if !player:
		# Knockback
		var player_body : Player = area.get_parent()
		if !player_body.invincible:
			player_body.stunned = true
			player_body.velocity = global_position.direction_to(body_position) * knockback
			player_body.anim.play("stunned")
			
			# Health
			for item in area.get_children():
				if item is Health:
					item.take_damage(damage)



#player stuff
func _on_attack_start():
	collider.disabled = false
	await get_tree().create_timer(0.1).timeout
	collider.disabled = true
