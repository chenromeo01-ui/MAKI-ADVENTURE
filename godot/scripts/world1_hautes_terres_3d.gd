extends Node3D

const COLLECTIBLE_SCRIPT = preload("res://scripts/collectible_3d.gd")
var _grass := StandardMaterial3D.new()
var _soil := StandardMaterial3D.new()
var _wood := StandardMaterial3D.new()
var _brick := StandardMaterial3D.new()
var _leaf := StandardMaterial3D.new()
var _stone := StandardMaterial3D.new()

func _ready() -> void:
	_grass.albedo_color = Color(0.20, 0.55, 0.12)
	_soil.albedo_color = Color(0.48, 0.16, 0.055)
	_wood.albedo_color = Color(0.34, 0.13, 0.035)
	_brick.albedo_color = Color(0.57, 0.19, 0.075)
	_leaf.albedo_color = Color(0.12, 0.40, 0.08)
	_stone.albedo_color = Color(0.34, 0.35, 0.32)
	_build_corridor()
	_build_village()
	_build_collectibles()
	var player := get_parent().get_node_or_null("Maki")
	if player and player.has_signal("attack_requested"):
		player.attack_requested.connect(_on_player_attack)

func _build_corridor() -> void:
	for i in range(9):
		var z := -float(i) * 8.0
		var width := 13.0 if i < 3 else 10.0
		_add_platform(Vector3(0.0, -0.5, z), Vector3(width, 1.0, 8.4))
		if i > 1 and i % 2 == 0:
			_add_platform(Vector3(-3.6, 0.45, z - 3.0), Vector3(3.2, 0.8, 2.8))
			_add_platform(Vector3(3.6, 0.45, z - 5.5), Vector3(3.0, 0.8, 2.5))
	_add_bridge(Vector3(0.0, 0.2, -22.0))
	_add_house(Vector3(7.5, 0.0, -18.0))
	_add_house(Vector3(-8.0, 0.0, -27.0))
	_add_baobab(Vector3(8.5, 0.0, -34.0))
	_add_stall(Vector3(-7.0, 0.0, -13.0))
	_add_tree(Vector3(-8.0, 0.0, -38.0))
	_add_tree(Vector3(9.0, 0.0, -43.0))
	_add_zebu(Vector3(2.6, 0.55, -31.0))
	_add_chameleon(Vector3(5.2, 1.05, -39.0))
	_add_crate(Vector3(-2.8, 0.65, -8.0), false)
	_add_crate(Vector3(3.0, 0.65, -25.0), false)
	_add_crate(Vector3(-4.0, 0.65, -34.0), true)

