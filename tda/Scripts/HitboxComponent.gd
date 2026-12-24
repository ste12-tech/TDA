class_name HitboxComponent
extends Area2D

@export var damage: float = 10.0
@export var knock_force: float = 200.0


var source_node: Node = null


func _ready() -> void:
	add_to_group("hitbox")
