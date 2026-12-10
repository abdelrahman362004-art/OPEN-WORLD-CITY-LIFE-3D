extends Node3D
# First playable framework for the Egyptian city-life systems.
# Interactions are fictional, menu-driven game mechanics.

var cash := 2500
var coins := 50
var wanted_level := 0
var player_job := "بدون وظيفة"
var player_role := "مواطن"
var has_id := true
var has_license := false
var has_passport := false
var in_jail := false
var owned_vehicles: Array[String] = []
var owned_properties: Array[String] = []
var active_calls: Array[String] = []
var _hud: CanvasLayer
var _status_label: Label
var _menu: PanelContainer
var _mission_panel: PanelContainer
var _mission_target: Label3D
var _active_mission: Dictionary = {}
var _mission_active := false

const LOCATIONS := [
    {"title":"معرض السيارات", "action":"dealership", "position":Vector3(0,0,-28), "color":Color(0.12,0.35,0.72)},
    {"title":"البنك", "action":"bank", "position":Vector3(22,0,-28), "color":Color(0.12,0.55,0.32)},
    {"title":"مكتب الوظائف", "action":"jobs", "position":Vector3(-22,0,-28), "color":Color(0.7,0.48,0.12)},
    {"title":"مكتب العقارات", "action":"property", "position":Vector3(42,0,-28), "color":Color(0.5,0.3,0.65)},
    {"title":"مركز الشرطة", "action":"police", "position":Vector3(-42,0,-28), "color":Color(0.1,0.22,0.55)},
    {"title":"المستشفى", "action":"hospital", "position":Vector3(0,0,32), "color":Color(0.82,0.82,0.82)},
    {"title":"المطافي", "action":"fire", "position":Vector3(22,0,32), "color":Color(0.78,0.12,0.08)},
    {"title":"مركز الجيش", "action":"army", "position":Vector3(-22,0,32), "color":Color(0.34,0.42,0.22)},
    {"title":"المطار", "action":"airport", "position":Vector3(52,0,32), "color":Color(0.15,0.48,0.65)},
    {"title":"المحكمة والسجن", "action":"court", "position":Vector3(-52,0,32), "color":Color(0.38,0.38,0.42)}
]

func _ready() -> void:
    _load_game()
    _build_city_facilities()
    _build_hud()
    _refresh_status()
    _build_mission_board()

func _process(_delta: float) -> void:
    if not _mission_active:
        return
    var player := get_parent().get_node_or_null("Player") as Node3D
    if not is_instance_valid(player):
        return
    var target: Vector3 = _active_mission.get("position", Vector3.ZERO)
    if player.global_position.distance_to(target) <= 10.0:
        _complete_mission()

