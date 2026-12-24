extends Camera3D

@export var target_path: NodePath
@export var offset := Vector3(0.0, 6.8, 13.0)
@export var follow_speed := 4.8
@export var x_follow_factor := 0.32
@export var look_ahead := 8.5
var _target: Node3D

func _ready() -> void:
	if target_path != NodePath():
		_target = get_node_or_null(target_path) as Node3D
	current = true
	fov = 62.0

func _process(delta: float) -> void:
	if not is_instance_valid(_target):
		return
	var desired := Vector3(_target.global_position.x * x_follow_factor, _target.global_position.y + offset.y, _target.global_position.z + offset.z)
	global_position = global_position.lerp(desired, 1.0 - exp(-follow_speed * delta))
	var look_pos := Vector3(_target.global_position.x * 0.28, _target.global_position.y + 1.25, _target.global_position.z - look_ahead)
	look_at(look_pos, Vector3.UP)
