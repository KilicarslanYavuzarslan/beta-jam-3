class_name NpcLook
extends Resource
## One appearance for a civilian: its walking pictures and its two lying
## pictures (the head points the way the character was looking). A civilian
## picks one look at random when it appears.

@export var frames: SpriteFrames
@export var dead_facing_left: Texture2D
@export var dead_facing_right: Texture2D
