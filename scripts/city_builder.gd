extends Node3D

# Mobile-friendly visual pass: cleaner streets, detailed facades, greenery and lighting.
const ROAD := Color(0.105, 0.125, 0.15)
const SIDEWALK := Color(0.58, 0.59, 0.57)
const BUILDING_COLORS := [
    Color(0.78, 0.72, 0.62), Color(0.62, 0.70, 0.76),
    Color(0.78, 0.65, 0.53), Color(0.62, 0.70, 0.61)
]
const WINDOW := Color(0.12, 0.28, 0.38)
const TRIM := Color(0.88, 0.82, 0.68)

func _ready() -> void:
    _build_environment()
    _build_roads()
    _build_districts()
    _build_trees()
    _build_street_lights()
    _build_egyptian_flags()
    _build_billboard()

func _build_environment() -> void:
    var world := WorldEnvironment.new()
    world.name = "CityEnvironment"
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_mat := ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = Color(0.18, 0.43, 0.72)
    sky_mat.sky_horizon_color = Color(0.72, 0.82, 0.91)
    sky_mat.ground_bottom_color = Color(0.16, 0.17, 0.18)
    sky_mat.ground_horizon_color = Color(0.48, 0.50, 0.49)
    sky.sky_material = sky_mat
    env.sky = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    env.ambient_light_energy = 0.72
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.tonemap_exposure = 1.05
    env.fog_enabled = true
    env.fog_light_color = Color(0.62, 0.73, 0.83)
    env.fog_density = 0.0015
    world.environment = env
    add_child(world)

func _build_roads() -> void:
    _add_box("MainRoad", Vector3(0, -0.42, 0), Vector3(80, 0.12, 12), ROAD, false)
    _add_box("CrossRoad", Vector3(0, -0.41, 0), Vector3(12, 0.13, 80), ROAD, false)
    for i in range(-3, 4):
        var z := float(i) * 1.65
        _add_box("LaneDash", Vector3(0, -0.335, z), Vector3(2.2, 0.025, 0.10), Color(0.96, 0.88, 0.62), false)
    for i in range(-3, 4):
        var x := float(i) * 1.65
        _add_box("CrossLaneDash", Vector3(x, -0.33, 0), Vector3(0.10, 0.025, 2.2), Color(0.96, 0.88, 0.62), false)
    _add_box("SidewalkNorth", Vector3(0, -0.28, -7.2), Vector3(80, 0.25, 2.2), SIDEWALK, false)
    _add_box("SidewalkSouth", Vector3(0, -0.28, 7.2), Vector3(80, 0.25, 2.2), SIDEWALK, false)
    _add_box("SidewalkEast", Vector3(7.2, -0.28, 0), Vector3(2.2, 0.25, 80), SIDEWALK, false)
    _add_box("SidewalkWest", Vector3(-7.2, -0.28, 0), Vector3(2.2, 0.25, 80), SIDEWALK, false)
    for i in range(6):
        var offset := float(i) * 0.62 - 1.55
        _add_box("CrosswalkNorth" + str(i), Vector3(offset, -0.32, -5.8), Vector3(0.34, 0.025, 1.25), Color(0.88, 0.89, 0.86), false)
        _add_box("CrosswalkSouth" + str(i), Vector3(offset, -0.32, 5.8), Vector3(0.34, 0.025, 1.25), Color(0.88, 0.89, 0.86), false)

func _build_districts() -> void:
    var lots := [
        Vector3(-18, 0, -18), Vector3(18, 0, -18),
        Vector3(-18, 0, 18), Vector3(18, 0, 18),
        Vector3(-32, 0, -18), Vector3(32, 0, -18),
        Vector3(-32, 0, 18), Vector3(32, 0, 18)
    ]
    var names := ["PoliceStation", "Hospital", "FireStation", "Bank", "Shops", "Apartments", "CityOffice", "Garage"]
    for i in range(lots.size()):
        var lot: Vector3 = lots[i]
        var floors := 3 + (i % 3)
        var height := 4.0 + float(floors) * 2.4
        var size := Vector3(10.0, height, 10.0)
        _add_box(names[i], Vector3(lot.x, height * 0.5 - 0.35, lot.z), size, BUILDING_COLORS[i % BUILDING_COLORS.size()], true)
        _add_box(names[i] + "RoofTrim", Vector3(lot.x, height - 0.28, lot.z), Vector3(10.25, 0.28, 10.25), TRIM, false)
        _add_box(names[i] + "Entrance", Vector3(lot.x, 0.65, lot.z + 5.08), Vector3(2.2, 1.3, 0.16), Color(0.12, 0.19, 0.25), false)
        _add_box(names[i] + "Sign", Vector3(lot.x, 2.0, lot.z + 5.18), Vector3(3.0, 0.42, 0.12), Color(0.08, 0.22, 0.32), false)
        for floor in range(floors):
            var y := 1.8 + float(floor) * 2.35
            for col in range(3):
                var x := lot.x - 3.25 + float(col) * 3.25
                _add_box(names[i] + "WindowF" + str(floor) + "C" + str(col), Vector3(x, y, lot.z + 5.075), Vector3(1.35, 1.15, 0.055), WINDOW, false)
                _add_box(names[i] + "SillF" + str(floor) + "C" + str(col), Vector3(x, y - 0.62, lot.z + 5.12), Vector3(1.5, 0.10, 0.12), TRIM, false)
                _add_box(names[i] + "SideWindowF" + str(floor) + "C" + str(col), Vector3(lot.x + 5.075, y, lot.z - 3.25 + float(col) * 3.25), Vector3(0.055, 1.15, 1.35), WINDOW, false)

