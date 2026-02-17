extends Node3D

@onready var hurtbox: HurtBox3D = $"Pivot Point/HurtBox3D"
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var timer: Timer = $Timer

var down: bool

func _ready() -> void:
	hurtbox.was_hurt.connect(hit)
	timer.timeout.connect(reset)
	
func hit(_damage: float):
	if not down:
		down = true
		animation_player.play("hit")
		timer.start(5)

func reset():
	down = false
	animation_player.play("RESET")
