extends CanvasLayer

@export var player_path: NodePath
var player: MakiCorridor3D
var counters_label: Label
var _pressed_dirs: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	player = get_node_or_null(player_path) as MakiCorridor3D
	_build_hud()
	if player:
		player.counters_changed.connect(_on_counters_changed)

func _build_hud() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)

	var panel := PanelContainer.new()
	panel.position = Vector2(22, 18)
	panel.custom_minimum_size = Vector2(420, 92)
	root.add_child(panel)
	var box := VBoxContainer.new()
	panel.add_child(box)
	var title := Label.new()
	title.text = "MAKI ADVENTURE – HAUTES TERRES"
	title.add_theme_color_override("font_color", Color(1.0, 0.83, 0.18))
	title.add_theme_font_size_override("font_size", 20)
	box.add_child(title)
	counters_label = Label.new()
	counters_label.text = "AKONDRO : 00     ARIARY : 0"
	box.add_child(counters_label)
	var subtitle := Label.new()
	subtitle.text = "MONDE 1 – LE VILLAGE DES HAUTES TERRES"
	subtitle.add_theme_font_size_override("font_size", 12)
	box.add_child(subtitle)

	var pause := _make_button("Ⅱ", Vector2.ZERO, Vector2(56, 48), root)
	pause.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	pause.position = Vector2(-78, 18)
	pause.pressed.connect(_on_pause_pressed)

	var help := Label.new()
	help.text = "ZQSD / FLÈCHES : se déplacer   |   ESPACE : sauter   |   SHIFT : courir   |   ÉCHAP : pause"
	help.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	help.offset_left = 0
	help.offset_right = 0
	help.offset_top = -42
	help.offset_bottom = -12
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help.add_theme_color_override("font_color", Color.WHITE)
	help.add_theme_font_size_override("font_size", 13)
	root.add_child(help)

	var dpad := Control.new()
	dpad.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	dpad.position = Vector2(28, -210)
	root.add_child(dpad)
	_add_direction_button(dpad, "▲", Vector2(64, 0), Vector2(0, 1))
	_add_direction_button(dpad, "◀", Vector2(0, 64), Vector2.LEFT)
	_add_direction_button(dpad, "▶", Vector2(128, 64), Vector2.RIGHT)
	_add_direction_button(dpad, "▼", Vector2(64, 128), Vector2(0, -1))

	var actions := Control.new()
	actions.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	actions.position = Vector2(-252, -166)
	root.add_child(actions)
	var weapon := _make_button("ARME", Vector2(0, 0), Vector2(112, 48), actions)
	weapon.pressed.connect(_on_weapon_pressed)
	var jump := _make_button("SAUT", Vector2(124, 0), Vector2(112, 48), actions)
	jump.pressed.connect(_on_jump_pressed)
	var attack := _make_button("ATTAQUE", Vector2(0, 58), Vector2(112, 48), actions)
	attack.pressed.connect(_on_attack_pressed)
	var sprint := _make_button("SPRINT", Vector2(124, 58), Vector2(112, 48), actions)
	sprint.button_down.connect(_on_sprint_down)
	sprint.button_up.connect(_on_sprint_up)

func _make_button(text_value: String, pos: Vector2, size: Vector2, parent: Control) -> Button:
	var button := Button.new()
	button.text = text_value
	button.position = pos
	button.custom_minimum_size = size
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_stylebox_override("normal", _button_style(Color(0.31, 0.12, 0.045, 0.94)))
	button.add_theme_stylebox_override("hover", _button_style(Color(0.52, 0.23, 0.06, 0.98)))
	parent.add_child(button)
	return button

func _button_style(color: Color) -> StyleBox:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = Color(1.0, 0.72, 0.18)
	style.set_border_width_all(3)
	style.set_corner_radius_all(12)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 5
	style.content_margin_bottom = 5
	return style

func _add_direction_button(parent: Control, caption: String, pos: Vector2, direction: Vector2) -> void:
	var button := _make_button(caption, pos, Vector2(58, 54), parent)
	button.button_down.connect(_on_direction_down.bind(direction))
	button.button_up.connect(_on_direction_up.bind(direction))

func _on_direction_down(direction: Vector2) -> void:
	_pressed_dirs[direction] = true
	_refresh_move()

func _on_direction_up(direction: Vector2) -> void:
	_pressed_dirs.erase(direction)
	_refresh_move()

func _refresh_move() -> void:
	var movement := Vector2.ZERO
	for direction in _pressed_dirs.keys():
		movement += direction
	if player:
		player.set_touch_move(movement.limit_length(1.0))

func _on_counters_changed(akondro: int, ariary: int) -> void:
	counters_label.text = "AKONDRO : %02d     ARIARY : %d" % [akondro, ariary]

func _on_pause_pressed() -> void:
	get_tree().paused = not get_tree().paused

func _on_weapon_pressed() -> void:
	if player:
		player.trigger_weapon()

func _on_jump_pressed() -> void:
	if player:
		player.trigger_jump()

func _on_attack_pressed() -> void:
	if player:
		player.trigger_attack()

func _on_sprint_down() -> void:
	if player:
		player.set_touch_sprint(true)

func _on_sprint_up() -> void:
	if player:
		player.set_touch_sprint(false)

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().paused = not get_tree().paused
