extends CharacterBody3D
class_name PlayerController

signal health_changed(current: int, maximum: int)
signal potion_changed(count: int)
signal cooldown_changed(slot: int, seconds: float)
signal attack_feedback(text: String)

@export var move_speed := 7.0
@export var dodge_speed := 15.0
@export var max_health := 100
@export var melee_damage := 25
@export var arrow_damage := 18
@export var potion_heal := 45
@export var potion_count := 3

var health := 100
var invulnerable := false
var _dodge_left := 0.0
var _attack_lock := 0.0
var _combo_step := 0
var _combo_window := 0.0
var _artifact_left := [0.0, 0.0, 0.0]
var _aim_direction := Vector3.FORWARD
var _hit_flash_left := 0.0
var _body_material: StandardMaterial3D

func _ready() -> void:
    health = max_health
    add_to_group("player")
    _build_visual()
    _build_collision()
    health_changed.emit(health, max_health)
    potion_changed.emit(potion_count)

func _physics_process(delta: float) -> void:
    _tick_timers(delta)
    _read_aim()
    var input := Vector2(
        Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
        Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
    ).normalized()
    var move_dir := Vector3(input.x, 0.0, input.y)
    if _dodge_left > 0.0:
        velocity.x = _aim_direction.x * dodge_speed
        velocity.z = _aim_direction.z * dodge_speed
    else:
        velocity.x = move_dir.x * move_speed
        velocity.z = move_dir.z * move_speed
    velocity.y = 0.0
    move_and_slide()
    if move_dir.length_squared() > 0.01 and _dodge_left <= 0.0:
        _aim_direction = move_dir
    if Input.is_action_just_pressed("dodge"):
        _start_dodge(move_dir)
    if Input.is_action_just_pressed("melee"):
        _melee()
    if Input.is_action_just_pressed("ranged"):
        _shoot_arrow()
    if Input.is_action_just_pressed("potion"):
        _drink_potion()
    for i in range(3):
        if Input.is_action_just_pressed("artifact_%d" % (i + 1)):
            _use_artifact(i)
    _update_flash(delta)

func _tick_timers(delta: float) -> void:
    _dodge_left = maxf(0.0, _dodge_left - delta)
    if _dodge_left == 0.0:
        invulnerable = false
    _attack_lock = maxf(0.0, _attack_lock - delta)
    _combo_window = maxf(0.0, _combo_window - delta)
    for i in range(3):
        if _artifact_left[i] > 0.0:
            _artifact_left[i] = maxf(0.0, _artifact_left[i] - delta)
            cooldown_changed.emit(i, _artifact_left[i])

func _read_aim() -> void:
    var camera := get_viewport().get_camera_3d()
    if camera == null:
        return
    var mouse := get_viewport().get_mouse_position()
    var origin := camera.project_ray_origin(mouse)
    var normal := camera.project_ray_normal(mouse)
    if absf(normal.y) < 0.001:
        return
    var point := origin + normal * ((global_position.y - origin.y) / normal.y)
    var direction := point - global_position
    direction.y = 0.0
    if direction.length_squared() > 0.05:
        _aim_direction = direction.normalized()

func _start_dodge(move_dir: Vector3) -> void:
    if _dodge_left > 0.0:
        return
    if move_dir.length_squared() > 0.01:
        _aim_direction = move_dir.normalized()
    _dodge_left = 0.42
    invulnerable = true
    attack_feedback.emit("DODGE • i-frames")

func _melee() -> void:
    if _attack_lock > 0.0:
        return
    _combo_step = (_combo_step % 3) + 1 if _combo_window > 0.0 else 1
    _combo_window = 0.72
    _attack_lock = 0.28
    var radius := 2.2
    var center := global_position + _aim_direction * 1.35
    var hit_count := 0
    for target in get_tree().get_nodes_in_group("damageable"):
        if target == self or not target.has_method("take_damage"):
            continue
        var offset: Vector3 = target.global_position - center
        offset.y = 0.0
        if offset.length() <= radius and _aim_direction.dot(offset.normalized()) > -0.15:
            target.take_damage(melee_damage + (_combo_step - 1) * 5, _aim_direction * (5.0 + _combo_step))
            hit_count += 1
    attack_feedback.emit("MELEE %d • %d hit" % [_combo_step, hit_count])
    if hit_count > 0 and _combo_step == 3:
        get_tree().call_group("game", "request_hitstop", 0.07)

