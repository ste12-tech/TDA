class_name EnemyBase
extends CharacterBody2D


enum State { IDLE, CHASE, TELEGRAPH, ATTACK, RECOVERY, DEAD }

@export var max_health: float = 50.0
@export var speed: float = 95.0
@export var attack_damage: float = 12.0
@export var attack_knockback: float = 180.0


@onready var sprite: Sprite2D = $Sprite2D
@onready var health: HealthComponent = $Health
@onready var hurtbox: HurtboxComponent = $Hurtbox
@onready var attack_area: HitboxComponent = $HitboxComponent
@onready var attack_shape: CollisionShape2D = $HitboxComponent/CollisionShape2D
@onready var telegraph: Sprite2D = $Telegraph
signal defeted(enemy)

var state: int = State.IDLE
var state_timer: float = 0.0
var _knockabck := Vector2.ZERO
var _player: Node2D = null
var _tele_elapsed := 0.0
var _hitstun := 0.0
var _spawning := false
var _base_sprite_scale := Vector2.ONE

func _ready() -> void:
	health.max_health = max_health
	health.current_health = max_health
	health.died.connect(die)
	attack_area.source_node = self
	attack_area.damage = attack_damage
	attack_area.knockback_force = attack_knockback
	_on_ready()
	_disable_attack_area()
	hide_telegraph()
	
func _on_ready() -> void:
	pass


func _ai_process(_delta: float) -> void:
	pass

func _physics_process(delta: float) -> void:
	#if state == State.DEAD:
		#return
	#if _player == null or not is_instance_valid(_player):
		#_player = get_tree().get_first_node_in_group("player")
	#_ai_process(delta)
	#_tick_telegraph(delta)
	#if _hitstun > 0.0: 
		#_hitstun -= delta
		#velocity = Vector2.ZERO
	#if _player and is_instance_valid(_player):
		#sprite.flip_h = _player.global_position.x < global_position.x
		#
	#velocity += _knockabck
	#_knockabck = _knockabck.move_toward(Vector2.ZERO, 1200 * delta)
	#move_and_slide()
	if state == State.DEAD or not is_inside_tree():
		return
	if _spawning:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player")
	#_ai_process(delta)
	_tick_telegraph(delta)
	
	#if _hitstun > 0.0:
		#_hitstun -= delta
		#velocity = Vector2.ZERO
		#
	if _hitstun > 0.0:
		_hitstun = maxf(_hitstun - delta, 0.0)
		velocity = Vector2.ZERO
	else:
		_ai_process(delta)
		if not velocity.is_finite():
			push_warning(name + " AI generated invalid velocity: " + str(velocity))
			velocity = Vector2.ZERO
		#duplicate
	#if not _knockabck.is_finite():
		#push_warning(name + " has invalid knockback: " + str(_knockabck))
		#_knockabck = Vector2.ZERO
		#end of duplicate
	#end more
	#velocity += _knockabck
	#_knockabck = _knockabck.move_toward(Vector2.ZERO, 1200.0 * delta)
	if not _knockabck.is_finite():
		push_warning(name + " has invalid knockback: " + str(_knockabck))
		_knockabck = Vector2.ZERO
	#velocity += _knockabck # temp fix
	
	if not _knockabck.is_finite():
		push_warning(name + "INVALID KNOCKBACK: " + str(_knockabck))
		_knockabck = Vector2.ZERO
	velocity += _knockabck
	if not velocity.is_finite():
		push_warning(name + "INVALID VELOCITY AFTER KNOCKBACK: " + str(velocity))
		velocity = Vector2.ZERO
		
	_knockabck = _knockabck.move_toward(Vector2.ZERO, 1200.0 * delta)
	
	if _player and is_instance_valid(_player):
		var direction := _player.global_position - global_position
		if direction.is_finite():
			sprite.flip_h = direction.x < 0.0
	#if not velocity.is_finite():
		#push_warning(name + " has invalid velocity: " + str(velocity))
		#velocity = Vector2.ZERO
	#if not _knockabck.is_finite():
		#push_warning(name + "has invalid knockback: " + str(_knockabck))
		#_knockabck = Vector2.ZERO
		#
	#if not global_position.is_finite():
		#push_warning(name + "has invalid position!")
		#global_position = player_pos()
		#velocity = Vector2.ZERO
	#move_and_slide()
	if not velocity.is_finite():
		velocity = Vector2.ZERO
	if not _knockabck.is_finite():
		_knockabck = Vector2.ZERO
	var velocity_length_squared := velocity.length_squared()
	if not is_finite(velocity_length_squared):
		velocity = Vector2.ZERO
	#if not global_position.is_finite():
		#velocity = Vector2.ZERO
		#global_position = player_pos()
		
		#replace after
		
	#if not global_position.is_finite():
		#push_error(name + " HAS INVALID POSITION")
		#if has_player() and _player.global_position.is_finite():
			#global_position = _player.global_position
		#else:
			#global_position = Vector2.ZERO
		#velocity = Vector2.ZERO
	#move_and_slide()
	
	#replace after
	
	if not global_position.is_finite():
		push_error(name + " HAS INVALID POSITION")
		push_error("Veclocity: " + str(velocity))
		push_error("knockback: " + str(_knockabck))
		
		velocity = Vector2.ZERO
		_knockabck = Vector2.ZERO
		
		if has_player() and _player.global_position.is_finite():
			global_position = _player.global_position + Vector2(50, 50)
		else:
			global_position = Vector2.ZERO
		return
	
	#move_and_slide()
	move_and_slide()
	if get_slide_collision_count() > 0:
		for i in range(get_slide_collision_count()):
			var collision := get_slide_collision(i)
			print(name, " collided with: ", collision.get_collider().name)
			
	
