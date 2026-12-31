class_name RoomController
extends Node2D

const GRUNT_SCENE := preload("res://Scenes/GruntEnemy.tscn")
const CHARGER_SCENE := preload("res://Scenes/ChargerEnemy.tscn")
const CASTER_SCENE := preload("res://Scenes/CasterEnemy.tscn")
const BRUTE_SCENE := preload("res://Scenes/BruteEnemy.tscn")
const SKITTER_SCENE := preload("res://Scenes/Scitterling.tscn")
const BOSS_SCENE := preload("res://Scenes/BossEnemy.tscn")

@onready var player: PlayerController = $Player
@onready var enemies: Node2D = $Enemies
@onready var floor_layer: Dungon = $Floor

var _living_enemies: Dictionary = {}
var _alive: int = 0
var _current_room: int = -2
var _active_room: int = -1
var _floor_depth: int = 1
var _busy: bool = false
func _ready() -> void:
	randomize()
	await get_tree().process_frame
	_enter_floor(1)
	print(_alive)
func _physics_process(delta: float) -> void:
	if _busy or _active_room != -1 or player == null:
		return
	var here := floor_layer.room_at(player.global_position)
	if here < 0:
		return
	var r: Rect2i = floor_layer.rooms[here]["rect"]
	var interior := Rect2(Vector2(r.position) * Dungon.TILE, Vector2(r.size) * Dungon.TILE).grow(-16.0)
	
	var player_local := floor_layer.to_local(player.global_position)
	
	if not interior.has_point(player_local):
		return
	if here != _current_room:
		_current_room = here
		_on_enter_room(here)


func _on_enemy_defeted(enemy: Node) -> void:
	#_alive -= 1
	#print("-1 enemy")
	#print(_alive)
	#if _alive <= 0:
		#_clear_active_room()
	####temp
	if not is_instance_valid(enemy):
		return
	var id := enemy.get_instance_id()
	if not _living_enemies.has(id):
		return
	_living_enemies.erase(id)
	_alive = _living_enemies.size()
	print("ENEMY DEFETED:", enemy.name)
	print("REMAINING ENEMIES:", _alive)
	
	print("REMAINING ENEMY DETAILS:")
	for enemy_id in _living_enemies:
		var remaining_enemy = _living_enemies[enemy_id]
		if is_instance_valid(remaining_enemy):
			print(
				remaining_enemy.name,
				" | ",
				remaining_enemy.get_script().resource_path
			)
	if _alive <= 0:
		_clear_active_room()
	
func _wave_list(depth: int) -> Array:
	var list: Array = []
	for i in clampi(2 + depth, 3, 7):
		list.append(GRUNT_SCENE)
	for i in 1 + int(depth / 3.0):
		list.append(CASTER_SCENE)
	for i in 1 + int(depth / 2.0):
		list.append(CHARGER_SCENE)
	if depth >= 1:
		for i in 2:
			list.append(SKITTER_SCENE)
	if depth >= 2:
		for i in int(depth / 2.0):
			list.append(BRUTE_SCENE)
	return list
	

func _set_status(text: String, auto_hide: float) -> void:
	if GameManager.hud and GameManager.hud.has_method("show_status"):
		GameManager.hud.show_status(text, auto_hide)

func _enter_floor(depth: int) -> void:
	_living_enemies.clear() ## temp
	_floor_depth = depth
	GameManager.run_stats["floor"] = depth
	_alive = 0
	floor_layer.generate(depth)
	player.global_position = floor_layer.entrance_center()
	_current_room = -2
	_active_room = -1
	_set_status("Floor %d - clear the boss room" % depth, 2.0)
	var mm := get_tree().get_first_node_in_group("Minimap")
	if mm and mm.has_method("set_dungon"):
		mm.set_dungon(floor_layer)
	

