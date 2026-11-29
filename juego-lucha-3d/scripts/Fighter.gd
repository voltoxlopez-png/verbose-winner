extends CharacterBody3D
class_name Fighter

## Luchador jugable o controlado por IA. El cuerpo se construye con formas
## simples (cajas y esferas) en vez de un modelo 3D importado, para no
## depender de archivos de arte externos. Toda la lógica de combate vive
## acá: moverse, golpear, patear, bloquear y transformarse en bestia.

const GRAVITY := 20.0
const HURTBOX_LAYER_BIT := 2 # capa física usada para detectar golpes

signal defeated(fighter: Fighter)

@export var base_color: Color = Color(0.3, 0.6, 1.0)
@export var beast_color: Color = Color(0.8, 0.2, 0.1)
@export var fighter_name: String = "Luchador"

var max_health := 100.0
var health := 100.0
var max_gauge := 100.0
var gauge := 0.0

var move_dir := 0.0        # -1, 0 o 1, lo fija el jugador o la IA
var is_blocking := false   # lo fija el jugador o la IA

var is_attacking := false
var attack_cooldown := 0.0
var is_transformed := false
var transform_time_left := 0.0

var opponent: Fighter = null

var _base_speed := 4.0
var _body_parts: Array[MeshInstance3D] = []
var _shared_material: StandardMaterial3D
var _hitbox: Area3D
var _hurtbox: Area3D
var _pending_damage := 0.0
var _pending_knockback := Vector3.ZERO


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	_build_body()
	_build_hurtbox()
	_build_hitbox()


func _build_body() -> void:
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.4
	capsule.height = 1.8
	collision.shape = capsule
	collision.position = Vector3(0, 0.9, 0)
	add_child(collision)

	_shared_material = StandardMaterial3D.new()
	_shared_material.albedo_color = base_color

	var torso := MeshInstance3D.new()
	var torso_mesh := BoxMesh.new()
	torso_mesh.size = Vector3(0.6, 0.9, 0.35)
	torso.mesh = torso_mesh
	torso.position = Vector3(0, 0.95, 0)
	torso.material_override = _shared_material
	add_child(torso)
	_body_parts.append(torso)

	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.25
	head_mesh.height = 0.5
	head.mesh = head_mesh
	head.position = Vector3(0, 1.65, 0)
	head.material_override = _shared_material
	add_child(head)
	_body_parts.append(head)

	for side in [-1, 1]:
		var arm := MeshInstance3D.new()
		var arm_mesh := BoxMesh.new()
		arm_mesh.size = Vector3(0.18, 0.7, 0.18)
		arm.mesh = arm_mesh
		arm.position = Vector3(0.42 * side, 0.95, 0)
		arm.material_override = _shared_material
		add_child(arm)
		_body_parts.append(arm)

		var leg := MeshInstance3D.new()
		var leg_mesh := BoxMesh.new()
		leg_mesh.size = Vector3(0.22, 0.8, 0.22)
		leg.mesh = leg_mesh
		leg.position = Vector3(0.18 * side, 0.1, 0)
		leg.material_override = _shared_material
		add_child(leg)
		_body_parts.append(leg)


func _build_hurtbox() -> void:
	_hurtbox = Area3D.new()
	_hurtbox.set_meta("fighter_owner", self)
	_hurtbox.collision_layer = 1 << HURTBOX_LAYER_BIT
	_hurtbox.collision_mask = 0
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.45
	capsule.height = 1.9
	shape.shape = capsule
	shape.position = Vector3(0, 0.9, 0)
	_hurtbox.add_child(shape)
	add_child(_hurtbox)


func _build_hitbox() -> void:
	_hitbox = Area3D.new()
	_hitbox.collision_layer = 0
	_hitbox.collision_mask = 1 << HURTBOX_LAYER_BIT
	_hitbox.monitoring = false
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.5, 0.5, 0.5)
	shape.shape = box
	_hitbox.add_child(shape)
	_hitbox.position = Vector3(0, 0.95, 0)
	add_child(_hitbox)
	_hitbox.area_entered.connect(_on_hitbox_area_entered)


