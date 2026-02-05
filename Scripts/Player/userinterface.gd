class_name UserInterface
extends Control

@export var anchors : Array[Control] = []
var previous_cards : Array[Control] = []
@onready var animator : AnimationPlayer = $"AnimationPlayer"

@export var cardarray : Array[Resource] = []
  

func _on_player_leveled_up() -> void:
	get_tree().paused = true
	make_cards()
	animator.play("Up")

func _on_card_selected() -> void:
	get_tree().paused = false
	animator.play("Down")
	await get_tree().create_timer(1.0).timeout
	destroy_cards()

func make_cards():
	var already_selected : Array[int] = []
	for i in range(0, 3):
		#Card number got
		var selection := randi_range(0, cardarray.size() - 1)
		for j in already_selected:
			if selection == j:
				selection = randi_range(0, cardarray.size() - 1)
			if selection == j:
				selection = randi_range(0, cardarray.size() - 1)
		already_selected.append(selection)

		#Spawn Card
		var card : CardAttributes = cardarray[selection].instantiate()
		anchors[i].add_child(card)
		card.global_position = anchors[i].global_position + Vector2(20, 35)
		previous_cards.append(card)
		var cb : CardButton = anchors[i].get_node("Button")
		cb.card = card
		cb.done = false
		cb.focus_mode = Control.FOCUS_NONE
		cb.focus_mode = Control.FOCUS_ALL

func destroy_cards():
	for i in range(0, 3):
		previous_cards[i].queue_free()
	previous_cards.clear()