func _build_trees() -> void:
    var sites := [Vector3(-12, 0, -10), Vector3(12, 0, -10), Vector3(-12, 0, 10), Vector3(12, 0, 10), Vector3(-26, 0, -10), Vector3(26, 0, 10), Vector3(-26, 0, 10), Vector3(26, 0, -10)]
    for i in range(sites.size()):
        var p: Vector3 = sites[i]
        _add_cylinder("TreeTrunk" + str(i), p + Vector3(0, 1.0, 0), 0.18, 2.0, Color(0.30, 0.17, 0.09))
        _add_sphere("TreeCrown" + str(i), p + Vector3(0, 2.45, 0), 1.05, Color(0.12, 0.38, 0.22))

func _build_street_lights() -> void:
    for x in [-30.0, -10.0, 10.0, 30.0]:
        for z in [-8.7, 8.7]:
            _add_cylinder("StreetLampPole", Vector3(x, 2.0, z), 0.07, 4.0, Color(0.20, 0.23, 0.25))
            _add_box("StreetLampArm", Vector3(x + 0.55, 3.85, z), Vector3(1.1, 0.08, 0.08), Color(0.20, 0.23, 0.25), false)
            _add_box("StreetLampHead", Vector3(x + 1.0, 3.75, z), Vector3(0.42, 0.14, 0.28), Color(1.0, 0.83, 0.48), false)

func _add_box(node_name: String, pos: Vector3, box_size: Vector3, color: Color, solid: bool) -> void:
    var mesh_instance := MeshInstance3D.new()
    mesh_instance.name = node_name + "Mesh"
    var box_mesh := BoxMesh.new()
    box_mesh.size = box_size
    mesh_instance.mesh = box_mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.78
    material.metallic = 0.04
    mesh_instance.material_override = material
    mesh_instance.position = pos
    add_child(mesh_instance)
    if solid:
        var body := StaticBody3D.new()
        body.name = node_name + "Collision"
        body.position = pos
        var collision := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = box_size
        collision.shape = shape
        body.add_child(collision)
        add_child(body)

func _add_cylinder(node_name: String, pos: Vector3, radius: float, height: float, color: Color) -> void:
    var mesh_instance := MeshInstance3D.new()
    mesh_instance.name = node_name
    var mesh := CylinderMesh.new()
    mesh.top_radius = radius
    mesh.bottom_radius = radius
    mesh.height = height
    mesh_instance.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.9
    mesh_instance.material_override = mat
    mesh_instance.position = pos
    add_child(mesh_instance)

func _add_sphere(node_name: String, pos: Vector3, radius: float, color: Color) -> void:
    var mesh_instance := MeshInstance3D.new()
    mesh_instance.name = node_name
    var mesh := SphereMesh.new()
    mesh.radius = radius
    mesh.height = radius * 2.0
    mesh_instance.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.95
    mesh_instance.material_override = mat
    mesh_instance.position = pos
    add_child(mesh_instance)

func _build_egyptian_flags() -> void:
    var sites := [Vector3(-18, 0, -12.7), Vector3(18, 0, -12.7), Vector3(-18, 0, 23.3), Vector3(18, 0, 23.3), Vector3(-32, 0, -12.7), Vector3(32, 0, -12.7)]
    for i in range(sites.size()):
        var site: Vector3 = sites[i]
        _add_cylinder("EgyptFlagPole" + str(i), site + Vector3(0, 1.6, 0), 0.045, 3.2, Color(0.72, 0.74, 0.77))
        _add_box("EgyptFlagRed" + str(i), site + Vector3(0.72, 2.65, 0), Vector3(1.35, 0.3, 0.045), Color(0.82, 0.08, 0.12), false)
        _add_box("EgyptFlagWhite" + str(i), site + Vector3(0.72, 2.35, 0), Vector3(1.35, 0.3, 0.045), Color(0.96, 0.96, 0.92), false)
        _add_box("EgyptFlagBlack" + str(i), site + Vector3(0.72, 2.05, 0), Vector3(1.35, 0.3, 0.045), Color(0.08, 0.08, 0.09), false)

func _build_billboard() -> void:
    _add_box("ABDO_BillboardFrame", Vector3(0, 9.0, -27.0), Vector3(12.0, 7.0, 0.55), Color(0.08, 0.10, 0.14), false)
    _add_box("ABDO_BillboardScreen", Vector3(0, 9.0, -26.68), Vector3(11.5, 6.5, 0.08), Color(0.04, 0.08, 0.13), false)
    var title := Label3D.new()
    title.name = "ABDO_BillboardTitle"
    title.text = "ABDO  |  CITY LIFE"
    title.font_size = 64
    title.modulate = Color(1.0, 0.82, 0.34)
    title.position = Vector3(0, 9.0, -26.58)
    title.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    add_child(title)
    _add_box("ABDO_BillboardSupport", Vector3(0, 2.0, -27.0), Vector3(0.55, 7.0, 0.6), Color(0.25, 0.27, 0.30), false)
