extends Node3D
class_name HautesTerresProps3D

var _brick: StandardMaterial3D
var _roof: StandardMaterial3D
var _wood: StandardMaterial3D
var _leaf: StandardMaterial3D
var _straw: StandardMaterial3D
var _stone: StandardMaterial3D
var _green: StandardMaterial3D
var _animated_props: Array[Dictionary] = []

func _ready() -> void:
	_brick = _mat(Color(0.62, 0.22, 0.12))
	_roof = _mat(Color(0.43, 0.11, 0.07))
	_wood = _mat(Color(0.28, 0.12, 0.045))
	_leaf = _mat(Color(0.12, 0.40, 0.08))
	_straw = _mat(Color(0.72, 0.53, 0.20))
	_stone = _mat(Color(0.35, 0.35, 0.31))
	_green = _mat(Color(0.24, 0.48, 0.15))
	_build_backdrop()
	_build_village()
	_build_vegetation()
	_build_animals()

func _process(delta: float) -> void:
	var t := Time.get_ticks_msec() * 0.001
	for entry in _animated_props:
		var node: Node3D = entry.node
		if is_instance_valid(node):
			node.rotation.y = entry.base_yaw + sin(t * entry.speed + entry.phase) * entry.swing
			node.position.y = entry.base_y + sin(t * entry.speed * 1.7 + entry.phase) * entry.bob

