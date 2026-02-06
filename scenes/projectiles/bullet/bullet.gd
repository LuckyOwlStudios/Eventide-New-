class_name Projectile3D
extends Node3D

@export var speed: float = 50
@onready var hitbox: HitBox3D = $HitBox3D
@onready var timer: Timer = $Timer

func _ready() -> void:
	hitbox.area_entered.connect(hit_body)
	hitbox.body_entered.connect(hit_body)
	timer.timeout.connect(remove)

func remove():
	queue_free()

## Used to detect if we hit a surface, if so we remove 
func hit_body(_body: Node3D):
	queue_free()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position += -transform.basis.z * speed * delta
