extends Control

const BUTTON_SIZE := Vector2(76, 76)
var phone_panel: PanelContainer

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _make_button("▲", "move_forward", Vector2(100, -190))
    _make_button("▼", "move_back", Vector2(100, -100))
    _make_button("◀", "move_left", Vector2(10, -100))
    _make_button("▶", "move_right", Vector2(190, -100))
    _make_button("قفز", "jump", Vector2(-112, -115), true)
    _make_button("جري", "sprint", Vector2(-112, -205), true)
    _make_button("دخول / نزول", "vehicle_enter", Vector2(-170, -300), true)
    _make_button("تقدم", "vehicle_forward", Vector2(-112, -390), true)
    _make_button("رجوع", "vehicle_back", Vector2(-112, -300), true)
    _make_button("يمين", "vehicle_right", Vector2(-25, -300), true)
    _make_button("شمال", "vehicle_left", Vector2(-200, -300), true)
    _make_button("ارتفاع", "vehicle_up", Vector2(-112, -480), true)
    _make_button("انخفاض", "vehicle_down", Vector2(-200, -480), true)
    _make_action_button()
    _make_phone_button()
    _make_phone_panel()

func _make_button(label_text: String, action: String, offset: Vector2, right_side: bool = false) -> void:
    var button := Button.new()
    button.text = label_text
    button.custom_minimum_size = BUTTON_SIZE
    button.position = Vector2(offset.x, get_viewport_rect().size.y + offset.y)
    if right_side:
        button.position.x = get_viewport_rect().size.x - BUTTON_SIZE.x + offset.x
    button.add_theme_font_size_override("font_size", 18)
    button.modulate = Color(1, 1, 1, 0.82)
    add_child(button)
    button.button_down.connect(func(): Input.action_press(action))
    button.button_up.connect(func(): Input.action_release(action))
    button.mouse_exited.connect(func():
        if Input.is_action_pressed(action):
            Input.action_release(action)
    )

func _make_action_button() -> void:
    var button := Button.new()
    button.text = "أكشن"
    button.position = Vector2(get_viewport_rect().size.x - 190, get_viewport_rect().size.y - 300)
    button.custom_minimum_size = Vector2(86, 76)
    button.add_theme_font_size_override("font_size", 19)
    button.modulate = Color(1.0, 0.78, 0.58, 0.94)
    add_child(button)
    button.pressed.connect(func():
        var player := get_tree().get_first_node_in_group("player")
        if is_instance_valid(player) and player.has_method("perform_arcade_action"):
            player.call("perform_arcade_action")
    )

func _make_phone_button() -> void:
    var button := Button.new()
    button.text = "📱"
    button.position = Vector2(get_viewport_rect().size.x - 92, 24)
    button.custom_minimum_size = Vector2(68, 68)
    button.add_theme_font_size_override("font_size", 28)
    add_child(button)
    button.pressed.connect(func(): phone_panel.visible = not phone_panel.visible)

func _make_phone_panel() -> void:
    phone_panel = PanelContainer.new()
    phone_panel.position = Vector2(get_viewport_rect().size.x * 0.5 - 155, 70)
    phone_panel.custom_minimum_size = Vector2(310, 390)
    phone_panel.visible = false
    add_child(phone_panel)
    var layout := VBoxContainer.new()
    layout.add_theme_constant_override("separation", 10)
    phone_panel.add_child(layout)
    var heading := Label.new()
    heading.text = "هاتف اللاعب"
    heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    heading.add_theme_font_size_override("font_size", 24)
    layout.add_child(heading)
    for app_name in ["الخرائط و GPS", "البنك والمحفظة", "الوظائف والرواتب", "السيارات والمعرض", "العقارات", "الرحلات والطيران", "الهوية والتراخيص"]:
        var app_button := Button.new()
        app_button.text = app_name
        app_button.custom_minimum_size.y = 38
        layout.add_child(app_button)
    var close_button := Button.new()
    close_button.text = "إغلاق"
    close_button.pressed.connect(func(): phone_panel.visible = false)
    layout.add_child(close_button)
