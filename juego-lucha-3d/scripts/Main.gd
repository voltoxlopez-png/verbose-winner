extends Node3D

## Orquesta la escena completa: construye el escenario, la cámara, a los
## dos luchadores (jugador y CPU) y la interfaz, y en cada fotograma lee
## los controles, actualiza la IA y revisa condiciones de victoria.

var player: Fighter
var cpu: Fighter
var hud: HUD
var ai: AIController
var _camera: Camera3D

var touch_left_held := false
var touch_right_held := false
var touch_block_held := false

var round_active := true
var round_time_left := 60.0

var _was_punch_pressed := false
var _was_kick_pressed := false
var _was_transform_pressed := false


func _ready() -> void:
	_build_environment()
	_build_arena()

	player = _spawn_fighter(Vector3(-3, 0, 0), Color(0.25, 0.55, 0.95), Color(0.95, 0.75, 0.1), "Jugador")
	cpu = _spawn_fighter(Vector3(3, 0, 0), Color(0.85, 0.25, 0.3), Color(0.55, 0.05, 0.75), "CPU")
	player.opponent = cpu
	cpu.opponent = player
	player.defeated.connect(_on_fighter_defeated)
	cpu.defeated.connect(_on_fighter_defeated)

	ai = AIController.new(cpu, player)

	hud = HUD.new()
	add_child(hud)
	hud.connect_controls(self)

	_camera = Camera3D.new()
	_camera.name = "FightCamera"
	add_child(_camera)
	_update_camera()


func _build_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.53, 0.68, 0.82)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.6, 0.6, 0.65)
	env.ambient_light_energy = 0.6

	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -30, 0)
	sun.light_energy = 1.1
	add_child(sun)


func _build_arena() -> void:
	var ground_body := StaticBody3D.new()
	ground_body.collision_layer = 1
	ground_body.collision_mask = 0
	var ground_shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(24, 1, 10)
	ground_shape.shape = box
	ground_shape.position = Vector3(0, -0.5, 0)
	ground_body.add_child(ground_shape)
	add_child(ground_body)

	var ground_mesh := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(24, 1, 10)
	ground_mesh.mesh = mesh
	ground_mesh.position = Vector3(0, -0.5, 0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.35, 0.3, 0.28)
	ground_mesh.material_override = mat
	add_child(ground_mesh)


func _spawn_fighter(spawn_pos: Vector3, base_color: Color, beast_color: Color, label: String) -> Fighter:
	var fighter := Fighter.new()
	fighter.base_color = base_color
	fighter.beast_color = beast_color
	fighter.fighter_name = label
	fighter.position = spawn_pos
	add_child(fighter)
	return fighter


func _physics_process(delta: float) -> void:
	if not round_active:
		return

	_read_player_input()
	ai.update(delta)

	round_time_left -= delta
	if round_time_left <= 0.0:
		_end_round_by_time()

	_update_camera()
	hud.refresh(player, cpu, round_time_left)


func _read_player_input() -> void:
	var kb_left := Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)
	var kb_right := Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)
	var kb_block := Input.is_key_pressed(KEY_L)
	var kb_punch := Input.is_key_pressed(KEY_J)
	var kb_kick := Input.is_key_pressed(KEY_K)
	var kb_transform := Input.is_key_pressed(KEY_SPACE)

	var left_held := kb_left or touch_left_held
	var right_held := kb_right or touch_right_held
	player.move_dir = (1.0 if right_held else 0.0) - (1.0 if left_held else 0.0)
	player.is_blocking = kb_block or touch_block_held

	if kb_punch and not _was_punch_pressed:
		player.punch()
	if kb_kick and not _was_kick_pressed:
		player.kick()
	if kb_transform and not _was_transform_pressed:
		player.try_transform()

	_was_punch_pressed = kb_punch
	_was_kick_pressed = kb_kick
	_was_transform_pressed = kb_transform


func on_touch_punch() -> void:
	player.punch()


func on_touch_kick() -> void:
	player.kick()


func on_touch_transform() -> void:
	player.try_transform()


func set_touch_left(held: bool) -> void:
	touch_left_held = held


func set_touch_right(held: bool) -> void:
	touch_right_held = held


func set_touch_block(held: bool) -> void:
	touch_block_held = held


func _update_camera() -> void:
	var mid := (player.global_position + cpu.global_position) * 0.5
	var distance := player.global_position.distance_to(cpu.global_position)
	var back := clamp(6.0 + distance * 0.5, 7.0, 12.0)
	var target_pos := mid + Vector3(0, 2.2, back)
	_camera.global_position = _camera.global_position.lerp(target_pos, 0.08)
	_camera.look_at(mid + Vector3(0, 1.2, 0), Vector3.UP)


func _on_fighter_defeated(fighter: Fighter) -> void:
	if not round_active:
		return
	round_active = false
	var winner: Fighter = cpu if fighter == player else player
	hud.show_result(winner.fighter_name + " gana la ronda")


func _end_round_by_time() -> void:
	round_active = false
	var winner_text := "¡Empate!"
	if player.health > cpu.health:
		winner_text = player.fighter_name + " gana por puntos"
	elif cpu.health > player.health:
		winner_text = cpu.fighter_name + " gana por puntos"
	hud.show_result(winner_text)


func restart_round() -> void:
	player.reset_for_new_round(Vector3(-3, 0, 0))
	cpu.reset_for_new_round(Vector3(3, 0, 0))
	round_time_left = 60.0
	round_active = true
	hud.hide_result()
