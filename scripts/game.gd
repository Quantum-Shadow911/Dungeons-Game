extends Node3D

const PlayerScript = preload("res://scripts/player_controller.gd")
const CameraScript = preload("res://scripts/follow_camera.gd")
const DummyScript = preload("res://scripts/training_dummy.gd")
var player: PlayerController
var camera_rig: FollowCamera
var ui: CanvasLayer
var health_bar: ProgressBar
var potion_label: Label
var artifact_labels: Array[Label] = []
var feedback_label: Label
var _hitstop_left := 0.0
var _world_time_scale := 1.0

func _ready() -> void:
    add_to_group("game")
    _setup_input()
    _build_world()
    _spawn_player()
    _spawn_dummy(Vector3(3.5, 0, 1.5), Color(0.82, 0.43, 0.22))
    _spawn_dummy(Vector3(-3.0, 0, 3.0), Color(0.75, 0.25, 0.35))
    _spawn_dummy(Vector3(2.0, 0, -4.0), Color(0.42, 0.55, 0.9))
    _build_ui()

func _process(delta: float) -> void:
    if _hitstop_left > 0.0:
        _hitstop_left -= delta
        if _hitstop_left <= 0.0:
            Engine.time_scale = _world_time_scale

func request_hitstop(seconds: float) -> void:
    _world_time_scale = 1.0
    Engine.time_scale = 0.12
    _hitstop_left = seconds * 0.12

func _setup_input() -> void:
    _bind_key("move_forward", KEY_W)
    _bind_key("move_forward", KEY_UP)
    _bind_key("move_back", KEY_S)
    _bind_key("move_back", KEY_DOWN)
    _bind_key("move_left", KEY_A)
    _bind_key("move_left", KEY_LEFT)
    _bind_key("move_right", KEY_D)
    _bind_key("move_right", KEY_RIGHT)
    _bind_key("dodge", KEY_SPACE)
    _bind_key("potion", KEY_Q)
    _bind_key("artifact_1", KEY_1)
    _bind_key("artifact_2", KEY_2)
    _bind_key("artifact_3", KEY_3)
    _bind_mouse("melee", MOUSE_BUTTON_LEFT)
    _bind_mouse("ranged", MOUSE_BUTTON_RIGHT)

func _bind_key(action: String, code: Key) -> void:
    if not InputMap.has_action(action):
        InputMap.add_action(action)
    var event := InputEventKey.new()
    event.physical_keycode = code
    InputMap.action_add_event(action, event)

func _bind_mouse(action: String, button: MouseButton) -> void:
    if not InputMap.has_action(action):
        InputMap.add_action(action)
    var event := InputEventMouseButton.new()
    event.button_index = button
    InputMap.action_add_event(action, event)

func _build_world() -> void:
    var floor := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(28, 24)
    floor.mesh = plane
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.12, 0.16, 0.2)
    floor.material_override = mat
    floor.position.y = -0.08
    add_child(floor)
    var light := DirectionalLight3D.new()
    light.rotation_degrees = Vector3(-52, -35, 0)
    light.light_energy = 1.4
    add_child(light)
    var env := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.48, 0.57, 0.7)
    environment.ambient_light_energy = 0.55
    env.environment = environment
    add_child(env)
    # Simple perimeter blocks make the test space read as a dungeon arena.
    for x in range(-12, 13, 2):
        _wall(Vector3(x, 0.65, -11.5))
        _wall(Vector3(x, 0.65, 11.5))
    for z in range(-10, 11, 2):
        _wall(Vector3(-13.5, 0.65, z))
        _wall(Vector3(13.5, 0.65, z))

func _wall(at: Vector3) -> void:
    var wall := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(1.8, 1.3, 1.8)
    wall.mesh = box
    wall.position = at
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.19, 0.23, 0.29)
    wall.material_override = mat
    add_child(wall)