func _build_mission_board() -> void:
    _mission_panel = PanelContainer.new()
    _mission_panel.position = Vector2(250, 90)
    _mission_panel.custom_minimum_size = Vector2(340, 360)
    _mission_panel.visible = false
    _hud.add_child(_mission_panel)
    var scroll := ScrollContainer.new()
    scroll.custom_minimum_size = Vector2(330, 310)
    _mission_panel.add_child(scroll)
    var list := VBoxContainer.new()
    list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    scroll.add_child(list)
    var heading := Label.new()
    heading.text = "لوحة المهمات - مدينة القاهرة"
    heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    heading.add_theme_font_size_override("font_size", 21)
    list.add_child(heading)
    var jobs_heading := Label.new()
    jobs_heading.text = "اختار شغلتك الأول:"
    list.add_child(jobs_heading)
    _add_job_select_button(list, "سائق تاكسي")
    _add_job_select_button(list, "مندوب توصيل")
    _add_job_select_button(list, "شرطي")
    _add_job_select_button(list, "مسعف")
    _add_job_select_button(list, "رجل إطفاء")
    _add_job_select_button(list, "جندي")
    _add_job_select_button(list, "ميكانيكي")
    _add_job_select_button(list, "سائق حافلة")
    _add_job_select_button(list, "متسابق")
    _add_job_select_button(list, "عضو فريق مافيا خيالي")
    _add_job_select_button(list, "رئيس المافيا")

    _add_job_heading(list, "🚕 مهمات سائق التاكسي")
    _add_job_mission(list, "سائق تاكسي", "توصيل راكب إلى المطار", Vector3(52, 0, 32), 500)
    _add_job_mission(list, "سائق تاكسي", "توصيل عائلة إلى المستشفى", Vector3(0, 0, 32), 380)
    _add_job_mission(list, "سائق تاكسي", "جولة سياحية في المدينة", Vector3(0, 0, -28), 420)

    _add_job_heading(list, "📦 مهمات مندوب التوصيل")
    _add_job_mission(list, "مندوب توصيل", "توصيل طلب إلى البنك", Vector3(22, 0, -28), 350)
    _add_job_mission(list, "مندوب توصيل", "توصيل أدوية للمستشفى", Vector3(0, 0, 32), 400)
    _add_job_mission(list, "مندوب توصيل", "تسليم مستندات لمكتب الوظائف", Vector3(-22, 0, -28), 300)

    _add_job_heading(list, "👮 مهمات الشرطة")
    _add_job_mission(list, "شرطي", "الاستجابة لبلاغ مواطن", Vector3(-42, 0, -28), 450)
    _add_job_mission(list, "شرطي", "تأمين منطقة عامة", Vector3(22, 0, 32), 500)
    _add_job_mission(list, "شرطي", "مرافقة مواطن إلى مركز الشرطة", Vector3(-42, 0, -28), 350)

    _add_job_heading(list, "🚑 مهمات الإسعاف")
    _add_job_mission(list, "مسعف", "نقل حالة إلى المستشفى", Vector3(0, 0, 32), 550)
    _add_job_mission(list, "مسعف", "توصيل مستلزمات طبية", Vector3(22, 0, 32), 350)
    _add_job_mission(list, "مسعف", "مساعدة مواطن في الحي", Vector3(42, 0, -28), 400)

    _add_job_heading(list, "🚒 مهمات المطافي")
    _add_job_mission(list, "رجل إطفاء", "الاستجابة لبلاغ حريق تدريبي", Vector3(22, 0, 32), 550)
    _add_job_mission(list, "رجل إطفاء", "توصيل معدات للمحطة", Vector3(22, 0, 32), 320)
    _add_job_mission(list, "رجل إطفاء", "تأمين مبنى بعد تدريب إخلاء", Vector3(42, 0, -28), 420)

    _add_job_heading(list, "🪖 مهمات الجيش")
    _add_job_mission(list, "جندي", "دورية تدريبية داخل المدينة", Vector3(-22, 0, 32), 500)
    _add_job_mission(list, "جندي", "توصيل إمدادات للمركز", Vector3(-22, 0, 32), 450)
    _add_job_mission(list, "جندي", "تحدي لياقة وتدريب ميداني", Vector3(-22, 0, 32), 400)

    _add_job_heading(list, "🔧 مهمات الميكانيكي")
    _add_job_mission(list, "ميكانيكي", "إصلاح سيارة في المعرض", Vector3(0, 0, -28), 400)
    _add_job_mission(list, "ميكانيكي", "سحب سيارة متعطلة", Vector3(42, 0, -28), 450)
    _add_job_mission(list, "ميكانيكي", "توصيل قطع غيار للجراج", Vector3(22, 0, 32), 300)

    _add_job_heading(list, "🚌 مهمات سائق الحافلة")
    _add_job_mission(list, "سائق حافلة", "رحلة ركاب إلى المطار", Vector3(52, 0, 32), 600)
    _add_job_mission(list, "سائق حافلة", "خط وسط البلد", Vector3(0, 0, -28), 450)
    _add_job_mission(list, "سائق حافلة", "نقل مجموعة إلى المستشفى", Vector3(0, 0, 32), 500)

    _add_job_heading(list, "🏁 مهمات المتسابق")
    _add_job_mission(list, "متسابق", "سباق سيارات رياضية - الجولة 1", Vector3(70, 0, -45), 600)
    _add_job_mission(list, "متسابق", "سباق سيارات رياضية - الجولة 2", Vector3(-70, 0, -45), 750)
    _add_job_mission(list, "متسابق", "سباق موتوسيكلات - الجولة 1", Vector3(0, 0, -75), 500)
    _add_job_mission(list, "متسابق", "سباق موتوسيكلات - الجولة 2", Vector3(0, 0, 75), 650)

    _add_job_heading(list, "👑 مهمات رئيس المافيا")
    _add_job_mission(list, "رئيس المافيا", "تأسيس مقر الفريق", Vector3(100, 0, -30), 700)
    _add_job_mission(list, "رئيس المافيا", "تكوين الفريق واختيار أعضائه", Vector3(110, 0, 30), 650)
    _add_job_mission(list, "رئيس المافيا", "تحدي نفوذ أركيد في المنطقة", Vector3(0, 0, -110), 850)
    _add_job_mission(list, "رئيس المافيا", "استرجاع سيارة الفريق", Vector3(110, 0, 30), 750)
    _add_job_mission(list, "رئيس المافيا", "حماية مقر الفريق في تحدي دفاعي", Vector3(100, 0, -30), 900)
    _add_job_mission(list, "رئيس المافيا", "حل نزاع بين فريقين", Vector3(-110, 0, 30), 800)
    _add_job_mission(list, "رئيس المافيا", "إدارة أموال وممتلكات الفريق", Vector3(22, 0, -28), 700)
    _add_job_mission(list, "رئيس المافيا", "مواجهة الزعيم المنافس في تحدي نهائي", Vector3(0, 0, -110), 1200)

    _add_job_heading(list, "🕶️ مهمات فريق المافيا الخيالي")
    _add_job_mission(list, "عضو فريق مافيا خيالي", "تحدي نفوذ أركيد في الحي", Vector3(100, 0, -30), 550)
    _add_job_mission(list, "عضو فريق مافيا خيالي", "استرجاع سيارة الفريق", Vector3(110, 0, 30), 700)
    _add_job_mission(list, "عضو فريق مافيا خيالي", "توصيل شخصية لمكان آمن", Vector3(-110, 0, 30), 600)
    _add_job_mission(list, "عضو فريق مافيا خيالي", "استعادة حقيبة مفقودة", Vector3(0, 0, -110), 500)
    var close := Button.new()
    close.text = "إغلاق المهمات"
    close.pressed.connect(func(): _mission_panel.visible = false)
    list.add_child(close)
    _mission_target = Label3D.new()
    _mission_target.text = "🎯 وجهة المهمة"
    _mission_target.font_size = 32
    _mission_target.modulate = Color(1.0, 0.85, 0.15)
    _mission_target.visible = false
    get_parent().add_child(_mission_target)

