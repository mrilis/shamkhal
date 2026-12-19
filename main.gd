extends Node3D

var camera: Camera3D
var army: Node3D
var enemy: Node3D
var marker: MeshInstance3D

var gold: int = 350
var troops: int = 2500
var enemies: int = 1800
var year: int = 1444
var month: int = 11

var playing: bool = false
var moving: bool = false
var battle: bool = false
var finished: bool = false

var destination := Vector3.ZERO
var timer: float = 0.0
var combat_timer: float = 0.0

var info: Label
var message: Label
var menu_panel: ColorRect

var world: Node3D
var armies: Node3D
var buildings: Node3D
var ui: CanvasLayer
var menu: CanvasLayer

func _ready():
    randomize()

    world = $World
    armies = $Armies
    buildings = $Buildings
    ui = $Interface
    menu = $Menu

    create_environment()
    create_camera()
    create_land()
    create_towns()
    create_armies()
    create_interface()
    create_menu()

    ui.visible = false
    refresh()

func material(color: Color) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.9
    return mat

func box(parent: Node3D, pos: Vector3,
        dimensions: Vector3, color: Color) -> MeshInstance3D:
    var obj := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = dimensions
    obj.mesh = mesh
    obj.material_override = material(color)
    parent.add_child(obj)
    obj.position = pos
    return obj

func cylinder(parent: Node3D, pos: Vector3,
        bottom: float, top: float,
        height: float, color: Color) -> MeshInstance3D:
    var obj := MeshInstance3D.new()
    var mesh := CylinderMesh.new()
    mesh.bottom_radius = bottom
    mesh.top_radius = top
    mesh.height = height
    mesh.radial_segments = 10
    obj.mesh = mesh
    obj.material_override = material(color)
    parent.add_child(obj)
    obj.position = pos
    return obj

func create_environment():
    var environment_node := WorldEnvironment.new()
    var env := Environment.new()

    env.background_mode = Environment.BG_COLOR
    env.background_color = Color("#91b5cb")
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color("#d4dce2")
    env.ambient_light_energy = 0.65

    environment_node.environment = env
    add_child(environment_node)

    var sun := DirectionalLight3D.new()
    sun.light_color = Color("#fff0cb")
    sun.light_energy = 1.2
    sun.rotation_degrees = Vector3(-52, -35, 0)
    sun.shadow_enabled = true
    sun.directional_shadow_max_distance = 60.0
    add_child(sun)

func create_camera():
    camera = Camera3D.new()
    add_child(camera)

    camera.position = Vector3(0, 24, 20)
    camera.look_at(Vector3.ZERO, Vector3.UP)
    camera.projection = Camera3D.PROJECTION_ORTHOGONAL
    camera.size = 26.0
    camera.current = true

func create_land():
    box(
        world,
        Vector3(-8, -0.5, 0),
        Vector3(44, 1, 40),
        Color("#72864a")
    )

    box(
        world,
        Vector3(28, -0.65, 0),
        Vector3(28, 1, 40),
        Color("#286b88")
    )

    box(
        world,
        Vector3(13.6, 0.01, 0),
        Vector3(0.8, 0.04, 40),
        Color("#c7af72")
    )

    for i in range(22):
        var x := randf_range(-21.0, 10.0)
        var z := randf_range(-15.0, -10.5)
        var h := randf_range(2.5, 7.0)

        cylinder(
            world,
            Vector3(x, h * 0.5, z),
            randf_range(2.0, 3.8),
            0.1,
            h,
            Color("#706d60")
        )

        cylinder(
            world,
            Vector3(x, h * 0.88, z),
            0.8,
            0.05,
            h * 0.28,
            Color("#e4e6e4")
        )

    for i in range(12):
        var h := randf_range(1.8, 4.5)
        cylinder(
            world,
            Vector3(
                randf_range(-20.0, -16.0),
                h * 0.5,
                randf_range(-9.0, 12.0)
            ),
            2.4,
            0.1,
            h,
            Color("#777564")
        )

    for i in range(85):
        var x := randf_range(-15.0, 12.0)
        var z := randf_range(-9.0, 10.0)

        if abs(x) < 8.0 and abs(z) < 5.0:
            continue

        tree(Vector3(x, 0, z))

    box(
        world,
        Vector3(-7, 0.035, 0),
        Vector3(0.55, 0.04, 20),
        Color("#b19c6d")
    )

    box(
        world,
        Vector3(1, 0.035, 3),
        Vector3(16, 0.04, 0.55),
        Color("#b19c6d")
    )

    world_label(
        "КАСПИЙСКОЕ МОРЕ",
        Vector3(18, 0.4, 0),
        Color("#c8eefc")
    )

    world_label(
        "КАВКАЗ",
        Vector3(-3, 5, -12),
        Color("#ffffff")
    )

