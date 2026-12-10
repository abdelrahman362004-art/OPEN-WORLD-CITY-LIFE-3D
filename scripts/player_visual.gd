extends Node3D

func _ready() -> void:
    _part("HoodieTorso", BoxMesh.new(), Vector3(0, 1.12, 0), Vector3(0.62, 0.72, 0.34), Color(0.035, 0.045, 0.06))
    _part("Head", SphereMesh.new(), Vector3(0, 1.72, 0), Vector3(0.25, 0.29, 0.25), Color(0.68, 0.46, 0.32))
    _part("Hair", SphereMesh.new(), Vector3(0, 1.86, -0.015), Vector3(0.26, 0.16, 0.26), Color(0.055, 0.045, 0.04))
    _part("LeftArm", CapsuleMesh.new(), Vector3(-0.39, 1.12, 0), Vector3(0.13, 0.48, 0.13), Color(0.035, 0.045, 0.06))
    _part("RightArm", CapsuleMesh.new(), Vector3(0.39, 1.12, 0), Vector3(0.13, 0.48, 0.13), Color(0.035, 0.045, 0.06))
    _part("LeftHand", SphereMesh.new(), Vector3(-0.39, 0.84, 0), Vector3(0.11, 0.12, 0.11), Color(0.68, 0.46, 0.32))
    _part("RightHand", SphereMesh.new(), Vector3(0.39, 0.84, 0), Vector3(0.11, 0.12, 0.11), Color(0.68, 0.46, 0.32))
    _part("LeftLeg", CapsuleMesh.new(), Vector3(-0.17, 0.43, 0), Vector3(0.16, 0.55, 0.16), Color(0.08, 0.09, 0.11))
    _part("RightLeg", CapsuleMesh.new(), Vector3(0.17, 0.43, 0), Vector3(0.16, 0.55, 0.16), Color(0.08, 0.09, 0.11))
    _part("LeftShoe", BoxMesh.new(), Vector3(-0.17, 0.12, -0.07), Vector3(0.22, 0.14, 0.34), Color(0.92, 0.92, 0.90))
    _part("RightShoe", BoxMesh.new(), Vector3(0.17, 0.12, -0.07), Vector3(0.22, 0.14, 0.34), Color(0.92, 0.92, 0.90))
    _part("ChestMark", BoxMesh.new(), Vector3(0, 1.18, -0.176), Vector3(0.28, 0.08, 0.015), Color(0.85, 0.78, 0.56))

func _part(part_name: String, primitive: PrimitiveMesh, pos: Vector3, dimensions: Vector3, tint: Color) -> void:
    var part := MeshInstance3D.new()
    part.name = part_name
    if primitive is BoxMesh:
        (primitive as BoxMesh).size = dimensions
    elif primitive is SphereMesh:
        (primitive as SphereMesh).radius = 0.5
        (primitive as SphereMesh).height = 1.0
    elif primitive is CapsuleMesh:
        (primitive as CapsuleMesh).radius = 0.5
        (primitive as CapsuleMesh).height = 2.0
    part.mesh = primitive
    part.position = pos
    if primitive is BoxMesh:
        part.scale = Vector3.ONE
    else:
        part.scale = dimensions
    var material := StandardMaterial3D.new()
    material.albedo_color = tint
    material.roughness = 0.88
    part.material_override = material
    add_child(part)
