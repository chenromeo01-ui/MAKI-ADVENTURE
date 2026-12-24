extends Node3D
class_name CorridorCourse3D

signal akondro_collected(amount: int)
signal ariary_collected(amount: int)
signal player_fell

@export var course_length: float = 112.0
@export var fall_y_threshold: float = -7.0
@export var lane_width: float = 11.0
@export var attack_range: float = 3.0
@export var attack_forward_distance: float = 2.8

const PLAYER_PATH: NodePath = NodePath("../Maki")
const COLLECTIBLE_GROUP: StringName = &"course_collectibles"
const CRATE_GROUP: StringName = &"course_crates"

var player: MakiCorridor3D
var _last_safe_position: Vector3 = Vector3(0.0, 0.2, 2.0)
var _last_checkpoint_z: float = 2.0
var _respawning: bool = false
var _materials: Dictionary = {}
var _active_projectiles: Array[Area3D] = []

func _ready() -> void:
	_init_materials()
	player = get_node_or_null(PLAYER_PATH) as MakiCorridor3D
	_build_course()
	_spawn_grass_detail()
	player_fell.connect(_respawn_player)
	if is_instance_valid(player):
		akondro_collected.connect(_on_akondro)
		ariary_collected.connect(_on_ariary)
		player.attack_requested.connect(_on_player_attack)
		player.weapon_requested.connect(_on_player_weapon)

func _process(delta: float) -> void:
	_animate_collectibles(delta)
	_update_projectiles(delta)
	if not is_instance_valid(player) or _respawning:
		return
	if player.global_position.y < fall_y_threshold:
		_respawning = true
		player_fell.emit()
		return
	if player.is_on_floor():
		_update_progress_checkpoint()

func _init_materials() -> void:
	_material("soil", Color(0.43, 0.16, 0.065))
	_material("grass", Color(0.20, 0.52, 0.10))
	_material("grass_light", Color(0.34, 0.68, 0.16))
	_material("crate", Color(0.48, 0.25, 0.09))
	_material("crate_trim", Color(0.78, 0.48, 0.19))
	_material("question", Color(1.0, 0.69, 0.035))
	_material("banana", Color(1.0, 0.78, 0.025)
	)
	_material("coin", Color(1.0, 0.66, 0.045), 0.55)
	_material("wood", Color(0.24, 0.095, 0.035))
	_material("checkpoint", Color(0.12, 0.72, 0.24), 0.2)

func _material(key: String, color: Color, metallic: float = 0.0) -> StandardMaterial3D:
	if _materials.has(key):
		return _materials[key] as StandardMaterial3D
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = 0.82
	if key == "soil" or key == "grass":
		var noise: FastNoiseLite = FastNoiseLite.new()
		noise.seed = 4127 if key == "soil" else 8271
		noise.frequency = 0.075 if key == "soil" else 0.11
		noise.fractal_octaves = 3
		var texture: NoiseTexture2D = NoiseTexture2D.new()
		texture.noise = noise
		texture.width = 128
		texture.height = 128
		texture.seamless = true
		material.albedo_texture = texture
		material.uv1_scale = Vector3(5.0, 5.0, 5.0)
	_materials[key] = material
	return material

func _build_course() -> void:
	# A continuous central route keeps the level traversable; raised side islands
	# provide optional jumps, crates and Ariary rewards like the visual reference.
	_spawn_platform(Vector3(0.0, -0.48, -course_length * 0.5 + 3.0), Vector3(12.0, 1.0, course_length + 12.0))
	_spawn_platform(Vector3(0.0, -0.48, 2.0), Vector3(14.0, 1.0, 13.0))

	for index: int in range(8):
		var z: float = -9.0 - float(index) * 13.0
		var side: float = -1.0 if index % 2 == 0 else 1.0
		var side_x: float = side * 7.0
		var island_height: float = 0.35 if index % 3 == 0 else 0.15
		_spawn_platform(Vector3(side_x, island_height, z), Vector3(4.6, 0.75, 6.8))
		_spawn_crate(Vector3(side_x, island_height + 1.15, z - 0.25), index % 2 == 0)
		_spawn_crate(Vector3(side_x - side * 1.45, island_height + 1.15, z + 1.55), false)

		for coin_index: int in range(3):
			var coin_z: float = z - 1.8 - float(coin_index) * 0.9
			_spawn_collectible(Vector3(side_x - side * 0.5, island_height + 1.35, coin_z), false)

		for banana_index: int in range(3):
			var banana_x: float = -1.2 + float(banana_index) * 1.2
			_spawn_collectible(Vector3(banana_x, 1.25 + float(banana_index % 2) * 0.18, z - 5.2), true)

		if index == 2 or index == 5:
			_spawn_checkpoint(Vector3(0.0, 0.1, z - 2.0))

	# A wide goal platform at the end gives the player a safe finish area.
	_spawn_platform(Vector3(0.0, -0.48, -course_length - 3.0), Vector3(14.0, 1.0, 13.0))
	_spawn_collectible(Vector3(-1.0, 1.35, -course_length - 4.0), true)
	_spawn_collectible(Vector3(0.0, 1.35, -course_length - 4.0), true)
	_spawn_collectible(Vector3(1.0, 1.35, -course_length - 4.0), true)

