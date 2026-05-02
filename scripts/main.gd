extends Control

const NUMBER_COUNT := 25
const GRID_COLUMNS := 5
const GRID_ROWS := 5
const BUTTON_MIN_SIZE := Vector2(112.0, 112.0)

const COLOR_BG := Color("#090a10")
const COLOR_PANEL := Color("#151826")
const COLOR_PANEL_BORDER := Color("#3b415f")
const COLOR_TEXT := Color("#f3f4ce")
const COLOR_ACCENT := Color("#8fe0d3")
const COLOR_TARGET := Color("#ffca52")
const COLOR_MENU_BUTTON := Color("#20263a")
const COLOR_MENU_BUTTON_HOVER := Color("#2f3855")
const COLOR_MENU_BUTTON_BORDER := Color("#7480ab")
const COLOR_TILE := Color("#ffffff")
const COLOR_TILE_HOVER := Color("#fff4a8")
const COLOR_TILE_BORDER := Color("#111111")
const COLOR_TILE_TEXT := Color("#000000")
const COLOR_TILE_CORRECT := Color("#73e38a")
const COLOR_TILE_WRONG := Color("#ff4f67")

@onready var background: ColorRect = $Background
@onready var title_label: Label = $TitleLabel
@onready var timer_label: Label = $TimerLabel
@onready var target_label: Label = $TargetLabel
@onready var play_area: Panel = $PlayArea
@onready var start_button: Button = $StartButton
@onready var result_label: Label = $ResultLabel
@onready var restart_button: Button = $RestartButton

var next_number := 1
var elapsed_time := 0.0
var running := false
var number_buttons: Array[Button] = []
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	rng.randomize()
	apply_theme()
	start_button.pressed.connect(start_game)
	restart_button.pressed.connect(start_game)
	update_labels()
	if OS.get_cmdline_user_args().has("--recording-demo"):
		call_deferred("run_recording_demo")


func _process(delta: float) -> void:
	if not running:
		return

	elapsed_time += delta
	update_labels()


func start_game() -> void:
	clear_number_buttons()
	next_number = 1
	elapsed_time = 0.0
	running = true
	result_label.visible = false
	start_button.visible = false
	restart_button.visible = false
	update_labels()
	call_deferred("create_number_buttons")


func create_number_buttons() -> void:
	var numbers := range(1, NUMBER_COUNT + 1)
	var cells := range(NUMBER_COUNT)
	numbers.shuffle()
	cells.shuffle()

	var area_size := play_area.size
	var cell_size := Vector2(area_size.x / GRID_COLUMNS, area_size.y / GRID_ROWS)
	var button_size := Vector2(
		max(BUTTON_MIN_SIZE.x, min(cell_size.x, cell_size.y) * 0.88),
		max(BUTTON_MIN_SIZE.y, min(cell_size.x, cell_size.y) * 0.88)
	)
	button_size = button_size.min(Vector2(cell_size.x - 4.0, cell_size.y - 4.0))

	for index in numbers.size():
		var number: int = numbers[index]
		var cell: int = cells[index]
		var column := cell % GRID_COLUMNS
		var row := int(cell / GRID_COLUMNS)
		var base_position := Vector2(column * cell_size.x, row * cell_size.y)
		var jitter_limit := (cell_size - button_size) * 0.22
		var jitter := Vector2(
			rng.randf_range(-jitter_limit.x, jitter_limit.x),
			rng.randf_range(-jitter_limit.y, jitter_limit.y)
		)
		var position := base_position + (cell_size - button_size) * 0.5 + jitter

		var button := Button.new()
		button.text = str(number)
		button.custom_minimum_size = button_size
		button.size = button_size
		button.position = position
		button.focus_mode = Control.FOCUS_NONE
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		apply_number_button_theme(button)
		button.set_meta("number", number)
		button.pressed.connect(_on_number_pressed.bind(button))
		play_area.add_child(button)
		number_buttons.append(button)


func _on_number_pressed(button: Button) -> void:
	if not running:
		return

	var number := int(button.get_meta("number"))
	if number != next_number:
		flash_wrong(button)
		return

	next_number += 1
	if next_number > NUMBER_COUNT:
		running = false
		update_labels()
		await remove_correct_button(button)
		finish_game()
		return

	update_labels()
	await remove_correct_button(button)


func remove_correct_button(button: Button) -> void:
	button.disabled = true
	button.modulate = COLOR_TILE_CORRECT
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(button, "scale", Vector2(1.18, 1.18), 0.08)
	tween.tween_property(button, "modulate:a", 0.0, 0.12)
	await tween.finished
	number_buttons.erase(button)
	button.queue_free()


