## Used to hit [HurtBox3D]
## Hitboxes should be set
class_name HitBox3D
extends Area3D

@export var _damage: int

func _ready() -> void:
	
	set_collision_layer_value(1, false)
	set_collision_layer_value(4, true)
	
	set_collision_mask_value(1, true)
	set_collision_mask_value(2, true)
	set_collision_mask_value(6, true)
	
	area_entered.connect(_area_entered)
	body_entered.connect(hit_body)

func _setup_collisions():
	CollisionHandler.set_collision_layers_to_be_in(self, 
		CollisionHandler.PROJECTILES)
	CollisionHandler.set_collision_layers_to_scan_for(self, 
		CollisionHandler.WORLD, 
		CollisionHandler.CHARACTERS,
		CollisionHandler.HURTBOX)

func _area_entered(area: Area3D):
	if area is HurtBox3D:
		var hurtbox: HurtBox3D = area
		hurtbox.hurt(_damage)

## Used to detect if we hit a surface, if so we remove 
func hit_body(_body: Node3D):
	queue_free()

func get_damage():
	return _damage
