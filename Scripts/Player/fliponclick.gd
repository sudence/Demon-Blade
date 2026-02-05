extends Node2D

var player : Player
var sprite : Sprite2D

func _ready() -> void:
	sprite = $Sprite
	player = $"../.."
	player.connect("attack_end", _on_player_attack_end, 0)

func _on_player_attack_end(flipx: bool) -> void:
	sprite.flip_h = flipx
