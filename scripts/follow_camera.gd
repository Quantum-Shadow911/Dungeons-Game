extends Camera3D
class_name FollowCamera

@export var follow_speed := 7.5
@export var follow_offset := Vector3(10.0, 12.0, 10.0)
var target: Node3D

func _process(delta: float) -> void:
    if not is_instance_valid(target):
        return
    var desired := target.global_position + follow_offset
    global_position = global_position.lerp(desired, 1.0 - exp(-follow_speed * delta))
    look_at(target.global_position + Vector3.UP * 0.5, Vector3.UP)
