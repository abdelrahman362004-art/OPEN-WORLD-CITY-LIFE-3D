extends StaticBody3D

@export var durability: float = 100.0
var _body_material: StandardMaterial3D
var _label: Label3D

func _ready() -> void:
    add_to_group("arcade_targets")
    var shape_node := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.48
    shape.height = 1.9
    shape_node.shape = shape
    shape_node.position.y = 0.95
    add_child(shape_node)

    var body := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.48
    capsule.height = 1.9
    body.mesh = capsule
    body.position.y = 0.95
    _body_material = StandardMaterial3D.new()
    _body_material.albedo_color = Color(0.22, 0.34, 0.48)
    _body_material.metallic = 0.25
    body.material_override = _body_material
    add_child(body)

    _label = Label3D.new()
    _label.text = "تحدي"
    _label.position.y = 2.15
    _label.font_size = 24
    add_child(_label)

func take_arcade_hit(amount: float) -> void:
    durability = maxf(0.0, durability - amount)
    _body_material.albedo_color = Color(1.0, 0.72, 0.18)
    _label.text = "نقاط: " + str(roundi(100.0 - durability))
    var tween := create_tween()
    tween.tween_property(_body_material, "albedo_color", Color(0.22, 0.34, 0.48), 0.22)
    if durability <= 0.0:
        _label.text = "اكتمل التحدي!"
        _body_material.albedo_color = Color(0.12, 0.62, 0.3)
