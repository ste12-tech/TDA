class_name WeaponController
extends Node2D

enum State { IDLE, WINDUP, ACTIVE, RECOVERY }

@onready var weapon_sprite: Sprite2D = $WeaponSprite
@onready var attack_hitbox: HitboxComponent = $AttackHitbox
@onready var hitbox_shape: CollisionShape2D = $AttackHitbox/CollisionShape2D

var state: int = State.IDLE
var _state_timer := 0.0
var _cooldown := 0.0 
var _current_is_heavy := false
var _player: Node = null

func _ready() -> void:
	_player = get_parent()
	_disable_hitbox()
	attack_hitbox.source_node = _player
	
func _enable_hitbox() -> void:
	attack_hitbox.monitoring = true
	attack_hitbox.set_deferred("monitorable", true)
	hitbox_shape.set_deferred("monitorable", true)
	
func _disable_hitbox() -> void:
	hitbox_shape.set_deferred("disabled", true)
	attack_hitbox.set_deferred("monitorable", false)
	
func _process(delta: float) -> void:
	if _cooldown > 0.0:
			_cooldown -= delta
	match state:
		State.WINDUP:
			_state_timer -= delta
			if _state_timer <= 0.0:
				_begin_active()
		State.ACTIVE:
			_state_timer -= delta
			if _state_timer <= 0.0:
				_begin_recovery()
		State.RECOVERY:
			_state_timer -= delta
			if _state_timer <= 0.0:
				state = State.IDLE
	

func try_quick_attack() -> void:
	if state != State.IDLE or _cooldown > 0.0:
		return
	_current_is_heavy = false
	_cooldown = 0.35
	_begin_active()
	
func try_heavy_attack() -> void:
	if state != State.IDLE or _cooldown > 0.0:
		return
	_current_is_heavy = true
	_cooldown = 0.90
	state = State.WINDUP
	_state_timer = 0.25
	
	
func _begin_active() -> void:
	state = State.ACTIVE
	_state_timer = 0.16 if _current_is_heavy else 0.10
	var size := Vector2(64, 48) if _current_is_heavy else Vector2(46, 32)
	var offset := 40.0 if _current_is_heavy else 30.0
	(hitbox_shape.shape as RectangleShape2D).size = size
	attack_hitbox.damage = 45.0 if _current_is_heavy else 20.0
	attack_hitbox.knockback_force = 290.0 if _current_is_heavy else 170.0
	attack_hitbox.reset_hits()
	_enable_hitbox()

	
	
func _begin_recovery() -> void:
	_disable_hitbox()
	state = State.RECOVERY 
	_state_timer = 0.2
	
func get_move_factor() -> float:
	match state: 
		State.WINDUP:
			return 0.35
		State.ACTIVE:
			return 0.6 if _current_is_heavy else 0.85
		State.RECOVERY:
			return 0.8
		_:
			return 1.0
func is_busy() -> bool:
	return state != State.IDLE
