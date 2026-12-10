extends CharacterBody3D

@export_enum("car", "sports_car", "motorcycle", "sport_bike", "bicycle", "microbus", "truck", "airplane", "helicopter") var vehicle_type: String = "car"
@export var drive_speed: float = 15.0
@export var reverse_speed: float = 7.0
@export var turn_speed: float = 1.8
@export var acceleration: float = 12.0
@export var gravity: float = 18.0

var _player: CharacterBody3D
var _occupied := false
var _current_speed := 0.0
var _vertical_speed := 0.0
var _is_aircraft := false

func _ready() -> void:
    _player = get_parent().get_node("Player") as CharacterBody3D
    _is_aircraft = vehicle_type == "airplane" or vehicle_type == "helicopter"
    _build_vehicle()

func _physics_process(delta: float) -> void:
    if not _occupied:
        if _player and global_position.distance_to(_player.global_position) < 4.0 and Input.is_action_just_pressed("vehicle_enter"):
            _enter_vehicle()
        return

    var throttle := Input.get_action_strength("vehicle_forward") - Input.get_action_strength("vehicle_back")
    var target_speed := throttle * (drive_speed if throttle >= 0.0 else reverse_speed)
    _current_speed = move_toward(_current_speed, target_speed, acceleration * delta)

    var steering := Input.get_action_strength("vehicle_right") - Input.get_action_strength("vehicle_left")
    if abs(_current_speed) > 0.2:
        rotation.y -= steering * turn_speed * delta * sign(_current_speed)

    var forward := -global_transform.basis.z
    velocity.x = forward.x * _current_speed
    velocity.z = forward.z * _current_speed

    if _is_aircraft:
        var lift := Input.get_action_strength("vehicle_up") - Input.get_action_strength("vehicle_down")
        var lift_power := 9.0 if vehicle_type == "helicopter" else 5.0
        _vertical_speed = move_toward(_vertical_speed, lift * lift_power, 5.0 * delta)
        velocity.y = _vertical_speed
        if vehicle_type == "airplane" and abs(_current_speed) < 5.0:
            velocity.y = minf(velocity.y, 0.0)
    else:
        if not is_on_floor():
            velocity.y -= gravity * delta
        else:
            velocity.y = -0.1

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
    _vertical_speed = 0.0
    _player.global_position = global_position + global_transform.basis.x * 2.5 + Vector3.UP * 0.5
    _player.rotation.y = rotation.y
    _player.visible = true
    _player.set_physics_process(true)
    var player_collision := _player.get_node_or_null("CollisionShape3D") as CollisionShape3D
    if player_collision:
        player_collision.set_deferred("disabled", false)

func _build_vehicle() -> void:
    match vehicle_type:
        "motorcycle":
            _build_two_wheeler(false)
        "sport_bike":
            _build_sport_bike()
        "sports_car":
            _build_sport_car()
        "bicycle":
            _build_two_wheeler(true)
        "microbus":
            _build_box_vehicle("Microbus", Vector3(2.0, 1.9, 4.8), Color(0.86, 0.88, 0.9), true)
        "truck":
            _build_truck()
        "airplane":
            _build_airplane()
        "helicopter":
            _build_helicopter()
        _:
            _build_car()

func _build_sport_car() -> void:
    _build_box_vehicle("SportsCarBody", Vector3(2.0, 0.72, 4.5), Color(0.03, 0.24, 0.78), false)
    _add_box("SportsCarCabin", Vector3(0, 1.05, 0.05), Vector3(1.55, 0.62, 1.9), Color(0.035, 0.08, 0.13))
    _add_box("FrontSplitter", Vector3(0, 0.28, -2.28), Vector3(2.05, 0.12, 0.42), Color(0.025, 0.025, 0.03))
    _add_box("RearSpoiler", Vector3(0, 1.05, 2.0), Vector3(1.8, 0.12, 0.35), Color(0.025, 0.025, 0.03))
    _add_wheels(1.02, 1.48, 0.39)

func _build_sport_bike() -> void:
    _build_two_wheeler(false)
    _add_box("SportBikeFairing", Vector3(0, 1.05, -0.58), Vector3(0.72, 0.58, 0.72), Color(0.82, 0.035, 0.045))
    _add_box("SportBikeWindshield", Vector3(0, 1.43, -0.82), Vector3(0.48, 0.36, 0.08), Color(0.12, 0.2, 0.28))
    _add_box("SportBikeTail", Vector3(0, 1.15, 0.58), Vector3(0.55, 0.32, 0.55), Color(0.82, 0.035, 0.045))

func _build_car() -> void:
    _build_box_vehicle("Car", Vector3(2.0, 1.25, 4.0), Color(0.72, 0.06, 0.045), false)
    _add_box("Cabin", Vector3(0, 1.22, -0.25), Vector3(1.65, 0.78, 2.0), Color(0.08, 0.13, 0.18))
    _add_wheels(1.02, 1.3, 0.38)