func tree(pos: Vector3):
    cylinder(
        world,
        pos + Vector3(0, 0.35, 0),
        0.09, 0.08, 0.7,
        Color("#65442e")
    )

    cylinder(
        world,
        pos + Vector3(0, 0.95, 0),
        0.43, 0.02, 1.3,
        Color("#315536")
    )

func world_label(text_value: String,
        pos: Vector3, color: Color):
    var label := Label3D.new()

    label.text = text_value
    label.font_size = 42
    label.pixel_size = 0.017
    label.modulate = color
    label.outline_size = 8
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    label.no_depth_test = true

    world.add_child(label)
    label.position = pos

func town(title: String, pos: Vector3, flag_color: Color):
    var root := Node3D.new()
    buildings.add_child(root)
    root.position = pos

    box(
        root,
        Vector3(0, 0.45, 0),
        Vector3(2.5, 0.9, 2.0),
        Color("#a69475")
    )

    for x in [-1.1, 1.1]:
        for z in [-0.9, 0.9]:
            cylinder(
                root,
                Vector3(x, 0.85, z),
                0.32, 0.32, 1.7,
                Color("#c1ae8c")
            )

            cylinder(
                root,
                Vector3(x, 1.9, z),
                0.42, 0.0, 0.5,
                Color("#783f2d")
            )

    box(
        root,
        Vector3(0, 1.2, 0),
        Vector3(1.15, 1.3, 1.0),
        Color("#d1b999")
    )

    box(
        root,
        Vector3(0, 2.3, 0),
        Vector3(0.06, 1.3, 0.06),
        Color("#49351f")
    )

    box(
        root,
        Vector3(0.38, 2.7, 0),
        Vector3(0.75, 0.42, 0.06),
        flag_color
    )

    world_label(
        title,
        pos + Vector3(0, 3.5, 0),
        Color("#fff1c4")
    )

func create_towns():
    town(
        "ТАРКИ",
        Vector3(8, 0, 3),
        Color("#19854b")
    )
    town(
        "ЭНДИРЕЙ",
        Vector3(-7, 0, -6),
        Color("#19854b")
    )
    town(
        "АКСАЙ",
        Vector3(-7, 0, 7),
        Color("#19854b")
    )
    town(
        "ДЕРБЕНТ",
        Vector3(10, 0, -7),
        Color("#a72d28")
    )

func create_army(pos: Vector3, color: Color) -> Node3D:
    var root := Node3D.new()
    armies.add_child(root)
    root.position = pos

    for row in range(3):
        for column in range(5):
            var x := (column - 2) * 0.45
            var z := (row - 1) * 0.5

            cylinder(
                root,
                Vector3(x, 0.34, z),
                0.16, 0.13, 0.58,
                color
            )

            cylinder(
                root,
                Vector3(x, 0.72, z),
                0.14, 0.09, 0.2,
                Color("#a6a7a4")
            )

            box(
                root,
                Vector3(x + 0.18, 0.57, z),
                Vector3(0.035, 1.12, 0.035),
                Color("#60432a")
            )

    box(
        root,
        Vector3(0, 1.2, 0),
        Vector3(0.07, 2.4, 0.07),
        Color("#4e3620")
    )

    box(
        root,
        Vector3(0.45, 2.15, 0),
        Vector3(0.9, 0.55, 0.08),
        color
    )

    return root

func create_armies():
    army = create_army(
        Vector3(-3, 0.1, 3),
        Color("#10744a")
    )

    enemy = create_army(
        Vector3(5, 0.1, -4),
        Color("#b62b27")
    )

    marker = cylinder(
        world,
        Vector3.ZERO,
        0.55, 0.55, 0.08,
        Color("#e7c35e")
    )

    marker.visible = false

