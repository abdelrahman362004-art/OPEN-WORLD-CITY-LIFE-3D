extends CharacterBody3D

@export var walk_speed: float = 5.0
@export var sprint_speed: float = 8.0
@export var acceleration: float = 18.0
@export var jump_velocity: float = 4.5
@export var gravity: float = 18.0
@export var look_sensitivity: float = 0.004
@onready var camera_pivot: Node3D = $CameraPivot
var _touch_look_active := false

func _input(event: InputEvent) -> void:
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
    if direction.length_squared() > 0.001:
        velocity.x = move_toward(velocity.x, direction.x * speed, acceleration * delta)
        velocity.z = move_toward(velocity.z, direction.z * speed, acceleration * delta)
        var target_yaw := atan2(direction.x, direction.z)
        rotation.y = lerp_angle(rotation.y, target_yaw, min(1.0, 10.0 * delta))
    else:
        velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
        velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)
    if Input.is_action_just_pressed("jump") and is_on_floor():
        velocity.y = jump_velocity
    move_and_slide()