func _spawn_player() -> void:
    player = PlayerScript.new()
    player.position = Vector3.ZERO
    add_child(player)
    player.health_changed.connect(_on_health_changed)
    player.potion_changed.connect(_on_potion_changed)
    player.attack_feedback.connect(_on_feedback)
    player.cooldown_changed.connect(_on_cooldown)
    camera_rig = CameraScript.new()
    camera_rig.target = player
    camera_rig.position = Vector3(10, 12, 10)
    add_child(camera_rig)
    camera_rig.current = true

func _spawn_dummy(at: Vector3, _tint: Color) -> void:
    var dummy: TrainingDummy = DummyScript.new()
    dummy.position = at
    add_child(dummy)

func _build_ui() -> void:
    ui = CanvasLayer.new()
    add_child(ui)
    var panel := PanelContainer.new()
    panel.position = Vector2(22, 20)
    panel.custom_minimum_size = Vector2(310, 132)
    ui.add_child(panel)
    var stack := VBoxContainer.new()
    panel.add_child(stack)
    var title := Label.new()
    title.text = "DUNGEON TRAINING • STAGE 1"
    title.add_theme_font_size_override("font_size", 17)
    stack.add_child(title)
    health_bar = ProgressBar.new()
    health_bar.max_value = player.max_health
    health_bar.value = player.health
    health_bar.custom_minimum_size.y = 20
    stack.add_child(health_bar)
    potion_label = Label.new()
    stack.add_child(potion_label)
    var hints := Label.new()
    hints.text = "WASD move • Mouse aim • LMB combo • RMB bolt • SPACE dodge • Q potion"
    hints.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    hints.custom_minimum_size.x = 285
    stack.add_child(hints)
    var bottom := HBoxContainer.new()
    bottom.position = Vector2(22, 164)
    ui.add_child(bottom)
    for i in range(3):
        var label := Label.new()
        label.text = "%d  READY" % (i + 1)
        bottom.add_child(label)
        artifact_labels.append(label)
    feedback_label = Label.new()
    feedback_label.position = Vector2(22, 205)
    ui.add_child(feedback_label)
    var center := Label.new()
    center.text = "Training dummies • Finish combo creates hitstop"
    center.position = Vector2(420, 22)
    ui.add_child(center)
    _on_potion_changed(player.potion_count)

func _on_health_changed(current: int, maximum: int) -> void:
    if health_bar:
        health_bar.max_value = maximum
        health_bar.value = current

func _on_potion_changed(count: int) -> void:
    if potion_label:
        potion_label.text = "Healing potions: %d" % count

func _on_feedback(message: String) -> void:
    if feedback_label:
        feedback_label.text = message

func _on_cooldown(slot: int, seconds: float) -> void:
    if slot < artifact_labels.size():
        artifact_labels[slot].text = "%d  READY" % (slot + 1) if seconds <= 0.0 else "%d  %.1fs" % [slot + 1, seconds]

func show_dummy_health(current: int, maximum: int) -> void:
    _on_feedback("DUMMY • %d / %d HP" % [current, maximum])

func spawn_bolt(from: Vector3, to: Vector3) -> void:
    var bolt := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 0.09
    sphere.height = 0.18
    bolt.mesh = sphere
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.55, 0.85, 1.0)
    mat.emission_enabled = true
    mat.emission = Color(0.2, 0.7, 1.0)
    bolt.material_override = mat
    bolt.position = from
    add_child(bolt)
    var tween := create_tween()
    tween.tween_property(bolt, "position", to, 0.12)
    tween.tween_callback(bolt.queue_free)

func spawn_ring(at: Vector3, color: Color) -> void:
    var ring := MeshInstance3D.new()
    var cylinder := CylinderMesh.new()
    cylinder.top_radius = 0.3
    cylinder.bottom_radius = 0.3
    cylinder.height = 0.05
    ring.mesh = cylinder
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.emission_enabled = true
    mat.emission = color
    mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    ring.material_override = mat
    ring.position = at + Vector3.UP * 0.05
    add_child(ring)
    var tween := create_tween()
    tween.tween_property(ring, "scale", Vector3(10, 1, 10), 0.25)
    tween.parallel().tween_property(mat, "albedo_color:a", 0.0, 0.25)
    tween.tween_callback(ring.queue_free)
