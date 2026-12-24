#checked is identical do not check again
extends CharacterBody2D

@onready var health: HealthComponent = $Health

func _ready() -> void:
	health.died.connect(_on_health_died)
# Inflicts damage
#func _unhandled_input(event: InputEvent) -> void:
	#if event.is_action_pressed("quick_attack"):
		#health.damage(10.0)
		#print(health.current_health)



func _on_health_died() -> void:
	queue_free()
