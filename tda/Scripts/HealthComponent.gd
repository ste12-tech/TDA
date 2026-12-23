class_name HealthComponent
extends Node

@export var max_health: float = 100.0

var current_health: float = 0.0


func _ready() -> void:
	current_health = max_health

func damage(amount: float) -> void:
	current_health -= amount
	
func heal(amount: float) -> void:
	current_health += amount
