extends Node3D
class_name CorridorCourse3D

signal akondro_collected(amount: int)
signal ariary_collected(amount: int)
signal player_fell

@export var segment_length := 13.0
@export var segment_count := 8
@export var fall_y_threshold := -7.0
@export var lane_width := 8.0

const PLAYER_PATH := NodePath("../Maki")
var player: MakiCorridor3D
var _last_safe_position := Vector3(0, 0.1, 2)
var _last_checkpoint_z := 2.0
var _mat_soil: StandardMaterial3D
var _mat_grass: StandardMaterial3D
var _mat_crate: StandardMaterial3D
var _mat_qblock: StandardMaterial3D
var _mat_banana: StandardMaterial3D
var _mat_coin: StandardMaterial3D
var _mat_wood: StandardMaterial3D
var _mat_brick: StandardMaterial3D
var _mat_roof: StandardMaterial3D
var _mat_leaf: StandardMaterial3D

func _ready() -> void:
	_init_materials()
	player = get_node_or_null(PLAYER_PATH) as MakiCorridor3D
	_build_course()
	player_fell.connect(_respawn_player)
	if player:
		akondro_collected.connect(_on_akondro)
		ariary_collected.connect(_on_ariary)
		player.attack_requested.connect(_on_player_attack)
		player.weapon_requested.connect(_on_player_weapon)

func _process(delta: float) -> void:
	for collectible in get_tree().get_nodes_in_group("course_collectibles"):
		if is_instance_valid(collectible):
			collectible.rotation.y += delta * 1.8
	if not is_instance_valid(player):
		return
	if player.global_position.y < fall_y_threshold:
		player_fell.emit()
		return
	if not player.is_on_floor():
		return
	var progress := int(floor(maxf(0.0, -player.global_position.z) / segment_length))
	if progress > int(floor(maxf(0.0, -_last_checkpoint_z) / segment_length)):
		_last_checkpoint_z = -float(progress) * segment_length + 1.5
		_last_safe_position = Vector3(0, 0.1, _last_checkpoint_z)

func _init_materials() -> void:
	_mat_soil = _mat(Color(0.62, 0.24, 0.10))
	_mat_grass = _mat(Color(0.24, 0.64, 0.16))
	_mat_crate = _mat(Color(0.68, 0.45, 0.22))
	_mat_qblock = _mat(Color(0.96, 0.76, 0.10))
	_mat_banana = _mat(Color(0.98, 0.78, 0.08))
	_mat_coin = _mat(Color(1.0, 0.68, 0.08), 0.35)
	_mat_wood = _mat(Color(0.30, 0.13, 0.055))
	_mat_brick = _mat(Color(0.68, 0.25, 0.14))
	_mat_roof = _mat(Color(0.46, 0.12, 0.08))
	_mat_leaf = _mat(Color(0.12, 0.40, 0.09))

