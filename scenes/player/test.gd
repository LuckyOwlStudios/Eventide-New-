extends RichTextLabel

@onready var player: Player = $".."

func _process(delta: float) -> void:
	text = str(player.movement_dir)
