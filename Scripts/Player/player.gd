class_name Player
extends CharacterBody2D

#Attributes
@export var speed := 300.0
@export var start_attack_timer := 0.35

#Experience
var exp_required := 10.0
var current_exp := 0.0
var filler_exp := 0.0
var level := 0
@onready var expbar : ProgressBar = $CanvasLayer/UI/ExpBar

@onready var scoreLabel : Label = $CanvasLayer/UI/Score
var score : int = 0

#Attack Related
@export var vine_end : Node2D
@export var vine_mid : Resource
@export var weapon_holder : Node2D

@export var attack_collider : CollisionShape2D
var attack_shape : CircleShape2D = CircleShape2D.new()

var holder_offset := 60
var vine_count := 0
var vine : Array[Node2D] = [] 

var attack_active : bool
var rot : float
var attack_timer : float
var attack_distance : float

signal attack_start
signal leveled_up

signal attack_end(flipx : bool)
var flipped : bool

#Damage Related
var stunned : bool
var stun_timer := 0.3
@onready var invincible_timer : Timer = $InvincibleTimer
var invincible : bool
var invincible_window := 0.5
@onready var anim : AnimationPlayer = $AnimationPlayer

#Saved Data
var save_data : SaveData
var highscore : int

func _ready() -> void:
	save_data = SaveData.load_or_create()
	highscore = save_data.highscore
	
	update_score(0)
	update_attributes("vine_count", 1, '+')
	rot = holder_offset
	attack_collider.shape = attack_shape
	expbar.max_value = exp_required

func _process(delta: float) -> void:
	expbar.value = lerpf(expbar.value, current_exp, 0.1)

func _physics_process(delta: float) -> void:
	if stunned:
		invincible = true
		move_and_slide()
		await get_tree().create_timer(stun_timer).timeout
		anim.play("invincible")
		stunned = false
		invincible_timer.start(invincible_window)
		return

	var direction := Input.get_vector("left", "right", "up", "down").normalized()
	velocity = direction * speed

	if current_exp >= exp_required:
		level_up()

	weapon_point(delta)
	
	move_and_slide()

func level_up():
	filler_exp = current_exp - exp_required
	current_exp = filler_exp
	
	level += 1
	exp_required = exp_required * 1.7
	expbar.max_value = exp_required
	show_cards()

func show_cards():
	leveled_up.emit()

func weapon_point(delta : float) -> void:
	#attack start
	if Input.is_action_pressed("shoot") and !attack_active and attack_timer <= 0:
		rot = -rot
		attack_start.emit()
		attack_active = true
		attack_timer = start_attack_timer
	
	#weapon position
	var point_direction = get_angle_to(get_global_mouse_position()) + PI/2
	var target = point_direction + deg_to_rad(rot)
	weapon_holder.rotation = wrap(lerp_angle(weapon_holder.rotation, target, 0.6), -PI, PI)
	
	#attack end
	if attack_timer >= 0:
		attack_timer -= delta
	elif attack_active and rad_to_deg(weapon_holder.rotation - target) < 15:
		flipped = !flipped
		attack_end.emit(flipped)
		attack_active = false

func update_vine():
	#reseting vine count
	if vine_count < 0: vine_count = 0
	
	#clear array
	for item in vine:
		item.queue_free()
	vine.clear()
	
	#remake vine
	for i in range(0, vine_count):
		var v : Node2D = vine_mid.instantiate()
		weapon_holder.add_child(v)
		vine.append(v)
		v.position = Vector2(0, -(10 + 16 * (i)))
	
	#setting other materials
	attack_distance = (16 + 16 * vine_count)
	vine_end.position.y = -attack_distance + 8
	attack_shape.radius = attack_distance - 5

func update_attributes(attribute : String, modifier : float, function : String):
	if attribute == "damage":
		var dmgr : Damager = attack_collider.get_parent()
		dmgr.damage = calculate(dmgr.damage, modifier, function)
		if dmgr.damage <= 0 : dmgr.damage = 1
		
	if attribute == "vine_count":
		vine_count = calculate(vine_count, modifier, function)
		update_vine()
		
	if attribute == "swing":
		holder_offset = calculate(holder_offset, modifier, function)
		rot = holder_offset	* sign(rot)
		
	if attribute == "attack_speed":
		start_attack_timer = calculate(start_attack_timer, modifier, function)

func calculate(attribute : float, modifier : float, function : String) -> float:
	if function == '+':
		attribute = attribute + modifier
	elif function == '-':
		attribute = attribute - modifier
	elif function == '*':
		attribute = attribute * modifier
	elif function == '/':
		attribute =  attribute / modifier
	return attribute

func _on_timer_timeout() -> void:
	invincible = false
	anim.play("RESET")

func update_score(plus : int):
	score += plus
	scoreLabel.text = "Angels Culled : 0" + str(score)

func _on_collision_shape_2d_died() -> void:
	if score > highscore:
		highscore = score
		save_data.highscore = score
		save_data.save()
	$CanvasLayer/UI/DeathScreen/Score.text = " Angels Culled in this life : 0" + str(score)
	$CanvasLayer/UI/DeathScreen/HighScore.text = "Most Culled:\n0" + str(highscore)
	
