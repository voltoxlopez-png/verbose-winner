extends RefCounted
class_name AIController

## Controla al luchador de la CPU: se acerca cuando hay distancia, y cuando
## está cerca elige al azar entre golpear, patear o bloquear. Si le queda
## poca vida, a veces retrocede; si tiene la barra de transformación llena,
## eventualmente se transforma.

var ai_fighter: Fighter
var target: Fighter
var decision_cooldown := 0.0


func _init(fighter: Fighter, opponent: Fighter) -> void:
	ai_fighter = fighter
	target = opponent


func update(delta: float) -> void:
	if ai_fighter.health <= 0.0 or target.health <= 0.0:
		ai_fighter.move_dir = 0.0
		return

	var distance: float = abs(target.global_position.x - ai_fighter.global_position.x)
	var dir_to_target: float = sign(target.global_position.x - ai_fighter.global_position.x)

	decision_cooldown = max(0.0, decision_cooldown - delta)

	if ai_fighter.health < ai_fighter.max_health * 0.3 and randf() < 0.4:
		ai_fighter.move_dir = -dir_to_target
		ai_fighter.is_blocking = randf() < 0.6
		return

	if distance > 1.6:
		ai_fighter.move_dir = dir_to_target
		ai_fighter.is_blocking = false
		return

	ai_fighter.move_dir = 0.0

	if decision_cooldown > 0.0:
		ai_fighter.is_blocking = false
		return

	decision_cooldown = randf_range(0.5, 1.1)
	var roll := randf()
	if roll < 0.08 and ai_fighter.gauge >= ai_fighter.max_gauge:
		ai_fighter.try_transform()
	elif roll < 0.45:
		ai_fighter.punch()
	elif roll < 0.75:
		ai_fighter.kick()
	else:
		ai_fighter.is_blocking = true