func make_label(parent: Node, text_value: String,
        pos: Vector2, dimensions: Vector2,
        font_size: int) -> Label:

    var label := Label.new()
    label.text = text_value
    label.position = pos
    label.size = dimensions

    label.add_theme_font_size_override(
        "font_size", font_size
    )

    label.add_theme_color_override(
        "font_color", Color("#f5dc9c")
    )

    label.add_theme_color_override(
        "font_outline_color", Color("#101010")
    )

    label.add_theme_constant_override("outline_size", 4)

    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    label.mouse_filter = Control.MOUSE_FILTER_IGNORE

    parent.add_child(label)
    return label

func make_button(parent: Node, title: String,
        pos: Vector2, dimensions: Vector2,
        action: Callable) -> Button:

    var button := Button.new()
    button.text = title
    button.position = pos
    button.size = dimensions

    button.add_theme_font_size_override(
        "font_size", 23
    )

    button.add_theme_color_override(
        "font_color", Color("#f1dba3")
    )

    var style := StyleBoxFlat.new()
    style.bg_color = Color("#242b27")
    style.border_color = Color("#b19455")
    style.set_border_width_all(2)
    style.set_corner_radius_all(8)

    button.add_theme_stylebox_override("normal", style)

    var pressed_style := style.duplicate() as StyleBoxFlat
    pressed_style.bg_color = Color("#76542a")

    button.add_theme_stylebox_override(
        "pressed", pressed_style
    )

    button.pressed.connect(action)
    parent.add_child(button)

    return button

func create_menu():
    menu_panel = ColorRect.new()
    menu_panel.color = Color(0.025, 0.035, 0.045, 0.78)
    menu.add_child(menu_panel)

    menu_panel.set_anchors_and_offsets_preset(
        Control.PRESET_FULL_RECT
    )

    var center := CenterContainer.new()
    menu.add_child(center)

    center.set_anchors_and_offsets_preset(
        Control.PRESET_FULL_RECT
    )

    var content := Control.new()
    content.custom_minimum_size = Vector2(900, 600)
    center.add_child(content)

    make_label(
        content,
        "НАСЛЕДИЕ",
        Vector2(0, 35),
        Vector2(900, 90),
        62
    )

    make_label(
        content,
        "ШАМХАЛЬСТВА",
        Vector2(0, 120),
        Vector2(900, 90),
        62
    )

    make_label(
        content,
        "К А В К А З   •   1 4 4 4",
        Vector2(0, 215),
        Vector2(900, 60),
        28
    )

    make_button(
        content,
        "НАЧАТЬ КАМПАНИЮ",
        Vector2(250, 310),
        Vector2(400, 78),
        start_game
    )

    make_button(
        content,
        "ВЫХОД",
        Vector2(250, 410),
        Vector2(400, 72),
        quit_game
    )

    make_label(
        content,
        "Демонстрационная версия 0.1",
        Vector2(0, 515),
        Vector2(900, 50),
        21
    )

func create_interface():
    var top := ColorRect.new()
    top.color = Color(0.03, 0.04, 0.04, 0.88)
    ui.add_child(top)
    top.anchor_right = 1.0
    top.offset_bottom = 70

    info = make_label(
        top,
        "",
        Vector2(0, 0),
        Vector2(1280, 70),
        25
    )

    info.anchor_right = 1.0
    info.offset_right = 0

    var bottom := HBoxContainer.new()
    ui.add_child(bottom)

    bottom.anchor_top = 1.0
    bottom.anchor_bottom = 1.0
    bottom.anchor_right = 1.0

    bottom.offset_top = -95
    bottom.offset_bottom = -15
    bottom.offset_left = 15
    bottom.offset_right = -15

    bottom.add_theme_constant_override("separation", 10)

    var b1 := make_button(
        bottom, "Нанять +300",
        Vector2.ZERO, Vector2.ZERO, recruit
    )

    var b2 := make_button(
        bottom, "В атаку",
        Vector2.ZERO, Vector2.ZERO, attack
    )

    var b3 := make_button(
        bottom, "Стоп",
        Vector2.ZERO, Vector2.ZERO, stop_army
    )

    var b4 := make_button(
        bottom, "Приблизить",
        Vector2.ZERO, Vector2.ZERO, zoom_in
    )

    var b5 := make_button(
        bottom, "Отдалить",
        Vector2.ZERO, Vector2.ZERO, zoom_out
    )

    var b6 := make_button(
        bottom, "Заново",
        Vector2.ZERO, Vector2.ZERO, restart_game
    )

    for b in [b1, b2, b3, b4, b5, b6]:
        b.size_flags_horizontal = Control.SIZE_EXPAND_FILL

    message = make_label(
        ui,
        "Коснитесь земли для перемещения армии",
        Vector2(0, 76),
        Vector2(1280, 45),
        23
    )

    message.anchor_right = 1.0
    message.offset_right = 0

