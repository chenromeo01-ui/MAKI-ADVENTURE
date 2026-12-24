extends Node3D
class_name World1ArtPass

@export var seed_value: int = 2026
var _m: Dictionary = {}
var _wind: Array[Node3D] = []
var _time: float = 0.0
var _zebu_legs: Array[MeshInstance3D] = []
var _zebu_root: Node3D
var _chameleon_root: Node3D
var _chameleon_tail: MeshInstance3D

func _ready() -> void:
	_make_materials()
	_make_scenic_bases()
	_make_market()
	_make_house()
	_make_baobab()
	_make_palms()
	_make_gardens()
	_make_zebu()
	_make_chameleon()
	_make_distant_mountains()
	_make_rice_terraces()
	_make_sky_clouds()
	_make_distant_village()
	_make_banana_groves()
	_make_foreground_grass()

func _process(delta: float) -> void:
	_time += delta
	for i: int in range(_wind.size()):
		var node: Node3D = _wind[i]
		if is_instance_valid(node):
			node.rotation.z = sin(_time * 1.1 + float(i) * 0.7) * 0.04
	for index: int in range(_zebu_legs.size()):
		var leg: MeshInstance3D = _zebu_legs[index]
		if is_instance_valid(leg):
			leg.rotation.x = sin(_time * 4.2 + float(index) * PI * 0.5) * 0.20
	if is_instance_valid(_zebu_root):
		_zebu_root.rotation.y = sin(_time * 0.65) * 0.10
	if is_instance_valid(_chameleon_root):
		_chameleon_root.rotation.y = sin(_time * 0.8) * 0.22
	if is_instance_valid(_chameleon_tail):
		_chameleon_tail.rotation.y = sin(_time * 1.7) * 0.48

func _make_materials() -> void:
	_mat("brick", Color(0.52, 0.16, 0.075))
	_mat("brick2", Color(0.70, 0.27, 0.13))
	_mat("tile", Color(0.40, 0.095, 0.045))
	_mat("wood", Color(0.19, 0.075, 0.028))
	_mat("wood2", Color(0.47, 0.24, 0.08))
	_mat("straw", Color(0.78, 0.61, 0.32))
	_mat("leaf", Color(0.07, 0.29, 0.035))
	_mat("leaf2", Color(0.22, 0.51, 0.07))
	_mat("stone", Color(0.32, 0.33, 0.30))
	_mat("red", Color(0.88, 0.035, 0.06))
	_mat("yellow", Color(1.0, 0.72, 0.06))
	_mat("banana", Color(1.0, 0.78, 0.025))
	_mat("zebu", Color(0.24, 0.12, 0.065))
	_mat("horn", Color(0.86, 0.79, 0.61))
	_mat("glass", Color(0.12, 0.30, 0.35))

func _mat(key: String, color: Color) -> void:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88
	_m[key] = material

func _box(parent: Node3D, label: String, pos: Vector3, size: Vector3, key: String) -> MeshInstance3D:
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	var node: MeshInstance3D = MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.material_override = _m[key]
	node.position = pos
	parent.add_child(node)
	return node

