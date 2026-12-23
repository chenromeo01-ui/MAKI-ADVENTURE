extends Area3D
class_name MakiCollectible3D

@export_enum("akondro", "ariary") var kind := "akondro"
var _time := 0.0

func _ready() -> void:
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 0.72
	shape.shape = sphere
	add_child(shape)
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	_time += delta
	rotation.y += delta * 1.8
	position.y += sin(_time * 2.0) * delta * 0.12

func _on_body_entered(body: Node3D) -> void:
	if body.has_method("add_collectible"):
		body.add_collectible(kind)
		queue_free()
