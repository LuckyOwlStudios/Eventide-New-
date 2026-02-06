class_name JumpHandler
extends AnimationPlayer

@onready var timer: Timer = $Timer
@onready var loop_audio_stream_player: AudioStreamPlayer = $LoopAudioStreamPlayer

enum JUMP_STATE {
	NONE,
	ENTERING,
	JUMPING,
	EXITING
}
var jump_state: JUMP_STATE = JUMP_STATE.NONE

func _ready() -> void:
	timer.timeout.connect(begin_exit)

func initiate_jump():
	jump_state = JUMP_STATE.ENTERING
	EventHandler.ship_jump_begins.emit()
	play("initiate_jump")

func finalize_initialization():
	jump_state = JUMP_STATE.JUMPING
	timer.start(30)
	loop_audio_stream_player.play()

func begin_exit():
	jump_state = JUMP_STATE.EXITING
	play("exit_jump")

func finalize_exit():
	jump_state = JUMP_STATE.NONE
	var world: World = WorldHandler.world
	world.jump_count += 1
	world.system_handler.change_system(world.jump_count)
	world.cosmic_meter.set_empty()
	EventHandler.ship_jump_ends.emit(world.jump_count)