func _ball(parent: Node3D, label: String, pos: Vector3, radius: float, key: String, scale_value: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mesh: SphereMesh = SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	var node: MeshInstance3D = MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.material_override = _m[key]
	node.position = pos
	node.scale = scale_value
	parent.add_child(node)
	return node

func _cylinder(parent: Node3D, label: String, pos: Vector3, top: float, bottom: float, height_value: float, key: String) -> MeshInstance3D:
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height_value
	var node: MeshInstance3D = MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.material_override = _m[key]
	node.position = pos
	parent.add_child(node)
	return node

func _make_market() -> void:
	var root: Node3D = Node3D.new()
	root.name = "BananaMarketDetailed"
	root.position = Vector3(-10.5, 0.0, -8.0)
	add_child(root)
	for x: float in [-1.9, 1.9]:
		for z: float in [-1.15, 1.15]:
			_cylinder(root, "MarketPost", Vector3(x, 1.4, z), 0.07, 0.10, 2.8, "wood")
	_box(root, "Counter", Vector3(0.0, 0.72, 1.12), Vector3(4.1, 0.72, 0.22), "wood2")
	_box(root, "CounterTop", Vector3(0.0, 1.12, 1.0), Vector3(4.3, 0.12, 0.68), "wood")
	_box(root, "RoofRidge", Vector3(0.0, 3.0, 0.0), Vector3(0.16, 0.16, 3.0), "wood")
	for side: float in [-1.0, 1.0]:
		var roof: MeshInstance3D = _box(root, "ThatchedRoof", Vector3(side * 1.05, 2.82, 0.0), Vector3(2.6, 0.18, 3.4), "straw")
		roof.rotation.z = side * -0.40
	for row: int in range(5):
		_box(root, "ThatchLayer", Vector3(0.0, 2.88, -1.25 + float(row) * 0.62), Vector3(4.9, 0.12, 0.68), "straw")
	for i: int in range(10):
		var fruit: MeshInstance3D = _ball(root, "BananaForSale", Vector3(-1.55 + float(i % 5) * 0.72, 1.62, 0.53), 0.19, "banana", Vector3(0.58, 1.25, 0.7))
		fruit.rotation.z = -0.3
	for i: int in range(5):
		_box(root, "ProduceBox", Vector3(-1.6 + float(i) * 0.8, 1.25, 1.02), Vector3(0.62, 0.25, 0.42), "wood2")

func _make_house() -> void:
	var root: Node3D = Node3D.new()
	root.name = "DetailedRedBrickHouse"
	root.position = Vector3(12.5, 0.0, -10.5)
	add_child(root)
	_box(root, "BrickWalls", Vector3(0.0, 1.5, 0.0), Vector3(5.0, 3.0, 4.0), "brick")
	_box(root, "Door", Vector3(-1.15, 1.05, 2.05), Vector3(0.9, 2.1, 0.12), "wood")
	for x: float in [0.8, 2.0]:
		_box(root, "WindowFrame", Vector3(x, 1.85, 2.05), Vector3(0.95, 0.95, 0.12), "wood")
		_box(root, "WindowGlass", Vector3(x, 1.85, 2.13), Vector3(0.70, 0.70, 0.04), "glass")
		_box(root, "WindowCross", Vector3(x, 1.85, 2.17), Vector3(0.06, 0.76, 0.04), "wood2")
	var left: MeshInstance3D = _box(root, "LeftTiledRoof", Vector3(-1.2, 3.3, 0.0), Vector3(3.0, 0.22, 4.8), "tile")
	left.rotation.z = -0.42
	var right: MeshInstance3D = _box(root, "RightTiledRoof", Vector3(1.2, 3.3, 0.0), Vector3(3.0, 0.22, 4.8), "tile")
	right.rotation.z = 0.42
	for row: int in range(5):
		for column: int in range(6):
			var tile: MeshInstance3D = _box(root, "RoofTile", Vector3(-2.0 + float(column) * 0.8, 3.8 - float(row) * 0.14, -1.6 + float(row) * 0.8), Vector3(0.7, 0.05, 0.65), "brick2")
			tile.rotation.z = -0.42
	_box(root, "RoofRidgeCap", Vector3(0.0, 4.0, 0.0), Vector3(0.16, 0.16, 4.9), "tile")

func _make_baobab() -> void:
	var root: Node3D = Node3D.new()
	root.name = "LargeBaobab"
	root.position = Vector3(15.5, 0.0, -34.0)
	add_child(root)
	_cylinder(root, "BaobabTrunk", Vector3(0.0, 3.0, 0.0), 0.95, 1.4, 6.0, "wood")
	for i: int in range(9):
		var angle: float = TAU * float(i) / 9.0
		var crown: MeshInstance3D = _ball(root, "BaobabCanopy", Vector3(cos(angle) * 1.8, 6.1 + sin(angle * 2.0) * 0.25, sin(angle) * 1.5), 1.45, "leaf2", Vector3(1.3, 0.8, 1.0))
		_wind.append(crown)
	_ball(root, "BaobabCanopyCenter", Vector3(0.0, 6.3, 0.0), 1.6, "leaf")

func _make_palms() -> void:
	_palm(Vector3(-16.0, 0.0, -6.0))
	_palm(Vector3(16.0, 0.0, -17.0))
	_palm(Vector3(-18.0, 0.0, -29.0))

func _palm(pos: Vector3) -> void:
	var root: Node3D = Node3D.new()
	root.name = "RavinalaPalm"
	root.position = pos
	add_child(root)
	_cylinder(root, "PalmTrunk", Vector3(0.0, 1.9, 0.0), 0.13, 0.24, 3.8, "wood")
	for i: int in range(10):
		var angle: float = TAU * float(i) / 10.0
		var leaf: MeshInstance3D = _box(root, "PalmLeaf", Vector3(cos(angle) * 0.8, 3.65, sin(angle) * 0.8), Vector3(0.26, 0.10, 3.3), "leaf2")
		leaf.rotation.y = angle
		leaf.rotation.x = -0.32
		_wind.append(leaf)

func _make_gardens() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	for i: int in range(26):
		var x: float = rng.randf_range(-17.0, 17.0)
		if absf(x) < 7.0:
			x = signf(x) * 8.0
		var z: float = rng.randf_range(-39.0, 1.0)
		var radius: float = rng.randf_range(0.35, 0.9)
		var rock: MeshInstance3D = _ball(self, "HighlandsRock", Vector3(x, radius * 0.4, z), radius, "stone", Vector3(1.35, 0.75, 1.0))
		rock.rotation.y = rng.randf_range(0.0, TAU)
	for i: int in range(24):
		var x: float = rng.randf_range(-15.0, 15.0)
		if absf(x) < 6.5:
			x = 7.0 * signf(x)
		_flower(Vector3(x, 0.12, rng.randf_range(-37.0, 1.0)))

func _flower(pos: Vector3) -> void:
	var root: Node3D = Node3D.new()
	root.name = "Hibiscus"
	root.position = pos
	add_child(root)
	for i: int in range(5):
		var angle: float = TAU * float(i) / 5.0
		_ball(root, "Petal", Vector3(cos(angle) * 0.2, 0.14, sin(angle) * 0.2), 0.15, "red", Vector3(1.0, 0.65, 1.0))
	_ball(root, "FlowerCenter", Vector3(0.0, 0.18, 0.0), 0.08, "yellow")

func _make_zebu() -> void:
	var root: Node3D = Node3D.new()
	root.name = "ZebuDecor"
	root.position = Vector3(7.3, 0.0, -25.5)
	_zebu_root = root
	add_child(root)
	_ball(root, "ZebuBody", Vector3(0.0, 1.1, 0.0), 0.82, "zebu", Vector3(1.5, 0.85, 0.8))
	_ball(root, "ZebuHump", Vector3(0.0, 1.7, 0.28), 0.45, "zebu")
	_ball(root, "ZebuHead", Vector3(0.0, 1.22, -1.0), 0.42, "zebu")
	_ball(root, "ZebuMuzzle", Vector3(0.0, 0.98, -1.34), 0.22, "horn")
	for side: float in [-1.0, 1.0]:
		var horn: MeshInstance3D = _cylinder(root, "ZebuHorn", Vector3(side * 0.36, 1.62, -1.0), 0.01, 0.12, 0.5, "horn")
		horn.rotation.z = side * -0.7
	for i: int in range(4):
		var x: float = -0.42 if i < 2 else 0.42
		var z: float = -0.45 if i % 2 == 0 else 0.45
		var leg: MeshInstance3D = _box(root, "ZebuLeg", Vector3(x, 0.42, z), Vector3(0.18, 0.8, 0.2), "zebu")
		_zebu_legs.append(leg)

func _make_chameleon() -> void:
	var root: Node3D = Node3D.new()
	var boulder: MeshInstance3D = _ball(self, "ChameleonBoulder", Vector3(12.8, 0.52, -31.5), 1.15, "stone", Vector3(1.25, 0.72, 1.0))
	boulder.rotation.y = 0.35
	root.name = "RockChameleon"
	root.position = Vector3(12.8, 1.28, -31.5)
	_chameleon_root = root
	add_child(root)
	_ball(root, "ChameleonBody", Vector3.ZERO, 0.34, "leaf2", Vector3(1.55, 0.68, 0.8))
	_ball(root, "ChameleonHead", Vector3(0.0, 0.1, -0.46), 0.23, "leaf2")
	for side: float in [-1.0, 1.0]:
		_ball(root, "ChameleonEye", Vector3(side * 0.18, 0.27, -0.54), 0.11, "yellow")
		_ball(root, "ChameleonPupil", Vector3(side * 0.18, 0.28, -0.62), 0.045, "wood")
		_box(root, "ChameleonLeg", Vector3(side * 0.32, -0.12, 0.08), Vector3(0.12, 0.22, 0.12), "leaf")
	_chameleon_tail = _ball(root, "ChameleonTail", Vector3(0.0, 0.1, 0.55), 0.13, "leaf", Vector3(0.7, 0.7, 2.2))

func _make_distant_mountains() -> void:
	var mountain_material: StandardMaterial3D = _mat_return("mountain", Color(0.28, 0.42, 0.53))
	var ridge_material: StandardMaterial3D = _mat_return("ridge", Color(0.40, 0.54, 0.62))
	for i: int in range(9):
		var x: float = -32.0 + float(i) * 8.0
		var z: float = -66.0 - float(i % 3) * 3.0
		var mountain: MeshInstance3D = MeshInstance3D.new()
		var mesh: CylinderMesh = CylinderMesh.new()
		mesh.top_radius = 0.0
		mesh.bottom_radius = 1.0
		mesh.height = 1.0
		mountain.mesh = mesh
		mountain.material_override = ridge_material if i % 3 == 0 else mountain_material
		mountain.position = Vector3(x, 7.0, z)
		mountain.scale = Vector3(8.0, 14.0 + float(i % 4) * 2.0, 5.0)
		mountain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mountain)

