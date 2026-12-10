extends Control

const BUTTON_SIZE := Vector2(82, 76)
var phone_panel: PanelContainer
var _action_buttons: Array[Dictionary] = []

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mouse_filter = Control.MOUSE_FILTER_PASS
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
    _layout_buttons()
    get_viewport().size_changed.connect(_layout_buttons)

func _layout_buttons() -> void:
    var view_size := get_viewport_rect().size
    for entry in _action_buttons:
        var button: Button = entry["button"]
        var offset: Vector2 = entry["offset"]
        var right_side: bool = entry["right"]
        button.position = Vector2(view_size.x - BUTTON_SIZE.x + offset.x, view_size.y + offset.y) if right_side else Vector2(offset.x, view_size.y + offset.y)
    if is_instance_valid(phone_panel):
        phone_panel.position = Vector2(view_size.x * 0.5 - 155.0, 70.0)

func _make_button(label_text: String, action: String, offset: Vector2, right_side: bool = false) -> void:
    var button := Button.new()
    button.text = label_text
    button.custom_minimum_size = BUTTON_SIZE
    button.size = BUTTON_SIZE
    button.add_theme_font_size_override("font_size", 18)
    button.modulate = Color(1, 1, 1, 0.94)
    button.focus_mode = Control.FOCUS_NONE
    button.mouse_filter = Control.MOUSE_FILTER_STOP
    button.z_index = 20
    add_child(button)
    button.button_down.connect(func(): Input.action_press(action))
    button.button_up.connect(func(): Input.action_release(action))
    _action_buttons.append({"button": button, "offset": offset, "right": right_side, "action": action})

func _make_action_button() -> void:
    var button := Button.new()
    button.text = "أكشن"
    button.custom_minimum_size = Vector2(90, 78)
    button.size = Vector2(90, 78)
    button.add_theme_font_size_override("font_size", 19)
    button.modulate = Color(1.0, 0.78, 0.58, 0.98)
    button.focus_mode = Control.FOCUS_NONE
    button.mouse_filter = Control.MOUSE_FILTER_STOP
    button.z_index = 21
    add_child(button)
    button.pressed.connect(func():
        var player := get_tree().get_first_node_in_group("player")
        if is_instance_valid(player) and player.has_method("perform_arcade_action"):
            player.call("perform_arcade_action")
    )
    _action_buttons.append({"button": button, "offset": Vector2(-190, -300), "right": true})

func _make_phone_button() -> void:
    var button := Button.new()
    button.text = "📱"
    button.custom_minimum_size = Vector2(68, 68)
    button.size = Vector2(68, 68)
    button.add_theme_font_size_override("font_size", 28)
    button.focus_mode = Control.FOCUS_NONE
    button.mouse_filter = Control.MOUSE_FILTER_STOP
    button.z_index = 30
    add_child(button)
    button.position = Vector2(get_viewport_rect().size.x - 92, 24)
    button.pressed.connect(func(): phone_panel.visible = not phone_panel.visible)

func _make_phone_panel() -> void:
    phone_panel = PanelContainer.new()
    phone_panel.custom_minimum_size = Vector2(310, 390)
    phone_panel.size = Vector2(310, 390)
    phone_panel.visible = false
    phone_panel.z_index = 40
    phone_panel.mouse_filter = Control.MOUSE_FILTER_STOP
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
        app_button.focus_mode = Control.FOCUS_NONE
        layout.add_child(app_button)
    var close_button := Button.new()
    close_button.text = "إغلاق"
    close_button.pressed.connect(func(): phone_panel.visible = false)
    layout.add_child(close_button)