func _mat(color: Color, metallic := 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	return material

func _build_course() -> void:
	_spawn_platform(Vector3(0, -0.45, 1), Vector3(9.0, 1.0, 10.0))
	for i in range(segment_count):
		var z := -float(i + 1) * segment_length
		var x := sin(float(i) * 0.82) * 1.35
		var width := 8.0 if i % 3 == 0 else 7.2
		_spawn_platform(Vector3(x, -0.45, z), Vector3(width, 1.0, 8.4))
		if i % 2 == 0:
			_spawn_crate(Vector3(x - 1.8, 0.65, z + 1.5), false)
			_spawn_crate(Vector3(x + 1.8, 0.65, z - 1.0), true)
		else:
			_spawn_platform(Vector3(x + 2.7, 0.45, z - 2.8), Vector3(2.8, 0.7, 2.8))
		for j in range(3):
			_spawn_collectible(Vector3(x - 1.2 + j * 1.2, 1.55 + (j % 2) * 0.25, z - 2.0), true)
		_spawn_collectible(Vector3(x + 2.1, 1.45, z - 3.2), false)
		if i == 3 or i == 6:
			_spawn_checkpoint(Vector3(x, 0.2, z - 1.0))
	_spawn_platform(Vector3(0, -0.45, -float(segment_count + 1) * segment_length), Vector3(10.0, 1.0, 10.0))

func _spawn_platform(pos: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	add_child(body)
	var soil := MeshInstance3D.new()
	var soil_mesh := BoxMesh.new()
	soil_mesh.size = size
	soil.mesh = soil_mesh
	soil.material_override = _mat_soil
	body.add_child(soil)
	var grass := MeshInstance3D.new()
	var grass_mesh := BoxMesh.new()
	grass_mesh.size = Vector3(size.x, 0.18, size.z)
	grass.mesh = grass_mesh
	grass.position.y = size.y * 0.5 + 0.09
	grass.material_override = _mat_grass
	body.add_child(grass)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(size.x, size.y + 0.18, size.z)
	collision.position.y = 0.09
	collision.shape = shape
	body.add_child(collision)

func _spawn_crate(pos: Vector3, is_question: bool) -> void:
	var root := StaticBody3D.new()
	root.position = pos
	root.add_to_group("course_crates")
	root.set_meta("question_block", is_question)
	add_child(root)
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3.ONE * 1.1
	mesh.mesh = box
	mesh.material_override = _mat_qblock if is_question else _mat_crate
	root.add_child(mesh)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3.ONE * 1.1
	col.shape = shape
	root.add_child(col)
	if is_question:
		var label := Label3D.new()
		label.text = "?"
		label.font_size = 64
		label.pixel_size = 0.012
		label.position.z = -0.57
		label.modulate = Color(0.35, 0.16, 0.04)
		root.add_child(label)

func _spawn_collectible(pos: Vector3, is_banana: bool) -> void:
	var area := Area3D.new()
	area.position = pos
	area.add_to_group("course_collectibles")
	area.set_meta("is_banana", is_banana)
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 0.68
	collision.shape = shape
	area.add_child(collision)
	var visual := MeshInstance3D.new()
	if is_banana:
		var banana := TorusMesh.new()
		banana.inner_radius = 0.20
		banana.outer_radius = 0.31
		visual.mesh = banana
		visual.material_override = _mat_banana
	else:
		var coin := CylinderMesh.new()
		coin.top_radius = 0.34
		coin.bottom_radius = 0.34
		coin.height = 0.10
		visual.mesh = coin
		visual.material_override = _mat_coin
	area.add_child(visual)
	area.body_entered.connect(_on_collectible_body.bind(area))
	add_child(area)

func _on_collectible_body(body: Node3D, area: Area3D) -> void:
	if body != player or not is_instance_valid(area):
		return
	if bool(area.get_meta("is_banana", false)):
		akondro_collected.emit(1)
	else:
		ariary_collected.emit(10)
	area.queue_free()

func _on_akondro(amount: int) -> void:
	if player:
		for _i in range(amount):
			player.add_collectible("akondro")

func _on_ariary(amount: int) -> void:
	if player:
		player.ariary += amount
		player.counters_changed.emit(player.akondro, player.ariary)

func _on_player_attack() -> void:
	if not player:
		return
	var nearest: Node3D
	var best := 2.8
	for node in get_tree().get_nodes_in_group("course_crates"):
		if not is_instance_valid(node):
			continue
		var distance := player.global_position.distance_to(node.global_position)
		if distance < best and absf(node.global_position.z - player.global_position.z) < 2.4:
			best = distance
			nearest = node
	if nearest:
		var was_question := bool(nearest.get_meta("question_block", false))
		var reward_pos := nearest.global_position + Vector3(0, 1.35, 0)
		nearest.queue_free()
		if was_question:
			_spawn_collectible(reward_pos, int(absf(nearest.global_position.z)) % 2 == 0)

func _on_player_weapon() -> void:
	# Point d'extension réservé au projectile/outil; aucun tir fictif sans asset ni mécanique validée.
	pass

func _spawn_checkpoint(pos: Vector3) -> void:
	var marker := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.10
	mesh.bottom_radius = 0.10
	mesh.height = 2.2
	marker.mesh = mesh
	marker.material_override = _mat_coin
	marker.position = pos + Vector3(0, 1.1, 0)
	add_child(marker)
	var area := Area3D.new()
	area.position = pos
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(5.0, 2.0, 5.0)
	col.shape = shape
	area.add_child(col)
	area.body_entered.connect(_on_checkpoint_body)
	add_child(area)

func _on_checkpoint_body(body: Node3D) -> void:
	if body == player:
		_last_safe_position = Vector3(body.global_position.x, 0.1, body.global_position.z)
		_last_checkpoint_z = body.global_position.z

func _respawn_player() -> void:
	if not is_instance_valid(player):
		return
	player.velocity = Vector3.ZERO
	player.global_position = _last_safe_position + Vector3(0, 0.2, 0)
