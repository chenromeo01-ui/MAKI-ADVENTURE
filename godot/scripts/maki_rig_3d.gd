extends Node3D
class_name MakiRig3D

@export var body_color := Color(0.28, 0.28, 0.30)
@export var belly_color := Color(0.88, 0.86, 0.82)
@export var accent_color := Color(0.85, 0.16, 0.14)
@export var hat_color := Color(0.95, 0.72, 0.12)

var _tail_pivot: Node3D
var _body_pivot: Node3D
var _attack_timer := 0.0
var _materials: Dictionary = {}

func _ready() -> void:
	_build_placeholder_maki()

func _material(key: String, color: Color) -> StandardMaterial3D:
	if _materials.has(key):
		return _materials[key]
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	_materials[key] = material
	return material

func _build_placeholder_maki() -> void:
	_body_pivot = Node3D.new()
	_body_pivot.name = "BodyPivot"
	add_child(_body_pivot)

	var torso := MeshInstance3D.new()
	var torso_mesh := CapsuleMesh.new()
	torso_mesh.radius = 0.35
	torso_mesh.height = 1.05
	torso.mesh = torso_mesh
	torso.material_override = _material("body", body_color)
	torso.position = Vector3(0, 0.9, 0)
	_body_pivot.add_child(torso)

	var belly := MeshInstance3D.new()
	var belly_mesh := SphereMesh.new()
	belly_mesh.radius = 0.245
	belly_mesh.height = 0.48
	belly.mesh = belly_mesh
	belly.material_override = _material("belly", belly_color)
	belly.position = Vector3(0, 0.91, -0.245)
	_body_pivot.add_child(belly)

	var belt := MeshInstance3D.new()
	var belt_mesh := BoxMesh.new()
	belt_mesh.size = Vector3(0.76, 0.18, 0.76)
	belt.mesh = belt_mesh
	belt.material_override = _material("accent", accent_color)
	belt.position = Vector3(0, 0.62, 0)
	_body_pivot.add_child(belt)

	var hat := MeshInstance3D.new()
	var hat_mesh := CylinderMesh.new()
	hat_mesh.top_radius = 0.22
	hat_mesh.bottom_radius = 0.44
	hat_mesh.height = 0.28
	hat.mesh = hat_mesh
	hat.material_override = _material("hat", hat_color)
	hat.position = Vector3(0, 1.52, 0)
	_body_pivot.add_child(hat)

	for side in [-1.0, 1.0]:
		var ear := MeshInstance3D.new()
		var ear_mesh := SphereMesh.new()
		ear_mesh.radius = 0.18
		ear_mesh.height = 0.36
		ear.mesh = ear_mesh
		ear.material_override = _material("ear", Color(0.12, 0.12, 0.14))
		ear.position = Vector3(side * 0.32, 1.78, 0.02)
		_body_pivot.add_child(ear)

	_tail_pivot = Node3D.new()
	_tail_pivot.name = "TailPivot"
	_tail_pivot.position = Vector3(0, 0.72, 0.32)
	add_child(_tail_pivot)
	for i in range(7):
		var segment := MeshInstance3D.new()
		var segment_mesh := SphereMesh.new()
		segment_mesh.radius = 0.14
		segment_mesh.height = 0.34
		segment.mesh = segment_mesh
		segment.material_override = _material("tail_light" if i % 2 == 0 else "tail_dark", Color(0.93, 0.90, 0.78) if i % 2 == 0 else Color(0.10, 0.10, 0.10))
		segment.position = Vector3(0, 0.10 * i, 0.22 * (i + 1))
		segment.rotation_degrees.x = -25.0
		_tail_pivot.add_child(segment)

func update_anim(speed_ratio: float, on_floor: bool, delta: float) -> void:
	var time := Time.get_ticks_msec() * 0.001
	if _attack_timer > 0.0:
		_attack_timer = maxf(_attack_timer - delta, 0.0)
		_body_pivot.rotation.y = sin((0.25 - _attack_timer) * 25.0) * 0.7
	else:
		_body_pivot.rotation.y = lerp_angle(_body_pivot.rotation.y, 0.0, 10.0 * delta)
	var bob := absf(sin(time * 10.0)) * 0.14 * clampf(speed_ratio, 0.0, 1.5) if on_floor else 0.0
	_body_pivot.position.y = bob
	if _tail_pivot:
		_tail_pivot.rotation.y = sin(time * 5.0) * (0.25 + 0.35 * clampf(speed_ratio, 0.0, 1.5))

func play_attack() -> void:
	_attack_timer = 0.25
