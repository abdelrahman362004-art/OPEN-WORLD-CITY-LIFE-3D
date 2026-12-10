extends CharacterBody3D

@export var drive_speed: float = 15.0
@export var reverse_speed: float = 7.0
@export var turn_speed: float = 1.8
@export var acceleration: float = 12.0
@export var gravity: float = 18.0

var _player: CharacterBody3D
var _occupied := false
var _current_speed := 0.0

func _ready() -> void:
    _player = get_parent().get_node("Player") as CharacterBody3D
    _build_car()

func _physics_process(delta: float) -> void:
    if not _occupied:
        if _player and global_position.distance_to(_player.global_position) < 3.2 and Input.is_action_just_pressed("vehicle_enter"):
            _enter_vehicle()
        return

    if not is_on_floor():
        velocity.y -= gravity * delta
    var throttle := Input.get_action_strength("vehicle_forward") - Input.get_action_strength("vehicle_back")
    var target_speed := throttle * (drive_speed if throttle >= 0.0 else reverse_speed)
    _current_speed = move_toward(_current_speed, target_speed, acceleration * delta)

    var steering := Input.get_action_strength("vehicle_right") - Input.get_action_strength("vehicle_left")
    if abs(_current_speed) > 0.2:
        rotation.y -= steering * turn_speed * delta * sign(_current_speed)

    var forward := -global_transform.basis.z
    velocity.x = forward.x * _current_speed
    velocity.z = forward.z * _current_speed
    move_and_slide()

    if Input.is_action_just_pressed("vehicle_enter"):
        _exit_vehicle()

func _enter_vehicle() -> void:
    _occupied = true
    _player.visible = false
    _player.set_physics_process(false)
    var player_collision := _player.get_node_or_null("CollisionShape3D") as CollisionShape3D
    if player_collision:
        player_collision.set_deferred("disabled", true)

func _exit_vehicle() -> void:
    _occupied = false
    _current_speed = 0.0
    _player.global_position = global_position + global_transform.basis.x * 2.0 + Vector3.UP * 0.15
    _player.rotation.y = rotation.y
    _player.visible = true
    _player.set_physics_process(true)
    var player_collision := _player.get_node_or_null("CollisionShape3D") as CollisionShape3D
    if player_collision:
        player_collision.set_deferred("disabled", false)

func _build_car() -> void:
    _add_box("CarBody", Vector3(0, 0.65, 0), Vector3(2.0, 0.65, 4.0), Color(0.72, 0.06, 0.045))
    _add_box("Cabin", Vector3(0, 1.22, -0.25), Vector3(1.65, 0.78, 2.0), Color(0.08, 0.13, 0.18))
    _add_box("FrontGlass", Vector3(0, 1.26, -1.28), Vector3(1.42, 0.55, 0.08), Color(0.18, 0.28, 0.34))
    _add_box("RearGlass", Vector3(0, 1.26, 0.78), Vector3(1.42, 0.55, 0.08), Color(0.18, 0.28, 0.34))
    _add_box("FrontBumper", Vector3(0, 0.42, -2.03), Vector3(1.9, 0.22, 0.16), Color(0.12, 0.12, 0.13))
    _add_box("RearBumper", Vector3(0, 0.42, 2.03), Vector3(1.9, 0.22, 0.16), Color(0.12, 0.12, 0.13))
    for x in [-1.02, 1.02]:
        for z in [-1.3, 1.3]:
            var wheel := MeshInstance3D.new()
            wheel.name = "Wheel"
            var cylinder := CylinderMesh.new()
            cylinder.top_radius = 0.38
            cylinder.bottom_radius = 0.38
            cylinder.height = 0.22
            wheel.mesh = cylinder
            wheel.rotation.z = PI * 0.5
            wheel.position = Vector3(x, 0.38, z)
            var tire := StandardMaterial3D.new()
            tire.albedo_color = Color(0.035, 0.035, 0.04)
            wheel.material_override = tire
            add_child(wheel)

    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(2.0, 1.25, 4.0)
    collision.shape = shape
    collision.position = Vector3(0, 0.7, 0)
    add_child(collision)

func _add_box(part_name: String, pos: Vector3, dimensions: Vector3, tint: Color) -> void:
    var part := MeshInstance3D.new()
    part.name = part_name
    var mesh := BoxMesh.new()
    mesh.size = dimensions
    part.mesh = mesh
    part.position = pos
    var material := StandardMaterial3D.new()
    material.albedo_color = tint
    material.roughness = 0.42
    part.material_override = material
    add_child(part)
