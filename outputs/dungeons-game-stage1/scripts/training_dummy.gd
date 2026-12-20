extends StaticBody3D
class_name TrainingDummy

signal destroyed(dummy: TrainingDummy)
@export var max_health := 100
var health := 100
var _flash_left := 0.0
var _material: StandardMaterial3D
var _knockback := Vector3.ZERO

func _ready() -> void:
    add_to_group("damageable")
    health = max_health
    _material = StandardMaterial3D.new()
    _material.albedo_color = Color(0.82, 0.43, 0.22)
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(0.85, 1.4, 0.85)
    mesh.mesh = box
    mesh.position.y = 0.8
    mesh.material_override = _material
    add_child(mesh)
    var shape := CollisionShape3D.new()
    var box_shape := BoxShape3D.new()
    box_shape.size = box.size
    shape.shape = box_shape
    shape.position.y = 0.8
    add_child(shape)

func _process(delta: float) -> void:
    if _flash_left > 0.0:
        _flash_left -= delta
        if _flash_left <= 0.0:
            _material.albedo_color = Color(0.82, 0.43, 0.22)

func take_damage(amount: int, knockback: Vector3 = Vector3.ZERO) -> void:
    health -= amount
    _knockback = knockback
    position += _knockback * 0.045
    _flash_left = 0.12
    _material.albedo_color = Color(1.0, 0.9, 0.55)
    if health <= 0:
        health = max_health
    get_tree().call_group("game", "show_dummy_health", health, max_health)
