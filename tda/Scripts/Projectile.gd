class_name Projectile
extends Area2D


@export var speed: float = 230.0
@export var damage: float = 10.0
@export var knockback_force: float = 140.0
@export var lifetime: float = 4.0

var source_node: Node = null

var _direction := Vector2.RIGHT
var _life := 0.0

func _ready() -> void:
	add_to_group("hitbox")
	body_entered.connect(_on_body_entered)
	
func setup(direction: Vector2, dmg: float, source: Node) -> void:
	#_direction = direction.normalized()
	#damage = dmg
	#source_node = source
	#rotation = _direction.angle()
	if not direction.is_finite():
		_direction = Vector2.RIGHT
	else:
		var length_squared := direction.length_squared()
		if not is_finite(length_squared) or length_squared < 0.000001:
			_direction = Vector2.RIGHT
		else:
			_direction = direction / sqrt(length_squared)
	damage = dmg
	source_node = source
	rotation = _direction.angle()
	
func _physics_process(delta: float) -> void:
	#global_position += _direction * speed * delta
	#_life += delta
	#if _life >= lifetime:
		#queue_free()
	if not is_finite(delta) or delta < 0.0:
		return
	if not is_finite(speed):
		queue_free()
		return
	global_position += _direction * speed * delta
	_life += delta
	if _life >= lifetime:
		queue_free()
	
	
func _on_body_entered(_body: Node) -> void:
	_pop()
	
func on_hurtbox_hit() -> void:
	_pop()
	
func _pop() -> void:
	Juice.impact(get_tree().current_scene, global_position, Color(0.72, 0.42, 1.0), 8, 0.9)
	queue_free()