func _shoot_arrow() -> void:
    if _attack_lock > 0.0:
        return
    _attack_lock = 0.55
    var best: Node3D = null
    var best_distance := 14.0
    for target in get_tree().get_nodes_in_group("damageable"):
        if target == self or not target.has_method("take_damage"):
            continue
        var offset: Vector3 = target.global_position - global_position
        offset.y = 0.0
        var distance := offset.length()
        if distance <= best_distance and _aim_direction.dot(offset.normalized()) > 0.72:
            best = target
            best_distance = distance
    if best != null:
        best.take_damage(arrow_damage, _aim_direction * 3.5)
        attack_feedback.emit("BOLT • hit")
        get_tree().call_group("game", "spawn_bolt", global_position + Vector3.UP, best.global_position + Vector3.UP)
    else:
        attack_feedback.emit("BOLT • miss")
        get_tree().call_group("game", "spawn_bolt", global_position + Vector3.UP, global_position + _aim_direction * 8.0 + Vector3.UP)

func _use_artifact(slot: int) -> void:
    if _artifact_left[slot] > 0.0:
        return
    var cooldowns := [8.0, 12.0, 15.0]
    _artifact_left[slot] = cooldowns[slot]
    cooldown_changed.emit(slot, cooldowns[slot])
    match slot:
        0:
            for target in _targets_in_radius(4.0):
                target.take_damage(32, (target.global_position - global_position).normalized() * 8.0)
            attack_feedback.emit("SHOCKWAVE")
            get_tree().call_group("game", "spawn_ring", global_position, Color(0.25, 0.85, 1.0))
        1:
            health = mini(max_health, health + 35)
            health_changed.emit(health, max_health)
            attack_feedback.emit("HEALING PULSE +35")
            get_tree().call_group("game", "spawn_ring", global_position, Color(0.35, 1.0, 0.55))
        2:
            for target in _targets_in_radius(10.0):
                target.take_damage(42, _aim_direction * 4.0)
            attack_feedback.emit("ARCANE BURST")
            get_tree().call_group("game", "spawn_ring", global_position, Color(0.8, 0.45, 1.0))

func _targets_in_radius(radius: float) -> Array:
    var found: Array = []
    for target in get_tree().get_nodes_in_group("damageable"):
        if target != self and target.has_method("take_damage") and target.global_position.distance_to(global_position) <= radius:
            found.append(target)
    return found

func take_damage(amount: int) -> void:
    if invulnerable:
        attack_feedback.emit("DODGE • avoided")
        return
    health = maxi(0, health - amount)
    health_changed.emit(health, max_health)
    _hit_flash_left = 0.16
    _body_material.albedo_color = Color(1.0, 0.22, 0.18)
    attack_feedback.emit("HIT • -%d" % amount)
    if health == 0:
        health = max_health
        health_changed.emit(health, max_health)
        global_position = Vector3.ZERO
        attack_feedback.emit("RESPAWN • training reset")

func _drink_potion() -> void:
    if potion_count <= 0 or health >= max_health:
        attack_feedback.emit("POTION • unavailable")
        return
    potion_count -= 1
    health = mini(max_health, health + potion_heal)
    potion_changed.emit(potion_count)
    health_changed.emit(health, max_health)
    attack_feedback.emit("POTION • +%d" % potion_heal)

func _update_flash(delta: float) -> void:
    if _hit_flash_left > 0.0:
        _hit_flash_left -= delta
        if _hit_flash_left <= 0.0:
            _body_material.albedo_color = Color(0.22, 0.72, 0.95)

func _build_collision() -> void:
    var shape := CapsuleShape3D.new()
    shape.radius = 0.48
    shape.height = 1.45
    var collision := CollisionShape3D.new()
    collision.shape = shape
    collision.position.y = 0.9
    add_child(collision)

func _build_visual() -> void:
    _body_material = StandardMaterial3D.new()
    _body_material.albedo_color = Color(0.22, 0.72, 0.95)
    var mesh := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.48
    capsule.height = 1.45
    mesh.mesh = capsule
    mesh.position.y = 0.9
    mesh.material_override = _body_material
    add_child(mesh)
