extends Node3D
# Lightweight mobile-friendly city ambience: day/night, weather, traffic lights and pedestrians.
@export var cycle_seconds: float = 240.0
var _elapsed := 0.0
var _sun: DirectionalLight3D
var _weather_timer := 0.0
var _rain_active := false
var _weather_label: Label3D
var _pedestrians: Array[Node3D] = []
var _player: Node3D
var _gps_label: Label

func _ready() -> void:
    _sun = get_parent().get_node_or_null("DirectionalLight3D") as DirectionalLight3D
    _player = get_parent().get_node_or_null("Player") as Node3D
    var hud := CanvasLayer.new()
    add_child(hud)
    _gps_label = Label.new()
    _gps_label.position = Vector2(18, 120)
    _gps_label.add_theme_font_size_override("font_size", 18)
    hud.add_child(_gps_label)
    _build_traffic_lights()
    _build_pedestrians()
    _build_weather_marker()\n    _build_arcade_targets()

func _process(delta: float) -> void:
    _elapsed = fmod(_elapsed + delta, cycle_seconds)
    if is_instance_valid(_gps_label) and is_instance_valid(_player):
        var p := _player.global_position
        _gps_label.text = "GPS | X: " + str(snappedf(p.x, 0.1)) + "  Z: " + str(snappedf(p.z, 0.1))
    var phase := _elapsed / cycle_seconds
    var daylight := maxf(0.12, sin(phase * TAU - PI * 0.5) * 0.5 + 0.5)
    if is_instance_valid(_sun):
        _sun.rotation.x = lerp(-0.15, -2.8, phase)
        _sun.light_energy = 0.18 + daylight * 1.05
    _weather_timer += delta
    if _weather_timer >= 55.0:
        _weather_timer = 0.0
        _rain_active = not _rain_active
        if is_instance_valid(_weather_label):
            _weather_label.text = "الطقس: " + ("ممطر" if _rain_active else "صحو")

    for i in range(_pedestrians.size()):
        var person := _pedestrians[i]
        if is_instance_valid(person):
            person.position.x += sin(_elapsed * 0.35 + float(i)) * delta * 0.8
            person.position.z += cos(_elapsed * 0.28 + float(i)) * delta * 0.55

func _build_weather_marker() -> void:
    _weather_label = Label3D.new()
    _weather_label.text = "الطقس: صحو"
    _weather_label.position = Vector3(0, 5.0, 12.0)
    _weather_label.font_size = 32
    add_child(_weather_label)

func _build_traffic_lights() -> void:
    for x in [-8.0, 8.0]:
        for z in [-8.0, 8.0]:
            var pole := MeshInstance3D.new()
            var pole_mesh := CylinderMesh.new()
            pole_mesh.top_radius = 0.08
            pole_mesh.bottom_radius = 0.1
            pole_mesh.height = 4.2
            pole.mesh = pole_mesh
            pole.position = Vector3(x, 2.1, z)
            add_child(pole)
            var housing := MeshInstance3D.new()
            var housing_mesh := BoxMesh.new()
            housing_mesh.size = Vector3(0.48, 1.25, 0.38)
            housing.mesh = housing_mesh
            housing.position = Vector3(x, 3.7, z)
            var mat := StandardMaterial3D.new()
            mat.albedo_color = Color(0.08, 0.08, 0.08)
            housing.material_override = mat
            add_child(housing)
            for j in range(3):
                var lamp := MeshInstance3D.new()
                var lamp_mesh := SphereMesh.new()
                lamp_mesh.radius = 0.13
                lamp_mesh.height = 0.26
                lamp.mesh = lamp_mesh
                lamp.position = Vector3(x, 4.12 - float(j) * 0.4, z - 0.22)
                var lamp_mat := StandardMaterial3D.new()
                lamp_mat.albedo_color = [Color(0.9, 0.08, 0.06), Color(0.95, 0.65, 0.08), Color(0.08, 0.8, 0.18)][j]
                lamp.material_override = lamp_mat
                add_child(lamp)

func _build_pedestrians() -> void:
    var colors := [Color(0.12, 0.22, 0.42), Color(0.55, 0.18, 0.12), Color(0.18, 0.35, 0.22), Color(0.65, 0.55, 0.38)]
    for i in range(8):
        var person := Node3D.new()
        person.position = Vector3(-12.0 + float(i) * 3.2, 0.0, 11.0 + float(i % 2) * 2.0)
        var body := MeshInstance3D.new()
        var body_mesh := CapsuleMesh.new()
        body_mesh.radius = 0.28
        body_mesh.height = 1.25
        body.mesh = body_mesh
        body.position.y = 0.85
        var body_mat := StandardMaterial3D.new()
        body_mat.albedo_color = colors[i % colors.size()]
        body.material_override = body_mat
        person.add_child(body)
        var head := MeshInstance3D.new()
        var head_mesh := SphereMesh.new()
        head_mesh.radius = 0.2
        head_mesh.height = 0.4
        head.mesh = head_mesh
        head.position.y = 1.58
        person.add_child(head)
        add_child(person)
        _pedestrians.append(person)

func _build_arcade_targets() -> void:
    var target_script := load("res://scripts/arcade_target.gd")
    if target_script == null:
        return
    for spot in [Vector3(0, 0, -18), Vector3(5, 0, -18), Vector3(-5, 0, -18)]:
        var target := StaticBody3D.new()
        target.set_script(target_script)
        target.position = spot
        get_parent().add_child(target)
