extends CharacterBody3D

@export var walk_speed: float = 5.0
@export var sprint_speed: float = 8.0
@export var acceleration: float = 18.0
@export var jump_velocity: float = 4.5
@export var gravity: float = 18.0
@export var look_sensitivity: float = 0.004
@export var max_health: float = 100.0
@export var max_armor: float = 100.0
@onready var camera_pivot: Node3D = $CameraPivot

var health: float = 100.0
var armor: float = 35.0
var _touch_look_active := false
var _camera_shake := 0.0
var _action_cooldown := 0.0
var _health_label: Label
var _damage_flash: ColorRect
var _action_label: Label

func _ready() -> void:
    add_to_group("player")
    health = max_health
    _build_combat_hud()
    _refresh_combat_hud()

func _process(delta: float) -> void:
    _action_cooldown = maxf(0.0, _action_cooldown - delta)
    if _camera_shake > 0.0:
        _camera_shake = maxf(0.0, _camera_shake - delta * 2.8)
        camera_pivot.position.x = randf_range(-_camera_shake, _camera_shake) * 0.08
        camera_pivot.position.y = 1.5 + randf_range(-_camera_shake, _camera_shake) * 0.06
    else:
        camera_pivot.position = camera_pivot.position.lerp(Vector3(0, 1.5, 0), minf(1.0, delta * 12.0))

func _build_combat_hud() -> void:
    var layer := CanvasLayer.new()
    layer.name = "CombatHUD"
    add_child(layer)

    _damage_flash = ColorRect.new()
    _damage_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _damage_flash.color = Color(0.72, 0.02, 0.02, 0.0)
    _damage_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
    layer.add_child(_damage_flash)

    _health_label = Label.new()
    _health_label.position = Vector2(18, 155)
    _health_label.add_theme_font_size_override("font_size", 20)
    layer.add_child(_health_label)

    _action_label = Label.new()
    _action_label.position = Vector2(18, 188)
    _action_label.add_theme_font_size_override("font_size", 16)
    _action_label.text = "نظام الأكشن: جاهز"
    layer.add_child(_action_label)

func _refresh_combat_hud() -> void:
    if is_instance_valid(_health_label):
        _health_label.text = "الصحة: %d%%  |  الدرع: %d%%" % [roundi(health), roundi(armor)]

func take_damage(amount: float) -> void:
    if amount <= 0.0 or health <= 0.0:
        return
    var remaining := amount
    var absorbed := minf(armor, remaining * 0.65)
    armor = maxf(0.0, armor - absorbed)
    remaining -= absorbed
    health = maxf(0.0, health - remaining)
    _camera_shake = 1.0
    _damage_flash.color = Color(0.72, 0.02, 0.02, 0.28)
    var tween := create_tween()
    tween.tween_property(_damage_flash, "color", Color(0.72, 0.02, 0.02, 0.0), 0.32)
    _refresh_combat_hud()
    if health <= 0.0:
        _action_label.text = "تم إغماؤك داخل اللعبة — ارجع للمستشفى"
    else:
        _action_label.text = "تلقيت ضررًا — ابحث عن مكان آمن"

func heal_player(amount: float) -> void:
    health = minf(max_health, health + maxf(0.0, amount))
    _refresh_combat_hud()

func restore_armor(amount: float) -> void:
    armor = minf(max_armor, armor + maxf(0.0, amount))
    _refresh_combat_hud()

# Fictional arcade interaction: a short-range visual pulse, not a real weapon simulator.
func perform_arcade_action() -> void:
    if _action_cooldown > 0.0 or health <= 0.0:
        return
    _action_cooldown = 0.65
    _action_label.text = "تأثير أكشن — إعادة التجهيز..."
    var camera := get_node_or_null("CameraPivot/SpringArm3D/Camera3D") as Camera3D
    if not is_instance_valid(camera):
        return
    var origin := camera.global_position
    var finish := origin + (-camera.global_transform.basis.z * 24.0)
    var query := PhysicsRayQueryParameters3D.create(origin, finish)
    query.exclude = [get_rid()]
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    if not hit.is_empty():
        var collider: Object = hit.get("collider")
        if is_instance_valid(collider) and collider.has_method("take_arcade_hit"):
            collider.call("take_arcade_hit", 25.0)
        _spawn_impact_spark(hit.get("position", finish))
    await get_tree().create_timer(0.65).timeout
    if is_instance_valid(_action_label):
        _action_label.text = "نظام الأكشن: جاهز"

func _spawn_impact_spark(at_position: Vector3) -> void:
    var spark := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radius = 0.12
    mesh.height = 0.24
    spark.mesh = mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(1.0, 0.72, 0.18)
    material.emission_enabled = true
    material.emission = Color(1.0, 0.42, 0.08)
    spark.material_override = material
    get_tree().current_scene.add_child(spark)
    spark.global_position = at_position
    var tween := create_tween()
    tween.tween_property(spark, "scale", Vector3(2.4, 2.4, 2.4), 0.12)
    tween.tween_callback(spark.queue_free)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        _touch_look_active = event.pressed and event.position.x > get_viewport().size.x * 0.42
    elif event is InputEventScreenDrag and _touch_look_active:
        _rotate_camera(event.relative)
    elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
        _rotate_camera(event.relative)

func _rotate_camera(relative: Vector2) -> void:
    camera_pivot.rotation.y -= relative.x * look_sensitivity
    camera_pivot.rotation.x = clamp(camera_pivot.rotation.x - relative.y * look_sensitivity, -0.85, -0.12)

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta
    var input_2d := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var camera_basis := camera_pivot.global_transform.basis
    var forward := -camera_basis.z
    var right := camera_basis.x
    forward.y = 0.0
    right.y = 0.0
    forward = forward.normalized()
    right = right.normalized()
    var direction := (right * input_2d.x + forward * -input_2d.y).normalized()
    var speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
    if health <= 0.0:
        direction = Vector3.ZERO
        speed = 0.0
    if direction.length_squared() > 0.001:
        velocity.x = move_toward(velocity.x, direction.x * speed, acceleration * delta)
        velocity.z = move_toward(velocity.z, direction.z * speed, acceleration * delta)
        var target_yaw := atan2(direction.x, direction.z)
        rotation.y = lerp_angle(rotation.y, target_yaw, min(1.0, 10.0 * delta))
    else:
        velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
        velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)
    if Input.is_action_just_pressed("jump") and is_on_floor() and health > 0.0:
        velocity.y = jump_velocity
    move_and_slide()
