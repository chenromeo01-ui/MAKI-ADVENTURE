extends Node3D
class_name MakiRig3D

@export var body_color: Color = Color(0.22, 0.22, 0.24)
@export var belly_color: Color = Color(0.86, 0.82, 0.72)
@export var accent_color: Color = Color(0.78, 0.035, 0.045)
@export var hat_color: Color = Color(0.98, 0.68, 0.08)

var _body: Node3D
var _tail: Node3D
var _left_arm: Node3D
var _right_arm: Node3D
var _left_leg: Node3D
var _right_leg: Node3D
var _attack_timer: float = 0.0
var _walk_time: float = 0.0
var _materials: Dictionary = {}

func _ready() -> void:
	_build_character()

func _mat(key: String, color: Color, roughness: float = 0.86) -> StandardMaterial3D:
	if _materials.has(key):
		return _materials[key] as StandardMaterial3D
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	_materials[key] = material
	return material

func _sphere(parent: Node3D, label: String, pos: Vector3, radius: float, material: Material, scale_value: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mesh: SphereMesh = SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	var node: MeshInstance3D = MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.material_override = material
	node.position = pos
	node.scale = scale_value
	parent.add_child(node)
	return node

func _capsule(parent: Node3D, label: String, pos: Vector3, radius: float, height_value: float, material: Material) -> MeshInstance3D:
	var mesh: CapsuleMesh = CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height_value
	var node: MeshInstance3D = MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.material_override = material
	node.position = pos
	parent.add_child(node)
	return node

func _box(parent: Node3D, label: String, pos: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	var node: MeshInstance3D = MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.material_override = material
	node.position = pos
	parent.add_child(node)
	return node

func _build_character() -> void:
	var dark: StandardMaterial3D = _mat("fur", body_color)
	var cream: StandardMaterial3D = _mat("cream", belly_color)
	var red: StandardMaterial3D = _mat("red_scarf", accent_color)
	var yellow: StandardMaterial3D = _mat("satroka", Color(0.88, 0.62, 0.22))
	var black: StandardMaterial3D = _mat("black", Color(0.045, 0.04, 0.035))
	var leather: StandardMaterial3D = _mat("leather", Color(0.30, 0.13, 0.055))
	var gold: StandardMaterial3D = _mat("gold", Color(0.95, 0.61, 0.08))
	var lamba: StandardMaterial3D = _mat("lamba_cloth", Color(0.72, 0.035, 0.045))
	var straw_light: StandardMaterial3D = _mat("straw_light", Color(0.98, 0.78, 0.39))

	_body = Node3D.new()
	_body.name = "BodyAnimatedPivot"
	add_child(_body)
	_capsule(_body, "LemurTorso", Vector3(0.0, 0.94, 0.0), 0.34, 1.15, dark)
	_sphere(_body, "ChestFur", Vector3(0.0, 0.94, -0.25), 0.25, cream, Vector3(1.0, 1.25, 0.45))
	_sphere(_body, "Head", Vector3(0.0, 1.66, -0.015), 0.40, dark, Vector3(1.0, 0.95, 0.88))
	_sphere(_body, "FaceMask", Vector3(0.0, 1.57, -0.31), 0.27, cream, Vector3(1.0, 0.78, 0.42))
	for side: float in [-1.0, 1.0]:
		_sphere(_body, "RoundEar", Vector3(side * 0.37, 1.72, 0.03), 0.19, black, Vector3(1.0, 1.12, 0.62))
		_sphere(_body, "EarInner", Vector3(side * 0.37, 1.72, -0.105), 0.105, cream, Vector3(1.0, 1.0, 0.5))
		_sphere(_body, "Eye", Vector3(side * 0.14, 1.64, -0.535), 0.065, black)
	# Yellow Malagasy satroka.
	var brim: MeshInstance3D = MeshInstance3D.new()
	var brim_mesh: CylinderMesh = CylinderMesh.new()
	brim_mesh.top_radius = 0.48
	brim_mesh.bottom_radius = 0.52
	brim_mesh.height = 0.085
	brim.mesh = brim_mesh
	brim.material_override = yellow
	brim.position = Vector3(0.0, 2.03, 0.0)
	_body.add_child(brim)
	var crown: MeshInstance3D = MeshInstance3D.new()
	var crown_mesh: CylinderMesh = CylinderMesh.new()
	crown_mesh.top_radius = 0.26
	crown_mesh.bottom_radius = 0.34
	crown_mesh.height = 0.28
	crown.mesh = crown_mesh
	crown.material_override = yellow
	crown.position = Vector3(0.0, 2.20, 0.0)
	_body.add_child(crown)
	var hat_band: MeshInstance3D = MeshInstance3D.new()
	var band_mesh: CylinderMesh = CylinderMesh.new()
	band_mesh.top_radius = 0.31
	band_mesh.bottom_radius = 0.35
	band_mesh.height = 0.075
	hat_band.mesh = band_mesh
	hat_band.material_override = gold
	hat_band.position = Vector3(0.0, 2.19, 0.0)
	_body.add_child(hat_band)
	var hat_top: MeshInstance3D = MeshInstance3D.new()
	var top_mesh: CylinderMesh = CylinderMesh.new()
	top_mesh.top_radius = 0.23
	top_mesh.bottom_radius = 0.29
	top_mesh.height = 0.035
	hat_top.mesh = top_mesh
	hat_top.material_override = straw_light
	hat_top.position = Vector3(0.0, 2.35, 0.0)
	_body.add_child(hat_top)
	# Red scarf wraps around the neck; trailing cloth is visible from the rear.
	_box(_body, "RedScarfCollar", Vector3(0.0, 1.38, 0.015), Vector3(0.72, 0.17, 0.62), red)
	var scarf_tail: MeshInstance3D = _box(_body, "ScarfTail", Vector3(-0.30, 1.17, 0.37), Vector3(0.48, 0.12, 0.78), red)
	scarf_tail.rotation.x = -0.25
	scarf_tail.rotation.z = -0.28
	var lamba_panel: MeshInstance3D = _box(_body, "RedLambaCape", Vector3(-0.28, 0.86, 0.39), Vector3(0.62, 0.92, 0.075), lamba)
	lamba_panel.rotation.z = -0.24
	lamba_panel.rotation.x = -0.10
	var lamba_edge: MeshInstance3D = _box(_body, "LambaGoldEdge", Vector3(-0.57, 0.83, 0.405), Vector3(0.055, 0.88, 0.085), gold)
	lamba_edge.rotation.z = -0.24
	_box(_body, "SmallAdventurePack", Vector3(0.0, 1.02, 0.39), Vector3(0.42, 0.48, 0.22), leather)
	_box(_body, "PackFlap", Vector3(0.0, 1.25, 0.52), Vector3(0.34, 0.16, 0.045), gold)
	var strap: MeshInstance3D = _box(_body, "AdventureStrap", Vector3(0.12, 0.98, 0.015), Vector3(0.12, 0.82, 0.72), leather)
	strap.rotation.z = -0.42
	_box(_body, "Belt", Vector3(0.0, 0.58, 0.0), Vector3(0.72, 0.16, 0.68), red)
	_box(_body, "BeltBuckle", Vector3(0.0, 0.58, -0.355), Vector3(0.16, 0.13, 0.045), gold)

	_left_arm = _make_limb("LeftArm", Vector3(-0.39, 1.12, 0.0), dark, 0.36, true)
	_right_arm = _make_limb("RightArm", Vector3(0.39, 1.12, 0.0), dark, 0.36, true)
	_left_leg = _make_limb("LeftLeg", Vector3(-0.19, 0.38, 0.0), black, 0.34, false)
	_right_leg = _make_limb("RightLeg", Vector3(0.19, 0.38, 0.0), black, 0.34, false)

	_tail = Node3D.new()
	_tail.name = "LongRingedLemurTail"
	_tail.position = Vector3(0.0, 0.70, 0.30)
	add_child(_tail)
	for index: int in range(13):
		var segment_radius: float = 0.145 - float(index) * 0.003
		var segment: MeshInstance3D = _sphere(_tail, "TailRing_%02d" % index, Vector3(0.0, 0.075 * float(index), 0.17 + 0.17 * float(index)), segment_radius, cream if index % 2 == 0 else black, Vector3(0.95, 0.95, 1.15))
		segment.rotation.x = -0.14
	_sphere(_tail, "TailTip", Vector3(0.0, 1.02, 2.12), 0.105, black)

func _make_limb(label: String, pos: Vector3, material: Material, length_value: float, arm: bool) -> Node3D:
	var pivot: Node3D = Node3D.new()
	pivot.name = label
	pivot.position = pos
	_body.add_child(pivot)
	_capsule(pivot, label + "Segment", Vector3(0.0, -length_value * 0.42, 0.0), 0.12 if arm else 0.13, length_value, material)
	_sphere(pivot, label + "HandFoot", Vector3(0.0, -length_value * 0.82, -0.04), 0.13, material, Vector3(1.0, 0.72, 1.15))
	return pivot

func update_anim(speed_ratio: float, on_floor: bool, delta: float) -> void:
	_walk_time += delta * (8.5 if speed_ratio > 0.08 else 2.0)
	var amount: float = clampf(speed_ratio, 0.0, 1.5)
	var stride: float = sin(_walk_time) * 0.52 * amount if on_floor else 0.0
	_body.position.y = absf(sin(_walk_time * 2.0)) * 0.055 * amount if on_floor else 0.0
	_left_leg.rotation.x = stride
	_right_leg.rotation.x = -stride
	_left_arm.rotation.x = -stride * 0.78
	_right_arm.rotation.x = stride * 0.78
	_tail.rotation.y = sin(_walk_time * 0.55) * (0.18 + amount * 0.28)
	_tail.rotation.x = 0.06 + sin(_walk_time * 0.8) * 0.07
	if _attack_timer > 0.0:
		_attack_timer = maxf(_attack_timer - delta, 0.0)
		_right_arm.rotation.x = -1.35
		_right_arm.rotation.z = -0.40
	else:
		_right_arm.rotation.z = lerpf(_right_arm.rotation.z, 0.0, 12.0 * delta)

func play_attack() -> void:
	_attack_timer = 0.25