func _on_hitbox_area_entered(area: Area3D) -> void:
	var owner_fighter = area.get_meta("fighter_owner", null)
	if owner_fighter == null or owner_fighter == self:
		return
	owner_fighter.receive_hit(_pending_damage, _pending_knockback)


func facing_sign() -> float:
	if opponent == null:
		return 1.0
	return 1.0 if opponent.global_position.x >= global_position.x else -1.0


func current_speed() -> float:
	return _base_speed * (1.4 if is_transformed else 1.0)


func punch() -> void:
	_start_attack(10.0, 0.18, 0.95)


func kick() -> void:
	_start_attack(16.0, 0.28, 0.55)


func _start_attack(damage: float, active_time: float, height: float) -> void:
	if is_attacking or attack_cooldown > 0.0:
		return
	is_attacking = true
	attack_cooldown = 0.45

	var multiplier := 1.6 if is_transformed else 1.0
	_pending_damage = damage * multiplier
	var dir := facing_sign()
	_pending_knockback = Vector3(dir * 3.0, 0, 0)

	_hitbox.position = Vector3(dir * 0.7, height, 0)
	_hitbox.monitoring = true

	var start_pos := position
	var lunge_pos := position + Vector3(dir * 0.3, 0, 0)
	var tween := create_tween()
	tween.tween_property(self, "position", lunge_pos, active_time * 0.4)
	tween.tween_property(self, "position", start_pos, active_time * 0.6)

	await get_tree().create_timer(active_time).timeout
	_hitbox.monitoring = false
	is_attacking = false


func receive_hit(damage: float, knockback: Vector3) -> void:
	var final_damage := damage
	if is_blocking:
		final_damage *= 0.3
	health = max(0.0, health - final_damage)
	gauge = min(max_gauge, gauge + final_damage * 0.8)
	velocity.x += knockback.x * 0.5
	_flash_hit()
	if health <= 0.0:
		defeated.emit(self)


func _flash_hit() -> void:
	var original := _shared_material.albedo_color if not is_transformed else beast_color
	var tween := create_tween()
	tween.tween_property(_shared_material, "albedo_color", Color.WHITE, 0.05)
	tween.tween_property(_shared_material, "albedo_color", original, 0.15)


func try_transform() -> void:
	if is_transformed or gauge < max_gauge:
		return
	is_transformed = true
	gauge = 0.0
	transform_time_left = 8.0
	var tween := create_tween()
	tween.tween_property(_shared_material, "albedo_color", beast_color, 0.3)
	tween.tween_property(self, "scale", Vector3.ONE * 1.35, 0.3)


func _revert_transform() -> void:
	is_transformed = false
	var tween := create_tween()
	tween.tween_property(_shared_material, "albedo_color", base_color, 0.3)
	tween.tween_property(self, "scale", Vector3.ONE, 0.3)


## Vuelve al luchador a su estado inicial para empezar una nueva ronda.
func reset_for_new_round(spawn_pos: Vector3) -> void:
	health = max_health
	gauge = 0.0
	is_transformed = false
	is_attacking = false
	is_blocking = false
	attack_cooldown = 0.0
	transform_time_left = 0.0
	move_dir = 0.0
	velocity = Vector3.ZERO
	scale = Vector3.ONE
	position = spawn_pos
	_shared_material.albedo_color = base_color


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = 0.0

	if not is_attacking:
		velocity.x = move_dir * current_speed()
	velocity.z = 0.0

	move_and_slide()
	position.x = clamp(position.x, -7.0, 7.0)

	if attack_cooldown > 0.0:
		attack_cooldown = max(0.0, attack_cooldown - delta)

	if is_transformed:
		transform_time_left -= delta
		if transform_time_left <= 0.0:
			_revert_transform()