func _add_platform(pos: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	add_child(body)
	var mesh := BoxMesh.new()
	mesh.size = size
	var soil := MeshInstance3D.new()
	soil.mesh = mesh
	soil.material_override = _soil
	body.add_child(soil)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(size.x, size.y + 0.16, size.z)
	collision.position.y = 0.08
	collision.shape = shape
	body.add_child(collision)
	var top_mesh := BoxMesh.new()
	top_mesh.size = Vector3(size.x + 0.06, 0.16, size.z + 0.06)
	var top := MeshInstance3D.new()
	top.mesh = top_mesh
	top.position.y = size.y * 0.5 + 0.08
	top.material_override = _grass
	body.add_child(top)

func _add_bridge(pos: Vector3) -> void:
	var bridge := Node3D.new()
	bridge.position = pos
	add_child(bridge)
	_add_colored_box(bridge, Vector3(0, 0.55, 0), Vector3(5.2, 0.35, 2.2), _wood)
	for x in [-2.35, 2.35]:
		for z in [-0.8, 0.8]:
			_add_colored_box(bridge, Vector3(x, 1.1, z), Vector3(0.16, 1.2, 0.16), _wood)
		_add_colored_box(bridge, Vector3(x, 1.45, 0), Vector3(0.16, 0.14, 1.7), _wood)

func _add_house(pos: Vector3) -> void:
	var house := Node3D.new()
	house.position = pos
	add_child(house)
	_add_colored_box(house, Vector3(0, 1.15, 0), Vector3(3.5, 2.3, 2.8), _brick)
	_add_colored_box(house, Vector3(0, 2.45, 0), Vector3(3.9, 0.22, 3.2), _wood)
	_add_colored_box(house, Vector3(0, 2.85, 0), Vector3(4.0, 0.16, 3.2), _brick)
	_add_colored_box(house, Vector3(0, 1.0, 1.43), Vector3(0.65, 1.5, 0.10), _wood)
	_add_colored_box(house, Vector3(1.0, 1.35, 1.46), Vector3(0.55, 0.55, 0.10), _wood)

func _add_stall(pos: Vector3) -> void:
	var stall := Node3D.new()
	stall.position = pos
	add_child(stall)
	for x in [-1.5, 1.5]:
		_add_colored_box(stall, Vector3(x, 1.2, 0), Vector3(0.16, 2.4, 0.16), _wood)
	_add_colored_box(stall, Vector3(0, 2.45, 0), Vector3(3.5, 0.18, 1.6), _wood)
	_add_colored_box(stall, Vector3(0, 0.75, 0.55), Vector3(3.3, 0.8, 0.35), _wood)
	for i in range(5):
		var banana := _make_sphere(Color(1.0, 0.72, 0.06), 0.20)
		banana.position = Vector3(-1.0 + i * 0.5, 1.6, 0.25)
		stall.add_child(banana)

func _add_baobab(pos: Vector3) -> void:
	var tree := Node3D.new()
	tree.position = pos
	add_child(tree)
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.65
	trunk.bottom_radius = 1.0
	trunk.height = 4.5
	var trunk_node := MeshInstance3D.new()
	trunk_node.mesh = trunk
	trunk_node.position.y = 2.25
	trunk_node.material_override = _wood
	tree.add_child(trunk_node)
	for p in [Vector3(0, 4.4, 0), Vector3(-1.3, 4.2, 0), Vector3(1.2, 4.3, 0)]:
		var crown := _make_sphere(Color(0.20, 0.48, 0.08), 1.45)
		crown.position = p
		crown.scale = Vector3(1.3, 0.75, 1.0)
		tree.add_child(crown)

func _add_tree(pos: Vector3) -> void:
	var tree := Node3D.new()
	tree.position = pos
	add_child(tree)
	var trunk := _make_cylinder(_wood.albedo_color, 0.28, 2.4)
	trunk.position.y = 1.2
	tree.add_child(trunk)
	var crown := _make_sphere(Color(0.16, 0.48, 0.08), 1.4)
	crown.position.y = 2.9
	crown.scale = Vector3(1.4, 0.8, 1.0)
	tree.add_child(crown)

func _add_zebu(pos: Vector3) -> void:
	var animal := Node3D.new()
	animal.position = pos
	add_child(animal)
	var body := _make_sphere(Color(0.32, 0.16, 0.07), 0.8)
	body.scale = Vector3(1.1, 0.7, 0.55)
	animal.add_child(body)
	var head := _make_sphere(Color(0.38, 0.20, 0.09), 0.35)
	head.position = Vector3(0, 0.12, -0.72)
	animal.add_child(head)
	for x in [-0.35, 0.35]:
		var leg := _make_cylinder(Color(0.22, 0.12, 0.06), 0.10, 0.8)
		leg.position = Vector3(x, -0.45, -0.1)
		animal.add_child(leg)

func _add_chameleon(pos: Vector3) -> void:
	var lizard := _make_sphere(Color(0.12, 0.62, 0.18), 0.45)
	lizard.position = pos
	lizard.scale = Vector3(1.4, 0.5, 0.7)
	add_child(lizard)

func _build_collectibles() -> void:
	for i in range(4):
		_add_collectible(Vector3(-1.5 + i, 1.55 + (i % 2) * 0.35, -11.0 - i * 1.5), "akondro")
	for i in range(5):
		_add_collectible(Vector3(-3.8 + i * 1.8, 1.45, -31.0), "ariary")

func _add_crate(pos: Vector3, mystery: bool) -> void:
	var crate := StaticBody3D.new()
	crate.position = pos
	crate.add_to_group("breakable_crate")
	add_child(crate)
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(1.15, 1.15, 1.15)
	var body_visual := MeshInstance3D.new()
	body_visual.mesh = body_mesh
	body_visual.material_override = _make_material(Color(0.95, 0.57, 0.06) if mystery else _wood.albedo_color)
	crate.add_child(body_visual)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.15, 1.15, 1.15)
	collision.shape = shape
	crate.add_child(collision)
	var mark := Label3D.new()
	mark.text = "?" if mystery else "X"
	mark.font_size = 64
	mark.pixel_size = 0.012
	mark.position = Vector3(0, 0, 0.59)
	mark.modulate = Color(1.0, 0.95, 0.65)
	crate.add_child(mark)

func _on_player_attack() -> void:
	var player := get_parent().get_node_or_null("Maki") as Node3D
	if player == null:
		return
	var nearest: Node3D
	var nearest_distance := 3.0
	for candidate in get_tree().get_nodes_in_group("breakable_crate"):
		if not is_instance_valid(candidate):
			continue
		var distance := player.global_position.distance_to(candidate.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = candidate
	if nearest:
		nearest.queue_free()

func _add_collectible(pos: Vector3, kind: String) -> void:
	var item := Area3D.new()
	item.set_script(COLLECTIBLE_SCRIPT)
	item.set("kind", kind)
	item.position = pos
	add_child(item)
	var mesh := MeshInstance3D.new()
	if kind == "akondro":
		var banana := TorusMesh.new()
		banana.inner_radius = 0.22
		banana.outer_radius = 0.34
		mesh.mesh = banana
		mesh.material_override = _make_material(Color(1.0, 0.72, 0.04))
	else:
		var coin := CylinderMesh.new()
		coin.top_radius = 0.36
		coin.bottom_radius = 0.36
		coin.height = 0.12
		mesh.mesh = coin
		mesh.material_override = _make_material(Color(1.0, 0.62, 0.05))
	item.add_child(mesh)

func _add_colored_box(parent: Node3D, pos: Vector3, size: Vector3, material: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = material
	node.position = pos
	parent.add_child(node)

func _make_sphere(color: Color, radius: float) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = _make_material(color)
	return node

func _make_cylinder(color: Color, radius: float, height: float) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = _make_material(color)
	return node

func _make_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	return material