func _add_job_select_button(parent: VBoxContainer, job_name: String) -> void:
    var button := Button.new()
    button.text = "اختيار وظيفة: " + job_name
    button.custom_minimum_size.y = 40
    button.pressed.connect(func():
        player_job = job_name
        _refresh_status()
        _notify("وظيفتك الحالية: " + job_name + " — تقدر تبدأ مهماتها من اللوحة.")
        _save_game()
    )
    parent.add_child(button)

func _add_job_heading(parent: VBoxContainer, heading_text: String) -> void:
    var heading := Label.new()
    heading.text = heading_text
    heading.add_theme_font_size_override("font_size", 19)
    parent.add_child(heading)

func _add_job_mission(parent: VBoxContainer, required_job: String, mission_name: String, target: Vector3, reward: int) -> void:
    var button := Button.new()
    button.text = mission_name + " · " + str(reward) + " جنيه"
    button.custom_minimum_size.y = 46
    button.pressed.connect(func():
        if player_job != required_job:
            _notify("المهمة دي خاصة بوظيفة " + required_job + ". اختار الوظيفة الأول.")
            return
        _start_mission(mission_name, target, reward)
    )
    parent.add_child(button)

func _add_mission_button(parent: VBoxContainer, title: String, mission_name: String, target: Vector3, reward: int) -> void:
    var button := Button.new()
    button.text = title
    button.custom_minimum_size.y = 48
    button.pressed.connect(func(): _start_mission(mission_name, target, reward))
    parent.add_child(button)

func _start_mission(mission_name: String, target: Vector3, reward: int) -> void:
    if _mission_active:
        _notify("أنهِ المهمة الحالية أولاً.")
        return
    _active_mission = {"name": mission_name, "position": target, "reward": reward}
    _mission_active = true
    _mission_panel.visible = false
    _mission_target.global_position = target + Vector3(0, 3.0, 0)
    _mission_target.visible = true
    _notify("بدأت مهمة: " + mission_name + " — اتجه إلى علامة الهدف الذهبية.")

func _complete_mission() -> void:
    cash += int(_active_mission.get("reward", 0))
    var completed_name := str(_active_mission.get("name", "المهمة"))
    _mission_active = false
    _active_mission.clear()
    _mission_target.visible = false
    _notify("أحسنت! أنهيت " + completed_name + " وحصلت على المكافأة.")
    _refresh_status()
    _save_game()

