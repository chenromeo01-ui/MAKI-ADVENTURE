extends Node3D
class_name MakiRig3D

# Real imported lemur model. The source GLB is static; this adapter preserves
# the gameplay animation API until the final custom rigged Maki is authored.
const MAKI_MODEL_PATH: String = "res://assets/models/cartoon_lemur.glb"

@export var model_scale: float = 0.92
var _model: Node3D
var _walk_time: float = 0.0
var _attack_timer: float = 0.0
var _base_position: Vector3 = Vector3.ZERO
var _base_rotation: Vector3 = Vector3.ZERO

func _ready() -> void:
	if not ResourceLoader.exists(MAKI_MODEL_PATH):
		push_warning("Modèle Maki absent : %s. Lance godot/tools/install_3d_assets.ps1." % MAKI_MODEL_PATH)
		return
	var packed: PackedScene = load(MAKI_MODEL_PATH) as PackedScene
	if packed == null:
		push_error("Le modèle GLB de Maki n'a pas pu être importé.")
		return
	var instance: Node = packed.instantiate()
	if not instance is Node3D:
		push_error("La racine du modèle Maki doit être Node3D.")
		instance.queue_free()
		return
	_model = instance as Node3D
	_model.name = "ImportedCartoonLemur"
	_model.scale = Vector3.ONE * model_scale
	_model.position = Vector3(0.0, -0.92, 0.0)
	add_child(_model)
	_base_position = _model.position
	_base_rotation = _model.rotation

func update_anim(speed_ratio: float, on_floor: bool, delta: float) -> void:
	if not is_instance_valid(_model):
		return
	_walk_time += delta * (8.0 if speed_ratio > 0.08 else 2.0)
	var movement: float = clampf(speed_ratio, 0.0, 1.5)
	var bob: float = absf(sin(_walk_time * 2.0)) * 0.045 * movement if on_floor else 0.0
	_model.position = _base_position + Vector3(0.0, bob, 0.0)
	_model.rotation.z = sin(_walk_time) * 0.035 * movement if on_floor else 0.0
	if _attack_timer > 0.0:
		_attack_timer = maxf(_attack_timer - delta, 0.0)
		_model.rotation.x = -0.12
	else:
		_model.rotation.x = lerpf(_model.rotation.x, _base_rotation.x, 10.0 * delta)

func play_attack() -> void:
	_attack_timer = 0.22