func _spawn_platform(pos: Vector3, size: Vector3) -> void:
	var body: StaticBody3D = StaticBody3D.new()
	body.name = "GrassEarthPlatform"
	body.position = pos
	add_child(body)

	var soil_mesh: BoxMesh = BoxMesh.new()
	soil_mesh.size = size
	var soil: MeshInstance3D = MeshInstance3D.new()
	soil.name = "RedLaterite"
	soil.mesh = soil_mesh
	soil.material_override = _material("soil", Color(0.43, 0.16, 0.065))
	body.add_child(soil)

	var grass_mesh: BoxMesh = BoxMesh.new()
	grass_mesh.size = Vector3(size.x + 0.06, 0.18, size.z + 0.06)
	var grass: MeshInstance3D = MeshInstance3D.new()
	grass.name = "ThickGrassTop"
	grass.mesh = grass_mesh
	grass.position.y = size.y * 0.5 + 0.09
	grass.material_override = _material("grass", Color(0.20, 0.52, 0.10))
	body.add_child(grass)

	var collision: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(size.x, size.y + 0.18, size.z)
	collision.position.y = 0.09
	collision.shape = shape
	body.add_child(collision)

func _spawn_crate(pos: Vector3, is_question: bool) -> void:
	var root: StaticBody3D = StaticBody3D.new()
	root.name = "QuestionBlock" if is_question else "WoodenCrate"
	root.position = pos
	root.add_to_group(CRATE_GROUP)
	root.set_meta("question_block", is_question)
	root.set_meta("already_hit", false)
	add_child(root)

	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = Vector3.ONE * 1.05
	var visual: MeshInstance3D = MeshInstance3D.new()
	visual.mesh = mesh
	visual.material_override = _material("question", Color(1.0, 0.69, 0.035)) if is_question else _material("crate", Color(0.48, 0.25, 0.09))
	root.add_child(visual)

	if not is_question:
		_add_crate_bracing(root)

	var collision: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3.ONE * 1.05
	collision.shape = shape
	root.add_child(collision)

	if is_question:
		var label: Label3D = Label3D.new()
		label.text = "?"
		label.font_size = 72
		label.pixel_size = 0.009
		label.position = Vector3(0.0, 0.0, -0.535)
		label.modulate = Color(0.24, 0.10, 0.015)
		root.add_child(label)

func _add_crate_bracing(root: StaticBody3D) -> void:
	var trim_material: Material = _material("crate_trim", Color(0.78, 0.48, 0.19))
	for side: float in [-1.0, 1.0]:
		var brace_mesh: BoxMesh = BoxMesh.new()
		brace_mesh.size = Vector3(0.10, 1.12, 0.10)
		var brace: MeshInstance3D = MeshInstance3D.new()
		brace.mesh = brace_mesh
		brace.material_override = trim_material
		brace.position = Vector3(side * 0.32, 0.0, -0.54)
		brace.rotation.z = side * 0.78
		root.add_child(brace)

func _spawn_collectible(pos: Vector3, is_banana: bool) -> Area3D:
	var area: Area3D = Area3D.new()
	area.name = "Akondro" if is_banana else "Ariary"
	area.position = pos
	area.add_to_group(COLLECTIBLE_GROUP)
	area.set_meta("is_banana", is_banana)
	area.set_meta("base_y", pos.y)
	area.set_meta("bouncing", false)

	var collision: CollisionShape3D = CollisionShape3D.new()
	var shape: SphereShape3D = SphereShape3D.new()
	shape.radius = 0.52
	collision.shape = shape
	area.add_child(collision)

	var visual: MeshInstance3D = MeshInstance3D.new()
	if is_banana:
		var banana_mesh: TorusMesh = TorusMesh.new()
		banana_mesh.inner_radius = 0.17
		banana_mesh.outer_radius = 0.28
		visual.mesh = banana_mesh
		visual.material_override = _material("banana", Color(1.0, 0.78, 0.025))
		visual.rotation_degrees.x = 90.0
	else:
		var coin_mesh: CylinderMesh = CylinderMesh.new()
		coin_mesh.top_radius = 0.34
		coin_mesh.bottom_radius = 0.34
		coin_mesh.height = 0.12
		visual.mesh = coin_mesh
		visual.material_override = _material("coin", Color(1.0, 0.66, 0.045), 0.55)
	area.add_child(visual)
	area.body_entered.connect(_on_collectible_body.bind(area))
	add_child(area)
	return area

