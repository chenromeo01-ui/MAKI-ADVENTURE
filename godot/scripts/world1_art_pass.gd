extends Node3D
class_name World1ArtPass

# This scene dressing uses imported GLB assets only. No runtime primitive meshes.
const HOUSE_SCENE: String = "res://assets/models/african_village_house.glb"
const BAOBAB_SCENE: String = "res://assets/models/baobab_tree_lod2.glb"
const ZEBU_SCENE: String = "res://assets/models/zebu_cattle.glb"

@export var scenery_scale: float = 1.0

func _ready() -> void:
	_spawn_imported(HOUSE_SCENE, "House_Foreground_Right", Vector3(12.5, 0.0, -10.5), Vector3.ONE * 3.1, PI)
	_spawn_imported(HOUSE_SCENE, "House_Background_Left", Vector3(-13.5, 0.0, -30.0), Vector3.ONE * 2.2, PI * 0.5)
	_spawn_imported(HOUSE_SCENE, "House_Background_Right", Vector3(17.0, 0.0, -43.0), Vector3.ONE * 1.8, -PI * 0.5)
	_spawn_imported(BAOBAB_SCENE, "Baobab_Landmark", Vector3(15.5, 0.0, -34.0), Vector3.ONE * 1.55, 0.0)
	_spawn_imported(ZEBU_SCENE, "Zebu_Village", Vector3(7.3, 0.0, -25.5), Vector3.ONE * 1.15, PI)

func _spawn_imported(path: String, node_name: String, world_position: Vector3, model_scale: Vector3, yaw: float) -> void:
	if not ResourceLoader.exists(path):
		push_warning("Asset GLB absent: %s. Lance godot/tools/install_3d_assets.ps1 puis recharge le projet." % path)
		return
	var packed: PackedScene = load(path) as PackedScene
	if packed == null:
		push_error("Impossible de charger le modèle GLB : %s" % path)
		return
	var instance: Node = packed.instantiate()
	if not instance is Node3D:
		push_error("La racine du modèle GLB n'est pas Node3D : %s" % path)
		instance.queue_free()
		return
	var model: Node3D = instance as Node3D
	model.name = node_name
	model.position = world_position
	model.scale = model_scale * scenery_scale
	model.rotation.y = yaw
	add_child(model)