func _on_enter_room(i: int) -> void:
	if i < 0:
		return
	var room: Dictionary = floor_layer.rooms[i]
	if room["cleared"] or room["type"] == Dungon.RoomType.ENTRANCE:
		return
	match room["type"]:
		Dungon.RoomType.COMBAT:
			_start_combat(i)
		Dungon.RoomType.BOSS:
			_start_boss(i)
			
func _start_combat(i: int) -> void:
	_active_room = i
	floor_layer.lock_room(i)
	_living_enemies.clear() #edit
	_alive = 0
	for scene in _wave_list(_floor_depth):
		_spawn(scene, i)
	_set_status("Fight!", 1.0)
	
## original
#func _spawn(scene: PackedScene, room_index: int) -> void:
	#if scene == null:
		#push_error("Enemy scene is missing!")
		#return
#
	#var e := scene.instantiate()
#
	#if e == null:
		#push_error("Failed to instantiate enemy!")
		#return
	#enemies.add_child(e)
	#var spawn_position := floor_layer.random_point_in_room(
		#room_index,
		#player.global_position,
		#120.0
	#)
	#e.global_position = spawn_position
	#if e.has_signal("defeted"):
		#e.defeted.connect(_on_enemy_defeted)
	#if e.has_method("spawn_in"):
		#e.spawn_in()
	#_alive += 1
	## original
func _spawn(scene: PackedScene, room_index: int) -> void:
	#print("BEFORE SPAWN: ", _alive)
	#var e := scene.instantiate()
	#if e == null:
		#return
	#enemies.add_child(e)
	#e.defeted.connect(_on_enemy_defeted)
	#var spawn_position := floor_layer.random_point_in_room(
		#room_index,
		#player.global_position,
		#120.0
	#)
	#e.global_position = spawn_position
	#_alive += 1
	#print("AFTER SPAWN: ", e.name, " | Count: ", _alive)
	#if e.has_method("spawn_in"):
		#e.spawn_in()
	if scene == null:
		push_error("Enemy scene is missing")
		return
	var e:= scene.instantiate()
	if e == null:
		push_error("Failed to instantiate enemy!")
		return
	enemies.add_child(e)

	var spawn_position := floor_layer.random_point_in_room(
		room_index,
		player.global_position,
		120.0
	)
	e.global_position = spawn_position
	
	_living_enemies[e.get_instance_id()] = e
	_alive = _living_enemies.size()
	e.defeted.connect(_on_enemy_defeted)
	
	print("SIGNAL CONNECTED: ", e.defeted.is_connected(_on_enemy_defeted))
	print("SPAWNED:", e.name, "| ALIVE: ", _alive)
	if e.has_method("spawn_in"):
		e.spawn_in()
	
func _start_boss(i: int) -> void:
	_active_room = i
	floor_layer.lock_room(i)
	
	_living_enemies.clear() ## edit
	_alive = 0
	var boss := BOSS_SCENE.instantiate()
	enemies.add_child(boss)
	
	boss.global_position = floor_layer.room_center_world(i)
	
	if boss.has_method("set_level"):
		boss.set_level(_floor_depth)
		
	_living_enemies[boss.get_instance_id()] = boss
	_alive = _living_enemies.size()
	
	boss.defeted.connect(_on_enemy_defeted)
	
	if boss.has_method("spawn_in"):
		boss.spawn_in()
		
	print("BOSS SPAWNED | ALIVE: ", _alive)
	_set_status("The Forge Warden", 2.0)
	
func _clear_active_room() -> void:
	var i := _active_room
	if i < 0:
		return
	_active_room = -1
	floor_layer.rooms[i]["cleared"] = true
	floor_layer.unlock_room(i)
	GameManager.slow_mo(0.35, 0.35)
	GameManager.run_stats["rooms_cleared"] += 1
	_set_status("ROOM CLEARED", 1.5)
	if floor_layer.rooms[i]["type"] == Dungon.RoomType.BOSS:
		_busy = true
		await get_tree().create_timer(1.5).timeout
		_enter_floor(_floor_depth + 1)
		_busy = false
	print("UnlockRooomsent")