func _build_two_wheeler(is_bicycle: bool) -> void:
    var frame_color := Color(0.08, 0.12, 0.16) if is_bicycle else Color(0.78, 0.05, 0.04)
    _add_box("Seat", Vector3(0, 1.0, 0), Vector3(0.42, 0.16, 0.9), Color(0.04, 0.04, 0.045))
    _add_box("Frame", Vector3(0, 0.78, 0), Vector3(0.16, 0.18, 1.45), frame_color)
    _add_box("Handlebar", Vector3(0, 1.25, -0.72), Vector3(0.95, 0.08, 0.08), Color(0.12, 0.12, 0.13))
    for z in [-0.78, 0.78]:
        var wheel := MeshInstance3D.new()
        var mesh := CylinderMesh.new()
        mesh.top_radius = 0.48 if is_bicycle else 0.42
        mesh.bottom_radius = mesh.top_radius
        mesh.height = 0.12
        wheel.mesh = mesh
        wheel.rotation.z = PI * 0.5
        wheel.position = Vector3(0, 0.55, z)
        var mat := StandardMaterial3D.new()
        mat.albedo_color = Color(0.025, 0.025, 0.03)
        wheel.material_override = mat
        add_child(wheel)
    if not is_bicycle:
        _add_box("FuelTank", Vector3(0, 1.15, -0.12), Vector3(0.58, 0.42, 0.72), Color(0.78, 0.05, 0.04))
    _add_collision(Vector3(1.1, 1.2, 2.2))

func _build_truck() -> void:
    _build_box_vehicle("TruckChassis", Vector3(2.2, 1.1, 5.5), Color(0.12, 0.28, 0.58), false)
    _add_box("CargoBox", Vector3(0, 2.0, 0.85), Vector3(2.15, 1.8, 2.9), Color(0.88, 0.89, 0.9))
    _add_box("TruckCab", Vector3(0, 1.55, -1.75), Vector3(2.05, 1.65, 1.65), Color(0.78, 0.82, 0.86))
    _add_wheels(1.12, 1.8, 0.48)

func _build_airplane() -> void:
    _add_box("Fuselage", Vector3(0, 0.2, 0), Vector3(1.3, 1.25, 9.0), Color(0.88, 0.9, 0.92))
    _add_box("Wings", Vector3(0, 0.0, 0), Vector3(12.0, 0.22, 1.65), Color(0.82, 0.84, 0.87))
    _add_box("TailWing", Vector3(0, 0.7, 3.65), Vector3(4.0, 0.16, 0.85), Color(0.82, 0.84, 0.87))
    _add_box("TailFin", Vector3(0, 1.25, 3.7), Vector3(0.18, 1.3, 1.0), Color(0.78, 0.06, 0.08))
    _add_box("Cockpit", Vector3(0, 0.52, -4.0), Vector3(0.95, 0.55, 0.65), Color(0.08, 0.2, 0.28))
    _add_collision(Vector3(12.0, 1.5, 9.0))

func _build_helicopter() -> void:
    _add_box("HeliCabin", Vector3(0, 0.65, 0), Vector3(2.0, 1.55, 3.0), Color(0.12, 0.25, 0.35))
    _add_box("HeliNoseGlass", Vector3(0, 0.85, -1.52), Vector3(1.55, 0.85, 0.12), Color(0.12, 0.28, 0.36))
    _add_box("TailBoom", Vector3(0, 0.75, 2.25), Vector3(0.22, 0.22, 2.6), Color(0.12, 0.25, 0.35))
    _add_box("MainRotor", Vector3(0, 1.65, 0), Vector3(8.0, 0.08, 0.18), Color(0.06, 0.06, 0.07))
    _add_box("TailRotor", Vector3(0.18, 0.8, 3.45), Vector3(0.12, 1.25, 0.12), Color(0.06, 0.06, 0.07))
    _add_collision(Vector3(2.2, 1.8, 5.5))

func _build_box_vehicle(label: String, size: Vector3, tint: Color, tall: bool) -> void:
    _add_box(label, Vector3(0, size.y * 0.5, 0), size, tint)
    _add_collision(size)

func _add_wheels(x_offset: float, z_offset: float, radius: float) -> void:
    for x in [-x_offset, x_offset]:
        for z in [-z_offset, z_offset]:
            var wheel := MeshInstance3D.new()
            var mesh := CylinderMesh.new()
            mesh.top_radius = radius
            mesh.bottom_radius = radius
            mesh.height = 0.22
            wheel.mesh = mesh
            wheel.rotation.z = PI * 0.5
            wheel.position = Vector3(x, radius, z)
            var mat := StandardMaterial3D.new()
            mat.albedo_color = Color(0.035, 0.035, 0.04)
            wheel.material_override = mat
            add_child(wheel)

func _add_collision(size: Vector3) -> void:
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    collision.position = Vector3(0, size.y * 0.5, 0)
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
