class_name GruntEnemy
extends EnemyBase

@export var attack_range: float = 45.0

func _on_ready() -> void:
	max_health = 50.0
	speed = 90.0
	attack_damage = 12.0
	attack_knockback = 200.0
	health.max_health = max_health
	health.current_health = max_health
	state = State.CHASE

func _ai_process(_delta: float) -> void:
	match state:
		State.IDLE, State.CHASE:
			velocity = dir_to_player() * speed