func _animate_collectibles(delta: float) -> void:
	var time_value: float = Time.get_ticks_msec() * 0.001
	for node: Node in get_tree().get_nodes_in_group(COLLECTIBLE_GROUP):
		var area: Area3D = node as Area3D
		if not is_instance_valid(area):
			continue
		area.rotation.y += delta * 1.65
		if bool(area.get_meta("bouncing", false)):
			continue
		var base_y: float = float(area.get_meta("base_y", area.position.y))
		area.position.y = base_y + sin(time_value * 2.2 + area.position.z) * 0.08

func _on_collectible_body(body: Node3D, area: Area3D) -> void:
	if body != player or not is_instance_valid(area):
		return
	if bool(area.get_meta("is_banana", false)):
		akondro_collected.emit(1)
	else:
		ariary_collected.emit(10)
	area.queue_free()

func _on_akondro(amount: int) -> void:
	if not is_instance_valid(player):
		return
	for _index: int in range(amount):
		player.add_collectible("akondro")

func _on_ariary(amount: int) -> void:
	if not is_instance_valid(player):
		return
	player.ariary += amount
	player.counters_changed.emit(player.akondro, player.ariary)

func _on_player_attack() -> void:
	if not is_instance_valid(player):
		return
	var nearest: StaticBody3D
	var nearest_distance: float = attack_range
	var forward: Vector3 = -player.global_basis.z
	forward.y = 0.0
	if forward.length_squared() < 0.001:
		forward = Vector3.FORWARD
	else:
		forward = forward.normalized()

	for node: Node in get_tree().get_nodes_in_group(CRATE_GROUP):
		var crate: StaticBody3D = node as StaticBody3D
		if not is_instance_valid(crate) or bool(crate.get_meta("already_hit", false)):
			continue
		var offset: Vector3 = crate.global_position - player.global_position
		var flat_offset: Vector3 = Vector3(offset.x, 0.0, offset.z)
		var distance: float = flat_offset.length()
		if distance >= nearest_distance or absf(offset.y) > 2.1:
			continue
		var forward_distance: float = flat_offset.dot(forward)
		if forward_distance < -0.25 or forward_distance > attack_forward_distance:
			continue
		nearest_distance = distance
		nearest = crate

	if not is_instance_valid(nearest):
		return
	nearest.set_meta("already_hit", true)
	var is_question: bool = bool(nearest.get_meta("question_block", false))
	var reward_is_banana: bool = int(absf(nearest.global_position.z)) % 2 == 0
	var reward_world_position: Vector3 = nearest.global_position + Vector3(0.0, 1.25, 0.0)
	nearest.queue_free()
	if is_question:
		_spawn_bouncing_reward(to_local(reward_world_position), reward_is_banana)

func _spawn_bouncing_reward(pos: Vector3, is_banana: bool) -> void:
	var reward: Area3D = _spawn_collectible(pos, is_banana)
	reward.position.y -= 0.28
	reward.set_meta("bouncing", true)
	var tween: Tween = create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.tween_property(reward, "position:y", pos.y + 0.62, 0.16).set_ease(Tween.EASE_OUT)
	tween.tween_property(reward, "position:y", pos.y + 0.22, 0.18).set_ease(Tween.EASE_IN)
	tween.tween_property(reward, "position:y", pos.y + 0.34, 0.10).set_ease(Tween.EASE_OUT)
	tween.tween_callback(_finish_reward_bounce.bind(reward, pos.y + 0.34))

func _on_player_weapon() -> void:
	if not is_instance_valid(player):
		return
	var forward: Vector3 = -player.global_basis.z
	forward.y = 0.0
	if forward.length_squared() < 0.001:
		forward = Vector3.FORWARD
	else:
		forward = forward.normalized()
	var projectile: Area3D = Area3D.new()
	projectile.name = "MakiEnergySeed"
	projectile.collision_layer = 0
	projectile.collision_mask = 1
	projectile.set_meta("direction", forward)
	projectile.set_meta("life", 1.0)
	var collision: CollisionShape3D = CollisionShape3D.new()
	var shape: SphereShape3D = SphereShape3D.new()
	shape.radius = 0.28
	collision.shape = shape
	projectile.add_child(collision)
	var visual: MeshInstance3D = MeshInstance3D.new()
	var orb: SphereMesh = SphereMesh.new()
	orb.radius = 0.24
	orb.height = 0.48
	visual.mesh = orb
	visual.material_override = _material("coin", Color(1.0, 0.66, 0.045), 0.55)
	projectile.add_child(visual)
	projectile.global_position = player.global_position + Vector3(0.0, 1.05, 0.0) + forward * 1.0
	projectile.body_entered.connect(_on_projectile_body.bind(projectile))
	add_child(projectile)
	_active_projectiles.append(projectile)

