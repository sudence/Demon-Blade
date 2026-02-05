class_name CardButton
extends Button

@onready var the_card_zone : UserInterface = $"../../.."
@onready var player : Player = $"../../../../../.."
var done : bool = false

var card : CardAttributes

func _ready() -> void:
	button_down.connect(on_button_down)

func on_button_down() -> void:
	if done: return

	player.update_attributes(card.attribute, card.modifier, card.function)
	the_card_zone._on_card_selected()

	done = true
