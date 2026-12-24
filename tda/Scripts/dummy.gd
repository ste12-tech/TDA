#checked is identical do not check again
extends CharacterBody2D

@onready var health: HealthComponent = $Health
const KNOCKBACK_DECAY := 1700
const KNOCKBACK_TAKEN := 1.0

var _knockback := Vector2.ZERO

func _ready() -> void:
	health.died.connect(_on_health_died)
	add_to_group("hitbox")
	print("DUMMY HITBOX READY")

func _physics_process(delta: float) -> void:
	velocity = _knockback
	_knockback = _knockback.move_toward(Vector2.ZERO, KNOCKBACK_DECAY * delta)
	move_and_slide()

func _on_health_died() -> void:
	queue_free()
	
func apply_knockback(dir: Vector2, force: float) -> void:
	print("KNOCKBACK RECIEVED")
	_knockback = dir.normalized() * force * KNOCKBACK_TAKEN