func flash_wrong(button: Button) -> void:
	if button.disabled:
		return

	button.disabled = true
	var original_modulate := button.modulate
	button.modulate = COLOR_TILE_WRONG
	var tween := create_tween()
	tween.tween_interval(0.12)
	tween.tween_callback(func() -> void:
		if is_instance_valid(button):
			button.modulate = original_modulate
			button.disabled = false
	)


func finish_game() -> void:
	result_label.text = "CLEAR %0.2f" % elapsed_time
	result_label.visible = true
	restart_button.visible = true


func run_recording_demo() -> void:
	await get_tree().create_timer(0.5).timeout
	start_game()
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().create_timer(0.5).timeout

	for number in range(1, NUMBER_COUNT + 1):
		var button := find_number_button(number)
		if button == null:
			return
		await _on_number_pressed(button)
		await get_tree().create_timer(0.08).timeout


func find_number_button(number: int) -> Button:
	for button in number_buttons:
		if is_instance_valid(button) and int(button.get_meta("number")) == number:
			return button
	return null


func clear_number_buttons() -> void:
	for button in number_buttons:
		if is_instance_valid(button):
			button.queue_free()
	number_buttons.clear()


func update_labels() -> void:
	timer_label.text = "TIME %0.2f" % elapsed_time
	target_label.text = "NEXT %d" % min(next_number, NUMBER_COUNT)


func apply_theme() -> void:
	background.color = COLOR_BG
	add_theme_color_override_to_labels()

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = COLOR_PANEL
	panel_style.border_color = COLOR_PANEL_BORDER
	panel_style.border_width_left = 3
	panel_style.border_width_top = 3
	panel_style.border_width_right = 3
	panel_style.border_width_bottom = 3
	panel_style.corner_radius_top_left = 0
	panel_style.corner_radius_top_right = 0
	panel_style.corner_radius_bottom_left = 0
	panel_style.corner_radius_bottom_right = 0
	play_area.add_theme_stylebox_override("panel", panel_style)

	var button_style := make_button_style(COLOR_MENU_BUTTON, COLOR_MENU_BUTTON_BORDER)
	var hover_style := make_button_style(COLOR_MENU_BUTTON_HOVER, COLOR_MENU_BUTTON_BORDER)
	var pressed_style := make_button_style(COLOR_TARGET, COLOR_TEXT)
	for button in [start_button, restart_button]:
		button.add_theme_stylebox_override("normal", button_style)
		button.add_theme_stylebox_override("hover", hover_style)
		button.add_theme_stylebox_override("pressed", pressed_style)
		button.add_theme_color_override("font_color", COLOR_TEXT)
		button.add_theme_color_override("font_hover_color", COLOR_TEXT)
		button.add_theme_color_override("font_pressed_color", COLOR_BG)


func add_theme_color_override_to_labels() -> void:
	title_label.add_theme_color_override("font_color", COLOR_TEXT)
	timer_label.add_theme_color_override("font_color", COLOR_ACCENT)
	target_label.add_theme_color_override("font_color", COLOR_TARGET)
	result_label.add_theme_color_override("font_color", COLOR_TEXT)


func apply_number_button_theme(button: Button) -> void:
	button.add_theme_stylebox_override("normal", make_number_button_style(COLOR_TILE))
	button.add_theme_stylebox_override("hover", make_number_button_style(COLOR_TILE_HOVER))
	button.add_theme_stylebox_override("pressed", make_number_button_style(COLOR_TARGET))
	button.add_theme_stylebox_override("disabled", make_number_button_style(COLOR_TILE))
	button.add_theme_color_override("font_color", COLOR_TILE_TEXT)
	button.add_theme_color_override("font_hover_color", COLOR_TILE_TEXT)
	button.add_theme_color_override("font_pressed_color", COLOR_TILE_TEXT)
	button.add_theme_color_override("font_disabled_color", COLOR_TILE_TEXT)
	button.add_theme_color_override("font_outline_color", COLOR_TILE_TEXT)
	button.add_theme_constant_override("outline_size", 2)
	button.add_theme_font_size_override("font_size", 64)


func make_number_button_style(bg_color: Color) -> StyleBoxFlat:
	var style := make_button_style(bg_color, COLOR_TILE_BORDER)
	style.content_margin_left = 2
	style.content_margin_top = 2
	style.content_margin_right = 2
	style.content_margin_bottom = 2
	return style


func make_button_style(bg_color: Color, border_color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg_color
	style.border_color = border_color
	style.border_width_left = 4
	style.border_width_top = 4
	style.border_width_right = 4
	style.border_width_bottom = 4
	style.corner_radius_top_left = 0
	style.corner_radius_top_right = 0
	style.corner_radius_bottom_left = 0
	style.corner_radius_bottom_right = 0
	style.content_margin_left = 8
	style.content_margin_top = 8
	style.content_margin_right = 8
	style.content_margin_bottom = 8
	return style
