extends Node3D

# Procedural starter city: simple low-poly blocks designed for mobile performance.
const ROAD_MATERIAL := Color(0.12, 0.14, 0.16)
const SIDEWALK_MATERIAL := Color(0.42, 0.44, 0.45)
const BUILDING_COLORS := [
    Color(0.72, 0.70, 0.65),
    Color(0.58, 0.64, 0.70),
    Color(0.72, 0.62, 0.52),
    Color(0.55, 0.62, 0.56)
]

func _ready() -> void:
    _build_roads()
    _build_districts()
    _build_egyptian_flags()
    _build_billboard()

func _build_roads() -> void:
    _add_box("MainRoad", Vector3(0, -0.42, 0), Vector3(80, 0.12, 12), ROAD_MATERIAL, false)
    _add_box("CrossRoad", Vector3(0, -0.41, 0), Vector3(12, 0.13, 80), ROAD_MATERIAL, false)
    for i in range(-3, 4):
        var z := float(i) * 10.0
        _add_box("RoadMark", Vector3(0, -0.34, z), Vector3(3.0, 0.025, 0.18), Color(0.92, 0.88, 0.68), false)
    _add_box("SidewalkNorth", Vector3(0, -0.28, -7.2), Vector3(80, 0.25, 2.2), SIDEWALK_MATERIAL, false)
    _add_box("SidewalkSouth", Vector3(0, -0.28, 7.2), Vector3(80, 0.25, 2.2), SIDEWALK_MATERIAL, false)
    _add_box("SidewalkEast", Vector3(7.2, -0.28, 0), Vector3(2.2, 0.25, 80), SIDEWALK_MATERIAL, false)
    _add_box("SidewalkWest", Vector3(-7.2, -0.28, 0), Vector3(2.2, 0.25, 80), SIDEWALK_MATERIAL, false)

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
        var height := 7.0 + float((i * 3) % 5) * 2.0
        var size := Vector3(10.0, height, 10.0)
        var color: Color = BUILDING_COLORS[i % BUILDING_COLORS.size()]
        _add_box(names[i], Vector3(lot.x, height * 0.5 - 0.35, lot.z), size, color, true)
        _add_box(names[i] + "Entrance", Vector3(lot.x, 0.65, lot.z + 5.08), Vector3(2.2, 1.3, 0.16), Color(0.18, 0.22, 0.26), false)

func _add_box(node_name: String, pos: Vector3, box_size: Vector3, color: Color, solid: bool) -> void:
    var mesh_instance := MeshInstance3D.new()
    mesh_instance.name = node_name + "Mesh"
    var box_mesh := BoxMesh.new()
    box_mesh.size = box_size
    mesh_instance.mesh = box_mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.86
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


func _build_egyptian_flags() -> void:
    # Every decorative flag in the city uses the Egyptian red-white-black tricolor.
    var flag_sites := [
        Vector3(-18, 0, -12.7),
        Vector3(18, 0, -12.7),
        Vector3(-18, 0, 23.3),
        Vector3(18, 0, 23.3),
        Vector3(-32, 0, -12.7),
        Vector3(32, 0, -12.7)
    ]
    for i in range(flag_sites.size()):
        _add_egyptian_flag(flag_sites[i], i)

func _add_egyptian_flag(site: Vector3, index: int) -> void:
    var pole := MeshInstance3D.new()
    pole.name = "EgyptFlagPole" + str(index)
    var pole_mesh := CylinderMesh.new()
    pole_mesh.top_radius = 0.035
    pole_mesh.bottom_radius = 0.05
    pole_mesh.height = 3.2
    pole.mesh = pole_mesh
    var pole_material := StandardMaterial3D.new()
    pole_material.albedo_color = Color(0.72, 0.74, 0.77)
    pole.material_override = pole_material
    pole.position = site + Vector3(0, 1.6, 0)
    add_child(pole)

    _add_flag_stripe("EgyptFlagRed" + str(index), site + Vector3(0.72, 2.65, 0), Color(0.82, 0.08, 0.12))
    _add_flag_stripe("EgyptFlagWhite" + str(index), site + Vector3(0.72, 2.35, 0), Color(0.96, 0.96, 0.92))
    _add_flag_stripe("EgyptFlagBlack" + str(index), site + Vector3(0.72, 2.05, 0), Color(0.08, 0.08, 0.09))

    var emblem := MeshInstance3D.new()
    emblem.name = "EgyptFlagGoldenEmblem" + str(index)
    var emblem_mesh := SphereMesh.new()
    emblem_mesh.radius = 0.09
    emblem_mesh.height = 0.12
    emblem.mesh = emblem_mesh
    var gold := StandardMaterial3D.new()
    gold.albedo_color = Color(0.78, 0.58, 0.18)
    emblem.material_override = gold
    emblem.position = site + Vector3(0.72, 2.35, -0.075)
    add_child(emblem)

func _add_flag_stripe(node_name: String, pos: Vector3, color: Color) -> void:
    var stripe := MeshInstance3D.new()
    stripe.name = node_name
    var stripe_mesh := BoxMesh.new()
    stripe_mesh.size = Vector3(1.35, 0.3, 0.045)
    stripe.mesh = stripe_mesh
    var stripe_material := StandardMaterial3D.new()
    stripe_material.albedo_color = color
    stripe_material.roughness = 0.9
    stripe.material_override = stripe_material
    stripe.position = pos
    add_child(stripe)


func _build_billboard() -> void:
    # Large plaza billboard placeholder. The supplied photo still needs to be imported
    # into the Godot project as a texture before it can appear on this surface.
    var base := MeshInstance3D.new()
    base.name = "ABDO_BillboardFrame"
    var frame_mesh := BoxMesh.new()
    frame_mesh.size = Vector3(12.0, 7.0, 0.55)
    base.mesh = frame_mesh
    var frame_mat := StandardMaterial3D.new()
    frame_mat.albedo_color = Color(0.10, 0.12, 0.15)
    frame_mat.metallic = 0.55
    base.material_override = frame_mat
    base.position = Vector3(0, 9.0, -27.0)
    add_child(base)

    var screen := MeshInstance3D.new()
    screen.name = "ABDO_BillboardScreen"
    var screen_mesh := BoxMesh.new()
    screen_mesh.size = Vector3(11.5, 6.5, 0.08)
    screen.mesh = screen_mesh
    var screen_mat := StandardMaterial3D.new()
    screen_mat.albedo_color = Color(0.06, 0.08, 0.11)
    screen_mat.emission_enabled = true
    screen_mat.emission = Color(0.08, 0.10, 0.14)
    screen.material_override = screen_mat
    screen.position = Vector3(0, 9.0, -26.68)
    add_child(screen)

    var title := Label3D.new()
    title.name = "ABDO_BillboardTitle"
    title.text = "ABDO  |  CITY LIFE"
    title.font_size = 64
    title.modulate = Color(1.0, 0.82, 0.34)
    title.position = Vector3(0, 9.0, -26.58)
    title.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    add_child(title)

    var support := MeshInstance3D.new()
    support.name = "ABDO_BillboardSupport"
    var support_mesh := BoxMesh.new()
    support_mesh.size = Vector3(0.55, 7.0, 0.6)
    support.mesh = support_mesh
    var support_mat := StandardMaterial3D.new()
    support_mat.albedo_color = Color(0.25, 0.27, 0.30)
    support.material_override = support_mat
    support.position = Vector3(0, 2.0, -27.0)
    add_child(support)