func _make_rice_terraces() -> void:
	var soil: StandardMaterial3D = _mat_return("terrace_soil", Color(0.40, 0.15, 0.065))
	var paddy: StandardMaterial3D = _mat_return("terrace_green", Color(0.20, 0.47, 0.10))
	for row: int in range(8):
		var z: float = -17.0 - float(row) * 5.7
		var y: float = 0.10 + float(row) * 0.18
		for side: float in [-1.0, 1.0]:
			var x: float = side * (10.2 + float(row) * 1.25)
			var width: float = 6.8 + float(row) * 0.45
			var earth: MeshInstance3D = _box(self, "TerraceRedEarth", Vector3(x, y - 0.28, z), Vector3(width, 0.62, 4.6), "brick")
			earth.material_override = soil
			var green: MeshInstance3D = _box(self, "TerraceGrassTop", Vector3(x, y + 0.06, z), Vector3(width + 0.12, 0.16, 4.72), "leaf2")
			green.material_override = paddy
			green.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _mat_return(key: String, color: Color) -> StandardMaterial3D:
	if _m.has(key):
		return _m[key] as StandardMaterial3D
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	_m[key] = material
	return material

func _make_scenic_bases() -> void:
	_mat("base_soil", Color(0.39, 0.14, 0.055))
	_mat("base_grass", Color(0.24, 0.53, 0.11))
	var pads: Array[Dictionary] = [
		{"pos": Vector3(-10.5, -0.36, -8.0), "size": Vector3(7.0, 0.62, 6.0)},
		{"pos": Vector3(12.5, -0.36, -10.5), "size": Vector3(7.4, 0.62, 6.5)},
		{"pos": Vector3(15.5, -0.36, -34.0), "size": Vector3(7.0, 0.62, 7.0)},
		{"pos": Vector3(7.3, -0.36, -25.5), "size": Vector3(4.5, 0.62, 4.5)},
		{"pos": Vector3(12.8, -0.36, -31.5), "size": Vector3(4.0, 0.62, 4.0)}
	]
	for pad: Dictionary in pads:
		var pos: Vector3 = pad["pos"]
		var size: Vector3 = pad["size"]
		var earth: MeshInstance3D = _box(self, "ScenicEarthPlinth", pos, size, "base_soil")
		earth.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var grass: MeshInstance3D = _box(self, "ScenicGrassCap", pos + Vector3(0.0, size.y * 0.5 + 0.08, 0.0), Vector3(size.x + 0.12, 0.16, size.z + 0.12), "base_grass")
		grass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _make_sky_clouds() -> void:
	var cloud_material: StandardMaterial3D = _mat_return("soft_cloud", Color(0.91, 0.96, 1.0))
	for cloud_index: int in range(18):
		var cloud_root: Node3D = Node3D.new()
		cloud_root.name = "DistantCloud_%02d" % cloud_index
		var side: float = -1.0 if cloud_index % 2 == 0 else 1.0
		var x: float = side * (12.0 + float(cloud_index % 5) * 5.5)
		var z: float = -45.0 - (float(cloud_index) / 5.0) * 10.0
		cloud_root.position = Vector3(x, 18.0 + float(cloud_index % 3) * 1.2, z)
		add_child(cloud_root)
		for puff_index: int in range(4):
			var puff: MeshInstance3D = _ball(
				cloud_root,
				"CloudPuff",
				Vector3(float(puff_index) * 1.25 - 1.8, sin(float(puff_index)) * 0.25, 0.0),
				1.0,
				"soft_cloud",
				Vector3(1.55, 0.72, 0.82)
			)
			puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _make_distant_village() -> void:
	for house_index: int in range(13):
		var side: float = -1.0 if house_index % 2 == 0 else 1.0
		var row: int = floori(float(house_index) / 2.0)
		var root: Node3D = Node3D.new()
		root.name = "DistantHighlandsHouse"
		root.position = Vector3(side * (17.0 + float(row % 3) * 4.0), 1.0, -47.0 - float(row) * 3.0)
		root.scale = Vector3.ONE * (0.65 + float(row % 3) * 0.10)
		add_child(root)
		_box(root, "DistantBrickHouse", Vector3.ZERO, Vector3(3.2, 2.2, 2.6), "brick2")
		var roof: MeshInstance3D = _box(root, "DistantTerracottaRoof", Vector3(0.0, 1.35, 0.0), Vector3(3.7, 0.18, 3.0), "tile")
		roof.rotation.z = 0.0
		_box(root, "DistantDoor", Vector3(0.0, 0.48, 1.34), Vector3(0.42, 0.95, 0.06), "wood")

