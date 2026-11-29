extends CanvasLayer
class_name HUD

## Construye toda la interfaz por código: barras de vida y de
## transformación, cronómetro, controles táctiles (mover, golpear, patear,
## bloquear, transformar) y la pantalla de resultado con botón de revancha.

var player_bar: ProgressBar
var cpu_bar: ProgressBar
var player_gauge_bar: ProgressBar
var cpu_gauge_bar: ProgressBar
var timer_label: Label

var left_button: Button
var right_button: Button
var punch_button: Button
var kick_button: Button
var block_button: Button
var transform_button: Button

var result_panel: Control
var result_label: Label
var restart_button: Button

var main_ref = null


func _ready() -> void:
	layer = 10
	_build_top_bars()
	_build_bottom_controls()
	_build_result_panel()


func connect_controls(main) -> void:
	main_ref = main
	left_button.button_down.connect(func(): main_ref.set_touch_left(true))
	left_button.button_up.connect(func(): main_ref.set_touch_left(false))
	right_button.button_down.connect(func(): main_ref.set_touch_right(true))
	right_button.button_up.connect(func(): main_ref.set_touch_right(false))
	block_button.button_down.connect(func(): main_ref.set_touch_block(true))
	block_button.button_up.connect(func(): main_ref.set_touch_block(false))
	punch_button.button_down.connect(func(): main_ref.on_touch_punch())
	kick_button.button_down.connect(func(): main_ref.on_touch_kick())
	transform_button.button_down.connect(func(): main_ref.on_touch_transform())
	restart_button.button_down.connect(func(): main_ref.restart_round())


func _build_top_bars() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_TOP_WIDE)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 20)
	add_child(margin)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 24)
	margin.add_child(row)

	var left_col := VBoxContainer.new()
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(left_col)

	player_bar = _make_bar(Color(0.25, 0.75, 0.3), 22)
	left_col.add_child(player_bar)
	player_gauge_bar = _make_bar(Color(0.95, 0.75, 0.1), 10)
	player_gauge_bar.value = 0
	left_col.add_child(player_gauge_bar)

	timer_label = Label.new()
	timer_label.text = "60"
	timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	timer_label.add_theme_font_size_override("font_size", 28)
	timer_label.custom_minimum_size = Vector2(80, 0)
	row.add_child(timer_label)

	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(right_col)

	cpu_bar = _make_bar(Color(0.85, 0.25, 0.3), 22)
	right_col.add_child(cpu_bar)
	cpu_gauge_bar = _make_bar(Color(0.75, 0.3, 0.9), 10)
	cpu_gauge_bar.value = 0
	right_col.add_child(cpu_gauge_bar)


func _make_bar(color: Color, height: int) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = 100
	bar.value = 100
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, height)
	var fg := StyleBoxFlat.new()
	fg.bg_color = color
	bar.add_theme_stylebox_override("fill", fg)
	return bar


func _build_bottom_controls() -> void:
	var move_box := HBoxContainer.new()
	move_box.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	move_box.position = Vector2(24, -140)
	move_box.add_theme_constant_override("separation", 14)
	add_child(move_box)

	left_button = _make_control_button("◀")
	move_box.add_child(left_button)
	right_button = _make_control_button("▶")
	move_box.add_child(right_button)

	var action_box := HBoxContainer.new()
	action_box.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	action_box.position = Vector2(-24 - 4 * 92, -140)
	action_box.add_theme_constant_override("separation", 14)
	add_child(action_box)

	punch_button = _make_control_button("👊")
	action_box.add_child(punch_button)
	kick_button = _make_control_button("🦵")
	action_box.add_child(kick_button)
	block_button = _make_control_button("🛡")
	action_box.add_child(block_button)
	transform_button = _make_control_button("🔥")
	action_box.add_child(transform_button)


func _make_control_button(label: String) -> Button:
	var button := Button.new()
	button.text = label
	button.custom_minimum_size = Vector2(80, 80)
	button.add_theme_font_size_override("font_size", 28)
	button.focus_mode = Control.FOCUS_NONE
	return button


func _build_result_panel() -> void:
	result_panel = Control.new()
	result_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	result_panel.visible = false
	add_child(result_panel)

	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.55)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	result_panel.add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	result_panel.add_child(center)

	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 16)
	center.add_child(box)

	result_label = Label.new()
	result_label.add_theme_font_size_override("font_size", 32)
	result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(result_label)

	restart_button = Button.new()
	restart_button.text = "Revancha"
	restart_button.custom_minimum_size = Vector2(180, 56)
	box.add_child(restart_button)


func refresh(player: Fighter, cpu: Fighter, time_left: float) -> void:
	player_bar.value = (player.health / player.max_health) * 100.0
	cpu_bar.value = (cpu.health / cpu.max_health) * 100.0
	player_gauge_bar.value = (player.gauge / player.max_gauge) * 100.0
	cpu_gauge_bar.value = (cpu.gauge / cpu.max_gauge) * 100.0
	timer_label.text = str(int(ceil(max(0.0, time_left))))


func show_result(text: String) -> void:
	result_label.text = text
	result_panel.visible = true


func hide_result() -> void:
	result_panel.visible = false