func _build_city_facilities() -> void:
    for item in LOCATIONS:
        var building := StaticBody3D.new()
        building.name = str(item.action).capitalize() + "Building"
        building.position = item.position
        add_child(building)

        var mesh_instance := MeshInstance3D.new()
        var mesh := BoxMesh.new()
        mesh.size = Vector3(12, 7, 10)
        mesh_instance.mesh = mesh
        var material := StandardMaterial3D.new()
        material.albedo_color = item.color
        mesh_instance.material_override = material
        mesh_instance.position.y = 3.5
        building.add_child(mesh_instance)

        var collision := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = Vector3(12, 7, 10)
        collision.shape = shape
        collision.position.y = 3.5
        building.add_child(collision)

        var sign := Label3D.new()
        sign.text = str(item.title)
        sign.position = Vector3(0, 8.2, -5.2)
        sign.font_size = 36
        sign.modulate = Color(1, 1, 1)
        building.add_child(sign)

func _build_hud() -> void:
    _hud = CanvasLayer.new()
    add_child(_hud)
    var open_button := Button.new()
    open_button.text = "📱 الهاتف والأنظمة"
    open_button.position = Vector2(18, 18)
    open_button.custom_minimum_size = Vector2(210, 56)
    _hud.add_child(open_button)
    open_button.pressed.connect(_toggle_menu)

    _status_label = Label.new()
    _status_label.position = Vector2(18, 82)
    _status_label.add_theme_font_size_override("font_size", 20)
    _hud.add_child(_status_label)

    _menu = PanelContainer.new()
    _menu.position = Vector2(250, 70)
    _menu.custom_minimum_size = Vector2(360, 560)
    _menu.visible = false
    _hud.add_child(_menu)
    var list := VBoxContainer.new()
    list.add_theme_constant_override("separation", 5)
    _menu.add_child(list)

    var heading := Label.new()
    heading.text = "هاتف ABDO - أنظمة المدينة"
    heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    heading.add_theme_font_size_override("font_size", 23)
    list.add_child(heading)

    _add_menu_button(list, "معرض السيارات وشراء مركبة", "dealership")
    _add_menu_button(list, "البنك والخزنة", "bank")
    _add_menu_button(list, "الوظائف والرواتب", "jobs")
    _add_menu_button(list, "العقارات بيع وإيجار", "property")
    _add_menu_button(list, "الشرطة وتقديم بلاغ", "police")
    _add_menu_button(list, "الإسعاف وطلب مساعدة", "hospital")
    _add_menu_button(list, "المطافي وبلاغ حريق", "fire")
    _add_menu_button(list, "الجيش والتقديم", "army")
    _add_menu_button(list, "المطار والجوازات", "airport")
    _add_menu_button(list, "المحكمة والسجن", "court")
    _add_menu_button(list, "الهوية ورخصة القيادة", "identity")
    _add_menu_button(list, "لوحة المهمات والتحديات", "missions")
    _add_menu_button(list, "المتجر والمعدات", "store")
    _add_menu_button(list, "الجرائم والمخالفات", "crime")
    _add_menu_button(list, "السجن والترحيل", "prison")
    _add_menu_button(list, "الإشارات والرادار", "traffic")
    _add_menu_button(list, "الشريك والعصابة", "gang")
    _add_menu_button(list, "السكان والأحياء", "citizens")
    _add_menu_button(list, "التكسير والتفاعل", "environment")
    _add_menu_button(list, "الطيران العسكري", "military_air")
    var close := Button.new()
    close.text = "إغلاق الهاتف"
    close.pressed.connect(func(): _menu.visible = false)
    list.add_child(close)

func _add_menu_button(parent: VBoxContainer, label_text: String, action: String) -> void:
    var button := Button.new()
    button.text = label_text
    button.custom_minimum_size.y = 38
    button.pressed.connect(func(): _run_system(action))
    parent.add_child(button)

func _toggle_menu() -> void:
    _menu.visible = not _menu.visible