func _make_banana_groves() -> void:
	for plant_index: int in range(10):
		var side: float = -1.0 if plant_index % 2 == 0 else 1.0
		var root: Node3D = Node3D.new()
		root.name = "BananaPlant"
		root.position = Vector3(side * (14.0 + float(plant_index % 3) * 1.8), 0.0, -5.0 - float(plant_index) * 4.0)
		add_child(root)
		_cylinder(root, "BananaStem", Vector3(0.0, 1.25, 0.0), 0.16, 0.22, 2.5, "leaf")
		for leaf_index: int in range(7):
			var angle: float = TAU * float(leaf_index) / 7.0
			var leaf: MeshInstance3D = _box(
				root,
				"BananaLeaf",
				Vector3(cos(angle) * 0.72, 2.25, sin(angle) * 0.72),
				Vector3(0.34, 0.10, 2.4),
				"leaf2"
			)
			leaf.rotation.y = angle
			leaf.rotation.x = -0.38
			_wind.append(leaf)

func _make_foreground_grass() -> void:
	var grass_material: StandardMaterial3D = _mat_return("bright_grass", Color(0.31, 0.62, 0.12))
	var blade_mesh: BoxMesh = BoxMesh.new()
	blade_mesh.size = Vector3(0.07, 0.36, 0.07)
	blade_mesh.material = grass_material
	var multimesh: MultiMesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = blade_mesh
	multimesh.instance_count = 260
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value + 913
	for blade_index: int in range(multimesh.instance_count):
		var side: float = -1.0 if blade_index % 2 == 0 else 1.0
		var x: float = side * rng.randf_range(6.4, 9.8)
		var z: float = rng.randf_range(-42.0, 1.0)
		var transform: Transform3D = Transform3D.IDENTITY
		transform.origin = Vector3(x, 0.18, z)
		transform = transform.rotated_local(Vector3.UP, rng.randf_range(0.0, TAU))
		transform = transform.scaled(Vector3.ONE * rng.randf_range(0.65, 1.35))
		multimesh.set_instance_transform(blade_index, transform)
	var grass: MultiMeshInstance3D = MultiMeshInstance3D.new()
	grass.name = "HighlandsGrassTufts"
	grass.multimesh = multimesh
	grass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(grass)
