extends Control

const BUTTON_SIZE := Vector2(76, 76)

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _make_button("▲", "move_forward", Vector2(100, -190))
    _make_button("▼", "move_back", Vector2(100, -100))
    _make_button("◀", "move_left", Vector2(10, -100))
    _make_button("▶", "move_right", Vector2(190, -100))
    _make_button("قفز", "jump", Vector2(-112, -115), true)

func _make_button(label_text: String, action: String, offset: Vector2, right_side: bool = false) -> void:
    var button := Button.new()
    button.text = label_text
    button.custom_minimum_size = BUTTON_SIZE
    button.position = Vector2(get_viewport_rect().size.x + offset.x, get_viewport_rect().size.y + offset.y) if right_side else Vector2(offset.x, get_viewport_rect().size.y + offset.y)
    if right_side:
        button.position.x = get_viewport_rect().size.x - BUTTON_SIZE.x + offset.x
    button.add_theme_font_size_override("font_size", 24)
    button.modulate = Color(1, 1, 1, 0.78)
    add_child(button)
    button.button_down.connect(func(): Input.action_press(action))
    button.button_up.connect(func(): Input.action_release(action))
    button.mouse_exited.connect(func():
        if Input.is_action_pressed(action):
            Input.action_release(action)
    )