func _update_projectiles(delta: float) -> void:
	for index: int in range(_active_projectiles.size() - 1, -1, -1):
		var projectile: Area3D = _active_projectiles[index]
		if not is_instance_valid(projectile):
			_active_projectiles.remove_at(index)
			continue
		var life: float = float(projectile.get_meta("life", 0.0)) - delta
		projectile.set_meta("life", life)
		var direction: Vector3 = projectile.get_meta("direction", Vector3.FORWARD)
		projectile.global_position += direction * 17.0 * delta
		projectile.rotation.y += delta * 8.0
		if life <= 0.0:
			projectile.queue_free()
			_active_projectiles.remove_at(index)

func _on_projectile_body(body: Node3D, projectile: Area3D) -> void:
	if body == player or not is_instance_valid(projectile):
		return
	if body.is_in_group(CRATE_GROUP):
		body.queue_free()
		projectile.queue_free()
		var index: int = _active_projectiles.find(projectile)
		if index >= 0:
			_active_projectiles.remove_at(index)

func _spawn_checkpoint(pos: Vector3) -> void:
	var marker: MeshInstance3D = MeshInstance3D.new()
	marker.name = "CheckpointFlag"
	var pole_mesh: CylinderMesh = CylinderMesh.new()
	pole_mesh.top_radius = 0.055
	pole_mesh.bottom_radius = 0.075
	pole_mesh.height = 2.1
	marker.mesh = pole_mesh
	marker.material_override = _material("checkpoint", Color(0.12, 0.72, 0.24), 0.2)
	marker.position = pos + Vector3(0.0, 1.05, 0.0)
	add_child(marker)

	var flag: MeshInstance3D = MeshInstance3D.new()
	var flag_mesh: BoxMesh = BoxMesh.new()
	flag_mesh.size = Vector3(0.8, 0.42, 0.06)
	flag.mesh = flag_mesh
	flag.material_override = _material("grass_light", Color(0.34, 0.68, 0.16))
	flag.position = pos + Vector3(0.42, 1.78, 0.0)
	add_child(flag)

	var area: Area3D = Area3D.new()
	area.name = "CheckpointArea"
	area.position = pos
	var collision: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(10.0, 2.4, 4.0)
	collision.shape = shape
	area.add_child(collision)
	area.body_entered.connect(_on_checkpoint_body)
	add_child(area)

func _on_checkpoint_body(body: Node3D) -> void:
	if body != player:
		return
	_last_safe_position = Vector3(body.global_position.x, 0.2, body.global_position.z)
	_last_checkpoint_z = body.global_position.z

func _update_progress_checkpoint() -> void:
	var progress: float = -player.global_position.z
	var previous: float = -_last_checkpoint_z
	if progress < previous + 13.0:
		return
	_last_checkpoint_z = player.global_position.z
	_last_safe_position = Vector3(
		clampf(player.global_position.x, -lane_width * 0.5, lane_width * 0.5),
		0.1,
		player.global_position.z
	)

func _respawn_player() -> void:
	if not is_instance_valid(player):
		_respawning = false
		return
	player.velocity = Vector3.ZERO
	player.global_position = _last_safe_position + Vector3(0.0, 0.25, 0.0)
	_respawning = false

func _finish_reward_bounce(reward: Area3D, final_y: float) -> void:
	if not is_instance_valid(reward):
		return
	reward.set_meta("base_y", final_y)
	reward.set_meta("bouncing", false)

func _spawn_grass_detail() -> void:
	var grass_mesh: BoxMesh = BoxMesh.new()
	grass_mesh.size = Vector3(0.055, 0.34, 0.055)
	var grass_material: StandardMaterial3D = StandardMaterial3D.new()
	grass_material.albedo_color = Color(0.35, 0.70, 0.16)
	grass_material.roughness = 1.0
	grass_mesh.material = grass_material
	var multimesh: MultiMesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = grass_mesh
	multimesh.instance_count = 180
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 14027
	for index: int in range(multimesh.instance_count):
		var side: float = -1.0 if index % 2 == 0 else 1.0
		var x: float = side * rng.randf_range(5.15, 5.85)
		var z: float = rng.randf_range(-course_length + 2.0, 7.0)
		var blade: Transform3D = Transform3D.IDENTITY
		blade.origin = Vector3(x, 0.34, z)
		blade = blade.rotated_local(Vector3.UP, rng.randf_range(0.0, TAU))
		blade = blade.scaled(Vector3.ONE * rng.randf_range(0.65, 1.35))
		multimesh.set_instance_transform(index, blade)
	var grass_detail: MultiMeshInstance3D = MultiMeshInstance3D.new()
	grass_detail.name = "PlayableRouteGrassTufts"
	grass_detail.multimesh = multimesh
	grass_detail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(grass_detail)
