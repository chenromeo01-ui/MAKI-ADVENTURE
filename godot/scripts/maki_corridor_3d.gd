extends CharacterBody3D
class_name MakiCorridor3D

signal counters_changed(akondro: int, ariary: int)
signal attack_requested
signal weapon_requested

@export var move_speed := 6.5
@export var sprint_multiplier := 1.45
@export var jump_velocity := 10.5
@export var lane_clamp_x := 5.5
@export var gravity := 26.0

var touch_move_vec := Vector2.ZERO
var touch_sprint := false
var jump_buffer_timer := 0.0
var akondro := 0
var ariary := 0
var health := 3
@onready var visual_pivot: Node3D = $VisualPivot

func _ready() -> void:
	_ensure_input_actions()
	floor_snap_length = 0.28
	motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED

func _physics_process(delta: float) -> void:
	var input_vec := _get_move_input()
	var speed := move_speed * (sprint_multiplier if _is_sprinting() else 1.0)
	velocity.x = input_vec.x * speed
	velocity.z = -input_vec.y * speed

	if not is_on_floor():
		velocity.y -= gravity * delta
	elif velocity.y < 0.0:
		velocity.y = -0.5

	if Input.is_action_just_pressed("maki_jump"):
		trigger_jump()
	if Input.is_action_just_pressed("maki_attack"):
		trigger_attack()
	if Input.is_action_just_pressed("maki_weapon"):
		trigger_weapon()
	if jump_buffer_timer > 0.0:
		if is_on_floor():
			velocity.y = jump_velocity
			jump_buffer_timer = 0.0
		else:
			jump_buffer_timer = maxf(jump_buffer_timer - delta, 0.0)

	move_and_slide()
	global_position.x = clampf(global_position.x, -lane_clamp_x, lane_clamp_x)

	var flat_vel := Vector3(velocity.x, 0.0, velocity.z)
	if flat_vel.length() > 0.25:
		var target_yaw := atan2(-flat_vel.x, -flat_vel.z)
		visual_pivot.rotation.y = lerp_angle(visual_pivot.rotation.y, target_yaw, 10.0 * delta)

func _get_move_input() -> Vector2:
	var x := Input.get_axis("maki_left", "maki_right")
	var forward := Input.get_action_strength("maki_forward") - Input.get_action_strength("maki_back")
	var v := Vector2(x, forward)
	if touch_move_vec.length() > 0.05:
		v = touch_move_vec
	return v.limit_length(1.0)

func _is_sprinting() -> bool:
	return touch_sprint or Input.is_action_pressed("maki_sprint")

func trigger_jump() -> void:
	jump_buffer_timer = 0.16

func trigger_attack() -> void:
	attack_requested.emit()

func trigger_weapon() -> void:
	weapon_requested.emit()

func set_touch_move(vec: Vector2) -> void:
	touch_move_vec = vec.limit_length(1.0)

func set_touch_sprint(active: bool) -> void:
	touch_sprint = active

func add_collectible(kind: String) -> void:
	if kind == "akondro":
		akondro += 1
	elif kind == "ariary":
		ariary += 1
	counters_changed.emit(akondro, ariary)

func _ensure_input_actions() -> void:
	_add_key_action("maki_left", [KEY_Q, KEY_A, KEY_LEFT])
	_add_key_action("maki_right", [KEY_D, KEY_RIGHT])
	_add_key_action("maki_forward", [KEY_Z, KEY_W, KEY_UP])
	_add_key_action("maki_back", [KEY_S, KEY_DOWN])
	_add_key_action("maki_sprint", [KEY_SHIFT])
	_add_key_action("maki_jump", [KEY_SPACE])
	_add_key_action("maki_attack", [KEY_J, KEY_F])
	_add_key_action("maki_weapon", [KEY_K, KEY_E])

func _add_key_action(action: String, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for keycode in keys:
		var found := false
		for existing in InputMap.action_get_events(action):
			if existing is InputEventKey and existing.physical_keycode == keycode:
				found = true
				break
		if not found:
			var event := InputEventKey.new()
			event.physical_keycode = keycode
			InputMap.action_add_event(action, event)