func start_game():
    menu.visible = false
    ui.visible = true
    playing = true
    message.text = "Разгромите красную армию. Коснитесь земли для движения."
    refresh()

func quit_game():
    get_tree().quit()

func restart_game():
    get_tree().reload_current_scene()

func refresh():
    info.text = (
        "ШАМХАЛЬСТВО   |   %02d.%d   |   Золото: %d   |   Армия: %d   |   Враг: %d"
        % [month, year, gold, troops, enemies]
    )

func recruit():
    if finished:
        return

    if gold < 100:
        message.text = "Недостаточно золота. Нужно 100."
        return

    gold -= 100
    troops += 300

    message.text = "Набрано 300 воинов."
    refresh()

func attack():
    if finished or enemies <= 0:
        return

    destination = enemy.position
    moving = true
    marker.visible = true
    marker.position = destination

    message.text = "Армия выдвинулась к противнику."

func stop_army():
    if finished:
        return

    moving = false
    marker.visible = false
    message.text = "Армия остановлена."

func zoom_in():
    camera.size = maxf(14.0, camera.size - 3.0)

func zoom_out():
    camera.size = minf(32.0, camera.size + 3.0)

func _unhandled_input(event):
    if not playing or finished:
        return

    if event is InputEventMouseButton:
        if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
            move_to_screen(event.position)

func move_to_screen(screen_position: Vector2):
    var origin := camera.project_ray_origin(screen_position)
    var direction := camera.project_ray_normal(screen_position)

    var ground := Plane(Vector3.UP, 0.1)
    var point = ground.intersects_ray(origin, direction)

    if point == null:
        return

    if point.x > 13.0 or point.x < -15.0:
        message.text = "Армия не может пройти туда."
        return

    if point.z < -9.0 or point.z > 10.0:
        message.text = "За пределами доступной территории."
        return

    destination = Vector3(point.x, 0.1, point.z)
    moving = true

    marker.position = destination
    marker.visible = true

    message.text = "Приказ принят."

func _process(delta):
    if not playing or finished:
        return

    timer += delta

    if timer >= 8.0:
        timer = 0.0
        advance_month()

    if moving:
        army.position = army.position.move_toward(
            destination,
            delta * 3.5
        )

        if army.position.distance_to(destination) < 0.12:
            moving = false
            marker.visible = false

    if enemies > 0:
        var distance := army.position.distance_to(enemy.position)

        if distance < 2.1:
            battle = true
            combat_timer += delta

            if combat_timer >= 1.0:
                combat_timer = 0.0
                fight()
        else:
            battle = false

            if distance < 7.0:
                enemy.position = enemy.position.move_toward(
                    army.position,
                    delta * 0.65
                )

func advance_month():
    month += 1

    if month > 12:
        month = 1
        year += 1

    var income := 65
    var expenses := int(troops / 100.0)

    gold = maxi(0, gold + income - expenses)
    refresh()

func fight():
    var our_loss := randi_range(60, 140)
    var enemy_loss := randi_range(90, 180)

    troops = maxi(0, troops - our_loss)
    enemies = maxi(0, enemies - enemy_loss)

    message.text = (
        "Сражение! Наши потери: %d. Потери врага: %d."
        % [our_loss, enemy_loss]
    )

    if troops <= 0:
        army.visible = false
        marker.visible = false
        message.text = "ПОРАЖЕНИЕ. Нажмите «Заново»."
        finished = true
        moving = false

    elif enemies <= 0:
        enemy.visible = false
        marker.visible = false
        gold += 500

        message.text = "ПОБЕДА! Шамхальство выстояло. Получено 500 золота."
        finished = true
        moving = false

    refresh()
