extends CanvasLayer

@export var player_path: NodePath
var player: MakiCorridor3D
var counters_label: Label
var _pressed_dirs: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	player = get_node_or_null(player_path) as MakiCorridor3D
	_build_hud()
	if is_instance_valid(player):
		player.counters_changed.connect(_on_counters_changed)
		_on_counters_changed(player.akondro, player.ariary)

func _build_hud() -> void:
	var root: Control = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)

	var panel: PanelContainer = PanelContainer.new()
	panel.position = Vector2(20.0, 16.0)
	panel.custom_minimum_size = Vector2(470.0, 112.0)
	panel.add_theme_stylebox_override("panel", _panel_style(Color(0.025, 0.075, 0.045, 0.94), Color(0.98, 0.72, 0.12), 4, 20))
	root.add_child(panel)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	panel.add_child(row)

	var portrait: PanelContainer = PanelContainer.new()
	portrait.custom_minimum_size = Vector2(78.0, 78.0)
	portrait.add_theme_stylebox_override("panel", _panel_style(Color(0.10, 0.16, 0.10), Color(1.0, 0.75, 0.14), 3, 40))
	row.add_child(portrait)
	var portrait_label: Label = Label.new()
	portrait_label.text = "🐒\n🎩"
	portrait_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	portrait_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	portrait_label.add_theme_font_size_override("font_size", 27)
	portrait.add_child(portrait_label)

	var info: VBoxContainer = VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 2)
	row.add_child(info)
	var title: Label = Label.new()
	title.text = "MAKI ADVENTURE – HAUTES TERRES"
	title.add_theme_color_override("font_color", Color(1.0, 0.84, 0.18))
	title.add_theme_font_size_override("font_size", 19)
	info.add_child(title)
	counters_label = Label.new()
	counters_label.text = "🍌 AKONDRO : 00       🟡 ARIARY : 0"
	counters_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.65))
	counters_label.add_theme_font_size_override("font_size", 17)
	info.add_child(counters_label)
	var subtitle: Label = Label.new()
	subtitle.text = "MONDE 1 – LE VILLAGE DES HAUTES TERRES"
	subtitle.add_theme_color_override("font_color", Color(0.95, 0.95, 0.91))
	subtitle.add_theme_font_size_override("font_size", 12)
	info.add_child(subtitle)

	var pause: Button = _make_button("Ⅱ", Vector2.ZERO, Vector2(58.0, 52.0), root, true)
	pause.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	pause.position = Vector2(-78.0, 18.0)
	pause.pressed.connect(_on_pause_pressed)

	var help: Label = Label.new()
	help.text = "ZQSD / FLÈCHES : se déplacer    |    ESPACE : sauter    |    SHIFT : courir    |    ÉCHAP : pause"
	help.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	help.offset_left = 0.0
	help.offset_right = 0.0
	help.offset_top = -43.0
	help.offset_bottom = -10.0
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help.add_theme_color_override("font_color", Color.WHITE)
	help.add_theme_font_size_override("font_size", 14)
	help.add_theme_stylebox_override("normal", _panel_style(Color(0.025, 0.025, 0.025, 0.82), Color(0.75, 0.56, 0.15), 2, 16))
	root.add_child(help)

	var dpad: Control = Control.new()
	dpad.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	dpad.position = Vector2(24.0, -206.0)
	root.add_child(dpad)
	_add_direction_button(dpad, "▲", Vector2(64.0, 0.0), Vector2(0.0, 1.0))
	_add_direction_button(dpad, "◀", Vector2(0.0, 64.0), Vector2.LEFT)
	_add_direction_button(dpad, "▶", Vector2(128.0, 64.0), Vector2.RIGHT)
	_add_direction_button(dpad, "▼", Vector2(64.0, 128.0), Vector2(0.0, -1.0))

	var actions: Control = Control.new()
	actions.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	actions.position = Vector2(-300.0, -178.0)
	root.add_child(actions)
	var weapon: Button = _make_button("⚔ ARME", Vector2(0.0, 0.0), Vector2(132.0, 56.0), actions, false)
	weapon.pressed.connect(_on_weapon_pressed)
	var jump: Button = _make_button("SAUT", Vector2(144.0, 0.0), Vector2(132.0, 56.0), actions, true)
	jump.pressed.connect(_on_jump_pressed)
	var attack: Button = _make_button("✊ ATTAQUE", Vector2(0.0, 66.0), Vector2(132.0, 56.0), actions, true)
	attack.pressed.connect(_on_attack_pressed)
	var sprint: Button = _make_button("SPRINT", Vector2(144.0, 66.0), Vector2(132.0, 56.0), actions, true)
	sprint.button_down.connect(_on_sprint_down)
	sprint.button_up.connect(_on_sprint_up)

func _panel_style(fill: Color, border: Color, border_width: int, radius: int) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	style.content_margin_top = 7.0
	style.content_margin_bottom = 7.0
	return style

func _make_button(caption: String, pos: Vector2, button_size: Vector2, parent: Control, orange: bool) -> Button:
	var button: Button = Button.new()
	button.text = caption
	button.position = pos
	button.custom_minimum_size = button_size
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", Color.WHITE)
	var fill: Color = Color(0.83, 0.25, 0.025, 0.97) if orange else Color(0.055, 0.07, 0.075, 0.97)
	var hover: Color = Color(1.0, 0.43, 0.035, 1.0) if orange else Color(0.17, 0.20, 0.21, 1.0)
	button.add_theme_stylebox_override("normal", _panel_style(fill, Color(1.0, 0.73, 0.12), 3, 18))
	button.add_theme_stylebox_override("hover", _panel_style(hover, Color(1.0, 0.86, 0.32), 3, 18))
	button.add_theme_stylebox_override("pressed", _panel_style(Color(0.36, 0.14, 0.035), Color(1.0, 0.86, 0.32), 3, 18))
	parent.add_child(button)
	return button

func _add_direction_button(parent: Control, caption: String, pos: Vector2, direction: Vector2) -> void:
	var button: Button = _make_button(caption, pos, Vector2(60.0, 56.0), parent, false)
	button.button_down.connect(_on_direction_down.bind(direction))
	button.button_up.connect(_on_direction_up.bind(direction))

func _on_direction_down(direction: Vector2) -> void:
	_pressed_dirs[direction] = true
	_refresh_move()

func _on_direction_up(direction: Vector2) -> void:
	_pressed_dirs.erase(direction)
	_refresh_move()

func _refresh_move() -> void:
	var movement: Vector2 = Vector2.ZERO
	for direction: Variant in _pressed_dirs.keys():
		movement += direction as Vector2
	if is_instance_valid(player):
		player.set_touch_move(movement.limit_length(1.0))

func _on_counters_changed(akondro: int, ariary: int) -> void:
	if is_instance_valid(counters_label):
		counters_label.text = "🍌 AKONDRO : %02d       🟡 ARIARY : %d" % [akondro, ariary]

func _on_pause_pressed() -> void:
	get_tree().paused = not get_tree().paused

func _on_weapon_pressed() -> void:
	if is_instance_valid(player):
		player.trigger_weapon()

func _on_jump_pressed() -> void:
	if is_instance_valid(player):
		player.trigger_jump()

func _on_attack_pressed() -> void:
	if is_instance_valid(player):
		player.trigger_attack()

func _on_sprint_down() -> void:
	if is_instance_valid(player):
		player.set_touch_sprint(true)

func _on_sprint_up() -> void:
	if is_instance_valid(player):
		player.set_touch_sprint(false)

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().paused = not get_tree().paused