func _run_system(action: String) -> void:
    match action:
        "missions":
            _mission_panel.visible = true
            _menu.visible = false
        "dealership":
            if cash >= 1200:
                cash -= 1200
                owned_vehicles.append("سيارة مدينة")
                _notify("اشتريت سيارة جديدة. تقدر تجرب نظام المركبات.")
            else:
                _notify("رصيدك لا يكفي لشراء السيارة.")
        "bank":
            cash += 100
            _notify("تمت إضافة مكافأة بنكية تجريبية 100 جنيه.")
        "jobs":
            player_job = "موظف خدمات المدينة"
            cash += 250
            _notify("أنهيت وردية عمل وحصلت على 250 جنيه.")
        "property":
            if cash >= 900:
                cash -= 900
                owned_properties.append("شقة سكنية")
                _notify("تم شراء شقة تجريبية.")
            else:
                _notify("تحتاج 900 جنيه لشراء الشقة.")
        "police":
            active_calls.append("بلاغ مواطن")
            _notify("تم تسجيل بلاغ تجريبي في مركز الشرطة.")
        "hospital":
            active_calls.append("طلب إسعاف")
            _notify("تم إرسال طلب إسعاف تجريبي.")
        "fire":
            active_calls.append("بلاغ مطافي")
            _notify("تم تسجيل بلاغ مطافي تجريبي.")
        "army":
            player_role = "متدرب بالجيش"
            _notify("تم تسجيلك كمتدرب في نشاط الجيش داخل اللعبة.")
        "airport":
            has_passport = true
            _notify("تم إصدار جواز سفر تجريبي. نظام الطيران ما زال قيد التطوير.")
        "court":
            if wanted_level > 0:
                wanted_level = 0
                _notify("تمت تسوية المخالفة التجريبية أمام المحكمة.")
            else:
                _notify("لا توجد قضايا مسجلة عليك حاليًا.")
        "identity":
            has_id = true
            has_license = true
            _notify("بطاقة الهوية ورخصة القيادة التجريبيتان جاهزتان.")
        "store":
            if cash >= 100:
                cash -= 100
                _notify("اشتريت مستلزمات عامة داخل اللعبة.")
            else:
                _notify("رصيدك لا يكفي.")
        "crime":
            wanted_level = mini(wanted_level + 1, 5)
            _notify("تم تسجيل مخالفة خيالية. مستوى المطاردة: " + str(wanted_level))
        "prison":
            if wanted_level > 0:
                in_jail = true
                wanted_level = 0
                _notify("تم نقلك إلى السجن داخل اللعبة. المحكمة تقدر تراجع القضية.")
            else:
                _notify("لا توجد أحكام أو مخالفات تستدعي السجن.")
        "traffic":
            _notify("نظام الإشارات والرادار: نقطة مرور تجريبية. الربط المروري الكامل قيد التطوير.")
        "gang":
            player_role = "قائد فريق"
            _notify("تم تعيين شريك وفريق مرافق تجريبي. إدارة الشخصيات قيد التطوير.")
        "citizens":
            _notify("الأحياء السكنية: تصنيف السكان إلى مستويات معيشة مختلفة قيد التطوير.")
        "environment":
            _notify("التفاعل مع البيئة والتكسير التجريبي قيد التطوير.")
        "military_air":
            _notify("تم فتح قائمة الطيران العسكري. المركبات والمهام العسكرية قيد التطوير.")
    _refresh_status()
    _save_game()

func _notify(message: String) -> void:
    _status_label.text = message

func _refresh_status() -> void:
    if is_instance_valid(_status_label):
        _status_label.text = "الرصيد: " + str(cash) + " جنيه | الوظيفة: " + player_job + " | الدور: " + player_role

func _save_game() -> void:
    var config := ConfigFile.new()
    config.set_value("player", "cash", cash)
    config.set_value("player", "coins", coins)
    config.set_value("player", "wanted_level", wanted_level)
    config.set_value("player", "player_job", player_job)
    config.set_value("player", "player_role", player_role)
    config.set_value("player", "has_id", has_id)
    config.set_value("player", "has_license", has_license)
    config.set_value("player", "has_passport", has_passport)
    config.set_value("player", "in_jail", in_jail)
    config.set_value("player", "owned_vehicles", owned_vehicles)
    config.set_value("player", "owned_properties", owned_properties)
    config.save("user://city_life_save.cfg")

func _load_game() -> void:
    var config := ConfigFile.new()
    if config.load("user://city_life_save.cfg") != OK:
        return
    cash = int(config.get_value("player", "cash", cash))
    coins = int(config.get_value("player", "coins", coins))
    wanted_level = int(config.get_value("player", "wanted_level", wanted_level))
    player_job = str(config.get_value("player", "player_job", player_job))
    player_role = str(config.get_value("player", "player_role", player_role))
    has_id = bool(config.get_value("player", "has_id", has_id))
    has_license = bool(config.get_value("player", "has_license", has_license))
    has_passport = bool(config.get_value("player", "has_passport", has_passport))
    in_jail = bool(config.get_value("player", "in_jail", in_jail))
    owned_vehicles.assign(config.get_value("player", "owned_vehicles", []))
    owned_properties.assign(config.get_value("player", "owned_properties", []))

func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_PREDELETE:
        _save_game()