func apply_knockback(direction: Vector2, force: float) -> void:
	#if not (is_finite(direction.x) and is_finite(direction.y)):
		#return
	#_knockabck = direction * force
	#_hitstun = maxf(_hitstun, clampf(force / 1800.0, 0.8, 0.22))
	if not direction.is_finite() or not is_finite(force):
		return
	var length_squared := direction.length_squared()
	if not is_finite(length_squared) or length_squared < 0.0001:
		return
	#var safe_force := clampf(force, 0.0, 350.0)
	var safe_force := clampf(absf(force), 0.0, 350.0)
	var dir := direction / sqrt(length_squared)
	#_knockabck = dir * safe_force #safer fix dont replace
	#_hitstun = maxf(_hitstun, clampf(safe_force / 1800.0, 0.0, 0.22)) #safer fix dont replace
	var new_knockback := dir * safe_force
	if not new_knockback.is_finite():
		push_warning(name + "GENERATED INVALID KNOCKBACK")
		return
	_knockabck = new_knockback
	_hitstun = maxf(_hitstun, 0.15)
	
func show_charge_warning(travel: float, radius: float, direction: Vector2) -> void:
	show_telegraph_rect(travel + radius * 2.0, radius * 2.0, direction)
	telegraph.position = direction * travel * 0.5
	
	
func die() -> void:
	if state == State.DEAD:
		return
	state = State.DEAD
	velocity = Vector2.ZERO
	AudioManager.play("enemy_death")
	defeted.emit(self)
	queue_free()
	print("ENEMY DIED: ", name, " | ID: ", get_instance_id())

func player_pos() -> Vector2:
	return _player.global_position if (_player and is_instance_valid(_player)) else global_position

func has_player() -> bool:
	return _player != null and is_instance_valid(_player)

#func dir_to_player() -> Vector2:
	##var d := player_pos() - global_position
	##return d.normalized() if d.length() > 0.001 else Vector2.RIGHT
	#
	#var d := player_pos() - global_position
	#if not is_finite(d.x) or not is_finite(d.y):
		#return Vector2.RIGHT
	#if d.length_squared() < 0.000001:
		#return Vector2.RIGHT
	#return d.normalized()
	
func dir_to_player() -> Vector2:
	#if not has_player():
		#return Vector2.RIGHT
	#var d: Vector2 = _player.global_position - global_position
	#if not d.is_finite():
		#return Vector2.RIGHT
	#if d.length_squared() < 0.000001:
		#return Vector2.RIGHT
	#return d.normalized()
	if not has_player():
		return Vector2.RIGHT
	var direction: Vector2 = _player.global_position - global_position
	if not direction.is_finite():
		return Vector2.RIGHT
	var length_squared := direction.length_squared()
	if not is_finite(length_squared) or length_squared < 0.000001:
		return Vector2.RIGHT
	return direction / sqrt(length_squared)
#func distance_to_player() -> float:
	#return global_position.distance_to(player_pos())
func distance_to_player() -> float:
	if not has_player():
		return INF
	var d := global_position.distance_to(_player.global_position)
	if not is_finite(d):
		return INF
	return d

func enable_attack_area(offset: Vector2, radius: float) -> void:
	(attack_shape.shape as CircleShape2D).radius = radius
	attack_area.position = offset
	attack_area.damage = attack_damage
	attack_area.knockback_force = attack_knockback
	attack_area.reset_hits()
	attack_area.set_deferred("monitorable", true)
	attack_shape.set_deferred("disabled", false)
	
func _disable_attack_area() -> void:
	attack_area.set_deferred("monitorable", false)
	attack_shape.set_deferred("disabled", true)
	
func show_telegraph_circle(radius: float, color := Color(1, 0.15, 0.15, 0.5)) -> void:
	if not telegraph.visible:
		_tele_elapsed = 0.0
	telegraph.rotation = 0.0
	telegraph.scale = Vector2.ONE * (radius * 2.0 / 64.0)
	telegraph.modulate = color
	telegraph.visible = true

func show_telegraph_rect(length: float, width: float, direction: Vector2,
		color := Color(1, 0.2, 0.2, 0.55)) -> void:
	telegraph.rotation = direction.angle()
	telegraph.scale = Vector2(length / 64.0, width / 64.0)
	telegraph.position = Vector2(length * 0.5, 0).rotated(direction.angle())
	telegraph.modulate = color
	telegraph.visible = true
	
func _tick_telegraph(delta: float) -> void:
	if not telegraph.visible:
		return
	_tele_elapsed += delta
	var total := maxf(_tele_elapsed + maxf(state_timer, 0.0), 0.001)
	var fill := clampf(_tele_elapsed / total, 0.0, 1.0)
	telegraph.modulate.a = lerpf(0.25, 0.75, fill)
	
func hide_telegraph() -> void:
	telegraph.visible = false
	telegraph.position = Vector2.ZERO
	telegraph.rotation = 0.0
	telegraph.scale = Vector2.ONE
	_tele_elapsed = 0.0

func spawn_in() -> void:
	_spawning = true
	var world := get_tree().current_scene
	Juice.ring(world, global_position, Color(0.9, 0.3, 0.3, 0.8), 30.0, 0.32)
	Juice.impact(world, global_position, Color(0.5, 0.2, 0.2), 8, 0.8)
	var keep := sprite.modulate
	sprite.scale = _base_sprite_scale * 0.1
	sprite.modulate = Color(keep.r, keep.g, keep.b, 0.0)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(sprite, "scale", _base_sprite_scale, 0.3)\
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(sprite, "modulate:a", keep.a, 0.25)
	tw.chain().tween_callback(func() -> void: _spawning = false)
		
