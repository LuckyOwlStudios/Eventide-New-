class_name System
extends Resource

enum TEMPERATURE {
	FREEZING,
	COLD,
	NORMAL,
	HOT,
	SCORCHING
}

## The name of the star system
@export var name: String
## Description
@export_multiline var description: String
## The minimum jump count needed for this star system to enter the jump pool.
@export var minimum_jump_count: int = 0
## The temperature of the star system. This will affect players, vehicles, and many other parts of the game.
@export var temperature: TEMPERATURE = TEMPERATURE.NORMAL
## The [Star](s) in this system
@export var stars: Array[Star]
## Background Image
@export var background_image: Texture2D