func _mat(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	return m

func _box(parent: Node3D, pos: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = material
	node.position = pos
	parent.add_child(node)
	return node

func _sphere(parent: Node3D, pos: Vector3, radius: float, material: Material, scale := Vector3.ONE) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = material
	node.position = pos
	node.scale = scale
	parent.add_child(node)
	return node

func _build_backdrop() -> void:
	for i in range(5):
		var hill := _sphere(self, Vector3(-17.0 + i * 8.0, 4.5 + (i % 2) * 1.1, -48.0 - (i % 3) * 4.0), 8.0, _green, Vector3(1.5, 0.65, 0.6))
		hill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for terrace in range(5):
		var z := -17.0 - terrace * 6.0
		var y := -0.2 + terrace * 0.35
		for side in [-1.0, 1.0]:
			var ledge := _box(self, Vector3(side * (9.5 + terrace * 1.2), y, z), Vector3(7.0, 0.28, 4.6), _green)
			ledge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_box(self, Vector3(side * (9.5 + terrace * 1.2), y - 0.25, z), Vector3(7.0, 0.35, 4.6), _brick)

func _build_village() -> void:
	_house(Vector3(-10.0, 0.0, -12.0))
	_house(Vector3(10.5, 0.0, -25.0))
	_house(Vector3(-11.0, 0.0, -39.0))
	_banana_stall(Vector3(-9.0, 0.0, -19.0))
	_rock(Vector3(8.0, 0.0, -14.0), 1.2)
	_rock(Vector3(-9.0, 0.0, -32.0), 0.9)

func _house(pos: Vector3) -> void:
	var root := Node3D.new()
	root.position = pos
	add_child(root)
	_box(root, Vector3(0, 1.25, 0), Vector3(4.0, 2.5, 3.4), _brick)
	_box(root, Vector3(0, 2.65, 0), Vector3(4.5, 0.18, 3.8), _wood)
	var roof_left := _box(root, Vector3(-1.0, 3.15, 0), Vector3(2.5, 0.18, 4.0), _roof)
	roof_left.rotation.z = -0.48
	var roof_right := _box(root, Vector3(1.0, 3.15, 0), Vector3(2.5, 0.18, 4.0), _roof)
	roof_right.rotation.z = 0.48
	_box(root, Vector3(0, 0.9, 1.73), Vector3(0.72, 1.8, 0.12), _wood)
	for x in [-1.1, 1.1]:
		_box(root, Vector3(x, 1.55, 1.76), Vector3(0.55, 0.62, 0.10), _wood)

func _banana_stall(pos: Vector3) -> void:
	var root := Node3D.new()
	root.position = pos
	add_child(root)
	for x in [-1.5, 1.5]:
		_box(root, Vector3(x, 1.2, 0), Vector3(0.14, 2.4, 0.14), _wood)
	_box(root, Vector3(0, 2.35, 0), Vector3(3.4, 0.16, 1.5), _straw)
	_box(root, Vector3(0, 2.48, 0), Vector3(3.5, 0.12, 1.55), _straw)
	_box(root, Vector3(0, 0.75, 0.45), Vector3(3.2, 0.75, 0.4), _wood)
	for i in range(6):
		_sphere(root, Vector3(-1.1 + i * 0.44, 1.42, 0.35), 0.19, _mat(Color(0.98, 0.73, 0.06)), Vector3(0.8, 0.7, 1.3))

func _build_vegetation() -> void:
	_baobab(Vector3(12.0, 0.0, -42.0))
	for pos in [Vector3(-13, 0, -8), Vector3(13, 0, -17), Vector3(-14, 0, -29), Vector3(14, 0, -38)]:
		_palm(pos)
	for i in range(8):
		var pos := Vector3(-13.0 + float(i % 4) * 8.5, 0.0, -9.0 - float(i) * 4.4)
		_rock(pos, 0.45 + float(i % 3) * 0.18)

func _baobab(pos: Vector3) -> void:
	var root := Node3D.new()
	root.position = pos
	add_child(root)
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.75
	trunk_mesh.bottom_radius = 1.15
	trunk_mesh.height = 5.2
	var trunk := MeshInstance3D.new()
	trunk.mesh = trunk_mesh
	trunk.position.y = 2.6
	trunk.material_override = _wood
	root.add_child(trunk)
	for offset in [Vector3(0, 5.0, 0), Vector3(-1.3, 4.7, 0), Vector3(1.3, 4.8, 0)]:
		_sphere(root, offset, 1.55, _leaf, Vector3(1.3, 0.72, 0.9))

func _palm(pos: Vector3) -> void:
	var root := Node3D.new()
	root.position = pos
	add_child(root)
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.12
	trunk_mesh.bottom_radius = 0.24
	trunk_mesh.height = 3.2
	var trunk := MeshInstance3D.new()
	trunk.mesh = trunk_mesh
	trunk.position.y = 1.6
	trunk.material_override = _wood
	root.add_child(trunk)
	for i in range(6):
		var frond := _box(root, Vector3(0, 3.15, 0), Vector3(0.16, 0.12, 2.5), _leaf)
		frond.rotation.y = float(i) * TAU / 6.0
		frond.rotation.x = -0.3

func _rock(pos: Vector3, size: float) -> void:
	var rock := _sphere(self, pos + Vector3(0, size * 0.4, 0), size, _stone, Vector3(1.3, 0.8, 1.0))
	rock.rotation.y = randf() * TAU

func _build_animals() -> void:
	_zebu(Vector3(7.2, 0.45, -31.0))
	_chameleon(Vector3(-5.8, 0.8, -35.0))

func _zebu(pos: Vector3) -> void:
	var root := Node3D.new()
	root.position = pos
	add_child(root)
	_sphere(root, Vector3(0, 0.8, 0), 0.78, _mat(Color(0.34, 0.18, 0.09)), Vector3(1.35, 0.78, 0.8))
	_sphere(root, Vector3(0, 1.0, -0.8), 0.34, _mat(Color(0.38, 0.22, 0.12)))
	for x in [-0.42, 0.42]:
		for z in [-0.38, 0.38]:
			var leg := _box(root, Vector3(x, 0.18, z), Vector3(0.18, 0.62, 0.18), _wood)
			_animated_props.append({"node": leg, "base_y": 0.18, "base_yaw": 0.0, "speed": 5.0, "phase": float(x + z), "swing": 0.20, "bob": 0.0})
	for x in [-0.28, 0.28]:
		var horn := _sphere(root, Vector3(x, 1.3, -0.8), 0.12, _mat(Color(0.90, 0.82, 0.56)), Vector3(0.7, 1.8, 0.7))
		horn.rotation.x = -0.45
	_animated_props.append({"node": root, "base_y": pos.y, "base_yaw": 0.0, "speed": 1.2, "phase": 0.0, "swing": 0.12, "bob": 0.05})

func _chameleon(pos: Vector3) -> void:
	var root := Node3D.new()
	root.position = pos
	add_child(root)
	_sphere(root, Vector3.ZERO, 0.38, _mat(Color(0.12, 0.58, 0.16)), Vector3(1.5, 0.55, 0.7))
	_sphere(root, Vector3(0, 0.12, -0.48), 0.2, _mat(Color(0.16, 0.66, 0.20)))
	for side in [-1.0, 1.0]:
		_sphere(root, Vector3(side * 0.18, 0.25, -0.52), 0.09, _mat(Color(0.95, 0.75, 0.12)))
	_animated_props.append({"node": root, "base_y": pos.y, "base_yaw": 0.0, "speed": 1.8, "phase": 1.1, "swing": 0.35, "bob": 0.08})
